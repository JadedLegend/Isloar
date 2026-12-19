# Party RPG design spec (working draft)

Dec 16, 2026 · @Michael Mistree

## Vision and pillars

A party-based, open-world RPG for mobile and PC where one player builds, plays and teaches a whole company of characters across three interconnected eras, and every system respects the player’s time and intelligence.

**Pitch:** Build your own adventuring party. Play every character. Teach them how to fight together.

**Design pillars**

1. **Playable immediately, deep by invitation.** Setup is optional; complexity is something you descend into voluntarily.
2. **Assistance everywhere, with a Why.** Every recommendation can explain itself, and help sits where confusion occurs.
3. **Earned automation.** You can delegate what you have shown you understand; participation stays a choice.
4. **Every character matters.** Alts stay useful, develop independently and change what the world offers you.
5. **Experiment before you commit.** A free sandbox lets players test builds, gear and shop items before spending time or money.
6. **Readable, mostly recoverable consequences.** Choices show their effects up front, and few of them are permanent.
7. **Returning is easy.** The game welcomes you back without punishment and tells you what you were doing.
8. **The player owns their time.** No energy gates, no manufactured scarcity, no events that punish people for having lives.

**Underlying theme:** the relationship between freedom and structure, individuality and connection, creation and control.

**Non-goals for the first release:** a persistent public MMO, real-time multiplayer, and any paid randomized reward.

## World and the three eras

The game is set in its own world, independent of the Cryptic Syndicate timeline, across three eras the player can visit and influence. The Syndicate universe stays available as an optional mystery layer for players who go looking.

The third era is called the Possible, not the Future, after Article IV of the Cryptic Constitution (“past, present, possible”). It is a trajectory the player can learn from, influence or prevent, which keeps cross-era effects simple.

|  | Past: Age of Wonder | Present: Age of Discovery | Possible: Age of Transcendence |
| --- | --- | --- | --- |
| Feel | Mythology still being written | A world rediscovering what came before | Beautiful, strange, technologically advanced |
| Power | Ritual, spirit, elemental forces | Knowledge, invention, hybridization | Augmentation, consciousness, computation |
| Society | Kingdoms, tribes, orders | Guilds, nations, independent settlements | Corporations, networks, collective intelligences |
| Conflict | Faith and discovery | Tradition and transformation | Autonomy and perfection |
| Role in play | Roots and secrets | Home base, hub and most malleable era | Consequences and technology |

The Present is where players begin, build a headquarters and recruit. It is the era the player changes most visibly, not just a hub between the other two.

**Motifs that persist across all three eras**

- A species of large, softly luminous trees (inspired by the Saturnalia trees in the Syndicate stories), used for rest, party changes and era access.
- A mysterious tower or structure whose purpose changes with each era.
- One recurring symbol with unrelated meanings in each civilization.
- One musical theme arranged three ways: acoustic, orchestral-electronic, and synthetic.

**Three depths of narrative engagement**

| Depth | What the player gets |
| --- | --- |
| Adventure | Characters, gear, exploration, combat, professions, dungeons, quests. Fully satisfying alone. |
| History | Ancient civilizations, shifting politics, lost technology, competing accounts of the past. |
| Mystery | Consciousness, recurring identities, simulation, and hidden links to the Cryptic Syndicate universe. |

**Canon discipline.** Keep three lists: established truths the game depends on, in-world beliefs that may contradict each other, and open mysteries that stay deliberately unresolved.

## The player and the core loop

The player runs a company of characters and can place their attention in any one of them. The mechanics are built so the question “who is the player?” can stay open without blocking development.

**Candidate answers (undecided)**

| Reading | The player is... |
| --- | --- |
| Individual | An adventurer who recruits other autonomous people and can take control of them. |
| Distributed consciousness | One awareness expressed through several lives. |
| Presence outside time | An observer inhabiting people in all three eras. |
| Emergent | An intelligence that arises between independent characters. |

