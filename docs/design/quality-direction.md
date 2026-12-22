---
title: Isloar / Crucible — quality direction for builders
source: Claude Code (cloud session), from the Isloar repo at 5bb7e2f, this vault and web research
date: 2026-12-22
status: proposed
---

# Isloar / Crucible — quality direction for builders

Copy of the Mine2ndMind note `Atlas/Inbox/2026-12-22 Isloar quality direction.md` (branch `isloar-quality-direction`). Michael asked for help directing the builders toward better overall game quality.

This note was written from:
- reading the repository at commit `5bb7e2f`;
- this vault's Isloar packet, the 2026-12-21 handoff, and the 2026-12-17 Claude chat;
- web research, with sources at the end.

It did **not** come from playing a build. No Godot or phone was available to this session. Everything below is a recommendation, not an owner decision.

## Where the game stands (checked in the repo)

**Age and size**
- About five days of building: the first commit was 2026-12-17, the latest 2026-12-22.
- About 6,900 lines of GDScript and nine headless test scripts. Godot 4.4.1, Compatibility renderer.

**Six separate playable slices**
- the movement courtyard;
- Last Ferry;
- the Reedbank opening;
- the Hollowmere valley;
- the Ruined Tower trials;
- Datura Street, the current main scene.

Some are linked by doors and roads. Even so, the README says "Datura's party and the earlier Hollowmere roster still have their own records." The README also lists six different builds to open.

**Art and sound**
- **Built from code:** every place and person is placed in code as coloured boxes, with 14 floating text labels (`Label3D`).
- **Imported assets:** none. There are no models, textures, animations or recorded sounds.
- **Sound:** two short cues synthesized in code, in `opening/world.gd`.

**Builder log versus phone testing**
- The builder log (`.conductor/crucible/tasks.md`) marks stages 1 to 4 "done", including the four-role combat, tactics and the Hollowmere campaign.
- "Done" there means the headless tests passed and the APK signature was verified.
- The log says repeatedly: "No connected Android device was available."
- The only phone feedback is Michael's, about the earlier starter release.

## The main finding

The design thinking is strong and unusually humane:
- no FOMO (fear of missing out);
- mistakes that can be repaired;
- a **Why?** button for companion choices;
- choices shown in the world;
- delegating repetitive work, with level checks along the way.

The systems are moving faster than the *experience*. There are six slices, each about one idea, and none of them yet looks, sounds or feels like a game a stranger would keep playing.

