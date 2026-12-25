import Foundation

/// Zoor's saved data, kept in the app's own files (Application Support).
///
/// The web app still reads and writes localStorage. Every write to the keys
/// below is mirrored here, and this copy is put back into localStorage each
/// time the page loads, so the app's files are the copy that counts.
/// iCloud sync is added on top of this file once the Apple Developer Program
/// membership allows the iCloud capability.
final class LocalStore {
    static let keys: [String] = [
        "liftlog.v1",
        "liftlog.v1.before-upgrade",
        "liftlog.v1.unreadable",
        "zoor.rwt",
    ]

    private(set) var values: [String: String] = [:]
    private let url: URL
    private let queue = DispatchQueue(label: "zoor.localstore")

    init() {
        let fm = FileManager.default
        let dir = fm.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
            .appendingPathComponent("Zoor", isDirectory: true)
        try? fm.createDirectory(at: dir, withIntermediateDirectories: true)
        url = dir.appendingPathComponent("store.json")
        if let data = try? Data(contentsOf: url),
           let saved = try? JSONDecoder().decode([String: String].self, from: data) {
            values = saved
        }
    }

    /// Sets or (with nil) removes a value, then writes the file in the background.
    func set(_ key: String, _ value: String?) {
        guard LocalStore.keys.contains(key) else { return }
        values[key] = value
        let snapshot = values
        let url = self.url
        queue.async {
            guard let data = try? JSONEncoder().encode(snapshot) else { return }
            try? data.write(to: url, options: [.atomic, .completeFileProtectionUntilFirstUserAuthentication])
        }
    }
}
