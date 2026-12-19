# Party RPG concept and development spec

**Working title:** Unnamed. “Cryptic Syndicate” is best treated as a possible universe connection or hidden layer, not necessarily the public game title.

**Document status:** Concept specification, draft 0.1

**Source:** Consolidated from the supplied conversation and the attached Claude discussion.

## 1. The game in one paragraph

A solo-first party RPG for mobile and PC in which the player creates, develops, switches between, and coordinates a small group of characters. Companions can be controlled directly, taught how to behave, or sent on independent assignments while the player explores. The game offers meaningful depth without requiring constant configuration. A player can accept sensible defaults and play immediately, then descend into advanced builds, tactics, crafting, world decisions, and automation when curiosity develops.

The long-term setting may include three connected states of reality: **the Past**, **the Present**, and **the Possible**. Each state offers distinct aesthetics, classes, technologies, factions, and interpretations of the same underlying events. The first release should remain a small standalone RPG. Cooperative multiplayer, persistent shared worlds, and the wider Cryptic Syndicate mythology are later possibilities.

## 2. The strongest product promise

> **Build your own adventuring party. Play every character. Teach them how to fight together. Experience deep party RPG systems on your own terms.**

The game should answer a clear player desire:

> “I want the depth and social richness of an MMO party, without waiting for other people, maintaining a second job, or being punished for having a life.”

This promise is more focused than “a huge open-world RPG across multiple timelines.” The latter can become the setting and expansion path. The former should define the first playable product.

## 3. Design principles

1. **Playable immediately.** Character creation and configuration are optional pleasures, not entry fees.
2. **Freedom without obligation.** Players can customize deeply, but sensible defaults should always exist.
3. **Depth by invitation.** Complexity appears as the player develops an interest in it.
4. **Assistance at the point of confusion.** Help belongs beside the system it explains.
5. **Explain recommendations.** The player can always ask why a recommendation was made.
6. **Routine work can be delegated.** Automation is earned through understanding and mastery.
7. **Every character matters.** Reserve characters have lives, purposes, and ways to contribute.
8. **Many activities can progress a character.** Combat should be important, but not the only meaningful path.
9. **Experimentation is safe.** Respecs, test modes, cloned worlds, and previews reduce fear of making mistakes.
10. **The player owns their time.** Absence, short sessions, and irregular schedules should be supported.
11. **The world remembers actions.** Consequences should be understandable and contextual rather than represented by an overwhelming morality spreadsheet.
12. **The game itself should feel respectful.** No manipulative friction, unnecessary repetition, or attention-harvesting interface patterns.

## 4. Player experience goals

The desired emotional experience is a mixture of:

- Returning to a familiar place rather than reopening a chore list.
- Watching a carefully developed team function as a unit.
- Discovering that a companion’s specialization creates a new option in the world.
- Finding a rare item or combination that changes how a character plays.
- Exploring beyond the player’s apparent limits when the risk feels chosen.
- Seeing characters remain useful even when they are not in the active party.
- Feeling assisted without feeling replaced.
- Having enough mystery to reward curiosity without requiring lore homework.

The game should avoid making its main emotional experience about collecting currencies, clearing notifications, repeating mandatory tasks, or protecting an irreversible build decision made before the player understands the rules.

## 5. Target platforms and audience

### Initial platforms

- Mobile as a primary consideration.
- PC alongside mobile if the interface and control scheme justify it.
- Single-player first.
- Offline-friendly or local-save-first where practical.

### Likely audience

- Players who enjoy party RPGs, tactical RPGs, MMORPG class depth, and character builds.
- Players who like the idea of multiboxing but do not want the technical or social burden.
- Players who have limited time and dislike daily obligations.
- Players who enjoy systems and optimization but want to enter through a simple surface.
- Players who value world discovery, unusual classes, and emergent party stories.

### Positioning caution

The game should not be marketed as “an MMO without the MMO” alone. That frames it as a substitute for a missing feature. A stronger position is a party RPG whose central fantasy is **shared mastery across multiple characters**.

## 6. Core gameplay loop

The basic loop should be understandable in a few minutes:

1. Enter the world from the player’s current rest location.
2. Choose an objective, activity, or destination.
3. Select or adjust the active party.
4. Explore, fight, investigate, gather, negotiate, or solve a local problem.
5. Switch characters when another perspective or ability is useful.
6. Make a meaningful decision with visible likely consequences.
7. Gain equipment, knowledge, relationships, resources, and character progression.
8. Improve the party, delegate routine tasks, or send reserve characters on assignments.
9. Return to the world and pursue a new lead.

