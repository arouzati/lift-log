import Foundation

/// JavaScript injected before the web app's own code runs.
///
/// - Puts the saved data from the app's files back into localStorage.
/// - Mirrors writes to Zoor's keys back to the app (message "set" / "del").
/// - Turns backup downloads into the iPhone share sheet (message "share").
/// - Keeps the screen awake through the native idle timer (message "awake").
/// - Shows a warning when the app can't save or couldn't read its save file
///   (window.zoorSaveProblem, called by the app; messages "retry" / "ack").
enum Bridge {
    static func script(seed: [String: String], problem: LocalStore.Problem) -> String {
        source
            .replacingOccurrences(of: "__KEYS__", with: json(LocalStore.keys))
            .replacingOccurrences(of: "__SEED__", with: json(seed))
            .replacingOccurrences(of: "__PROBLEM__", with: json([problem.rawValue]))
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

      // 6. Save warnings. The app's file is the copy that counts, so a failed write
      //    or an unreadable file must never be silent. The note sits outside #app,
      //    so the web app's re-renders don't remove it.
      var note = null;
      var NOTES = {
        write: ['Zoor couldn\u2019t save',
          'Your latest changes are on screen but not saved to this iPhone, so they could be lost if the app closes. Tap Try again. If this keeps showing, back up from More now and free up space on the phone.',
          'Try again', 'retry'],
        read: ['Zoor couldn\u2019t open its save file',
          'A copy of the file was kept, and Zoor is using the data still in the app. Check your history. If something is missing, restore a backup from More.',
          'OK', 'ack']
      };
      var showNote = function (kind) {
        var n = NOTES[kind];
        if (!n) { if (note) { note.remove(); note = null; } return; }
        if (!document.body) { document.addEventListener('DOMContentLoaded', function () { showNote(kind); }); return; }
        if (!note) {
          note = document.createElement('div');
          note.setAttribute('role', 'alert');
          note.style.cssText = 'position:fixed;z-index:2147483647;left:12px;right:12px;' +
            'top:calc(env(safe-area-inset-top) + 8px);padding:14px 16px;border-radius:14px;' +
            'background:#1c1b19;color:#f6eedc;border:1.5px solid #ff5a4e;box-shadow:0 8px 30px rgba(0,0,0,.6);' +
            'font:15px/1.35 -apple-system,system-ui,sans-serif;-webkit-user-select:none;user-select:none';
          document.body.appendChild(note);
        }
        note.innerHTML = '';
        var h = document.createElement('div');
        h.style.cssText = 'font-weight:700;font-size:17px;margin-bottom:4px';
        h.textContent = n[0];
        var p = document.createElement('div');
        p.textContent = n[1];
        var b = document.createElement('button');
        b.type = 'button';
        b.textContent = n[2];
        b.style.cssText = 'margin-top:10px;min-height:44px;padding:0 18px;border-radius:10px;border:0;' +
          'background:#f6eedc;color:#111;font:600 16px -apple-system,system-ui,sans-serif';
        b.addEventListener('click', function () {
          post({ t: n[3] });
          if (n[3] !== 'retry') return;
          b.textContent = 'Saving\u2026';
          setTimeout(function () { b.textContent = n[2]; }, 1500);
        });
        note.appendChild(h); note.appendChild(p); note.appendChild(b);
      };
      window.zoorSaveProblem = showNote;
      if (__PROBLEM__[0]) showNote(__PROBLEM__[0]);

      window.zoorNative = true;
    })();
    """#
}
