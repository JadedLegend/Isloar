# Log

## December 18, 2026. Baseline

- The working tree contains the courtyard and ferry studies as untracked source. Retain all existing work.
- Movement, controls and ferry tests pass cleanly in Godot 4.4.1. Existing binaries are earlier study exports.
- Sol identified a complete local errand as the critical starting loop. Its perception is in the plan.

## December 18, 2026. Opening implementation and review

- The initial draft advanced unrelated states on global input and its early test generated opening_checkpoint.json in the game data folder. The conductor took over after the implementation stalled. The playable campaign stores hollowmere.json and the verification injects an isolated save path.
- The new scene ties interactions to the bridge, sluice, Mara and the valley road, shows which service received power, and supports keyboard, mouse/touch choices and optional leader switching.
- The opening input and checkpoint checks pass in Godot 4.4.1. Independent review and export are next.

## December 18, 2026. Hollowmere opening verified

- Terra passed the opening test and inspected the normal startup render at 640 by 360. Sol found a failed-save message and blocked follower route. Direct touch-button handling, save retry and bridge routing now have playable or testable paths and pass the opening checks.
- The conductor drove the garden-and-Mara route in graphical Godot through the real scene and inspected the sluice screenshot. The visual pass also led to a distinct Mara model and a more lateral camera follow, then a fresh opening test and export.
- Windows export and normal launch use Godot 4.4.1 Compatibility and completed cleanly after using an absolute screenshot output path. Android exported and its APK signature verified. The current APK has not been run on a physical phone and no phone was connected.
- Deliverables are build/Crucible-Hollowmere.exe and build/Crucible-Hollowmere.apk. The two earlier studies are still available. An automated draft checkpoint was identified and preserved under an explicit test filename.
- Task 2 starts with independent combat rules, then connects them to a playable Ruined Tower scene.

## December 18, 2026. Ruined Tower playable

- Luna's initial rules draft did not compile. The conductor replaced it with a scene-free, data-driven encounter model and integrated it with a dedicated arena, HUD and controls.
- Independent review found paused attacks reused global focus, the Apothecary could miss a poisoned ally, and left-half touch taps could not target enemies. The fixes have targeted regression checks. The 640 by 360 render review found a clipped control panel. It was corrected and rechecked with both the pre-fight and active Warden HUD.
- Six Godot runners passed. Tower rules reported 39 passing checks, tower scene 41. The full scripted run won all four encounters as Vanguard and observed both Warden casts. Tower entry from the finished opening, rehearsal selection, mobile event routing, retry and return were exercised in the engine.
- The Windows Playtest executable rendered the normal opening and tower scenes. The Android debug Playtest APK exported and its signature verified. ADB found no device. Build and test logs are under build/tower-verification.
- Current deliverables are build/Crucible-Playtest.exe and build/Crucible-Playtest.apk. The full game goal remains active. Next up are optional ordered AI rules, action reasons, mechanically distinct gear, and saved configurations and return points. Campaign progression, three eras and raids follow.

## December 18, 2026. Companion tactics and local tower progress

- The new Tactics panel has presets, four ordered condition and action rows, Focus conservation and an on-demand explanation of the most recent ability. Each role has two alternative kits with different effects. Rules may change during tactical pause. Equipment changes between trials.
- The tower now saves loadouts, completed trials and an optional personal note. Re-entry points to the next uncleared encounter. Saves validate candidates and fall back to the previous readable record.
- Independent source and visual review found an out-of-order advance, dead cast trigger, and save-candidate gap. These were fixed with focused tests. The current graphical 640 by 360 test showed all four rows and a real Heal explanation. Seven Godot suites passed, including 37 tactics checks.
- Both scenes launched from build/Crucible-Tactics.exe. The debug APK build/Crucible-Tactics.apk exported and passed signature verification. Physical device runtime is open.
- For Hollowmere, Sol identified a walkable local loop: show two stalled outlets, let the player inspect both and choose a route at the regulator, then see which service resumed. Keep the walk solo-capable and the familiar survey delegable only after it has been completed personally.

## December 18, 2026. Hollowmere campaign chapter playable

- The finished Reedbank checkpoint carries the earlier sluice choice, Mara decision, and selected leader into a new walkable valley. The first button continues the campaign and the second opens the optional four-role practice.
- Hollowmere includes the mill, grove, regulator, camp, and ridge tower. Survey both outlets to understand who depends on the water. Mill power resumes a visible wheel; grove water raises a second crossing. The dry outlet yields a pin that can let the player repair both services. Ivo joins only if invited. Players can reach and save at the ridge solo.
- Fieldcraft, repair progress, and standing are recorded per character. After surveying both sites personally, the player can choose a companion other than the leader to repeat the survey. The companion steps out of the party and returns after ninety seconds with their own progress and a report.
- Sol found unstable bridge edges and unsafe respawn points, and Terra identified unclear wayfinding. Regressions now cover sustained bridge-edge movement, a restarted active Ivo at the mill, safe timed return and preserved Mara leadership. Added a road sign, tightened the on-screen panel, and kept the traveler visible when trees cross the camera.
- Eight Godot runners passed, including 96 Valley checks. The available routes, water change and compact 640 by 360 layout were driven and rendered. The Windows build launched both normal entry and the valley scene. The Android package exported and signature verification passed. No connected Android device was available.
- Current builds are build/Crucible-Valley.exe and build/Crucible-Valley.apk. Next task opens the Past and Possible from the ridge and builds toward the raid. Keep the Past and Possible authored and distinct, carry water-related consequences across eras, and preserve solo control and voluntary switching.

## December 18, 2026. Reedbank playtest feedback

- The reported Hollowmere console binary was an earlier build that ended at the saved arch. The existing local checkpoint was already completed with Mara leading. It remains readable in the current build.
- Reedbank now opens the arch on a successful save and restores it open on resume. Walking through and the visible Enter Hollowmere action both open the valley. Bridge, bell, garden, and gate actions show or sound an outcome. Garden, bell, and bridge inspections can be used again.
- Walking uses configurable acceleration, braking, independent stride and facing, and a steadier elevated camera in both exploration scenes. The reference notes keep the gameplay and style observations from the eight inspirations separate from the original specs.
- Graphical Godot input walked an isolated copy of the old gate state into Hollowmere with Mara leading. Eight suites passed. The current Windows build launched with the actual local checkpoint and left its file hash unchanged. The Android APK signature verified. No Android handset was attached.
- Current player builds are build/current/Crucible.exe and build/current/Crucible.apk. The Past, Possible, and raid remain the larger goal's next milestone.

## Reedbank starter playtest

- Reedbank starts solo and teaches the crossing, sluice, and three practice actions in sequence. A moving wooden arm signals when to guard. The quilted coat reduces missed-block damage, and a successful guard opens Riposte. The exploration HUD has a visible left thumbstick for touch.
- Returning players can open a solo replay from the saved gate. Replay and main journey checkpoints use separate paths through Reedbank and Hollowmere. Older Mara saves still resume and cross the gate.
- Ivo's offer becomes available at level 3. The local companion decision engine saves witnessed events, interests, and the first stop chosen on a delegated survey. Campaign choices remain with the player, and tower combat tactics stay separate.
- Eight engine test scripts passed, including 111 Hollowmere checks and the solo replay regression. The 640×360 desktop render checked the touch-sized layout. The exported Windows build launched with both existing save files unchanged, and the Android APK signature verified. A physical Android test remains open.
- Starter playtest builds are build/starter/Crucible.exe and build/starter/Crucible.apk.