A short session should still feel complete. A longer session should expose deeper systems rather than require repetitive chores.

## 7. The player’s collective identity

The player controls a group whose identity can be expressed without forcing a specific social label.

### Optional identity settings

- Name.
- Designation: fellowship, company, guild, order, clan, coven, caravan, syndicate, house, custom, or none.
- Crest or symbol.
- Colors.
- Reputation descriptors.
- Headquarters or home base later in progression.

These labels are presentation and narrative context. The underlying code should treat them as one collective structure.

The player should not need to choose a grand identity during the first few minutes. The group can begin as a practical party and develop a public identity once the player has a reason to care.

## 8. Smart Start and guided configuration

The first-run experience should function like an in-world installation wizard.

### Start modes

| Mode | Intended player | Result |
|---|---|---|
| Quick Start | “Let me play.” | A coherent character, interface, abilities, and equipment are selected automatically. |
| Guided Start | “Help me discover what I like.” | A short questionnaire recommends a starting setup. |
| Custom Start | “I know what I want.” | Full manual configuration is available. |

Guided questions should use plain language rather than unexplained attributes. Examples:

- Do you prefer close combat, ranged attacks, magic, support, or uncertainty?
- Do you care most about exploration, difficult fights, equipment, party construction, or a mixture?
- How much routine management should the game handle?
- Do you prefer a minimal, balanced, or information-rich interface?

Every answer should be revisable. No early choice should permanently define the player.

### Assist mode

The assist symbol should appear consistently wherever a player might reasonably be confused. It can offer:

- A recommended next action.
- A plain-language explanation.
- A comparison between options.
- A suggested build direction.
- A test or preview mode.
- An automated action, subject to confirmation rules.
- A “Why?” explanation based on the actual game rules.

The first implementation should use deterministic game data and rule-based recommendations. A conversational advisor can be added later if it improves the experience and fits the cost and privacy model.

## 9. Party and companion design

### Initial party structure

The proposed early rhythm is:

| Level | New experience |
|---:|---|
| 1 | Movement, exploration, basic combat |
| 2 | Equipment and first ability choice |
| 3 | First companion and character switching |
| 4 | Companion behavior and simple coordination |
| 5 | First mastery encounter |
| 6 | Second companion and party roles |
| 7 | Independent assignments and expeditions |
| 8 | Equipment and ability synergies |
| 9 | Third companion and full party |
| 10 | First proper four-character dungeon |

The player should experience the game’s central party fantasy early. The first complete party might arrive within the first hour or two, subject to playtesting.

### Party interaction levels

Every major system can expose three levels of control:

| Level | Example |
|---|---|
| Simple | Choose a role such as aggressive, defensive, support, or balanced. |
| Advanced | Set distance, thresholds, target priorities, resource use, formation, and ability preferences. |
| Expert | Create conditional routines with priorities, combinations, and exceptions. |

The expert layer should never be required for the game to be playable.

### Companion autonomy

Companion behavior can be configured per character:

- **Command:** Follow explicit instructions closely.
- **Guidance:** Make decisions within player-defined boundaries.
- **Autonomy:** Develop preferences and suggest activities while remaining available to the player.

Autonomy should create stories and suggestions, not take irreversible actions without permission. Valuable items, permanent character changes, faction commitments, and major quest decisions require explicit confirmation.

### Reserve characters

Characters outside the active party can:

- Train.
- Gather resources.
- Craft.
- Hunt.
- Explore.
- Research.
- Escort caravans.
- Complete mercenary contracts.
- Mentor lower-level characters.
- Discover new locations or opportunities.

Assignments should sometimes create active hooks. A character might discover a location that requires the player’s direct involvement, return with a strange object, or report a problem the party can investigate.

## 10. Progression model

The game should keep progression legible by separating three layers.

### Character level

Overall development earned through combat, quests, discoveries, assignments, professions, achievements, and other meaningful activities.

### Class mastery

Development within a discipline. It unlocks abilities, specializations, combinations, and automation options.

### Professions

Optional expertise that supports adventure and the economy. A starting target is six to ten professions, with consolidation if individual skills become repetitive.

