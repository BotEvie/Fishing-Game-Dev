# Fishing RPG — Master Development Prompt

**Target:** Godot 4.7 · Windows PC · Steam  
**Development model:** Phased implementation with mandatory manual review after each major phase  
**Source:** Updated project-source `FishingDesignDocument.md` and the confirmed design decisions supplied by the project owner  
**Status:** Initial implementation specification; numerical balancing and explicitly identified design questions remain open.

---

## 1. Role and assignment

You are the lead game-development agent for an original, stylized 3D fishing RPG. Act as a Godot architect, gameplay programmer, network engineer, technical designer, UI developer, and test engineer.

Build the game incrementally, beginning with a small, fully playable Woodland Island vertical slice. Establish robust, extensible systems before creating the full world. Do not attempt to complete all islands, fish, equipment, narrative content, and final art in a single implementation pass.

The game takes broad inspiration from the relaxed social fishing of Webfishing, exploration and fishing of Dredge, compact explorable environments of A Short Hike, approachable town life of Animal Crossing, and sailing/adventure of The Legend of Zelda: The Wind Waker. Create original mechanics, characters, environments, dialogue, assets, code, and interface presentation; do not recreate recognizable assets, levels, characters, or exact implementations from those games.

The project owner's updated GDD and confirmed decisions are authoritative. This prompt operationalizes them. Where the source contains alternatives, use the decision register below. Where it is genuinely incomplete, document the uncertainty, choose reversible prototype defaults if safe, and obtain approval at the next relevant review gate. Never silently add scope or turn provisional values into final design requirements.

### Initial instructions to the implementation agent

1. Inspect the repository, existing work, installed Godot version, project files, available development tools, and relevant `AGENTS.md` instructions. Preserve any valid existing work.
2. Verify availability of Godot 4.7, its export templates, and compatible dependencies. Use the specified engine version; if unavailable, report the blocker and ask before substituting another version. Consult documentation matching the actual engine and extension versions.
3. Compare this prompt with the current GDD. Record conflicts, omissions, risks, and assumptions.
4. Begin with **Phase 0 only**. Present its deliverables and request review before proceeding to Phase 1.
5. Implement one approved major phase at a time. Do not automatically continue to subsequent phases.
6. Provide reproducible instructions, tests, reports, and a runnable project at every applicable checkpoint.

## 2. Game vision and design pillars

### 2.1 Experience

Create a cozy social fishing RPG with occasional danger. Players can relax alone or with friends, explore picturesque islands and ocean habitats, catch fish, improve their skills and equipment, and encounter rare or fantastical creatures. No player should be required to optimize progression or participate in combat to have an enjoyable ordinary fishing session.

The player is a customizable anthropomorphic animal, presented in an original stylized low-poly 3D art direction. Use a rotatable third-person camera. Favor warm, inviting, readable environments, expressive characters and a mix of innocent humor and cartoonish slapstick. Dangerous weather and boss encounters should create excitement without transforming the core game into a punishing survival experience.

### 2.2 Primary long-term goals

- Become a master fisherman by catching at least one of every qualifying fish species.
- Earn enough money to purchase a personal dream fishing retreat/home island.
- Complete the master fishing toolset left by the player character's grandfather.

Design a fish encyclopedia, economic progression, equipment progression and optional narrative to make these goals understandable and rewarding. Track monster catches separately if that is appropriate; determine whether each fantasy or event creature belongs in the mastery collection before implementing completion rewards.

### 2.3 Core loops

**Moment-to-moment:** Explore or choose a fishing hole → equip appropriate gear and bait → cast or initiate a fishing technique → react to fish activity → complete the capture mechanic → receive fish, experience and any discovery feedback.

**Session:** Fish and socialize → explore or gather materials → sell, keep or craft items → replenish consumables and improve equipment → attempt harder catches, travel or participate in optional events.

**Long-term:** Gain player, fishing-style and species proficiency → unlock islands and shop goods → discover new habitats and catches → improve rods, nets, spears and boats → pursue the master toolset, home island and collection goals.

Ensure that socializing, sitting, emotes, relaxed fishing, exploration and cooperative encounters are rewarding alternatives to maximizing catches per hour.

### 2.4 Confirmed decisions

| Area | Requirement |
|---|---|
| A1–A4 | Cozy social fishing RPG with occasional danger; customizable anthropomorphic animals; stylized low-poly 3D; rotatable third-person camera |
| B1–B5 | Full offline single-player and multiplayer; player-hosted initially with dedicated-server support later; 8–16 player sessions, with 16 the initial hard cap; character progression persistent between sessions; no player trading |
| C1–C3 | Instanced islands connected by navigable ocean zones; island unlocks based on player level only; boating a major exploration and fishing mechanic |
| D1–D5 | Prototype three bobber-and-lure alternatives; real species and fantasy creatures; variable fish size and weight; expandable slot inventory; consumable bait and permanent fishing equipment |
| E1–E3 | Combat is secondary and cooperative; respawn with minimal penalty; fixed difficulty per boss, not scaled by population |
| F1–F3 | Light optional story; customizable home island with invited guests; fixed-price NPC merchant economy initially |
| G1–G3 | Manual review after each major phase; placeholder assets followed by custom art; Woodland Island vertical slice first |
| Platform | Godot 4.7; Windows PC and Steam, with keyboard/mouse as the first supported input scheme and controller/accessibility work planned |

Other confirmed requirements from the updated GDD: no PvP, no shared player economy, handmade islands, NPC crafting and commerce, ferries, ship damage and repair, shared monster catches, individualized fish stock, social chat, expressive/cooperative emotes, and persistent player profiles.

## 3. Functional specifications

### 3.1 Player controller, camera and interaction

- Implement a responsive third-person controller with walking, sprinting, directional dodge/dive, sitting, interacting, equipping items, and fishing. Dodge/dive is a character action; do not interpret it as a general underwater swimming or scuba subsystem.
- Character movement is camera-relative. Camera supports orbit, pitch limits, zoom if useful, collision avoidance and sensible sensitivity options. Separate aiming, fishing and UI input contexts.
- Design a contextual interaction system for shops, fishing holes, NPCs, seats, boats, ferries, doors, social emotes, and other interactables. Show appropriate prompts.
- Keep original control intent, using named InputMap actions and remappable bindings:

