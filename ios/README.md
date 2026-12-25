# Zoor for iPhone

The native iPhone app. It wraps the web app (`../index.html`) and keeps the saved data in the app's own files.

## How it works

- **Web app inside.** A build step copies `index.html`, `fonts/` and the icons from the repo root into the app, so the iPhone app always ships the current web code and works offline. Edit the web app as usual; rebuild the iPhone app to pick it up.
- **Saved data.** The web app still uses localStorage key `liftlog.v1`. Every write to Zoor's keys is mirrored to `Application Support/Zoor/store.json`, and that file is put back into localStorage before each page load. The data shape and `MIG` rules in `index.html` are unchanged.
- **Save warnings.** If writing `store.json` fails, a red note at the top says Zoor couldn't save, with Try again (it clears after the next good save). If `store.json` can't be read at launch, it is copied to `store.unreadable-<time>.json` before anything writes over it, and a note asks you to check your history. Saves get a few seconds to finish when the app goes to the background.
- **Backups.** More > Back up opens the iPhone share sheet (Save to Files, AirDrop). More > Restore opens the file picker. Use these to move history from the web app into the iPhone app.
- **Sound.** Timer beeps play with the ring switch on silent and mix over music.
- **Screen awake.** The run-walk timer and workouts keep the screen on through the app.

## Not yet (needs the paid Apple Developer Program)

A free Apple account can install on your own iPhone for 7 days at a time, but it can't use iCloud or in-app purchases. Those are added once enrolled:

- iCloud sync of `store.json` (CloudKit private database).
- Subscriptions and the 14-day trial (StoreKit).

## Run it

1. Open `ios/Zoor.xcodeproj` in Xcode.
2. Select the Zoor target > Signing & Capabilities > Team: your Apple ID (Personal Team). If the bundle ID is taken, change `com.arouzati.zoor` to something unique.
3. Simulator: pick an iPhone and press Run.
4. Your iPhone: plug it in, pick it as the run destination, press Run. The first time, allow the developer on the phone in Settings > General > VPN & Device Management, and turn on Developer Mode (Settings > Privacy & Security). Free installs stop opening after 7 days; press Run again to renew.