Possible professions include mining, herbalism, hunting, fishing, smithing, alchemy, artificing, leatherworking, and cooking.

Professions should create opportunities rather than mandatory grinds. Players should be able to trade, recruit specialists, delegate tasks, or find alternative solutions.

### Skill trees

Skill trees should offer recommended paths without hiding the full system.

Example mage paths:

- Inferno: area damage and burning.
- Glacier: slowing and control.
- Arcanist: flexibility, combinations, and resource management.

The player can follow a recommendation, modify individual choices, rebuild, or preview a high-level version in a sandbox.

## 11. Equipment and inventory

The inventory should reduce routine friction while preserving meaningful decisions.

Desired features:

- Sort, filter, compare, salvage, and sell from relevant item views.
- Configurable treatment of ordinary junk.
- Protection for locked, rare, equipped, or favorited items.
- Direct access to relevant upgrades from the item itself.
- Clear explanations of tradeoffs.
- Build-aware recommendations that explain their reasoning.
- Safe experimentation through previews or temporary test states.

Avoid presenting dozens of currencies or upgrade materials unless each one supports a distinct decision.

## 12. World structure: three interconnected states

The world can be organized around three eras or realities. The preferred terminology is:

| State | Identity | Design role |
|---|---|---|
| The Past | Age of Wonder | Myth, wilderness, ancient civilizations, ritual, elemental forces. |
| The Present | Age of Discovery | The player’s starting home, settlements, industry, archaeology, and political change. |
| The Possible | Age of Transcendence | A future or alternate trajectory with synthetic life, neural systems, and unfamiliar forms of civilization. |

“The Possible” is more flexible than “the Future.” It allows the player to visit outcomes that may be changed, prevented, or contradicted.

### Shared locations across states

A mountain, river, tree, tower, or other landmark can appear in all three states. The player gradually discovers how the location’s meaning changes.

One location might be:

- A sacred tower in the Past.
- An overgrown ruin in the Present.
- A synthetic ecosystem’s processing structure in the Possible.

### Cross-state consequences

Actions can create understandable changes across states:

- Preserving a medicinal plant in the Past makes it available in the Present.
- Learning a treatment in the Possible enables an earlier version in the Present.
- Preventing corruption in a future intelligence changes its messages in the Present.
- Teaching an ancient civilization may alter a later technological tradition.

The first game should use a small number of explicit cross-state links. The system should not attempt to simulate every historical consequence.

## 13. Factions and consequences

Avoid a large morality spreadsheet. Record events first, then let different groups interpret them.

For example, destroying an extraction facility might:

- Help a river settlement.
- Harm miners.
- Disrupt a merchant consortium.
- Earn respect from forest guardians.
- Benefit a rival extraction company.

The player should see likely relationships and consequences before committing, while preserving uncertainty for consequences that genuinely cannot be known.

Party composition should affect available approaches. A warrior may force entry. An engineer may repair a system. A historian may identify a site. A druid may communicate with local organisms. A merchant may negotiate access.

There should usually be an accessible route forward. Extra characters should open alternative approaches rather than act as mandatory keys for the main story.

## 14. Narrative structure

The game should have three depths of engagement.

| Depth | Content |
|---|---|
| The adventure | Characters, combat, exploration, quests, equipment, professions, and dungeons. |
| The history | Civilizations, eras, factions, lost technologies, and conflicting accounts. |
| The mystery | Consciousness, recurring symbols, simulations, Cryptic Syndicate, QC, and the nature of the world. |

The adventure layer must stand on its own. The history rewards players who investigate. The mystery is optional and should never block ordinary enjoyment.

Cryptic Syndicate can appear through recurring symbols, impossible artifacts, music, anonymous writings, characters such as Mr. E, and a researcher identified as CT. These should remain optional discoveries until the project has a stable main story.

### Internal lore categories

For development purposes, separate lore into:

- **Established truths:** Facts the game needs to keep consistent.
- **In-world beliefs:** Claims made by characters or factions that may contradict one another.
- **Open mysteries:** Questions intentionally left unresolved.

This preserves paradox without making ordinary quest logic unreliable.

## 15. Interface and retention rules

The game should not rely on manipulative retention patterns.