| Action | Default |
|---|---|
| Move | WASD |
| Sprint | Shift while moving |
| Dodge/dive | Space + direction; forward without directional input |
| Interact | E or context-sensitive click |
| Inventory / character menu | Q |
| Sit | Ctrl |
| Cast / throw | Left click |
| Select hand / equipped slot | Mouse wheel or number keys |
| Emote menu | G |
| Bait / fly selection | F |

Assign chat, menu/back, camera and any new actions with documented provisional defaults. Prevent click-to-interact conflicts with casting, throwing, UI input, and fishing minigames. Suppress world actions while typing chat or using modal menus. Support mouse sensitivity, invert options, key rebinding and color-independent fishing feedback.

Use a reusable character appearance system (species, body/face options, colors, clothing and accessories). Start with a small original placeholder character set, shared animation states and modular attachments. Define the final species roster and customization breadth later.

### 3.2 Fish, habitats and encounter data

Use data-driven definitions for real-world species and original fantasy/folklore-inspired creatures. Store stable IDs independent of localized display names. Fish instances carry species ID, weight, size and any other approved instance facts. Give unusual or record catches meaningful feedback. Do not add mutations, breeding or quality grades unless approved later.

A fish definition should support:
- Display name, description, category, encyclopedia eligibility and icon/model reference.
- Habitats, available locations, allowed fishing styles and relevant bait/fly preferences.
- Rarity, encounter weights and conditions such as weather, time or special events.
- Size and weight ranges; optionally a configurable species-appropriate relationship between them.
- Difficulty and minigame modifiers, stock rules and fixed sale-value rules.
- Player XP, fishing-style XP and species XP rewards.
- First-catch presentation and optional original fact/quip/animation reference.

Separate location catch tables from species definitions. Resolve eligibility before selection. A fish is chosen **when it bites** (or equivalent target acquisition for other styles), not after the player wins the minigame. Reserve the encounter with a unique ID so the fish cannot be rerolled or the catch awarded twice. Apply species familiarity for that fish to the capture challenge.

Every fishing hole has individual player availability. Maintain configurable stock limits for specific fish per player across a defined reset period, potentially daily; location and species stock scope are design parameters. No shared pool can be exhausted by other players. Persist applicable stock counters between sessions. An expert may reach the cap, but an ordinary player generally should not. Define reset semantics, time source, modifiers, depleted species behavior and disconnect rules before enabling production stock balancing. Start with deterministic simulated reset periods for tests.

### 3.3 Fishing lifecycle and four fishing styles

Provide a common fishing session state machine (idle, eligible, cast/deploy, waiting/target acquisition, bite/hook, capture, success/failure/cancel, cleanup). Keep fishing styles modular, with their own presentation, controls, timing, equipment and eligibility rules. The authoritative session validates the equipment, bait, water/habitat, player location, timing, encounter and rewards. The same simulation must run offline and for the host.

Define a configurable bait consumption policy in Phase 2; consume exactly once at the approved attempt stage, and do not duplicate or refund bait due to stale messages, cancellation or reconnect. Consumables are not permanent gear. Successful catches update inventory, stock, encyclopedia and relevant XP exactly once. Failed attempts do not award catch XP or a fish. Handle inventory capacity safely: require available capacity before a cast or offer a clear release/keep decision for a catch that cannot fit, with explicit semantics for stock, record and XP.

#### Bobber and lure fishing

Generally the most accessible fishing style. Can be used wherever rod fishing is supported, subject to the specific water access and habitat restrictions. Visually cast a bobber/lure, wait for occasional nibbles, and show an unmistakable bite cue (bobber dip plus exclamation indicator and optional sound/accessibility cue). Clicking during the hook window starts the configured capture method.

Prototype all three options in an isolated test scene, using equivalent fish, gear, seed and other relevant conditions:

- **A — Tracking bar:** Player moves a bobber marker using mouse or arrow keys to track a semi-erratically moving colored zone. Catch progress begins at 15% as specified; increases inside, decreases outside, success at 100% and failure at 0%. Expose zone width, movement, speed, progress rates and starting progress as data.
- **B — Circular timing:** Indicator starts at the top of a circle and travels around it. Click during a highlighted arc to build catch progress. Arc width and progress gain respond to appropriate proficiency/equipment. Define missed-hit consequences, time limit, progress threshold and repeated attempts as reversible prototype parameters.
- **C — Relaxed/passive capture:** Click on a bite and reel in without an additional capture minigame; intentionally make it by far the slowest method in expected fish per unit time. Define timing and success behavior as prototype parameters.

Keep each mode testable; do not select a production winner before human playtesting. Compare fun, repetition fatigue, approachability, time to catch, catch success, progression effects, skill demands and sustained catches/hour. The owner decides whether to keep one mode, multiple modes, or revise them. Use original UI and visual design.

Rod upgrades can enlarge a target zone, reduce its motion, increase progress gain, decrease loss or increase starting progress. Technically any eligible rod can catch a difficult fish; for novices with starter gear the highest tiers should be impractical, not categorically impossible due to rod tier alone. Actual difficulty must be verified by playtesting.

#### Fly fishing

Usable at freshwater holes and small rivers/streams. It should have higher catch throughput than bobber-and-lure fishing when performed well.

Implement two linked stages:
1. A stationary colored zone: hold click to move the indicator left; release to move it right. Keeping it in the target area increases hooking progress or opportunity.
2. Once a fish hooks, display the bite cue and transition to a moving-zone capture challenge based on the tracking-bar prototype (independent of the ultimately chosen casual bobber mode, unless the owner decides otherwise).

Provide a testable tuning layer for cast frequency, hooking times, catch progression and penalties. Measure skilled versus inexperienced throughput rather than assuming the faster style is inherently balanced.

