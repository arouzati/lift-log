import Foundation

/// JavaScript injected before the web app's own code runs.
///
/// - Puts the saved data from the app's files back into localStorage.
/// - Mirrors writes to Zoor's keys back to the app (message "set" / "del").
/// - Turns backup downloads into the iPhone share sheet (message "share").
/// - Keeps the screen awake through the native idle timer (message "awake").
enum Bridge {
    static func script(seed: [String: String]) -> String {
        source
            .replacingOccurrences(of: "__KEYS__", with: json(LocalStore.keys))
            .replacingOccurrences(of: "__SEED__", with: json(seed))
    }

    private static func json(_ value: Any) -> String {
        guard let data = try? JSONSerialization.data(withJSONObject: value),
              let text = String(data: data, encoding: .utf8) else { return "null" }
        return text
    }

    private static let source = #"""
    (function () {
      var keys = __KEYS__;
      var seed = __SEED__ || {};
      var post = function (m) {
        try { window.webkit.messageHandlers.zoor.postMessage(m); } catch (e) {}
      };

      // 1. The app's saved copy wins. Anything only in localStorage goes up to the app.
      try {
        keys.forEach(function (k) {
          if (Object.prototype.hasOwnProperty.call(seed, k)) {
            localStorage.setItem(k, seed[k]);
          } else {
            var v = localStorage.getItem(k);
            if (v !== null) post({ t: 'set', k: k, v: v });
          }
        });
      } catch (e) {}

      // 2. Mirror every later write to Zoor's keys.
      var sp = Storage.prototype;
      var setItem = sp.setItem, removeItem = sp.removeItem, clear = sp.clear;
      var mine = function (store, k) {
        try { return store === window.localStorage && keys.indexOf(String(k)) >= 0; } catch (e) { return false; }
      };
      sp.setItem = function (k, v) {
        setItem.call(this, k, v);
        if (mine(this, k)) post({ t: 'set', k: String(k), v: String(v) });
      };
      sp.removeItem = function (k) {
        removeItem.call(this, k);
        if (mine(this, k)) post({ t: 'del', k: String(k) });
      };
      sp.clear = function () {
        clear.call(this);
        try {
          if (this === window.localStorage) keys.forEach(function (k) { post({ t: 'del', k: k }); });
        } catch (e) {}
      };

      // 3. Backup "downloads" open the share sheet (Save to Files, AirDrop, iCloud Drive).
      var blobs = {};
      var createObjectURL = URL.createObjectURL;
      URL.createObjectURL = function (b) {
        var u = createObjectURL.call(URL, b);
        if (b instanceof Blob) blobs[u] = b;
        return u;
      };
      var click = HTMLAnchorElement.prototype.click;
      HTMLAnchorElement.prototype.click = function () {
        var b = blobs[this.href];
        if (b && this.hasAttribute('download')) {
          var name = this.getAttribute('download') || 'zoor-backup.json';
          b.text().then(function (t) { post({ t: 'share', name: name, data: t }); });
          return;
        }
        return click.call(this);
      };

      // 4. Screen wake lock through the app, which works reliably on iPhone.
      var held = 0;
      var wakeLock = {
        request: function () {
          held++;
          post({ t: 'awake', on: true });
          var handlers = [];
          var lock = {
            released: false,
            type: 'screen',
            addEventListener: function (e, f) { if (e === 'release') handlers.push(f); },
            removeEventListener: function () {},
            release: function () {
              if (lock.released) return Promise.resolve();
              lock.released = true;
              held = Math.max(0, held - 1);
              if (!held) post({ t: 'awake', on: false });
              handlers.forEach(function (f) { try { f(); } catch (e) {} });
              return Promise.resolve();
            }
          };
          return Promise.resolve(lock);
        }
      };
      try { Object.defineProperty(navigator, 'wakeLock', { value: wakeLock, configurable: true }); } catch (e) {}

      // 5. App feel: no text selection or callouts on buttons, no grey tap flash, no zoom.
      //    Fields stay selectable. Applied here so the web app itself is unchanged.
      var feel = function () {
        var st = document.createElement('style');
        st.textContent = 'body{-webkit-user-select:none;user-select:none;-webkit-touch-callout:none;-webkit-tap-highlight-color:transparent}' +
          'input,textarea,[contenteditable]{-webkit-user-select:text;user-select:text;-webkit-touch-callout:default}';
        (document.head || document.documentElement).appendChild(st);
        var vp = document.querySelector('meta[name=viewport]');
        if (vp && !/maximum-scale/.test(vp.content)) vp.content += ',maximum-scale=1,user-scalable=no';
      };
      if (document.readyState === 'loading') document.addEventListener('DOMContentLoaded', feel); else feel();

      window.zoorNative = true;
    })();
    """#
}