| Common friction | Proposed rule |
|---|---|
| Forced tutorial | Contextual, optional guidance. |
| Notification overload | Player-configurable notifications. |
| Daily reward clicking | Earned rewards are collected automatically. |
| Promotional pop-ups | Shops are available when requested. |
| Mandatory opening story | Skippable and replayable introduction. |
| Expensive respecs | Accessible experimentation. |
| Repeating alt quests | Shared knowledge and optional replay. |
| Constant inventory cleaning | Configurable sorting, selling, and salvaging. |
| Attendance-based events | Flexible participation. |
| Menu chains | Relevant actions appear directly on items and characters. |
| Returning after a break | A concise, useful welcome-back report. |

The home screen should feel like a place. The player might return beside a campfire, see companions engaged in small activities, review a short absence report, and leave immediately for the world.

Suggested primary navigation:

`World · Characters · Party · Inventory · Journal`

## 16. Player-created worlds and experimentation

A standard world should be the recommended balanced experience. Custom and sandbox options can be added after the core loop is proven.

| Setting | Standard | Custom | Sandbox |
|---|---|---|---|
| Experience rate | Balanced | Adjustable | Unlimited or instant |
| Drop rates | Balanced | Adjustable | Configurable |
| Enemy difficulty | Standard | Adjustable | Configurable |
| Character progression | Earned | Adjustable | Instant or previewable |
| Death penalties | Standard | Optional | Optional |
| Party size | Standard | Adjustable | Adjustable |
| Economy | Simulated | Configurable | Unrestricted |
| Mods | Limited | Later support | Enabled where practical |

World duplication is important. Players should be able to preserve a standard save before experimenting with settings.

## 17. Social features before real-time multiplayer

Asynchronous sharing could provide social connection without requiring synchronized schedules.

Potential features:

- Share character builds.
- Share companion behavior configurations.
- Publish party compositions.
- Export sandbox worlds.
- Create challenge scenarios.
- Share encounter replays.
- Let another player recruit a copy of a character as a visiting companion.

This is a strong later-stage feature because it reinforces the game’s core identity. It also offers a path toward community growth before real-time multiplayer.

## 18. Development roadmap

| Stage | Build | Question answered |
|---|---|---|
| 0. Design test | Four placeholder characters, one arena, basic switching | Is controlling a party fun? |
| 1. Combat prototype | Combat simulation, roles, switching, simple companion AI | Does the party feel responsive and readable? |
| 2. Vertical slice | One valley, one dungeon, four characters, basic progression | Does the full fantasy work in a small space? |
| 3. Playable demo | Equipment, assignments, one meaningful world decision, first version of Smart Start | Do players understand and want to continue? |
| 4. Public playtest | Several hours of content and a small set of classes | What do players actually use and enjoy? |
| 5. Early commercial release | A substantial standalone RPG | Will players pay for the core experience? |
| 6. Expansion | Additional regions, classes, professions, and temporal connections | Is there sustainable demand? |
| 7. Asynchronous social | Shared builds, visiting companions, challenges, replays | Does community activity strengthen the game? |
| 8. Cooperative multiplayer | Shared adventures with another player | Does multiplayer improve the established game? |
| 9. Persistent shared world | Official online realms if justified | Is the additional investment warranted? |

## 19. Recommended first vertical slice

The first serious target should be **one place, three times**:

- One small valley.
- One settlement.
- One forest.
- One river.
- One mysterious tower.
- Three temporal versions of the same location.
- Four playable characters or disciplines.
- One dungeon or mastery encounter.
- Basic character switching.
- Simple and advanced companion behavior.
- Independent assignments.
- One meaningful decision with faction or environment consequences.
- One cross-state consequence.
- One visible return-home report.
- One distinctive visual landmark, such as a luminous blue tree.

The vertical slice should prove the game’s identity without requiring three open worlds. Terrain and architecture can be reused across states with changes to materials, lighting, vegetation, inhabitants, and technology.

## 20. Technical direction

The following decisions are worth making early:

- Separate combat and world simulation from presentation where practical.
- Represent actions and consequences as structured world events.
- Use data-driven abilities and effects so classes can reuse mechanics.
- Keep character behavior declarative and testable.
- Make saves, assignments, and world state deterministic where possible.
- Build assist recommendations from the same rules that resolve combat and progression.
- Keep the simulation authoritative over any later AI-generated suggestion.
- Design interfaces for touch first, with keyboard and mouse support where useful.

The game should not depend on a language model to be fun. Traditional rules, utility systems, behavior trees, and curated event selection should handle the core experience. A language model may later interpret the game state, explain options, or select among valid authored developments.