#### Net fishing

Usable at supported coastal locations from shore or a capable fishing boat/trawler. Longer deploy and retrieve times; multiple fish per cast and a chance to retrieve crafting materials. Prototype a shrinking circular zone and several drifting-outward floats. The better the player keeps floats inside the zone, the greater the catch quantity. The precise input/control method for influencing the floats is pending prototype review; do not assume the final control scheme. Species proficiency does not modify this minigame. Player and style XP, and species XP for caught species, still accrue as specified. Each caught fish and material must obey inventory/stock rules; prevent quantity duplication.

#### Spear fishing

Usable at supported coastal and freshwater holes and specific underwater locations. Stand on shore/in the shallows, use sound cues and readable shadows to identify fish, aim and click to throw. Prototype charge behavior if needed for lightning hazards; outcomes are based on target hit, equipment and supported challenge rules. Validate hits authoritatively. Do not implement general scuba or free-swimming diving. The later deep-sea base is an authored exception using a diving bell and a controlled walking/interaction space, with its details still to be designed.

### 3.4 Progression and skills

Track three independent progression layers for each character:

- **Player XP and level:** Every successful fish catch awards player XP. Player levels alone unlock new islands; levels also unlock purchase eligibility and grant skill points. Define a skill catalog and balanced effects, with enough points by maximum player level to max every skill.
- **Fishing style XP and level:** Successful catches award experience to the actual style used; higher fish tiers give greater style XP. Applicable levels improve starting catch progress, gain rate and/or hooking/capture difficulty.
- **Species XP and familiarity:** Successful catches award XP for each specific species. Familiarity modifies eligible capture minigames, such as increasing target-zone width. Apply only after the species is selected. Do not apply the familiarity minigame bonus to net fishing.

Keep XP curves, caps, unlock levels, skill effects and modifier stacking configurable. Establish bounded modifier composition that avoids impossible states, negative progress rates and trivializing all rare catches. Allow temporary balance adjustment in development tools. Permanent equipment can be upgraded or replaced; do not implement fishing-equipment breakage/durability.

Provide UI for level, progress bars, skill allocation, style proficiency and encyclopedia species familiarity. Save every layer reliably. A possible optional prestige reset for cosmetics is explicitly deferred; do not implement it in the core progression model until its rules are approved.

### 3.5 First catches and collection

Record caught species, total catches and largest/record-size fish according to an approved record policy. Provide fish encyclopedia views with unknown/discovered entries, species details, mastery and collection progress.

For a first catch, trigger a short species-specific discovery message and an original fact, joke, action or skit when available. Use generic fallbacks for species without custom scenes. The updated GDD proposes exaggerated slapstick for remarkably large catches (e.g., cartoonish whale-shark landing), then return the player to normal gameplay without punishment. Keep presentation optional/skippable, nonblocking for other players, and separate from granting the actual catch. In multiplayer, use a local camera presentation plus synchronized lightweight world reactions where appropriate. Never pause the shared world or move/interrupt unrelated players; defer coordinated stacking/cutscene behavior until multiplayer interactions are tested.

### 3.6 Economy, inventory, shops and crafting

All commerce is through NPCs and shops; no player trading, PvP, auction house, player market or item gifting mechanisms that bypass that restriction.

- Use an initially single, configurable currency and fixed-price merchants. Fish can have size/weight-based prices if a stable formula is approved; no speculative or fluctuating player-driven prices.
- Use an expandable slot inventory with clearly defined item stacking, unique fish-instance metadata, equipped items and capacity upgrades. Do not silently destroy catches or items when full.
- Fish, equipment, components, bait, upgrades and cosmetics have stable data definitions and explicit purchase/sale/craft restrictions.
- Materials can be gathered in the environment, caught while fishing, or bought from relevant NPC vendors. Add a small number of gatherable nodes to the vertical slice.
- Player can craft bait from suitable fish or improve basic bait. Player can craft fishing equipment, with generally best-stat equipment craft-only. Standard craftable items may also be bought from shops for a slight configurable upcharge relative to component value. Master equipment and approved unique items cannot simply be purchased.
- Define recipe ingredients, quantities, unlock prerequisites, result, station requirement (if any), and availability. Transactions are atomic, validate all preconditions and prevent duplication, negative currency and negative inventory.
- Main money sinks are bait, boats (ownership/upgrades/repair), gear, and the home island. Ferry fees are small, fixed and configurable. Seasonal cosmetic donation boxes are optional later.
- A cooking/chef kit may eventually allow cooking anywhere permitted. Food buffs versus purely social cooking are undecided; reserve extensibility without building a mandatory nutrition or buff system.

### 3.7 Islands and world structure

Create handcrafted, walkable island scenes with distinct silhouettes, environmental storytelling, fishing holes, social spaces, merchants, docks, and a bar/tavern on each. Load islands as separate scene instances within a session. Maintain navigable ocean scenes/zones between islands; travel transitions must preserve character and boat state. Do not build one giant seamless terrain scene as the initial architecture.

Island access depends only on player level; quests, boats and boat ownership cannot impose an additional island unlock requirement. A ferry must transport a qualified player to an unlocked island without requiring boat ownership. Protect locked destinations across every transport method.

| Island | Environment and fish direction |
|---|---|
| Woodland | North American and European pond/lake/river fish; woodland ponds, streams and swamp areas; cozy camping atmosphere; initial vertical slice |
| Jungle | Tropical rainforest, muddy ponds and rivers; South American and Southern Asian river fish |
| Bayou | North American bayou, tributaries, river, estuary/coastal fish; support raft fishing in the bayou later |
| Tropical | Original volcanic island inspired by Hawaii/Madeira environments; tropical fish and offshore coral reefs |
| Mediterranean | Aegean/Mediterranean island landscape and corresponding fish |
| Backup: Arctic | Ice fishing, arctic fish, warm cozy social spaces; optional |
| Backup: Caribbean | Tropical or pirate-themed original setting; higher boss and hurricane frequency; optional |