The emergent reading fits the companion unlocks best: players start believing they are their first character, then gain access to others at levels 3, 6 and 9. Nothing in the first release needs the answer.

**In-world explanation for character switching.** Each era names the same phenomenon differently: soulbinding in the Past, psychic resonance in the Present, consciousness synchronization in the Possible. Players never need it explained; they tap a portrait and it works.

**Core loop**

1. Explore a region and take one character directly.
2. Fight with that character while the rest of the party follows their configured tactics.
3. Reach a fork and read the consequence card (see Choices and consequences).
4. Return to the hub to recruit, equip, craft and adjust tactics.
5. Assign reserve characters to expeditions, crafting or training.
6. Come back to a short report, new locations and new options.

**Session shapes**

| Time available | A good session |
| --- | --- |
| 5 minutes | Collect reports, reassign expeditions, adjust one tactic. |
| 20 minutes | One quest or one dungeon section with the active party. |
| 1 hour or more | Full dungeon, era travel, deep build work in the sandbox. |

## Characters, classes and progression

Progression has three tracks, kept deliberately few: character level, class mastery and professions.

- **Character level:** overall development, earned from combat, quests, discoveries, expeditions and professions.
- **Class mastery:** abilities, specializations and combinations for the chosen class.
- **Professions:** optional expertise that feeds adventures and the economy. Start with six to ten, learned at company level, with individual characters developing efficiency.

**First ten levels**

| Level | Introduced |
| --- | --- |
| 1 | Movement, exploration, basic combat |
| 2 | Equipment and first ability choice |
| 3 | First companion and character switching |
| 4 | Companion behavior and simple coordination |
| 5 | First mastery trial |
| 6 | Second companion and party roles |
| 7 | Independent assignments and expeditions |
| 8 | Gear and ability synergies |
| 9 | Third companion and full party |
| 10 | First four-character dungeon |

Target: the first complete party within the first one to two hours, adjusted by playtesting.

**Mastery trials** appear every 5 to 10 levels and gate automation. Passing the Level 5 trial unlocks independent hunting, for example, and a later boss-mechanics trial unlocks delegated dungeon runs. Characters of an already-mastered class can inherit part of that knowledge through mentoring, so players do not repeat the same education.

**Class structure.** Eight roles across three eras gives 24 disciplines. Build four at first and add the rest over time.

| Role | Past | Present | Possible |
| --- | --- | --- | --- |
| Defender | Knight | Vanguard | Juggernaut |
| Healer | Druid | Apothecary | Biomancer |
| Ranged | Ranger | Gunslinger | Railgunner |
| Assassin | Shadowblade | Infiltrator | Ghost |
| Caster | Sorcerer | Arcanist | Technomancer |
| Summoner | Necromancer | Beastmaster | Drone Architect |
| Support | Bard | Tactician | Synchronist |
| Specialist | Monk | Engineer | Psion |

Class names are placeholders. The key technical decision is a shared library of reusable effects (poison, bleed, regeneration, shield, threat, movement, summon, interrupt, amplify) that classes combine differently. Cross-era hybrids, such as a Ranger with Engineering and future augmentation, come later.

**Skill trees.** Each class offers three suggested paths, for example Inferno, Glacier and Arcanist for a mage. The Advisor can allocate points along a chosen path, but the full tree stays open. Builds can be shared as short codes.

**Professions must create options, not walls.** No profession level should gate unrelated progress; players can always trade, recruit or delegate.

## Companions and automation

Each character can be controlled in three ways at any moment, and given one of three levels of freedom over time.

**How a character is being played right now**

| Mode | What it means |
| --- | --- |
| Direct | The player controls movement, targeting, abilities and positioning. |
| Tactical | The player controls one character while others follow configured rules. |
| Independent | The character acts on an assignment while the player is elsewhere or away. |

**How much freedom a character has (set per character)**