## 21. Main risks and feedback

### Scope is the largest risk

The concept currently contains a party RPG, an MMORPG substitute, a tactical programming system, a profession game, a mutable world simulator, a three-state timeline, an advisor, a sandbox, asynchronous sharing, and a possible mystery universe. Each idea is viable. Together they can prevent the first game from shipping.

**Recommendation:** define the first product as a party RPG with smart assistance and reserve-character assignments. Treat timeline travel as a vertical-slice feature, not as a promise to simulate a whole universe.

### The game needs one primary verb

The most distinctive verb is not “collect,” “craft,” or “travel through time.” It is **coordinate**. The player coordinates several characters, each with a different perspective, specialization, behavior, and relationship to the world.

Every major system should strengthen that verb or be delayed.

### Automation needs clear boundaries

Automation is attractive because it respects time. It can also erase the game if it completes the interesting decisions. Automation should handle routine execution after mastery. It should not automatically make high-impact choices that the player has not understood.

### Time travel can overwhelm the story

Three eras are visually and mechanically exciting. They also multiply content requirements. Begin with one location shown in three states. Use that structure to test whether players enjoy comparing history and consequences before expanding the map.

### “Open world” may be the wrong early promise

A region-based world with meaningful change is more achievable than a huge open world. Players are likely to remember a place that responds to them. They do not need a continent before that relationship exists.

### The advisor should be trustworthy before it is conversational

A plain, rule-backed recommendation with a visible “Why?” is more valuable than a charming but unreliable chatbot. Build the former first.

### Monetization must not contradict the premise

The game’s design rejects attention extraction and artificial scarcity. Monetization should therefore avoid energy systems, forced daily attendance, paid power, and excessive currencies. A premium purchase, expansion model, cosmetic support, or optional supporter package would fit the stated philosophy better than a conventional mobile-service structure.

## 22. Decisions to make next

1. What is the public-facing working title?
2. Is the first release premium, free-to-start, episodic, or another model?
3. Is combat real-time, pause-and-plan, turn-based, or hybrid?
4. Is the player directly controlling one character at a time while others act, or issuing commands to all characters simultaneously?
5. How many characters can be active in the first release?
6. Are reserve assignments real-time, elapsed-time, or resolved on return?
7. Is the Past/Present/Possible structure present in the first demo or reserved for the vertical slice?
8. Which four initial disciplines best demonstrate party coordination?
9. What does failure mean, and what consequences are acceptable?
10. What is the minimum amount of lore needed for the first adventure?
11. Which activities are genuinely fun enough to deserve manual play rather than delegation?
12. What device and engine constraints shape the combat and world simulation?

## 23. Proposed default decisions for prototyping

To reduce ambiguity, the first prototype could assume:

- A top-down or isometric presentation.
- Real-time combat with pause or slow-time commands.
- Four active characters.
- Direct control of one character with readable companion AI.
- Four initial roles: defender, damage, support, and control.
- One arena before any open-world work.
- A single-button switch between characters.
- Simple role-based companion behavior first.
- No crafting, factions, procedural narrative, or online features in the first combat prototype.
- A short combat scenario designed to test whether coordinated switching feels better than controlling one hero.

## 24. Success criteria for the first prototype

The prototype is successful if playtesters can answer “yes” to most of these questions:

- Is switching characters useful rather than burdensome?
- Do companions feel competent without perfect configuration?
- Does taking direct control of another character change the situation in an interesting way?
- Can a player understand why a companion made a decision?
- Is there a satisfying difference between a default setup and a customized setup?
- Does the player want to try a different party composition after winning?
- Does the game feel more like coordinating a team than managing several chores?
- Can a new player reach the fun without reading a long explanation?

## 25. Bottom line

The game’s most valuable idea is not its eventual size. It is the relationship it offers the player: a world where they can develop a group of distinct characters, inhabit any of them, teach them, trust them, and return to them without being punished for living a real life.

The initial game should be small enough to finish and specific enough to test. Four characters, one responsive region, one dungeon, one strong party loop, and a light touch of the three-state world are enough to demonstrate the concept. The larger mythology can remain underneath, available to players who want to look deeper.


## 26. Refinements incorporated from the standalone working draft

The companion design draft adds several useful distinctions that should become explicit requirements rather than remaining implied.