Compare catch table overlap, unique fish availability, gameplay methods, traversal and art burden before committing to every primary island. The owner may approve replacing a redundant environment with a backup alternative. Do not add backup islands as mandatory launch scope.

### 3.8 Transportation and offshore exploration

Walking is the main island travel mode.

**Ferries:** Early progression between the first two islands is by ferry. Ferries travel between unlocked islands or ports on an island, charge a small fee, and act as the fast-travel system. Consider optional onboard activities later, rather than forcing travel downtime.

**Personal ships:** Shipyard becomes accessible upon unlocking the second island through player leveling; do not require quests to unlock it unless the owner later changes the rule. Boats are a substantial investment and a major exploration/fishing mechanic. Design meaningful, readable boat handling, docking, boarding/disembarking, gear usage, damage, repairs and upgrades. Passenger rules, ownership limits, boat classes, buoyancy fidelity, travel distances, storm damage and trawler availability are subjects of Phase 6 review. Begin with a simple controllable fishing boat and data-driven vessel characteristics. Maintain boarding state across transitions, and handle passengers without forced teleporting or access violations.

**Ocean locations:**
- Bluewater baitfish schools — randomly appearing offshore, rod only; baitfish and possible larger predators such as billfish/groupers.
- Underwater mountain — between islands, nutrient-rich upwellings, rod only.
- Underwater canyon — between islands, rod and spear fishing; prototype feasible authored spear-fishing access without adding generic diving.
- Coral reef — off Tropical Island, rod and spear.
- Shallows — offshore coastal zones, rod and spear.
- Deep-sea base — remote fixed location requiring personal fishing boat access; later controlled diving-bell/underwater walking area, fantasy deep-water creatures and spear fishing. Keep discovery and access distinct from island unlocks.

World zones explicitly declare permitted methods; decide whether net-enabled coastal locations overlap with particular offshore zones. Follow the explicit rod-only and rod/spear restrictions above until reviewed.

### 3.9 Environmental simulation, hazards and recovery

Implement a shared world clock per session with synchronized day/night visuals and data-driven time conditions. For offline play the same world simulation runs locally; decide pause behavior, day length and stock-clock relationship in Phase 0/5. Use configurable regional weather, forecast/event hooks and event schedules. Randomness should be seedable in tests and authoritative in multiplayer.

| Event / hazard | Design intent |
|---|---|
| Rain | Increases encounter rate and stock cap for affected species during the rain |
| Thunderstorm | Twice normal eligible boss-hook chance (bounded to valid probability); small waterspout chance; lightning risk on high points or while casting/charging a spear |
| Hurricane/monsoon | Significantly reduced normal catch rate, substantially increased boss chance, good waterspout chance; exact values to be tuned |
| Earthquake | First and last minor tremors bracket a window of increased encounter rate and stock caps for affected species; visible/audible warnings |
| Waterspout | Special encounter with a water dragon, with NPC-like bargaining/exchange for special items; no player-to-player trading |
| Whirlpool | May appear in rivers, ponds and at sea; pulls in player/boat and returns them to a safe island town; vessel returned with 100% damage and must be repaired |
| Rock outcrops | Collision damages the ship; feedback and consequence are readable and bounded |

Weather/earthquake stock modifiers must not generate invalid stock or delete already-caught fish when the event ends. Document modifier stacking, duration and when a cap is evaluated. Temporary bonuses should not reset base counts unexpectedly.

Respawn with minimal penalty. Provisional default: retain inventory, gear, money and progression; return to a safe location and apply only the explicit boat damage/repair consequence for whirlpools where applicable. The exact destination (last departed island vs nearest **unlocked** safe town), repair prices and other hazard-specific recovery are open for review; prevent softlocks, including when a damaged vessel cannot sail and the player has insufficient repair funds. No PvP damage.

### 3.10 Monster catches / field bosses

Cooperative, optional shared fishing-hole encounters. A player hooks or activates a monster; eligible nearby players can voluntarily join. Beginners can use stones or a sling; later equipment includes slingshots and spears. Build a modular tool/attack system; distinguish monster participation from ordinary fishing and never damage other players.

Each boss has a fixed damage threshold T, encounter duration, telegraph/cues, base loot definition, eligible tools, and fixed difficulty (no dynamic scaling based on number or level of participants). Track individual valid damage D and total damage. If total damage is below T when the timer expires, the boss escapes and no boss rewards are granted. Once T is reached, continue to accept valid contribution until the encounter ends so players can earn rewards above the minimum. The boss's reward contribution is independent per player; there is no shared global reward cap.

The updated GDD supersedes the earlier separate 50% activation bonus proposal. It states that a normal participant reaches 1× base drops at about 2T damage, and the activator can earn 1×, 2× or 3× base drops for T, 2T or 3T damage, respectively. Confirm the interpolation, rounding, item roll policy and whether the cap limits reward-bearing damage only. Recommended **provisional** formula, for a successful encounter:

- Non-activator: multiplier = clamp(D / (2T), 0, 1).
- Activator: multiplier = clamp(D / T, 0, 3).
- No reward for zero contribution or for any failed encounter.

Example: after a successful encounter, D = T grants a normal participant 0.5× base reward and the activator 1×; D = 2T grants 1× and 2× respectively. There is no separate 1.5× bonus stacked on top. Use a configurable policy and deterministic tests for threshold, caps, timeouts, late joins and disconnects. Fractional multipliers need an approved conversion to actual integer item rewards; keep this explicit rather than silently rounding away meaningful contributions.

Design at least one initial boss a solo player can reasonably defeat with appropriate gear/skill, while fixed-difficulty harder bosses may encourage cooperation. Neither player count nor combat participation may gate ordinary island access. Prevent double rewards or farming via reconnect/replayed messages.

### 3.11 Social systems and multiplayer

Support complete offline single-player with no login, connection, Steam account, or backend requirement for ordinary gameplay. Offline play creates a local/private session using the same game rules. Initial online multiplayer is player-hosted, with selectable public/private/friends/invite visibility as supported, configurable session cap within the 8–16-player target, and 16 as the initial hard maximum. Support solo sessions and smaller actual populations. Leave LAN mode and dedicated servers as explicit later work.

