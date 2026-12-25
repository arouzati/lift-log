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
6. **Bump the cache name in `sw.js`** (now `liftlog-v38` live) on every published change, or phones keep the old version.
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
- `icon-180.png`, `icon-192.png`, `icon-512.png` — live icon (mosaic mil on near-black; lapis original in alt-icons/3).
- `alt-icons/` — the two shortlisted icons.

### What is built

- Tabs: Today, Train, centre plus (start next / resume), Progress, More.
- Today: race countdown, marathon block week, weekly goals vs done, today's plan, run and mobility log, backup reminder. Best lifts and insight tiles are on Progress > Charts.
- Train: week strip, routine cards, routine editor, empty workout.
- Logging: exercise strip, one exercise at a time, target column, RIR badge, custom keypad with RIR dots, rest timer with ±10 s and presets.
- Workout complete: totals, records, offer to save changes back to the routine.
- Progress: per-exercise chart (est. 1RM, top weight, volume), weekly volume, sets by muscle group.
- Levels: benchmarks and ranks for cardio, strength, mobility. Plain-English level names.
- More: categorised settings rows, history, backup and restore, spreadsheet import (workouts and routines), reset.
- Library: 109 standard exercises (Landmine Press added in v38) in 7 groups, plus custom exercises.
- Logic: RIR-aware double progression, set-to-set adjustment, least-recently-done rotation.

## Update queue (build these, publish only on "update")

Empty. Published 2026-12-25 as liftlog-v38 (Amir said "update"): setup work from claude/project-thread-4m6it6 merged with the Sunday calendar branch claude/project-thread-nvq0tz, no data version change (S.plan.avoid, S.plan.doc, S.plan.sw, S.plan.sh, S.plan.spl are optional fields):

0. Month calendar and Train week strip start on Sunday (Amir, 2026-12-25). Display only: plan weeks, weekly totals and the Today strip stay Monday to Sunday.

1. Areas to protect (Amir, 2026-12-24). Setup step 5 "Anything to work around?": pick areas (knees, lower back, shoulders, hips, wrists or elbows, ankles or feet, neck, somewhere else), then "Hurts right now" / "Old injury, fine now", then "Has a doctor limited your exercise?". Banned moves per area (AV) swap to the same movement pattern for the equipment (PAT, pickEx); the mobility routine drops banned moves. Hurts now = health 'pain' (4 in reserve, plus one mobility session, run-walk starts 2 steps lower for knee/hip/ankle/back). Doctor = p.doc (no hard runs).
2. Swap on the plan screen: "Your lifts" lists Full body A/B(/C); Swap cycles a slot through same-pattern moves (saved in S.plan.sw).
3. More > Your plan (only phones with S.plan): summary plus "Change my plan", which reruns setup prefilled. Keeps history, start date, check-in, and the race block if race and date are unchanged; rebuilds Full body A/B/C only.
4. Audit fixes: plan screen says each lift finds its weight the first time and the check-in comes after one lift and one run; routine preview shows the sets and reserve the workout starts with (2 sets in week 1, calibration reserve).
5. Shoulders get one more tap (SHM): pressing overhead, pressing forward, hanging or pull-ups; only those moves swap (none picked = all three). Overhead press swaps to Landmine Press (new library exercise, gym) or high-incline dumbbell press, then lateral raise. Lateral and front raises get "Raise to shoulder height, no higher." when shoulders are protected. S.plan.sh.
6. Lift split (Amir chose full body or upper/lower, 2026-12-24): step 3 asks "How to split your lifts" with pros and cons, from 2 lift days, not for no-equipment. Upper/lower builds Upper A + Lower A, plus Upper B + Lower B from 3 lift days (PUL), ids pA-pD. S.plan.spl. Your plan shows it.
Test: project files zoor/qa/setup/injury-swap-test.js. Old setup tests pass; calibration-checkin test now picks Knees. Also shoulder-overhead-test.js and upper-lower-test.js.

Before that: Published 2026-12-25 as liftlog-v37, no data change (Amir said "update"):