This is the same pattern as ParadoxTrader: many careful studies built side by side, with the step that touches reality (a phone in someone's hands) left for later.

Quality now comes from **depth on one path**, not more breadth.

## Recommendations, in order

### 1. Choose one golden path and freeze everything else

Make **one continuous 15–20 minute run "the game"**:
1. Datura Street home;
2. Mina's delivery book;
3. the lamp and service room, with the first timed guard;
4. Len joins at level 9;
5. the trail to Hollowmere and its water choice;
6. one tower fight with Len and one more companion.

Supporting changes:
- **One save, one party record, one build.** Ferry, the courtyard and the solo replay become dev-only scenes or move to an `archive/` folder.
- **No new systems until this path passes the playtest gate in step 5.** No raids, no eras beyond the existing visit, no creator.

This matches Michael's own brief ("complex yet simple, engaging but not engulfing") and the PLAN's 10–20 minute target.

### 2. Replace boxes with one consistent art kit

Programmer boxes are the single biggest drag on perceived quality.

- **Pick one free kit for a consistent stylized low-poly look.** Candidates:
  - [KayKit's rigged, animated Adventurers pack](https://kaylousberg.itch.io/kaykit-adventurers), also on the [Godot asset library](https://godotengine.org/asset-library/asset/2129);
  - [Kenney Character Assets](https://kenney.itch.io/kenney-character-assets);
  - [Quaternius RPG characters](https://opengameart.org/content/lowpoly-rpg-characters).

  Licences differ between listings: the Godot library entry for KayKit shows both CC0 and "attribution required". Record each asset's licence in an `ASSETS.md`.
- **Characters must walk, idle and attack with animation.** A sliding box reads as unfinished, whatever the systems underneath.
- **Use one material palette and baked lighting.** Godot's docs say real-time lights and shadows are costly on phones and that baked lighting is better on mobile. Fewer materials also render faster. See the [GPU optimization](https://docs.godotengine.org/en/stable/tutorials/optimization/gpu_optimization.html) and [3D performance](https://docs.godotengine.org/en/4.8/tutorials/performance/optimizing_3d_performance.html) pages.
- **Give each area one landmark** you can see from anywhere: the lamp, the minimart sign, the mill wheel. This answers the wayfinding problem the log already found.
- **The *EverQuest* and *Cyberpunk* atmosphere** comes from light, fog and colour more than from detail. Keep the existing era fog tints.

### 3. Make actions feel good

There is almost no feedback today. Add these layers one at a time, testing each:
- **Before an attack:** a visible wind-up the player can read. The lamp arm's guard cue already does this.
- **On a hit:** a short white flash, a tiny freeze (hit-stop), and a spark where the blow lands.
- **When something dies:** a puff and a small number, and a clear ring around the current target.
- **Sound:** footsteps, UI clicks, an ambient loop for each place, and a layered hit (sharp start, heavy body, short tail).

See [GDQuest's juicy attack guide for Godot 4](https://gdquest.com/library/juicy_attack) and [hit-stop and screen shake in one script](https://dev.to/saltmire/godot-4-screen-shake-and-hit-stop-in-one-script-11eh). Use slow motion and screen shake sparingly.

This matters especially here. *Villagers & Heroes* reviews praise its housing and accessibility but call its combat and controls "clunky" ([MMOs.com](https://mmos.com/review/villagers-and-heroes), [Engadget](https://engadget.com/2013/04/12/why-i-play-villagers-and-heroes)). Isloar can take V&H's gentleness without its weak combat feel.

### 4. Introduce tactics a little at a time, as rewards

The tower's ordered rules and **Why?** follow the right models:
- *Final Fantasy XII*'s gambits work because options arrive "little-by-little" and feel like a path to power.
- *Dragon Age: Origins* is praised for blending manual control with automation.

([PC Gamer](https://www.pcgamer.com/games/final-fantasy/turn-based-rpgs-are-officially-back-in-fashion-but-i-want-more-its-time-for-modern-developers-to-take-another-pass-at-ff12s-gambit-system), [comparison](https://rpgtourist.blogspot.com/2022/09/exploring-tactical-systems-in-final.html))

Tie each new rule to Michael's "level checks every 5–10 levels":
- At the check, the player does the task by hand once.
- Then they unlock "let them handle this", with a default rule already written.
- Companions should be competent with no setup at all, so the editor stays optional.

### 5. Put it in strangers' hands every milestone

**Physical phone test.** Each milestone gets one real phone test: 30 FPS, text readable, thumbs not covering anything, resume after backgrounding. Record it separately from APK creation, as AGENTS.md already says.

**Silent playtests.** Three to five people play the golden path while a builder watches and says nothing. Record:
- where each person stopped;
- whether they can name the next place to go;
- whether they understood what a choice changed.

The PLAN's own gates apply: 80% finish the opening unaided, 70% understand switching, 50% try tactics or gear.

**First minute.** Industry guidance agrees the first minute decides most of day-one retention ([Unity's first-time user experience tips](https://unity.com/how-to/10-first-time-user-experience-tips-games), [Roblox onboarding guide](https://create.roblox.com/docs/production/game-design/onboarding), [GDC 2016 soft-launch talk](https://www.slideshare.net/slideshow/gdc-top-soft-launch-strategies-for-awesome-metrics/72910231)). Today the instructions for playing live in the README. Everything the README tells a player must be in the game itself, shown in the world.

**Michael skips dialogue.** He says he "never read[s] or listen[s]". So test the path with someone who skips every line. The consequence scale he proposed belongs on every choice: who it affects, the difficulty and the reward.

### 6. Companions: people first, roles second

Celtic Heroes' lesson, already in the repo's reference notes, is to let a character be useful in a local errand before their role matters in a fight. Len already does this well.

- Keep the 3 / 6 / 9 companion rhythm Michael described.
- Give each companion a home, a want, a visible errand and one line of disagreement with the player.
- Grow the second companion the same way before adding a fourth.

### 7. Assignments while away: keep them small and kind

The design already rules out deadlines and streaks. Keep it that way. Idle-game research and critics separate respectful expeditions from ones that use timers and gated companions to create FOMO ([Spiel et al.](https://par.nsf.gov/servlets/purl/10174274), [Greenheart Necromancer](https://gamedeveloper.com/design/greenheart-necromancer-reinvents-the-idle-game-shows-how-to-rethink-predatory-mechanics)).

Ship exactly one: a single departure, a real offline return, and one reward applied exactly once, as the design README already specifies.

### 8. Keep raids as the horizon, not the next task

*Crusaders of Light* drew praise for its 40-player raids and criticism for heavy auto-combat ([MMOs.com](https://mmos.com/review/crusaders-of-light)). It closed in November 2021 when NetEase changed strategy ([Delisted Games](https://delistedgames.com/crusaders-of-light/)).

That supports the offline-first plan. A raid built from your own trained specialists works without servers.

The ferry note already has the right path: one signal held by one character, then a relay, then specialists. Don't start a raid until the golden path and the two-companion fight are polished.

## Proposed next three builder tasks

**1. Golden-path consolidation**
- Make one main scene flow and one save with one party record.
- Move the other slices to dev-only.
- Rewrite the README to a single "Play" section.
- **Done when:** a fresh install reaches the Hollowmere water choice and the tower fight with Len, with no menu choices outside the story.

**2. Art and sound pass on Datura Street only**
- Swap in one licensed low-poly kit with animated characters.
- Bake the lighting, add a landmark per area, and add footstep, UI, ambient and hit sounds.
- Write an `ASSETS.md` with each licence.
- **Done when:** side-by-side before and after screenshots at phone size, a sustained 30 FPS on a real phone, and Michael says it looks like a game.

**3. First silent playtest**
- Three outside players, no coaching. Write up where they stopped, against the PLAN gates.
- **Done when:** the notes are in `docs/playtests/` and the top three fixes are queued. Don't add systems until those are fixed.

## Already right: keep these

- offline-first;
- no ads, accounts or streaks;
- repairable mistakes;
- consequences visible in the world;
- the **Why?** button;
- a separate player-input layer;
- headless tests for rules;
- one-action-per-signal teaching;
- keeping Michael's original specs intact while recording decisions separately.

## Sources

- *Villagers & Heroes*: [App Store](https://apps.apple.com/us/app/villagers-heroes/id1183113853), [MMOs.com review](https://mmos.com/review/villagers-and-heroes), [Engadget](https://engadget.com/2013/04/12/why-i-play-villagers-and-heroes)
- *Crusaders of Light*: [Delisted Games](https://delistedgames.com/crusaders-of-light/), [MMOs.com review](https://mmos.com/review/crusaders-of-light)
- *Dark Age of Camelot* class and realm balance: [Ten Ton Hammer Q&A](https://www.tentonhammer.com/articles/10-years-of-rvr-an-exclusive-q-a-with-daoc-producer-stuart-zissu), [Massively OP](https://massivelyop.com/2016/07/02/the-game-archaeologist-dark-age-of-camelot/)
- *Celtic Heroes*: [App Store](https://apps.apple.com/app/id431837446), [Steam](https://store.steampowered.com/app/2829820)
- Party AI: [PC Gamer on FFXII gambits](https://www.pcgamer.com/uk/15-years-on-final-fantasy-12s-combat-system-is-still-the-best)
- First-time experience: [Apple onboarding for games](https://developer.apple.com/app-store/onboarding-for-games/)
- Godot on Android: [Android developers story](https://developer.android.com/stories/games/godot-vulkan), [Arm: optimizing Godot scenes](https://developer.arm.com/community/arm-community-blogs/b/mobile-graphics-and-gaming-blog/posts/optimizing-3d-scenes-in-godot-on-arm-gpus-part-2)