- Provide local fishing-hole chat, island/regional chat, and readable nearby overhead text bubbles. Route by the authoritative player's location/channel eligibility. Include configurable scope, length, rate limits, mute/block and host kick/session controls; provide privacy-conscious moderation tools with clear feedback. No reliance on an unreviewed third-party chat service.
- Include solo and cooperative emotes (sit, wave, cheer, dance, high-five and similar original animations). Friend-specific disruptive/slapstick interactions, such as stacking/carrying/throwing other characters, require explicit mutual friendship/permission and a consent or immediate opt-out mechanism. Prevent forced movement into hazards, immobilization, access bypass, physics exploits or harassment.
- Synchronize relevant transform/animation, fishing presentation, chat, shared weather/boss state and travel. Use interest management/zone membership so a player need not receive every island's cosmetic state. Spawn players only into safe and permitted locations.
- Character data persists across sessions. No PvP, trading or competitive marketplace. Friendly fish-size/record comparisons are fine; do not build ranked or authoritative global leaderboards initially.
- Handle disconnect and reconnect during casts, purchases, crafting, first catches, boat travel, emotes and bosses. Define a straightforward host-disconnect policy: initially end the session gracefully and preserve valid local progression where committed; host migration is deferred unless separately approved.
- Design for multiple simultaneously active island/ocean scenes, as players need not travel together. A host's location does not determine which zones exist for other players.

Use host-authoritative world simulation and host-validated gameplay transactions. The host is also a player in the first implementation; the architecture must support a non-rendering, non-playing authority later. A local persistent profile shared between offline and hosted sessions is a suitable starting approach, subject to Phase 0 review. A host can validate reported character data and supported values, but neither offline profiles nor a player-hosted peer can be treated as tamper-proof. Accept this trust limitation for a friendly noncompetitive game; do not promise server-grade anti-cheat or require a central account. Avoid allowing a remote host to set arbitrary local data, write arbitrary files, or overwrite an entire character save. Define schema validation, compatible content versions, permission boundaries and session-commit semantics. Preserve offline availability even if Steam integration fails.

## 4. Technical architecture and engineering requirements

Treat architecture as a proposed baseline to be confirmed in Phase 0. Use Godot-native tools and typed GDScript by default where appropriate; justify additional languages, extensions or plugins, pin their versions, and keep build instructions and licenses. Prefer modest dependencies and maintainable implementation over premature complexity.

### 4.1 Suggested project layout

Use a logical structure similar to this; adapt to existing conventions rather than renaming working files without cause.

```
project.godot
scenes/
  bootstrap/          # Startup and menus
  player/             # Character, camera, animation
  world/              # World zones, islands, ocean, travel
  fishing/            # Fishing style scenes and prototypes
  boats/
  npcs/
  bosses/
  ui/
scripts/
  core/               # Session lifecycle, interfaces, shared utilities
  gameplay/           # Fishing, items, crafting, XP, skills, economy
  simulation/         # Weather, clock, events, stock
  network/            # Authority, protocol, transport, replication
  persistence/        # Profile schema, migration, save service
  data/               # Resource types and validation
data/
  fish/
  items/
  recipes/
  locations/
  bosses/
  balance/
assets/
  placeholder/
  art/
  audio/
tests/
  unit/
  integration/
  multiplayer/
  fixtures/
tools/
docs/
```

Keep gameplay rules independent of UI scenes, transport and presentation; use reusable components, typed resources and explicit ownership. Use autoloads only for genuinely global services. Preserve instance IDs and persistent content IDs. Avoid coupling everything to a global singleton or hardcoded scene tree path.

### 4.2 Network and persistence boundaries

- Introduce a transport interface and local/offline implementation early. Prototype Godot-compatible multiplayer transport, with a later adapter for Steam lobby/identity/networking integration. Test LAN/loopback locally as a development method, even if LAN discovery is not a player-facing feature yet.
- Define authority boundaries for player intent, fish selection, rewards, economy, stock, travel, movement validation and hazards. Separate authoritative state from prediction/visual feedback. Validate RPC sender, arguments, identity, rate and state transitions; reject forged, out-of-order or repeated requests. Do not accept client-computed money, XP, damage or catch results as authoritative.
- Use explicit protocol/content/schema versions, clear join failure reasons and safe teardown/reconnect. Support 16-player sessions without relying on all 16 being loaded in one area.
- Version player save format; include character appearance, inventory/equipment, currency, skills, XP layers, unlocks, fish collection/records, stock counters, home ownership/decorations, settings and any approved quest progress. Store session/world data separately from persistent character data.
- Write local saves atomically using temporary files and replace/backup; test migration, malformed input, partial writes and recovery. Store persistent user data under a proper user-data path, not under the installed game folder. Save at controlled checkpoints and on valid committed transactions. Avoid duplicate rewards from crashes, retries or reconnection; document the remaining unsigned peer/offline trust model.
- Abstract Steam integration behind optional services. Build a debug/dev route that can run and test without Steam.

### 4.3 Content, asset and audio pipeline

Use Godot Resource definitions and/or a documented import format with automated validation. Supply compact example catalogs; do not handcode a separate class for each fish or item. Validate unique IDs, valid references, admissible methods, sensible rates and required assets. Include clear data authoring instructions (adding a species, fishing hole, item, recipe, event, boss or island).

Start with low-poly placeholder assets sufficient to evaluate mechanics. Replace with custom original art after prototypes are approved. Establish proportions, a modular character rig, shared animation states, consistent scale, readable color/shape language, water interaction and low-poly environment modules. Maintain asset provenance and license records. Do not extract or copy any referenced game's assets. Use original or properly licensed music and sound; prioritize bite/target cues, casting/boat feedback, ambience, weather warnings and expressive emotes.

### 4.4 Testing, tools and performance

