# Zoor — handoff for Claude Code

Written 2026-12-10 by Claude (chat) for Claude Code. Read this before any work in this repo.

## What Zoor is

Zoor: House of Strength. A training app for lifting, cardio and mobility. The idea is balance across the three. Formerly "Lift Log".

- Owner: Amir Rouzati. He approves everything.
- Live app: https://arouzati.github.io/lift-log (home-screen web app on iPhone).
- Repo: github.com/arouzati/lift-log, public, GitHub Pages from `main`.
- Amir uses the live app for his real gym sessions. His data is real.

## Rules. Do not break these.

1. **Nothing is published until Amir says "update".** Pushing to `main` publishes to the live app. Commit locally. Do not push until he says the word.
2. **Never submit, enroll, buy, publish or post anything.** No App Store submission. No Apple Developer enrollment. No Small Business Program application. Amir does those himself.
3. **Never invent** his enrollment status, earnings, or code he has. If you don't know, ask.
4. **Protect his data.** All data lives in the phone's localStorage under the key `liftlog.v1`. Do not rename the key. The data carries a version (`S.ver`); change its shape only by adding a step to the end of `MIG` in index.html. Do not change the URL path `/lift-log`. Either one wipes his history. Any change to the data shape needs a migration that keeps old data working.
5. **Keep his personal history out of the repo.** It is public.
6. **Bump the cache name in `sw.js`** (now `liftlog-v20`) on every published change, or phones keep the old version.
7. **Plain and direct.** Short sentences. Ask him one thing at a time when you need a decision.
8. **End every session with a "For Muse" block** (format below).

## Who does what

- **Claude Code:** writes the code.
- **Claude (chat):** planning, research, and the tracking files.
- **Muse:** Amir's other assistant. Checks live facts, App Store rules and enrollment steps. Tracks tasks. Does not write code.
- **Amir:** the bridge. Claude and Muse share nothing automatically. He copies things between them.

Tracking lives in Google Drive: `Muse + Claude — Apps/Zoor/` with APP-BRIEF.md, DECISIONS.md, TASKS.md, BUILD-LOG.md.

### "For Muse" block, end of every session

```
FOR MUSE — YYYY-MM-DD
Changed:
Files:
For Muse: what Muse needs to check or do next
Blocked on:
```

## The code today

Everything is in the repo root. No build step. No dependencies.

- `index.html` — the whole app. HTML, CSS and JavaScript in one file (~77 KB).
- `sw.js` — service worker for offline use.
- `manifest.json` — home-screen app name, colours, icons.
- `icon-180.png`, `icon-192.png`, `icon-512.png` — live icon (mosaic mil on plain lapis).
- `alt-icons/` — the two shortlisted icons.

### What is built

- Tabs: Dashboard, Workout, centre plus (start next / resume), Progress, More.
- Dashboard: weekly rings, next-up card, best lifts, insight tiles, backup reminder.
- Workout: week strip, routine cards, routine editor, empty workout.
- Logging: exercise strip, one exercise at a time, target column, RIR badge, custom keypad with RIR dots, rest timer with ±10 s and presets.
- Workout complete: totals, records, offer to save changes back to the routine.
- Progress: per-exercise chart (est. 1RM, top weight, volume), weekly volume, sets by muscle group.
- Levels: benchmarks and ranks for cardio, strength, mobility. Plain-English level names.
- More: categorised settings rows, history, backup and restore, reset.
- Library: 108 standard exercises in 7 groups, plus custom exercises.
- Logic: RIR-aware double progression, set-to-set adjustment, least-recently-done rotation.

## Update queue (build these, publish only on "update")

1. **Rest times by exercise type, plus a rest picker.** Heavy barbell lifts 3:00, other compounds 2:00, isolation and bodyweight 1:00, timed holds 0:30. Routines still on the old blanket 90 s move to these once. Each exercise in Edit routine gets a "Rest" picker (none to 4:00). NOTE: this was built in a chat session (commit 86c8859) but that commit is NOT in this repo. Rebuild it. Open question for Amir: raise isolation and bodyweight to 1:30?
2. **Auto go to the next exercise** when the last set is logged. To settle: move at once or after a short pause. Keep the rest timer running across the move.
3. **Exercise strip order.** Current exercise always first, at the left edge. Finished exercises (all sets green) move to the end. Display only. The logged order stays as done.
4. **No more "Unranked".** Friendlier starting label (proposed "Getting started", Amir to confirm). One logged workout earns level 1. Untested pillars read "Not tested yet" and do not block the rank.
5. **Three-pillar level triangle.** Strength top, cardio bottom left, mobility bottom right. Five rings for five levels. The athlete's shape drawn inside. Rank label in the middle. Overall rank follows the weakest pillar (balance).

## Later, not in the queue

- Align the RIR circles into even columns on the routine preview and logging screen.
- After set 1 is logged, pre-fill the remaining sets (weight and reps toward the top of the rep range at target RIR).
- A slight progression toward a top set. Confirm with Amir what he means first.
- Share cards for Instagram, Facebook, X and Threads. Amir finds in-app social feeds cringe. Sharing out is the route.
- Gym profiles for his two Life Time clubs (waiting on his floor videos).
- Cardio logging, injury flag, exercise cues or photos, automatic cloud sync.

## Native iPhone app (next phase, not started)

- Plan: wrap the web app as an iPhone app in Xcode, then add HealthKit.
- Apple Watch runs one workout session at a time. Apple Workout owns the watch. Zoor logs on the phone. Amir does not want to log lifts on the watch.
- First native features: rest-timer local notification (so the watch taps when rest ends), HealthKit sync, forced-update screen.
- Build the forced-update screen early.
- Apple Developer Program: Amir is NOT enrolled. $99/year. Individual vs Organization undecided. Without it, no TestFlight. Free 7-day device installs may do for a trial.
- Ask Amir whether Xcode is installed on his new MacBook before assuming it is.

## App Store rules to remember

These came from a reel. Muse is verifying them. Treat as cautions, not facts.

- Never mention Android in the App Store description.
- In the EU, Apple may show the developer's address on the app page if they are a trader. Flag before any submission.
- A featuring nomination can be submitted in App Store Connect, at least 3 weeks before launch.

## Design

- Feel: clean, smart, intentional.
- Dark charcoal background, soft grey text. Colour only on data. No exercise photos yet.
- Bottom tab bar with icons.
- Amir likes MacroFactor Workouts' UI. He finds Hevy clunky.
- Curated exercise list. No odd variations.
- Icon palette: lapis #183480, turquoise #26b2b2 / #14868e, cream #f6eedc, gold #d6a442.
- Level names stay plain English, not Persian terms.
- A full design pass is still owed. Amir has a DESIGN.md with the process. Ask him for it before any visual redesign.

## Not decided. Ask, don't assume.

- Monetization and price.
- Individual vs Organization for Apple.
- Wording of the starting level label.
- Rest time for isolation and bodyweight (1:00 or 1:30).
