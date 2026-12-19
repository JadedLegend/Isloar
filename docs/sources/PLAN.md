# Project Crucible — First Playable Android Prototype

*Crucible is an internal working title, not a commitment to the game's eventual public identity.*

## 1. Purpose

Build an original, offline, three-dimensional party RPG prototype that establishes whether controlling, developing and teaching a party of characters is enjoyable enough to support a commercial game.

Deliver a presentable Android APK with a playable Windows development build from the same project.

The intended initial experience is 10–20 minutes, with enough freedom to encourage voluntary experimentation and replay.

## 2. Technical foundation

- Use Godot 4, GDScript and the Compatibility renderer, subject to an early physical-device performance check. Godot's Compatibility renderer supports lower-end mobile hardware, and its Android export workflow supports the existing Java 17 environment. ([docs.godotengine.org](https://docs.godotengine.org/en/stable/tutorials/export/exporting_for_android.html?utm_source=openai))
- Verify and complete the Android export toolchain, including matching engine export templates.
- Separate gameplay simulation, character decisions, visual presentation, input, interface and persistence.
- Define reusable, data-driven abilities, effects, equipment, tactical instructions and encounters.
- Use a shared player-command interface for touch, mouse, keyboard and companion decisions. Keep networking out of the prototype while avoiding direct dependencies between combat rules and local screen input.
- Implement versioned local saves, automatic checkpoints and safe recovery from interruptions.
- Preserve the project vision, architectural decisions, asset provenance and development roadmap in maintained project documentation.

## 3. Playable experience

**Environment:** A small, handcrafted training ground beneath an ancient ruined tower, with natural vegetation, weathered architecture and subtle evidence of the other eras. Include a safe resting area and a connected combat arena.

**Presentation:** Stylized, lightweight 3D models, original character designs, restrained lighting, readable silhouettes, subdued interface materials and distinct visual effects for important abilities.

**Party:** Four immediately playable characters, each with a basic attack and three active abilities.

| Character | Abilities |
|---|---|
| Vanguard | Taunt, shield wall, intercept |
| Apothecary | Heal, regeneration, cleanse |
| Ranger | Mark, piercing shot, snare |
| Arcanist | Arcane bolt, interrupt, frost field |

**Controls:**

- Landscape mobile layout with floating movement stick, tap targeting, contextual actions and portrait switching.
- Windows support through keyboard movement, mouse targeting, numbered party shortcuts and ability shortcuts.
- Elevated camera with adjustable zoom and rotation.
- Real-time combat with optional tactical pause for issuing orders.
- Automatic basic attacks against selected targets, with manual ability control and repositioning.

**Encounters:**

1. A straightforward skirmish that demonstrates immediate party competence.
2. A ranged ambush that rewards repositioning and switching.
3. A mixed encounter introducing enemy casting, hazards and healing priorities.
4. The Tower Warden, a boss with a telegraphed area attack, interruptible channel and summoned reinforcements.

Defeat returns the party to the encounter checkpoint without equipment loss. Encounters can be replayed freely.

## 4. Companion intelligence and interface

- Give each companion competent default movement, targeting, positioning and ability decisions.
- Provide selectable behavior presets and an optional editor with ordered condition-and-action rules.
- Support health thresholds, target priorities, enemy casting, ally conditions and resource conservation.
- Record the reason behind significant companion actions for an optional **Why?** explanation.
- Include two equipment alternatives per character that change behavior or ability interactions rather than merely adding statistics.
- Allow unrestricted experimentation with the prototype's available equipment and tactics, including restoring defaults and saving configurations.

Keep the ordinary interface limited to party health, active abilities, essential targeting information and a compact menu. Reveal deeper controls through inspection, contextual interactions and tactical pause.

Provide a short return summary, optional personal note and clear stopping moment after each encounter. No daily incentives, advertising, purchasing, accounts or mandatory connectivity.

## 5. Development and validation

Build in successive, independently testable stages:

| Stage | Deliverable | Acceptance condition |
|---|---|---|
| Foundation | Android export and movement test | Installs, launches and responds on a physical phone |
| Combat | Four-character mechanical prototype | Switching is responsive and companions function independently |
| Intelligence | Tactical rules and explanations | Changing a rule produces an observable, understandable result |
| Presentation | Original environment, character assets, interface and audio | Combat remains readable and comfortable at phone size |
| Playtest | Complete arena, boss, saving and feedback | A new player can complete the experience without developer assistance |

Automate tests for ability resolution, companion priorities, cooldowns, damage, healing, switching, save restoration and encounter resets. Verify touch controls, backgrounding, interrupted sessions, screen aspect ratios and desktop controls. Target sustained 30 FPS or better on the selected midrange Android test device.

Conduct a private pilot with approximately 15–25 outside testers. Use voluntary feedback and locally generated, shareable session summaries rather than automatic tracking.

Initial decision thresholds:

- At least 80% complete the opening encounter without assistance.
- At least 70% understand how to switch characters.
- At least 50% voluntarily experiment with tactics or equipment.
- At least 40% voluntarily replay an encounter or return for another session within a week.

Treat these as provisional development gates, not proof of market demand. Test commercial interest separately through an opt-in waitlist and clearly described future purchase options before funding a larger world.

## 6. Expansion boundaries

If the arena succeeds, develop **Hollowmere**, the first explorable valley: a settlement, forest, river, tower, companion recruitment, early progression, independent assignments and one consequential world decision.

Preserve the longer-term direction of the Past, Present and Possible; company management; mastery-based delegation; professions; shared builds; asynchronous social features; private cooperative worlds; and potentially a persistent MMO.

Defer live servers, cross-device account synchronization, procedural storytelling, hosted AI, real-money transactions and public multiplayer until their value and operating costs can be independently justified.