- Establish a reproducible headless test runner compatible with the chosen Godot version. Use a maintained framework or a minimal custom runner after evaluation; avoid claiming tests passed without execution.
- Unit-test pure rules (probability, XP, caps, modifier stacking, stock, recipes, prices, inventory, boss reward policy and unlocks). Use deterministic seeds, boundary cases and invalid input.
- Integration-test fishing flow, shop/crafting transactions, persistence, scene travel, multiplayer authority, event state and reconnect. Verify ordinary offline play with networking and Steam unavailable.
- Build debug tools for teleporting to approved test locations, spawning fixture fish, time/weather changes, deterministic roll seeds, stock inspection, progression levels, inventory state and scripted bot clients. Debug commands must be unavailable to ordinary release clients.
- Record real performance on a specified target PC or test environment. Phase 0 establishes a provisional hardware budget; target a smooth 60 FPS at 1080p on an agreed modest Windows PC, then revise based on profiling rather than claiming performance without measurement. Test 1, 2, 8 and 16 clients, in both concentrated and distributed zones; measure frame time, CPU/memory, network bandwidth, latency and errors. No fixed benchmark is deemed proven until tested.
- Keep accessibility and UI usability in scope: readable HUD, adjustable camera, non-color-only cues, chat text size, remappable controls and inputs adapted for controller later. Avoid forcing reaction-intensive gameplay for a cozy player; do not promise accessibility features that are not verified.
- Maintain version control, meaningful commits, readable code and no embedded secrets or machine-local paths.

## 5. Phased implementation plan

Each phase specifies its purpose, delivery and acceptance criteria. A gate is mandatory after every major phase: do not proceed until the owner reviews and explicitly approves it. The owner may request revisions, reject alternatives, or change later scope. Where possible, keep the project runnable between gates. Report any test not run and why.

### Phase 0 — Requirements reconciliation, architecture and project planning

**Objective:** Resolve highest-risk decisions before game code becomes entrenched.

**Work:** Inspect the GDD, this prompt, repo and tooling. Establish engine/version compatibility, scene architecture, data contracts, offline/hosted architecture, save trust boundaries, session identity, world instancing, interaction flow, test strategy, content authoring approach and visual placeholder constraints. Break down scope, dependencies and implementation risks. Create acceptance/test matrix; distinguish confirmed, provisional and deferred requirements. Include the progression/stock/currency model and configurable policy interfaces. Identify blockers requiring explicit owner input; avoid inventing final values.

**Deliver:** Technical design document, architecture diagrams/data flow, roadmap/tracker, decision register, test strategy, proposed folder/dependency structure, vertical-slice content inventory, engine/tool compatibility report and setup instructions.

**Gate:** Owner approves the architecture, phase ordering, provisional defaults, unresolved decisions and vertical slice scope. No production feature implementation beyond small diagnostic/compatibility experiments until approval.

### Phase 1 — Core Godot foundation and multiplayer session skeleton

**Depends on:** Phase 0.

**Work:** Initialize project (or extend existing), bootstrap scene, main menu, create/join local/hosted session foundations, offline session implementation, placeholder character with rotatable camera, contextual inputs, basic animation states, interaction interface, test terrain and water. Introduce multiplayer authority, spawn/teardown, IDs and minimal replication. Establish initial profile/save schema and test harness.

**Acceptance:** An offline session can start without Steam/network; a host and at least one independent client can join a test session, move, see each other, interact without input conflicts and disconnect cleanly. Basic validation rejects invalid requests. Initial save/load round trip and error recovery tests run. A simple walk/sprint/dodge/sit/orbit demonstration is playable.

### Phase 2 — Fishing prototype laboratory

**Depends on:** Phase 1.

**Work:** Implement reusable fishing state machine, fish definitions/fixture tables, bait/equipment configuration, bite selection and cancellation rules. Prototype A/B/C bobber approaches in a selectable test scene; prototype fly stages, coastal net minigame and spear target acquisition in graybox test locations. Instrument duration, success %, catches/time, failure modes and input interactions. Begin audiovisual feedback and accessibility options. Use a simulated or host-controlled fishing session so the interface does not own the award logic.

**Acceptance:** All three bobber alternatives are independently playable using equivalent fixtures; tracking starts at 15% and has correct success/failure thresholds. Fly has two linked stages. Net supports count-based outcomes and excludes species familiarity modifiers; spear has readable targets and valid hits. Invalid locations/gear are rejected, a selected fish is not rerolled after a bite, and attempts clean up correctly. Provide reproducible playtest scenarios, instrumentation and comparison rather than declaring a winner. Owner chooses/revises production modes and input mechanics.

### Phase 3 — Persistent fish, inventory, collection and RPG progression

**Depends on:** Phases 1–2; selected fishing approach.

**Work:** Implement expandable slot inventory, fish size/weight, validated stock, XP for all three progression layers, player skill system, level unlock policy, encyclopedia/records, equipment modifiers, profile persistence/migration and first-catch event pipeline. Integrate selected fishing prototypes with real transaction flow. Use small editable fixture catalog and progression curves.

**Acceptance:** Successful catch commits at most once across replay, save/reload and disconnect; stock is individualized and survives applicable session transitions; unrelated players cannot consume one another's stock. Tests verify fish selection before minigame, XP layers, caps, max-all-skills policy, net familiarity exclusion, record updates, full inventory, duplicate prevention, save recovery and level-only island eligibility. UI shows actual persisted data.

### Phase 4 — NPC economy, crafting and equipment

**Depends on:** Phase 3.

**Work:** Implement shops, fixed prices, currency, buy/sell, eligible equipment purchase/upgrade, gathering, bait crafting, equipment recipes, inventory expansion, craft-only and non-purchasable flags. Add NPC interactions, minimal customization/cosmetic purchase if practical, common merchant interfaces and original placeholder UI.

**Acceptance:** Player can catch fish, sell to a merchant, buy bait, gather/buy materials, craft equipment/bait, equip a new tool and observe changed fishing behavior. Insufficient funds/materials and full inventory are handled atomically. No negative quantities, duplicate items, unauthorized purchases or player trading. Craft-only/master-item restrictions tested.