| Relationship | Behavior |
| --- | --- |
| Command | Follows the configured instructions exactly. Best for hard raids. |
| Guidance | Makes its own decisions inside boundaries the player sets. |
| Autonomy | Pursues its own interests and suggests ideas, such as a path found while scouting. |

**Tactical rules.** Each companion runs an ordered list of condition and action pairs, edited by dragging blocks in a visual interface (for example: ally below 20% health, emergency heal; tank poisoned, cleanse; everyone healthy, assist the leader’s target). Three depths of the same editor:

1. **Simple:** pick a role (Aggressive, Defensive, Support, Balanced). Competent immediately.
2. **Advanced:** adjust distance, healing thresholds, target priority, resource conservation, formation.
3. **Expert:** build full routines and save loadouts per encounter.

**Conduct rules.** Players can set values that automation must respect, such as never attack civilians, flee at 30% health, or never take contracts against a named faction. Delegated actions still count in the world’s record, so conduct rules protect the player’s reputation.

**Mastery gates automation.** A rule set or delegated activity unlocks only after the player has passed the matching trial. Higher difficulty or new mechanics send the player back in.

**Independent assignments**

| Activity | Typical return |
| --- | --- |
| Hunting, gathering | Experience, materials |
| Dungeon expeditions | Experience, gear |
| Exploration | Map discoveries, locations |
| Mercenary contracts, caravans | Gold, reputation |
| Crafting commissions, research | Gold, recipes |
| Training, mentoring | Faster growth for junior characters |

Assignments are calculated on return from elapsed time, character capability and conditions, so no server runs while the player is away. Results arrive as a short report and can create new quests or locations a character found but could not handle alone.

**Participation by choice.** Anything automatable can also be done by hand, and no required content should demand repetitive manual work.

## Smart Start and the Advisor

The player gets freedom to customize without an obligation to customize. No answer in setup is permanent, and the wizard can be rerun at any time.

**First launch offers three starts**

| Start | Result |
| --- | --- |
| Quick | A coherent character, gear and interface; playing within seconds. |
| Guided | Four or five plain questions (fighting style, what you enjoy, how much to manage, interface density), then a recommended setup to accept or change piece by piece. |
| Custom | Everything configurable up front. |

**Automation dial.** Each system is set independently to Manual, Suggest or Automatic, with defaults chosen by the Guided start.

| System | Typical default |
| --- | --- |
| Inventory sorting, junk selling | Automatic |
| Equipment, skill points, companion behavior, quest navigation | Suggest |
| Combat, party composition, crafting | Manual |

Valuable or irreversible actions never run automatically without an extra confirmation.

**The Advisor.** A consistent small symbol appears wherever help is possible. It works in two layers:

1. **Deterministic layer (ships first).** Recommendations calculated directly from the game’s own data: gear comparisons, skill suggestions, companion recommendations, “what can I do in 20 minutes”. Every recommendation has a Why that shows the actual numbers. Works offline and is verifiable.
2. **Language layer (optional, later).** Understands plain requests such as “my healer keeps dying” or “make the interface less cluttered” and turns them into proposed changes the player inspects and approves. It translates and explains; it never decides what is true.

**Returning players.** After a break the Advisor summarizes what the player was working toward, what happened while away and the easiest next step.

**Voice.** The plain answer always comes first. An optional in-world voice layer, such as a cryptic broadcaster in the style of Cipher-9, can add atmosphere for players who want it and is off by default.

**Interface rules**

- No forced tutorial; guidance appears in context and can be dismissed.
- Rewards collect automatically; no daily check-in screens.
- Notifications are player-configured.
- As few currencies as possible, and relevant actions available directly on the item.

## Choices, consequences and factions

Dialogue is flavor; the consequence card is the interface. Readers get the full story, and players who skip text still make informed choices.