1. Quicker check-in (Amir, 2026-12-24): setup plans show the check-in after one lift and one run (whichever the plan has), with no 2-week wait (chkDue). The check-in lists weights found so far and says how many lifts still find their weight the first time; those keep e.cal and target 3 in reserve (4 with pain) even after the check-in. Week 1 of a setup plan keeps 2 sets. Today's tile just says "Calibration". Hard runs stay on plan weeks: none in weeks 1-2, 1 in week 3, 2 from week 4, and only after the check-in. Test: project files zoor/qa/setup/quick-checkin-test.js.

Before that: published 2026-12-25 as liftlog-v36, no data change (Amir said "update"). Dark icon: icon-180/192/512 now the mosaic mil on near-black (#2a2a2c to #0e0e10), lapis original in alt-icons/3, clear-background dark in alt-icons/4 for a native dark variant. Icon URLs carry ?v=2. iOS web apps get one icon (no auto dark switch) and keep the icon from when they were added, so the phone needs a re-add: export a backup first.

Before that: published 2026-12-25 as liftlog-v35, no data version change (Amir said "update"). S.plan and S.onb are optional fields, like S.race. Two parts:

A. Month calendar: Train header "History" text becomes a calendar icon that opens a month calendar (vCal, sub {v:"cal",id:"YYYY-MM"}): same pillar dots, logged days open the day screen (back says Calendar), arrows for earlier months (next disabled at this month), month totals line, "All history" row. "New routine" text becomes a + icon. Week strip cells fixed so days with dots line up with plain days.

B. Setup for new phones and plan work (from branch claude/project-thread-4m6it6):

1. Setup for new phones (Amir said build it, 2026-12-24). A phone with no saved data opens setup (S.onb): goal, starting point, days + long run day + equipment, optional race, health check, then "Your plan". It writes S.plan and starter routines Full body A/B(/C) from the library with no weights, knee warm-up off. Phones with data never see it; tested that Amir-style data renders the same on every tab. Calibration while S.plan.chk is unset: target 3 in reserve (4 with joint pain), 2 sets in week 1, and for exercises with no history the "Finding your weight" note plus a next-weight suggestion after each set (adjust(), e.cal). No-race plans use baseWeek() (10% caps, cutback every 4th week); half/marathon use the existing block only when there are enough weeks (raceNeed), else base weeks with a taper; a half-only block uses S.block.end/stop. Week-2 check-in (vChk) on Today. No question needs a lookup: weekly miles are tap ranges (MIB), race date can be "Not sure yet" (add later in More > Race, which prefills the race type). Time per session (30/45/60/75, default 45, S.plan.len) on the days screen: fitLen() trims or adds exercises to fit (max 8, 7 for new lifters); runCap() keeps easy runs inside it (~12 min/mi); long runs are not capped. Find-your-weight: a set with 6+ left steps at least 25% (Leg Press 160 -> 200 -> 250); on the last set the note offers + Set, which then carries the suggested weight (e.calw). Same-day lift + run note says lift first for Get stronger plans. Hard runs (Amir, 2026-12-24) for Run better plans only, after the check-in (S.plan.chk): 1 that week, 2 from the next (hardN/hardDays/hardRun). First is intervals (2-4 x 3-4 min hard, 3 min easy), second is tempo (10-20 min). Max 1 in cutback/taper weeks; none on run-walk under 8:1, with joint pain, or on runs under ~29 min; at least one easy run stays besides the long run (2-run weeks may get 1); never the day before the long run. Today hero shows the steps by effort, no pace. Start over now opens setup. Backups carry plan. No trial or paywall. Plan doc: https://claude.ai/artifact/GV8RJf3rhKrgRHU9kSdScq. Tests in project files zoor/qa/setup/. Old QA scripts that open a blank phone now land on setup.

Before that: published 2026-12-24 as liftlog-v34, no data change (Amir said "update"): Today (race block) swaps the run hero for a small "Easy run done" card with a blue check once a run is logged today (unless the timer is running), with "Log another run" under it; mobility row becomes "Mobility done" (teal check) once mobility is logged today. Apple Watch steps are cream text, not grey.

Before that: published 2026-12-24 as liftlog-v33, no data change (Amir said "update"). Three changes from his workout feedback:

1. Run-walk timer redo. Big phase panel (blue while running), timer up to 150 px, round and next part in large text, Pause and Finish pinned above the tab bar, Discard top right (two taps). Sounds: rising tones for run, falling for walk, ticks for the last 3 seconds, a voice says the next part; sound re-opens on any touch and on return to the app (it was dead after a reload or app switch); Test sound button. Run-walk timer on any day: Today > Run-walk timer > pick 1:1 to 8:1 and minutes.

2. Week strip days: Train week strip shows a dot per activity that day (Lift coral, Run blue, Mobility teal; mobility routine k==="M" counts as mobility). Any day with a dot is a button that opens a day screen (vDay, inside Train, back says Train): that day's workouts opened, runs and mobility with delete, "All history" row. "History" link top right of Train. More > Workout history unchanged. History rows say "1 set".

3. RIR keypad fix: the RIR badge in each set row opens the keypad on that set's reps (Reps left row sets RIR); the native RIR menu that covered the keypad is gone.

Before that: Published 2026-12-24 as liftlog-v31, no data change: HIG fixes from the Apple Design audit (Amir said "do them all"). Swipe back works (each sub-screen gets a history entry with the same URL; popstate restores it). Text follows iPhone Text Size (html uses -apple-system-body; sizes are calc(var(--u)*N), --u = 1/17 rem; tab bar, keypad and hero numbers stay fixed or capped). Field and button borders --edge #6b665c (3:1). Edit routine: one row per exercise, details in a bottom sheet (sets stepper, reps, rest, move, red Remove). 5-second Undo bar for removing an exercise (routine or workout) and deleting a custom exercise. Pillar colours: Lift coral, Run blue, Mobility teal (charts, records, muscle bars); rank triangle and level pips in cream. Plain text buttons lose the underline except Today's links. Disclosure chevrons, history grouped by month, on/off switches (input switch), sticky exercise search with inline Cancel and a Recent group, logging "•••" sheet for move/remove, RIR in its own column, rest timer shows "Rest 1:24" only while running, dark check on green, Finish primary and Discard red, back label Train, Done top right on Edit routine, week strip restyle, More drops the rows that jumped tabs, Start over red, chart dates "Nov 2", calendar icon for Today, filled selected tab icons. Centre + tab left as is (decide at native time).

Before that: published 2026-12-22 as liftlog-v30, no data change: Coach card look (Amir chose design direction B, 2026-12-21). Black background, cream text, Barlow body and Barlow Condensed italic headings (self-hosted in fonts/, OFL, cached by sw.js). Gold marks only today's Start. Today: big lapis hero card for today's run (title, run:walk, speeds left, round Start right), Log run and Apple Watch links under it, This week as one big number with daily run bars, then lifts / mobility / long run, race countdown at the bottom.

Before that: published 2026-12-17 as liftlog-v29, no data change: run-walk timer on Today (Start timer: 5 min walk, run/walk rounds from the ladder step, 5 min walk; beeps at each switch, screen kept awake, survives reload via localStorage key zoor.rwt, Finish and log pre-fills minutes and step). Apple Watch custom-workout steps under each run. Treadmill guide: run about 4.5-5 mph, walk 3-3.5 mph. Tab bar is translucent and blurred.

Before that: published 2026-12-16 as liftlog-v28, DATA CHANGE (MIG step 3->4 adds S.acts): Today tab replaces Dashboard (race countdown, this week's miles / sets / mobility minutes, week strip with lift/run/mobility dots, next lift, Log a run / Log mobility). Workout tab renamed Train. More > Training > Race (name + date). Runs and mobility listed and deletable in Workout history. Backups carry acts and race. Best lifts and Insights moved to Progress > Charts. Marathon block built on the same branch (spec: https://claude.ai/artifact/Jws5RY1KH45BmGfUSdoc6i, research: https://claude.ai/artifact/LcvEG9YnuJL7cixvzBFLCc): More > Race turns on a 42-week block (start Monday, optional half date, long run Saturday). Template TPL in index.html; each week's running = min(template, 1.1 x last week, 1.3 x 4-week avg), long run <= 1.1 x longest run in 30 days; week 1 from last 4 weeks (floor 60 min). Today shows phase/week, goals vs done, today's runs/lift/mobility, cap reasons, pain check. Run log adds run:walk step, effort, pain (optional fields, still MIG step 4). Plain working version: the DESIGN.md design pass comes next (ask Amir for the section 7 brief and reference screenshots).

Before that: published 2026-12-15 as liftlog-v27, no data change: "Stop your watch" note at the top of Workout complete (Done hides it). Same switch as the start note, renamed "Watch reminders" in More > Training.

Before that: published 2026-12-11 as liftlog-v26, no data change: kg imports round to 2.5 lb; RPE to RIR rounds down; backups carry the knee warm-up and watch reminder switches; imported routines stay out of the "next up" rotation; a banner shows if a save fails (storage full); "1 set" / "1 workout" wording; logging toolbar fits the screen (375 px and up).

Before that: published 2026-12-11 as liftlog-v25, no data change. Fixes from the 2026-12-11 checks-and-balances pass: (1) Service worker loads the page network-first and fills its cache past the browser's HTTP cache, so a publish shows on the next open; About shows the version. (2) Set-to-set adjustment had the weight term backwards: going heavier read as harder, lighter as easier. (3) Mid-workout ramp bump now moves the whole top-set group and re-targets it, so doing the bumped sets as told no longer drops the rest. (4) Any touch cancels auto-advance; RIR picker writes to its own exercise. (5) "− Set" on a logged set needs a second tap. (6) Grind drop under 50 lb now drops one step. (7) CSV: "1,000" reads as 1000; Strong's "Duration (sec)" read. (8) Mid-workout bump only counts a lighter set at 80%+ of the top weight (Amir chose), so warm-ups never bump.

Before that: published 2026-12-11 as liftlog-v24, no data change: (1) RIR-driven progression. Spare = (reps+RIR)-(top of range+target RIR); 0 to +2 goes up one step, +3 or more two steps, below 0 holds and adds a rep. Lighter sets follow the top set by the same %. Mid-workout, an easier set 2+ bumps the next different-weight set one step. "+ Set" / "− Set" labels. (2) Spreadsheet import in More > Data. CSV only. Reads Hevy and Strong exports, a Zoor workouts sheet (date, workout, exercise, weight, reps, rir, seconds) and a routines sheet (routine, exercise, sets, reps, weight, rir, rest). Preview first, adds only, skips same date + title, warm-ups left out, RPE to RIR = 10 − RPE, kg to lb.

## Later, not in the queue

- Align the RIR circles into even columns on the routine preview and logging screen.
- After set 1 is logged, pre-fill the remaining sets (weight and reps toward the top of the rep range at target RIR).
- A slight progression toward a top set. Confirm with Amir what he means first.
- Share cards for Instagram, Facebook, X and Threads. Amir finds in-app social feeds cringe. Sharing out is the route.
- Gym profiles for his two Life Time clubs (waiting on his floor videos).
- Injury flag, exercise cues or photos, automatic cloud sync.

## Native iPhone app (next phase, not started)

- Plan: wrap the web app as an iPhone app in Xcode, then add HealthKit.
- Apple Watch runs one workout session at a time. Apple Workout owns the watch. Zoor logs on the phone. Amir does not want to log lifts on the watch.
- Run-walk timer needs native for: time left in the Dynamic Island / Lock Screen (Live Activity), beeps while Zoor is in the background, and beeps with the ring switch on silent without stopping music.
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
- Coach card look (v30, Amir chose 2026-12-21): black background, cream text, Barlow + Barlow Condensed italic headings, lapis hero card. Gold only marks today's Start. Colour only on data. No exercise photos yet.
- Kept for later: direction A "Lapis night" as a possible second theme in Settings; direction C's balance triangle graphic (project files zoor/design/keep/).
- Bottom tab bar with icons.
- Amir likes MacroFactor Workouts' UI. He finds Hevy clunky.
- Curated exercise list. No odd variations.
- Icon palette: lapis #183480, turquoise #26b2b2 / #14868e, cream #f6eedc, gold #d6a442.
- Level names stay plain English, not Persian terms.
- Design pass in progress (DESIGN.md process): Today done in round 1; other tabs only got colours and fonts. Round 2 feedback pending.

## Not decided. Ask, don't assume.

- Monetization and price.
- Individual vs Organization for Apple.