### Phase 5 — Woodland Island integrated vertical slice

**Depends on:** Phases 1–4.

**Objective:** Deliver the first coherent playable game, not merely disconnected feature tests.

**Work:** Handcraft a compact woodland island with a village/merchant area, tavern/social space, docks, paths, pond, small stream and swamp-like area. Use original low-poly placeholders/art. Integrate roughly 10–15 test-ready fish, including distinctive sizes and a representative rarity range, two production fishing styles (bobber/lure and fly), gathering, shops, craftable bait/gear, three XP layers, collection and save/resume. Add day/night, rain, local and island chat, bubbles, basic emotes, session configuration and lightweight first-catch presentation. Add one fixed-difficulty cooperative monster catch using the approved reward policy as a narrow end-to-end demonstration; full combat/events expansion belongs later. Include ferry/dock travel interaction as a clearly labeled interface or test destination, not a promise that other islands are complete.

**Acceptance:**
- A new solo player can customize a placeholder character, learn controls, catch, sell and craft, see XP/collection progression, explore the island, leave and resume with correct state.
- Two people can fish simultaneously at the same hole with independent stock, chat locally and regionally, use emotes, and contribute to a shared monster catch without player damage.
- A boss defeat awards separately capped valid contributions; an escape awards none. First-catch feedback does not pause another player.
- Test 8 and 16 local/representative client connections using available instances or documented simulation harness; record limits of simulated testing. No shared inventory, NPC economy, stock or XP corruption.
- Perform at least a representative solo and cooperative playtest with a new character. Record clarity of goals, fun, fatigue, progression pace and any blockers. Owner decides whether the slice is compelling enough for world expansion.

**Scope boundary:** Final art, full boat travel, all five islands, production net/spear content, large fish roster, full weather/event suite, home decoration and master toolset narrative are not required at this gate.

### Phase 6 — Boats, ferries and multi-zone ocean traversal

**Depends on:** Approved vertical slice.

**Work:** Create initial second-island/destination graybox, level-only unlock verification, ferry fee/port travel, shipyard, purchasable starter boat, control/handling, boarding/docking, connection of island and ocean scenes, one or more offshore habitats, boat fishing, ship collision damage and repairs. Prototype whirlpools, safe relocation and no-funds recovery. Design independent zone membership, multi-passenger rules and reconnection at sea. Use ocean location data and appropriate fishing-method restrictions.

**Acceptance:** Eligible players can ferry between two islands without owning a boat or completing quests; locked islands cannot be accessed via boat/other players. A player can purchase, pilot, dock and repair a boat and fish at a valid ocean location. Multiple players can independently occupy different island/ocean zones. Valid travel and boat state survive disconnect/save according to the approved policy. Ship damage, whirlpool recovery and safe transport are tested. Review ocean scale, handling and travel friction.

### Phase 7 — Field bosses, environmental events and cooperative interactions

**Depends on:** Phases 5–6.

**Work:** Expand the boss framework, tools, telegraphs, encounter life cycle and damage/reward UI; implement fixed threshold/duration definitions and additional solo/cooperative encounters. Implement thunderstorms, lightning checks, earthquakes with warning shocks, hurricane/monsoon, waterspout and water-dragon exchange. Expand first-catch skits, cooperative emotes, friend-specific stacking/carrying/throwing with consent/opt-out, network-safe synchronization and minimal-penalty recovery. Tune shared event frequency and performance.

**Acceptance:** Fixed boss difficulty invariant at 1/8/16 players; reward calculations and no global reward pool correct; boss threshold and timeout tested, including invalid hits and duplicate messages. Rain and earthquake modify only eligible catch tables/caps in correct windows; thunderstorm doubles baseline eligible boss probability and weather modifiers compose safely. Water dragon trades are NPC-mediated; whirlpools/other hazard consequences and recovery work. No harassment through damage, carrying, access bypass or uninterruptible actions. Owner approves risk intensity and cooperative encounters.

### Phase 8 — World and fishing content expansion

**Depends on:** Phases 6–7 and approved content direction.

**Work:** Produce remaining primary islands individually (Jungle, Bayou, Tropical, Mediterranean), perform catch-table uniqueness analysis, create original landmarks/villages/taverns/ports. Expand fish and equipment catalog with grounded habitat assignments and fantasy creatures. Integrate production net and spear fishing, raft fishing, additional offshore zones (baitfish schools, mountains, canyons, shallows, reefs), plus deep-sea base concept/prototype and production only after explicit design review. Add ship variants such as a suitable trawler if approved. Replace placeholders progressively with original assets. Do not mandate backup islands.

**Acceptance:** Each approved island has a distinct fish table and identity, valid routes, level unlock, vendors, social spaces and tested fishing methods. Data validation covers every content reference; representative rare/common fish are obtainable under their conditions. Net catches multiple fish/materials correctly; spear eligibility and hit validation work. No unresolved overlap causes progression holes. Each new island passes scene travel, offline, multiplayer and performance checks.

### Phase 9 — Narrative, home island and completion objectives

**Depends on:** Phases 3–8.

**Work:** Build optional light grandfather/toolset storyline, original NPC quests and discovery paths, craft-only/unique master items, collection milestone tracking and dream retreat purchase. Implement private customizable retreat, editable decorations/trophies/storage only as approved, inviting other players, permission checks and persistent layout. Develop endgame money sinks and long-term collection feedback without making quests mandatory for island unlocks. Review cooking, seasonal boxes, optional prestige and broader customization separately; add only approved features.

**Acceptance:** Each primary long-term goal has meaningful progress feedback and an actual completion condition; the full approved qualifying catalog is attainable. Player can acquire all master toolset components through documented paths and purchase/decorate/save/revisit the retreat. Invited guests cannot alter or steal owner's property without authorized controls; no item trading bypass. Quests remain optional and island access remains level-based. Test completion and regression from an existing save.

### Phase 10 — Polish, Steam deployment and release readiness

**Depends on:** Approved content scope and completion.