**The consequence card** appears only at real forks and shows three ratings from 1 to 5, the factions affected with direction arrows, any companion reactions, and a Why button.

| Rating | Meaning |
| --- | --- |
| Challenge | How hard it is to do. |
| Stakes | How much the world changes and how hard it is to undo. |
| Reward | What the player stands to gain. |

Stakes absorbs reversibility, so no separate label is needed.

| Stakes | Tier | Recovery |
| --- | --- | --- |
| 1 to 2 | Everyday: reputation hits, minor crimes, burned bridges | Time, deeds or paying amnesty |
| 3 to 4 | Major: a key character’s death, a faction destroyed | A hard patch quest that leaves a scar |
| 5 | Sealed: one or two climactic choices per era | Not patchable in that playthrough |

A sealed tier is optional. Recovery has a cost (materials, favors, time, scars) rather than a lock, and some patches get harder the longer the player waits. Everything the card shows must be true; a consequence may be marked unknown, so players know surprises exist.

**Factions: record events, let the world interpret them.** The game stores what happened, and each faction and group of inhabitants interprets it. There is no single good-and-evil score and no set of moral axes to manage.

| Event: destroy an extraction facility | Interpretation |
| --- | --- |
| River settlements | Clean water restored |
| Industrial consortium | Supply chain disrupted |
| Northern trade routes | Metal becomes scarce |
| Forest guardians | Territory protected |

Reputation exists at two levels. The company has an overall name in the world that governs offers and endings. Each character also carries a personal record, so a character with a clean history can enter a place the company is banned from. Alternatives often appear because of who is in the party: an engineer repairs the filtration system instead of destroying it, a character with connections negotiates.

**Faction pages.** Tapping a faction tag opens a readout of what it controls, what it offers the player, what it is doing now and the deeds behind the player’s standing. This is a display of data the game already keeps, not a system to manage.

**Faction limits**

- Three to five major factions per era, with two to three lineages that carry across eras.
- Standing never gates core progression; it changes prices, offers, shortcuts and which companions appear.
- Reputation fades across generations: legends remain, grudges soften.
- Conduct rules can include factions, so automation does not quietly damage a relationship.

## World simulation and the decision engine

The game rules decide what is true; optional intelligence only chooses among options the rules already allow. This keeps consequence cards honest and costs nothing per player.

| Layer | Responsibility | Runs |
| --- | --- | --- |
| Rules engine | World state, event results, faction reactions, combat, companion tactics | On device, always |
| Selector (optional AI) | Picks which of several valid developments to surface next, given recent play | Periodically, at meaningful moments |
| Language layer (optional AI) | Turns plain requests into proposed rule changes; explains recommendations | On request, later release |

The selector cannot invent a kingdom, an unobtainable item or the revival of a plot-critical character. Combat intelligence, companion behavior and most world updates use conventional methods (behavior trees, utility scoring, weighted choices), which are cheap and predictable. Any hosted model must be benchmarked on cost, latency and quality before adoption.

**Region state.** Each region has a small number of variables that change substantially, with many smaller details derived from them.

| Variable (example: Hollowmere) | States |
| --- | --- |
| Settlement | Abandoned, developing, prosperous |
| Leadership | Independent, guild, corporate |
| Environment | Polluted, recovering, flourishing |
| Ancient facility | Sealed, operational, destroyed |
| Local conflict | Peaceful, unstable, hostile |

Five variables with three states each is 243 combinations, but vegetation, guards, merchants and contracts derive from the variables, so far fewer stories are written by hand.

**Cross-era anchors.** Between each pair of eras, define three to five anchor events (for example, who rules the harbor city). Each has two or three outcomes. Deeds in the Past or Possible push an anchor toward an outcome, and the Present updates when the player returns. An Echoes screen lists which anchors the player has moved and what changed, so effects are visible and the Present has a finite set of states.

## The Crucible sandbox and play modes