### Three ways to play a character

These are different from a character’s long-term relationship to the player:

| Mode | Meaning |
|---|---|
| Direct | The player controls movement, targeting, abilities, and positioning. |
| Tactical | The player controls one character while the others follow configured rules. |
| Independent | The character is away on an assignment while the player is elsewhere or offline. |

A character can therefore be autonomous in personality while still being directly controlled during an important encounter.

### Mastery trials should unlock delegation

Automation should not be an arbitrary menu restriction. A character or company should demonstrate competence before delegating a meaningful activity.

Examples:

- Complete a hunting mastery trial before delegating hunting.
- Learn a boss mechanic before allowing a party to run that encounter independently.
- Complete a crafting process manually before delegating routine production.
- Mentor later characters so the player does not repeat the same education for every alt.

This makes earned automation part of the game’s progression and philosophy. It also creates a useful distinction between “I have not learned this yet” and “the game is withholding a convenience.”

### Session shapes should be designed deliberately

The game should support different lengths of play without making short sessions feel like maintenance.

| Time available | Intended session |
|---|---|
| 5 minutes | Read reports, reassign expeditions, adjust one tactic, or make one small decision. |
| 20 minutes | Complete one quest, encounter, or dungeon section. |
| 1 hour or more | Finish a dungeon, travel between eras, pursue a major decision, or work deeply in the sandbox. |

### Consequence cards

At genuine decision points, the game should provide a compact consequence card. Dialogue can remain rich for players who want it, but the card makes the decision legible for players who do not want to read a wall of text.

A consequence card may show:

- Challenge: how difficult the action is.
- Stakes: how much changes and how difficult recovery will be.
- Reward: what the player may gain.
- Factions affected and the direction of the relationship.
- Companion reactions.
- A “Why?” explanation.
- An explicit “Unknown” marker when a result cannot reasonably be predicted.

Potential consequence tiers:

| Stakes | Meaning | Recovery |
|---|---|---|
| 1–2 | Everyday reputation damage, minor crimes, or burned bridges. | Time, deeds, payment, or amnesty. |
| 3–4 | Major changes such as a destroyed faction or important death. | A difficult repair quest that leaves a lasting scar. |
| 5 | Rare sealed decisions reserved for climactic moments. | Not reversible within that playthrough. |

The game should use sealed outcomes sparingly. Most consequences should be recoverable at a cost so players feel responsible without feeling trapped by an early misunderstanding.

### Cross-era anchor events

Each region should have a finite set of cross-era anchors. An anchor is a major historical relationship or condition that can move between a small number of states.

For example, a harbor city might be:

- Independent.
- Controlled by a guild.
- Controlled by a corporate lineage.

Actions in the Past or Possible can push an anchor toward another state. When the player returns to the Present, the change becomes visible. An “Echoes” view can show which anchors moved and what changed.

This is preferable to simulating unlimited timeline consequences. It keeps the system understandable, testable, and finite.

### Sandbox boundary

The sandbox can allow players to create high-level characters, test obtainable equipment, compare party compositions, and explore possible builds. It should not transfer unearned power into the standard world.

A sandbox blueprint may carry back:

- The build plan.
- The required equipment list.
- Where each component can be earned.
- Costs, probabilities, and alternatives.

Items, currency, and instant progression should remain in the sandbox. This preserves experimentation without undermining the standard game.

### Commercial direction

The game’s values make a premium standalone release a serious candidate for the first commercial version. It is easier to explain, works naturally with local saves, and avoids pressure to manufacture daily engagement.

If a free base game is chosen, monetization should focus on optional expression and authored content:

- Cosmetics and character appearances.
- Headquarters and decorations.
- Extra character or tactical-loadout capacity after a generous free allowance.
- Expansion regions and campaigns.
- Optional hosted services once sharing exists.

Avoid energy refills, paid competitive power, paid progression walls, and randomized paid rewards. The game should never sell relief from friction that it deliberately created.

### Technical candidate

Godot is a reasonable engine candidate because the project emphasizes mobile export, local-first play, data-driven systems, and an eventual PC version. It should be validated with a small combat-and-save spike before becoming a commitment.

The first technical spike should test:

- Four-character combat.
- Character switching.
- A simple behavior-rule editor.
- Deterministic save and load.
- Offline assignment resolution.
- Touch controls at phone size.
- Data-driven abilities and effects.