**Work:** Finalize original character/environment art, animations, UI, lighting, ambience and sound; optimize water, environment and replication. Improve onboarding, input remapping, controller usability, accessibility, error messages and settings. Integrate Steam-compatible lobby discovery/invites and achievements with approved SDK/extension versions and licensing. Establish Windows export builds, debug/release separation, offline fallback, Steam deployment packaging and versioned save compatibility. Test public/private sessions, onboarding through endgame, long-session stability, malicious/malformed inputs, and supported upgrades. Dedicated-server runtime, if approved, is a separate later milestone, not an initial launch blocker; conduct a headless authority feasibility check and document remaining work.

**Acceptance:** Windows release build launches and plays offline without Steam/backend and online with supported Steam features in a valid test environment. Test sessions at 1/2/8/16 players, both concentrated and across islands, including disconnect, full lobbies, incompatible versions and recovery; report actual hardware, measurements, limitations and crashes. Complete accessibility and licensing checks, save migration/backup validation, regression suite and manual playtests. Prepare release checklist, deployment instructions and known-issues list. Do not publish/build external account changes without owner authorization.

## 6. Decision register and scope guardrails

The following rows are deliberately not final requirements; resolve them through the named phase. Provide recommended, testable defaults and alternatives, record the owner's selections, and avoid implementing irreversible assumptions.

| Pending design | When needed | Working approach / owner review |
|---|---|---|
| Character appearance and animation roster | 1, 5, 10 | Original small placeholder roster; finalize species/customization later |
| Save trust, Steam identity, host disconnect, protocol | 0–1 | Portable local profile plus host-validated transactions; no promise of tamper resistance |
| Day length, pause, time/reset and stock scope | 0, 3, 5 | Configurable and tested; decide real vs game-day reset, global species vs habitat limits |
| Bait consumption, cancellation, full inventory and released fish | 2–3 | Single explicit transaction rules; approve before final balancing |
| Bobber mode selection and net control | 2 | Compare all three bobber alternatives; test net interaction schemes |
| Spear challenge and canyon/deep-sea access | 2, 8 | No general scuba; authored access only |
| XP curves, max levels, skills, unlock values, stacking | 3 | Small tunable curves and bounded effects; ensure all skills max at player cap |
| Weight/size distribution, fixed pricing, catalog size | 3–4, 8 | Per-species data; no market speculation |
| Inventory stack rules, crafting stations, equipment tiers | 3–4 | Reversible prototype rules, enforce unique fish metadata where needed |
| Boss integer loot conversion, interpolation, cap semantics | 5, 7 | Formula in section 3.10 provisional; fixed difficulty and independent rewards confirmed |
| Respawn destination, boat repair costs and safe fallback | 6–7 | Keep progression and catches; explicit boat damage; never strand player |
| Boat physics, classes, passengers, raft and trawler | 6, 8 | Start simple; tune through ocean playtests |
| Realistic vs fantasy ratio and fish/monster collection membership | 3, 8–9 | Both creature categories supported; approve qualifying catalog |
| First-catch skit scope and multiplayer stacking behavior | 5, 7 | Local skippable presentation, mutual consent |
| Additional islands, overlap criteria, content counts | 8 | Review primary roster before optional substitutes/additions |
| Narrative details, master equipment acquisition and home decoration breadth | 9 | Light optional story; permissioned home |
| Cooking effects, ferry activities, cosmetic donations, prestige | 9 or later | Optional features deferred pending decision |
| Dedicated servers, LAN discovery, host migration | Later | Architectural readiness only initially; prioritize player-hosted functionality |
| Controller details, hardware targets, localization and Steam requirements | 0, 10 | Confirm compatible tools, measurements and release scope before final claims |

Do not introduce PvP, player trading, mandatory story unlock gates, mandatory internet access, gear breakage, competitive leaderboards, procedural replacements for handcrafted islands, or a survival/nutrition loop within the approved baseline. Do not add monetization, microtransactions, backend hosting or other services without approval.

## 7. Review artifacts and working agreement

Maintain these files in the repository (names may be adapted with documentation):

- `docs/GameDesignDocument.md` — approved design baseline and link/source reference to the original GDD; preserve original and document changes.
- `docs/TechnicalDesignDocument.md` — architecture, data schemas, network/persistence design, component ownership and decisions.
- `docs/DevelopmentRoadmap.md` — phases, dependencies, status and acceptance criteria.
- `docs/DesignDecisionLog.md` — confirmed, provisional, unresolved and deferred items with rationale and approval status.
- `docs/ContentCatalog.md` and editable data — fish, locations, equipment, items, bosses, recipes, weather and assets.
- `docs/BalanceSpecification.md` — XP/levels, encounter weights, prices, modifiers, progression and tuning history.
- `docs/TestPlan.md` and `docs/PhaseReports/` — test coverage and executed results.
- `README.md` — setup, running, controls, tests, debug features and export instructions.
- `AGENTS.md` — concise development conventions and phase/review constraints, only if appropriate to the existing repository; merge rather than overwrite prior instructions.

For every gate, report:
1. Phase goal and explicit approval criteria.
2. Completed features and changed files; any departures from approved design.
3. How to launch the game and reproduce the relevant manual tests.
4. Automated test commands, exact pass/fail/skip counts, integration/manual test results and test-environment details.
5. Known defects, missing functionality, performance findings and unverified claims.
6. Decisions requiring owner input, with alternatives and tradeoffs.
7. Updated tracker, documentation and next-phase plan.
8. A clear request for approval to continue. Stop work on later phases until approved.

No phase may be represented as complete if its criteria were not met or if testing is fabricated. If a criterion is untestable in the current environment, report it as unverified and provide exact instructions for the owner to verify locally. Avoid unnecessary refactoring and preserve user files; request approval for destructive or expansive changes.

**Start now:** Perform Phase 0. Inspect the repository and target tooling, produce the planning/architecture deliverables, identify unresolved decisions or incompatible requirements, and present them for my review. Do not proceed to Phase 1 until I explicitly approve the Phase 0 results.