The sandbox (working name: the Crucible) is a celebrated feature, not a hidden developer menu. Players can duplicate their world before experimenting, so curiosity is safe.

| Setting | Standard | Custom | Sandbox |
| --- | --- | --- | --- |
| Experience rate | 1x | Adjustable | Unlimited |
| Drop rates | Standard | Adjustable | Configurable |
| Enemy difficulty | Standard | Adjustable | Configurable |
| Progression | Earned | Adjustable | Instant |
| Shop access | Standard | Configurable | Unlimited |
| Death penalties | Standard | Optional | Optional |
| Economy | Simulated | Configurable | Unrestricted |
| Mods | Limited | Enabled | Enabled |

Standard is the carefully balanced, recommended experience.

**What the sandbox lets players do**

- Create any class at any level and equip any obtainable item.
- See any character at level 50 to feel what they are working toward.
- Compare damage, healing and survivability, and test whole raid compositions.
- Simulate paid or randomized rewards and see the odds and expected cost before spending anything.
- Save builds as blueprints.

**The boundary rule.** Understanding crosses between worlds; unearned power does not. A blueprint carries over into the standard game as a personalized guide showing where each piece can be earned, what costs money, the probabilities and alternatives. Items and currency do not carry over.

**Commercial tension to test.** If everything can be tried free, some players will have little reason to spend. The bet is that persistent progression, expression, community and extra adventures still hold value. That must be measured, not assumed.

## Asynchronous social features

Players can share and witness each other’s creations without ever being online together. This serves players who enjoy community but not scheduling, and it arrives well before real-time multiplayer.

| Shareable | Early method |
| --- | --- |
| Character builds | Short codes |
| Tactical configurations | Short codes or exported files |
| Party compositions | Short codes |
| Custom dungeon challenges | Exported files |
| Sandbox worlds | Exported files |
| Encounter replays | Recorded and shared clips or logs |
| Visiting companions | A copy of a character joins a friend’s world, then reports back |

Visiting companions deserve early prototyping. A friend recruits a copy of your healer, adventures with it, and you receive a short account of what happened. Your characters have adventures in worlds you never visit.

**Sequence**

1. Codes and exported files (no servers).
2. A simple hosted gallery with moderation and reporting (needs servers and review).
3. Invite-only cooperative play in private worlds.
4. An official persistent shared realm, only if audience and finances justify it.

Public sharing adds moderation, abuse and privacy work, so start with private sharing by code.

## Monetization principles

Sell expression, capacity and content that players choose with full information. Never sell frustration relief for friction the game created. Prices below are untested starting hypotheses, not validated figures.

| Offering | Stance | Starting hypothesis |
| --- | --- | --- |
| Cosmetics, outfits, character transformations | Yes | $2 to $8 |
| Mounts and companion appearances | Yes | $3 to $10 |
| Headquarters, estates, decoration | Yes | $3 to $8 |
| Extra character slots | Yes, with a generous free allowance | $2 to $5 |
| Extra tactical loadout slots | Yes | $2 to $5 |
| Expansion regions and campaigns | Yes | $5 to $15 |
| Experience boosts | Carefully; must not feel like a requirement | to test |
| Hosted persistent worlds (later) | Possible once multiplayer exists | $4 to $10 per month |
| Randomized paid rewards | Avoid; regulatory and ethical risk | n/a |
| Competitive power, energy refills, paid progression walls | No | n/a |

**Two release models to compare.** A premium standalone release (one-time purchase, complete offline RPG) is simpler to explain and avoids the pressure free-to-play creates. A free base game with cosmetic and expansion purchases reaches more players but depends on the free sandbox not removing all reasons to spend. Pick one for the first release after the prototype is playable.

**If randomized rewards are ever added,** publish odds, provide the sandbox expected-cost calculator and check rules in each target region first.

The standalone single-player version can itself be the first commercial product, so no multiplayer infrastructure is needed to earn the first dollar.

