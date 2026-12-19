# Living design foundation

**Michael’s brief:** “complex yet simple, and engaging but not engulfing.” Start with one life worth playing. Give the player room to develop several, bring them together, and eventually take on raids with a group they know intimately.

[Player journey](#player-journey) · [Look and controls](#look-and-controls) · [Experiments](#experiments) · [Open questions](#open-questions) · [Sources](#sources)

## Player journey

Michael’s priorities, updated December 17, 2026. These describe the intended experience, not a list of shipped features.

- **Begin in the Present.** One character, a fairly ordinary day, somewhere worth exploring. Give a clear next step without closing off other paths. Let the Past and the Possible open later, once the player knows a place well enough to notice how it changes. The Possible is one direction the world could take.
- **Grow into a group.** Bring the pleasure of playing multiple accounts into one game. Each character is someone you can play, with their own development, work and relationships. A new favorite might emerge. Let players name their group and enjoy cooperation without having to earn a spot in someone else’s party.
- **Delegate repetition.** Learn a role firsthand, then hand off familiar tasks. Characters away from the party should have ways to gain experience. Keep unfamiliar encounters and consequential choices in the player’s hands.
- **Make choices legible.** In the spirit of *Fable*, let deeds change the places and people you meet. Show who is affected even if the player skips dialogue. Personal and group reputations can differ. Most damage should be repairable, sometimes through a difficult quest.
- **Aim toward raids.** Raiding is the preferred endgame, well beyond the opening. The appeal is coordinating specialists you developed yourself. That goal does not settle party size, multiplayer requirements or how much one player directs at once.

## Look and controls

**References from Michael:** *EverQuest* and *Cyberpunk 2077* for visual atmosphere, not a prescribed setting or a gameplay template. *Albion* and mobile MMOs for very simple play. *Crusaders of Light* for the pleasure of raiding. The courtyard’s cute proportions and fixed formation are not art or party decisions.

**Interpretation to test:** At a working riverbank, let weathered stone and timber establish the place. Give a single piece of machinery a precise line of luminous color. Does it look like something the locals use every day while making a visitor curious? Keep the traveler distinct from the scenery at phone size.

**Control proposal:** Move, select a target, use one obvious action. Offer sensible defaults and optional guidance before asking for configuration. Keep detailed tactics and explanations available on request. Borrow the easy entry of a mobile MMO, leave out the wall of reminders and routine taps.

## Experiments

| Scope | Question to answer |
| --- | --- |
| [Movement study](../superpowers/plans/2026-12-17-movement.md) | Can the player change who leads without losing their bearings? Four characters at once is a test setup, not the campaign opening. |
| **Last Ferry** — playable study, working label | Alone at a river crossing, line up and activate a signal to lower a bridge. No battle. Can a player spot the action, understand what changed and see where to go without a tutorial? |
| [Ruined Tower prototype brief](../sources/PLAN.md) | Can a party succeed with defaults, then visibly improve when the player teaches one tactic? This is the offline combat brief, not a commitment to a first quest or a raid. |

### Last Ferry · December 17, 2026

![The Present at dusk: a traveler facing two signal posts and a riverside gate](last-ferry.png)

**What exists:** [One walkable crossing](../../ferry/present.tscn). A traveler approaches paired posts, signals, waits for the raised span to lower and crosses. This is a scale and interaction study. The door marks the end, not an interior. All geometry is original placeholder work. The teal signal changes shape as well as color contrast against the warm background: a diamond rotates to match the square across the water. The fixed camera and palette are experiments.

**What to try next:** Let someone cross without verbal coaching. Can they tell where to stand, what to press, and when it is safe? If they miss the signal, change the landmark before adding a menu. If they are bored waiting, shorten the delay. If the place feels too uniform, give one building a visible trade before expanding the town.

**Path to raiding, not a raid specification:** First, one person reads a signal. Later, teach a second character to hold a relay while you cross. In a raid, different specialists might have to maintain a route for others while deciding when to abandon it to rescue someone. Reuse the same single action. Let teamwork change the problem, not the number of buttons. Avoid making every encounter a switch puzzle.

## Reedbank starter and companion introduction

- Teach movement at the bridge and an interaction with a visible result at the sluice. Then use Mara's quay post to teach Strike, timed Guard, and Riposte in sequence. The player heads out solo. Ivo can offer to join at level 3 in Hollowmere, and the ridge is reachable alone.
- Keep the phone's action set to two to five skills with a left thumbstick. This drill uses a Quaywood blade and a quilted coat. The post's moving arm gives Guard a clear cue, the coat softens a missed block, and a successful block buys time for a counter. The timber, brass, and working quay keep practice grounded in Reedbank. Weapon families and gear progression are still open.
- Companions are people who develop through their own experiences. Their history, preferences, and initiative belong to the character and carry between sessions. In the first local experiment, visiting the dry mill can change where Ivo starts his next survey, and he remembers where he went. The player's combat tactics still govern combat. Different AI and decision engines are part of the direction. This playtest runs a local decision engine.

## Open questions

- Why would a player want Ivo to travel with them at level 3? Which later encounters could lead to other companions?
- What can an absent character decide independently? Where should they stop and ask? How should the player catch up after a month away?
- Which changes should cross eras? Could a faction’s descendants remember the group but welcome one member personally?
- What should a raid ask the player to notice and do that a routine cannot? Can the same encounter support a solo player’s group and friends playing together?

## Sources

The conversation notes below summarize the three chats Michael supplied. Links lead to the resulting documents, not verbatim transcripts. Keep the originals intact; date new decisions here and distinguish them from proposals.

| Conversation and source | Michael’s emphasis | Assistant suggestions, not settled decisions |
| --- | --- | --- |
| GPT · [First playable plan](../sources/PLAN.md) | Multiboxing, mastery checks, freedom to experiment privately and try shop items before spending. | Ordered tactics, conversational coaching, a sandbox that transfers build plans rather than earned power. |
| Claude · [World and systems draft](../sources/Party%20RPG%20design%20spec%20%28working%20draft%29.md) | Three eras, individual and group standing, understandable stakes, room to repair mistakes. | A few events linking eras, five-point ratings, one consciousness across bodies. Cryptic Syndicate is a possible influence, not required lore. |
| Manus · [Concept and development spec](../sources/Party%20RPG%20concept%20and%20development%20spec.md) | Depth without constant upkeep or pressure to stay. | A short return report, personal note, explicit stopping points and limits on autonomous spending. |

