import SwiftUI
import UIKit
import WebKit

/// Shows the Zoor web app (bundled in the app, so it works offline) in a web view.
struct WebShell: UIViewRepresentable {
    func makeCoordinator() -> Coordinator { Coordinator() }

    func makeUIView(context: Context) -> WKWebView {
        let coordinator = context.coordinator
        let config = WKWebViewConfiguration()
        config.setURLSchemeHandler(WebFiles(), forURLScheme: WebFiles.scheme)
        config.mediaTypesRequiringUserActionForPlayback = []
        config.allowsInlineMediaPlayback = true
        config.userContentController.add(coordinator, name: "zoor")

        let webView = WKWebView(frame: .zero, configuration: config)
        webView.isOpaque = false
        webView.backgroundColor = .black
        webView.scrollView.backgroundColor = .black
        // The page handles the notch and home bar itself (viewport-fit=cover).
        webView.scrollView.contentInsetAdjustmentBehavior = .never
        // Swipe from the left edge goes back (the web app gives each sub-screen a history entry).
        webView.allowsBackForwardNavigationGestures = true
        // No Safari-style link previews or page zoom: it should feel like an app, not a web page.
        webView.allowsLinkPreview = false
        webView.scrollView.pinchGestureRecognizer?.isEnabled = false
        webView.navigationDelegate = coordinator
        webView.uiDelegate = coordinator
        #if DEBUG
        if #available(iOS 16.4, *) { webView.isInspectable = true }
        #endif

        coordinator.webView = webView
        coordinator.watchStore()
        coordinator.refreshScripts(webView)
        webView.load(URLRequest(url: WebFiles.start))
        return webView
    }

    func updateUIView(_ uiView: WKWebView, context: Context) {}

    final class Coordinator: NSObject, WKScriptMessageHandler, WKNavigationDelegate, WKUIDelegate {
        let store = LocalStore()
        weak var webView: WKWebView?

        /// Shows or clears the save warning on the page whenever the store's state changes.
        func watchStore() {
            store.onProblem = { [weak self] problem in
                guard let webView = self?.webView else { return }
                webView.evaluateJavaScript("window.zoorSaveProblem && window.zoorSaveProblem('\(problem.rawValue)')")
            }
        }

        /// Rebuilds the start-up script with the latest saved data. Runs before every
        /// page load, so a reload never brings back older data.
        func refreshScripts(_ webView: WKWebView) {
            let ucc = webView.configuration.userContentController
            ucc.removeAllUserScripts()
            ucc.addUserScript(WKUserScript(
                source: Bridge.script(seed: store.values, problem: store.problem),
                injectionTime: .atDocumentStart,
                forMainFrameOnly: true))
        }

        // MARK: Messages from the page

        func userContentController(_ userContentController: WKUserContentController,
                                   didReceive message: WKScriptMessage) {
            guard let body = message.body as? [String: Any],
                  let type = body["t"] as? String else { return }
            switch type {
            case "set":
                if let key = body["k"] as? String, let value = body["v"] as? String {
                    store.set(key, value)
                }
            case "del":
                if let key = body["k"] as? String { store.set(key, nil) }
            case "retry":
                store.write()
            case "ack":
                store.dismissReadProblem()
            case "awake":
                UIApplication.shared.isIdleTimerDisabled = (body["on"] as? Bool) ?? false
            case "share":
                if let name = body["name"] as? String, let data = body["data"] as? String {
                    share(name: name, text: data)
                }
            default:
                break
            }
        }

        private func share(name: String, text: String) {
            let safe = name.replacingOccurrences(of: "/", with: "-")
            let file = FileManager.default.temporaryDirectory
                .appendingPathComponent(safe.isEmpty ? "zoor-backup.json" : safe)
            do { try text.write(to: file, atomically: true, encoding: .utf8) } catch { return }
            guard let webView, let root = webView.window?.rootViewController else { return }
            var top = root
            while let presented = top.presentedViewController { top = presented }
            let sheet = UIActivityViewController(activityItems: [file], applicationActivities: nil)
            sheet.popoverPresentationController?.sourceView = webView
            top.present(sheet, animated: true)
        }

        // MARK: Navigation

        func webView(_ webView: WKWebView,
                     decidePolicyFor navigationAction: WKNavigationAction,
                     decisionHandler: @escaping (WKNavigationActionPolicy) -> Void) {
            guard let url = navigationAction.request.url, let scheme = url.scheme else {
                decisionHandler(.cancel)
                return
            }
            if scheme == WebFiles.scheme {
                if navigationAction.targetFrame?.isMainFrame == true { refreshScripts(webView) }
                decisionHandler(.allow)
            } else if ["about", "blob", "data"].contains(scheme) {
                decisionHandler(.allow)
            } else {
                // Web links (help pages, Apple Watch, etc.) open outside the app.
                UIApplication.shared.open(url)
                decisionHandler(.cancel)
            }
        }

        func webView(_ webView: WKWebView,
                     createWebViewWith configuration: WKWebViewConfiguration,
                     for navigationAction: WKNavigationAction,
                     windowFeatures: WKWindowFeatures) -> WKWebView? {
            if let url = navigationAction.request.url, url.scheme != WebFiles.scheme {
                UIApplication.shared.open(url)
            }
            return nil
        }

        func webViewWebContentProcessDidTerminate(_ webView: WKWebView) {
            webView.reload()
        }
    }
}

/// Serves the bundled web files (the "Web" folder in the app) at zoor://app/.
final class WebFiles: NSObject, WKURLSchemeHandler {
    static let scheme = "zoor"
    static let start = URL(string: "zoor://app/index.html")!

    private let root: URL = Bundle.main.resourceURL!
        .appendingPathComponent("Web", isDirectory: true)
        .standardizedFileURL

    func webView(_ webView: WKWebView, start urlSchemeTask: WKURLSchemeTask) {
        guard let url = urlSchemeTask.request.url else { return }
        var path = url.path
        if path.isEmpty || path == "/" { path = "/index.html" }
        let file = root.appendingPathComponent(String(path.dropFirst())).standardizedFileURL

        guard file.path.hasPrefix(root.path + "/"), let data = try? Data(contentsOf: file) else {
            let missing = HTTPURLResponse(url: url, statusCode: 404, httpVersion: "HTTP/1.1", headerFields: nil)!
            urlSchemeTask.didReceive(missing)
            urlSchemeTask.didFinish()
            return
        }
        let headers = [
            "Content-Type": Self.mimeType(file.pathExtension),
            "Content-Length": String(data.count),
            "Cache-Control": "no-cache",
        ]
        let ok = HTTPURLResponse(url: url, statusCode: 200, httpVersion: "HTTP/1.1", headerFields: headers)!
        urlSchemeTask.didReceive(ok)
        urlSchemeTask.didReceive(data)
        urlSchemeTask.didFinish()
    }

    func webView(_ webView: WKWebView, stop urlSchemeTask: WKURLSchemeTask) {}

    private static func mimeType(_ ext: String) -> String {
        switch ext.lowercased() {
        case "html": return "text/html; charset=utf-8"
        case "js": return "text/javascript; charset=utf-8"
        case "css": return "text/css; charset=utf-8"
        case "json": return "application/json"
        case "png": return "image/png"
        case "svg": return "image/svg+xml"
        case "woff2": return "font/woff2"
        case "txt": return "text/plain; charset=utf-8"
        default: return "application/octet-stream"
        }
    }
}