## Scope caps and the first prototype

The world can stay enormous; the first game stays small. These caps are working estimates to keep development oriented, to be revised by playtesting.

| Scope item | First release target |
| --- | --- |
| Eras | 3 designed; built one at a time |
| Active party | 4 |
| Roster | Up to about 12 |
| Playable classes | 4 initially; 8 to 12 eventually |
| Professions | 6 to 10 |
| Major factions per era | 3 to 5 |
| Cross-era faction lineages | 2 to 3 |
| Mutable conditions per region | 3 to 5 |
| Cross-era connections per region | 1 to 2 |
| Anchors between each pair of eras | 3 to 5 |

**Prototype A: the party arena.** Four characters (warrior, healer, ranger, mage), character switching, gear, tactical rules, a few enemies, one boss with several mechanics, and an unrestricted test room. The only question: is controlling and teaching this party fun enough that you play it when you should be working?

**Prototype B: one valley, three times.** A single valley with a settlement, forest, river and a mysterious tower. In the Present the tower is an overgrown ruin, in the Past a sacred structure, in the Possible the core of a synthetic ecosystem. The player starts in the Present, gains companions at levels 3, 6 and 9, learns tactics and assignments, then discovers the tower opens the other eras. Terrain and architecture are reused across eras with changed materials, lighting and inhabitants. Build it only after Prototype A feels good.

A small first game should ship something playable at each stage, so stopping early never leaves half a game.

*Diagram: Each gate must pass before the next phase is built (development roadmap · 5 phases, 4 gates)*

Each phase ships something playable, and a failed gate sends the work back before more is built.

## Technical approach, risks and open questions

**Technical approach**

- **Engine:** Godot is the leading candidate (free, open source, mobile export). Confirm with a small spike before committing.
- **Simulation separate from presentation.** Combat and world logic run independently of what the screen shows, which keeps later multiplayer possible and makes automated testing easier.
- **Content as data.** Classes, abilities, items, quests, factions and anchors live in data files, not code, so balancing and expansion do not require rewrites.
- **Local first.** Local saves, offline assignment calculation and no paid servers until sharing or multiplayer needs them.
- **Art:** a stylized, slightly elevated 3D view with simple geometry and a strong visual identity; reuse terrain across eras.
- **Build and verify in layers.** Develop systems in isolation and test integrations, because generating code is much faster than proving that many interacting systems behave correctly.

**Risks**

| Risk | Mitigation |
| --- | --- |
| Scope grows into an ecosystem | Hold the caps; ship a playable slice at every stage. |
| Art volume across three eras | One era first; reuse terrain; stylized low-detail assets. |
| Tonal clash between eras | Consistent hub and visual language; each era a distinct zone. |
| Balancing many class and era combinations | Shared effect library; automated simulation tests; sandbox comparison tools. |
| Dense mobile interface | Depth by invitation; test every screen at phone size. |
| Lore overwhelms the game | Three narrative depths; lore never required. |
| Free sandbox suppresses spending | Measure in playtests; premium release remains an option. |
| AI cost and accuracy | Rules engine is authoritative; AI is optional and benchmarked. |

**Success tests, in order**

1. Prototype A: you want to play it again unprompted.
2. Outside playtesters finish the first ten levels and reach a full party in one to two hours.
3. Testers understand a consequence card without explanation.
4. Players use tactical rules and assignments without being told to.
5. A public demo or trailer produces measurable wishlists or sign-ups.

**Open questions**

- Who is the player: individual, distributed consciousness, presence outside time, or emergent?
- Are consequence card ratings the same for everyone, or personal to each character’s ability?
- Premium one-time purchase or free base game?
- Which two eras (or which single era) does the first playable cover?
- Which decision-AI models, if any, to benchmark for the selector and language layer?
- Faction memory across eras: which two or three lineages carry over?
- Should cooperative private worlds come before or after a public gallery?
