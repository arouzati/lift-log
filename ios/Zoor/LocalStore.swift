import Foundation
import UIKit

/// Zoor's saved data, kept in the app's own files (Application Support).
///
/// The web app still reads and writes localStorage. Every write to the keys
/// below is mirrored here, and this copy is put back into localStorage each
/// time the page loads, so the app's files are the copy that counts.
/// iCloud sync is added on top of this file once the Apple Developer Program
/// membership allows the iCloud capability.
///
/// Problems are never silent: `onProblem` reports a failed write (until a later
/// write succeeds) and a save file that could not be read at launch.
final class LocalStore {
    static let keys: [String] = [
        "liftlog.v1",
        "liftlog.v1.before-upgrade",
        "liftlog.v1.unreadable",
        "zoor.rwt",
    ]

    enum Problem: String {
        case none = ""
        case write   // the latest data could not be written to the file
        case read    // the file was there at launch but could not be read
    }

    private(set) var values: [String: String] = [:]
    /// Called on the main queue whenever `problem` changes.
    var onProblem: ((Problem) -> Void)?

    private let url: URL
    private let queue = DispatchQueue(label: "zoor.localstore")
    private var writeFailed = false
    private var readFailed = false
    /// True when an unreadable file could not be copied aside. Writing would then
    /// replace it, so the app leaves it alone and keeps warning instead.
    private var blocked = false

    var problem: Problem { writeFailed ? .write : (readFailed ? .read : .none) }

    init() {
        let fm = FileManager.default
        let dir = fm.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
            .appendingPathComponent("Zoor", isDirectory: true)
        try? fm.createDirectory(at: dir, withIntermediateDirectories: true)
        url = dir.appendingPathComponent("store.json")

        guard fm.fileExists(atPath: url.path) else { return }  // first launch
        if let data = try? Data(contentsOf: url),
           let saved = try? JSONDecoder().decode([String: String].self, from: data) {
            values = saved
            return
        }
        // The file is there but can't be read. Keep a copy before anything writes
        // over it; the page then sends up whatever is still in localStorage.
        readFailed = true
        let stamp = ISO8601DateFormatter().string(from: Date())
            .replacingOccurrences(of: ":", with: "-")
        let aside = dir.appendingPathComponent("store.unreadable-\(stamp).json")
        do { try fm.copyItem(at: url, to: aside) } catch { blocked = true; writeFailed = true }
    }

    /// Sets or (with nil) removes a value, then writes the file in the background.
    func set(_ key: String, _ value: String?) {
        guard LocalStore.keys.contains(key) else { return }
        values[key] = value
        write()
    }

    /// Writes the current values to the file. Also used by "Try again".
    func write() {
        let snapshot = values
        let url = self.url
        let blocked = self.blocked
        // Let the write finish even if the app is sent to the background right now.
        let bg = BackgroundTask()
        bg.begin()
        queue.async { [weak self] in
            var ok = false
            if !blocked, let data = try? JSONEncoder().encode(snapshot) {
                ok = (try? data.write(to: url, options: [.atomic, .completeFileProtectionUntilFirstUserAuthentication])) != nil
            }
            DispatchQueue.main.async {
                self?.finished(ok: ok)
                bg.end()
            }
        }
    }

    /// The person has seen the "couldn't open" note.
    func dismissReadProblem() {
        guard readFailed else { return }
        let before = problem
        readFailed = false
        if problem != before { onProblem?(problem) }
    }

    private func finished(ok: Bool) {
        let before = problem
        writeFailed = !ok
        if problem != before { onProblem?(problem) }
    }
}

/// Asks iOS for a few seconds to finish a save when the app goes to the background.
/// Used on the main queue only.
private final class BackgroundTask {
    private var id = UIBackgroundTaskIdentifier.invalid

    func begin() {
        id = UIApplication.shared.beginBackgroundTask(withName: "zoor.save") { [weak self] in self?.end() }
    }

    func end() {
        guard id != .invalid else { return }
        UIApplication.shared.endBackgroundTask(id)
        id = .invalid
    }
}
