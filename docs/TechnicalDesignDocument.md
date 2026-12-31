# Technical design proposal • Phase 0

Use standard Godot 4.7 stable, typed GDScript and native Resources. Start with a custom headless assertion runner and built-in ENet for development. This keeps the initial dependency list small. No C#, extension, Steam SDK or external service required. Reassess a test framework if fixture management grows. Pin and record version, license, build steps and offline behavior before admitting any dependency.

## Ownership and flow

```text
Bootstrap → menu → SessionRoot (one lifetime per create/join)
                    ├─ endpoint → local queue OR ENet peer
                    ├─ authority only on solo/host
                    │   ├─ roster, transaction ledger, world clock
                    │   └─ zone registry → Woodland | ocean | other islands
                    │                       └─ actors, holes, events, vessels
                    └─ playing peer only
                        ├─ local profile store and receipt validator
                        └─ active zone view, avatar rig, camera, HUD, audio
```

Bootstrap constructs dependencies and disposes sessions on leave. Share only read-only catalogs and process settings across sessions. Use scene-local signals for views, explicit references for services and no mutable global gameplay state. A future headless authority omits the playing branch. The host plays through the same command interface as guests. An offline queue requires no socket, identity provider or Steam initialization.

```text
Input context → intent → sender/state checks → authority rules → staged delta
                                                      ↓
                               session ledger + updated authoritative state
                                  ├→ private receipt → local validation
                                  │                    → durable save → ACK
                                  └→ scoped world events → views and effects
```

**Scenes and controls.** CharacterBody3D owns movement, with separate camera pivot, collision arm, animation driver, equipment sockets and interaction probe. Predict local movement, correct against host snapshots and interpolate other actors. Validate speed, dodge windows, collisions, position and reach on authority. Camera-relative WASD and directional dive use facing as fallback. Bind actions through InputMap. Route each press once in priority order, modal/chat, fishing or aim, focused interaction, exploration. Consume closing clicks until release. Show the current action. E can interact when idle, left click casts with a valid fishing preview or activates the displayed interaction. Keep UI/remapping separate from commands.

**World.** A zone key combines session, location ID and instance ID. Keep occupied zones alive independently of host view, with separate physics spaces for overlapping coordinates. Clients receive their current zone and authorized private state. Retain lightweight timers and state when unloading empty scenes. For travel validate each passenger's consent, level and destination, reserve spawn and fee, prepare destination, then commit membership, boat, safe checkpoint and charge together. Roll back on load failure. Deny a crossing with an ineligible passenger and offer safe disembarkation. Recover at an unlocked port on invalid resume. Recheck access for invites, respawn and reconnect.

## Protocol and identity

1. Exchange protocol, catalog revision and supported profile projection version before spawn. Reject mismatches with an actionable reason, full sessions, duplicate active characters and invalid fields. Migrate saves locally first. Send only the relevant validated character projection. Keep device settings and unrelated saves private.
2. Use a persistent local character UUID, fresh session UUID, authority-issued participant ID and connection generation. Map sender peer to participant on the host. Reconnect via a short-lived opaque session credential, rotate it and invalidate prior connections. A display name or supplied character ID alone grants no resume rights. Optional Steam identity later verifies lobby membership separately.
3. Commands carry session, generation, per-stream sequence, request ID, expected revision, action and bounded primitive payload. Check actual sender, role, rate, length, finite ranges, references and legal transitions. Reject stale or gapped mutations and resync from last acknowledged revision. Return the recorded result for identical retries. Reject conflicting ID reuse. Never deserialize peer objects, file paths or executable content.
4. Use reliable ordered mutations, join, travel and receipts. Separate chat from transactions. Use sequenced disposable movement snapshots with periodic correction. Late joins get a zone snapshot with event cursor, then newer events. Host computes timing, hits, fish, XP, currency, weather and hazards. Send inputs for capture validation, never a client success flag. Test latency tolerance before fixing windows.
5. Route chat by current hole/island membership with size/rate limits, mute, block and host kick. Avoid persistent chat logs by default. On leave detach emotes, cancel unresolved casts, release capacity, preserve committed costs, settle purchases by receipt and retain valid boss contributions once per participant. Rejoin the live session before importing another projection. Host exit stops intake, drains receipts if possible and returns peers to menu. No migration.

## Data and persistence contracts

| Record | Minimum fields and constraints |
|---|---|
| Catalog | Version, namespaced stable IDs, localization keys, typed references. Immutable after validation. Godot runtime object IDs never enter saves. |
| FishDefinition | ID, category, mastery flag, description, icon/model, habitats, methods, bait preference, rarity, conditions, measurement ranges, difficulty, stock/price rule, three XP awards, discovery cue |
| Hole / table row | Location, zone, water tags, accessible volume, methods, stock scope, species ID, weight and conditions. Resolve intersections before drawing. |
| Encounter / catch | Attempt ID, actor, style, target IDs, locked modifiers, period, timing, cost state, outcome. Unique fish instance ID, species, length in mm and weight in g. |
| Item / recipe / merchant | ID, kind, stack limit, equip slot, stat effects, permissions, ingredients, outputs, prerequisites, station, fixed integer prices and allowed vendor |
| Event / boss / vessel | Scope, schedule and modifiers. Boss threshold, duration, tools, loot policy. Boat ID, owner, handling, hull damage and berth. |
| Character | Schema, catalog, UUID, revision, appearance, bag, equipment, currency, XP by player/style/species, skills, unlocks, records, stock, last safe port, boats, home/layout, approved quest flags and receipt cursors |
| Local settings / world | Separate versioned settings for bindings, camera, accessibility and preferences. Session holds seed, time, weather, instances, membership, transient entities and ledger. Persist solo world checkpoint separately. |

**Commit protocol.** Serialize mutations per character. Check expected revision, compute all effects on a copy, validate invariants and publish a single revision with transaction ID. Key awards by encounter and beneficiary. Keep pending receipts until acknowledged. Apply only whitelisted deltas consistent with the local catalog, prior revision, active session and permitted action. Validate ranges and resulting state again. Never accept a remote save replacement. Write the new revision and deduplication cursor together before acknowledging. Repeat ACK on redelivery, reject old revisions and suspend new mutations on save failure. Reconcile a lost ACK against the durable cursor. Discovery visuals follow commit and are skippable.

**Disk boundary.** Use bounded, versioned JSON with explicit integer validation and string IDs under `user://profiles/<local-id>/`. Write a sibling temporary file, flush, close and read back, keep the previous valid backup, then replace atomically using a platform-tested operation. Verify Windows replacement semantics before promising crash safety. If unavailable use two alternating validated generations and load the newest complete one. Migrate stepwise on a copy. Recover from backup on malformed data, preserve unknown newer versions and never silently reset. Save on transactions, safe checkpoints and clean exit. Keep one local writer per profile.

**Failure limit.** A live authority can resend unacknowledged receipts. After abrupt host loss retain only locally durable results. An in-flight award may be lost. No cross-host consensus, trusted clock or protection against edited profiles or dishonest hosts is assumed. An offline-friendly profile trades competitive integrity for portability. Test host loss on both sides of each write.

## Proposed tree and dependency direction

```text
project.godot                         Phase 1 onward
scenes/
  bootstrap/ player/ world/ fishing/ boats/ npcs/ bosses/ ui/
scripts/
  core/         session contracts, IDs, commands, results
  data/         typed Resources, catalogs, validators
  gameplay/     fishing, progression, inventory, NPC transactions
  simulation/   zones, clock, stock, weather, events
  network/      authority gateway, transports, replication
  persistence/  local projections, migrations, recovery
data/
  fish/ items/ recipes/ locations/ bosses/ balance/ events/ vessels/
assets/
  placeholder/ art/ audio/
tests/
  unit/ integration/ multiplayer/ fixtures/
tools/                               debug-only scenarios and validation
docs/PhaseReports/                   review evidence
```

Core and data have no UI or transport dependency. Gameplay and simulation consume contracts and injected clock, RNG and policies. Session orchestration calls them through commands. Network, persistence and presentation adapt those contracts. Add folders only when used. See [rules](BalanceSpecification.md), [content](ContentCatalog.md) and [validation](TestPlan.md).

## Phase 2 implementation boundary

The menu loads [lab.tscn](../scenes/fishing/lab.tscn) as an isolated local scene. The scene owns presentation, camera, fixture props, audio and input. [TrialDisplay](../scenes/fishing/display.gd) renders the model and maps viewport coordinates into a normalized target space. [FishingTrial](../scripts/gameplay/fishing/trial.gd) is a UI-independent simulated authority. It accepts a validated fixture configuration, elapsed time and attempt-scoped controls. It owns target acquisition, RNG, timing, bait, hit tests, termination and records. A new attempt increments a lab-local ID. Once idle, late commands cannot resolve the old attempt again.

Log export is explicitly local. Rows include attempt number, method, seed, water, tool, bait cost, selected IDs, modifiers, outcome, count, fiber, active seconds, hook delay, presses, missed inputs and marker adjustments. A hook delay of −1 indicates no manual hook. These IDs expire with the scene. Future persistent rewards require session-scoped IDs, host validation and durable receipts as described above. No profile writes or networking occur inside the lab.

## Phase 3 implementation boundary

**Ownership.** The original lab stays isolated. The main scene instantiates the same fishing presentation on the existing pier with a [FishingChannel](../scripts/network/fishing_channel.gd) connected to GameSession. The near section accepts pond methods and the far section accepts coast methods. In this view the camera shows a private presentation avatar and the local session actors are hidden. The authority continues to simulate every participant. Exiting restores the walking camera. Other participants keep their own views. No world pause is needed for first catches.

**Profile schema 2.** The existing UUID, file revision, display name, controls and camera settings remain. Each schema 1 profile receives a fresh gameplay record and a journal binding, preserving conflicting existing keys. The next successful save writes schema 2 to the alternate generation. Invalid generations fall back to the last valid one. Future schema versions prevent writes. Profiles are limited to 64 KiB. The gameplay revision is independent of settings and disk revision.

The gameplay record includes the player XP, four style totals, per-species counts, independent length and weight maxima and familiarity XP. It also contains fish instances, skills, permanent kit selection, last method, bait and fiber counts, stock by location/species and the latest UTC day. Bag capacity, spendable points, levels and island eligibility are derived. Each fish ID combines the owner UUID, deployment revision and index. A net can reserve the last few fish without exceeding personal stock.

**Session protocol 2/woodland-2/2.** The join message includes a bounded, validated gameplay projection. A host can see the bag and progress. It never receives local bindings or a file path. Each host-side participant has a separate copy. The solo queue and direct ENet connection use the same command and resolution handlers.

```text
Intent with session and expected gameplay revision
  → Host checks identity, position, method, capacity, stock and bait
  → Accepted deployment returns seed, water and period
  → Owner recomputes cost and saves before playing
  → Local simulation consumes input at 60 fixed steps per second
  → Host independently simulates ordered batches of up to four steps
  → Owner checks result against local simulation and revision
  → One saved revision includes fish, materials, stock, XP and records
  → Local discovery, level or record feedback
```

Skills, kit selection and voluntary release also require matching intent and revision. Fish input messages contain only the held state, normalized marker and optional press coordinates. The host binds requests to the actual peer, checks offsets, bounds simulation lead to 12 steps, locks movement during fishing and discards expired attempts. Private terminal results must match ticks, outcome, fish IDs by species and material flag. The owner calculates measurements and progression from the local catalog and seed. Stale or repeated messages cannot award a second result to a completed cast.

**Recovery limits.** The prototype uses reliable ordered transport, local verification and durable revisions. It has no persistent host-side receipt queue. A disconnect ends the attempt and preserves the last local save. An unsaved reward can be lost. The current revision protects a single profile writer. Simultaneous writers, restored backups, edited profiles, clock manipulation and dishonest peers are outside the guarantee. No central account or server-side profile is required.

## Phase 4 • exchange and equipment

Profile schema 3 adds a shop record with coins, reed and chum stacks, permanent ownership, equipped rod, reel and cap, patch deadlines and the most recent cast’s bait modifier. Schema 2 keeps its prior gameplay data and unlocks the selected rod if a rod was active. Schema 1 receives fresh gameplay defaults. Peers require version 3/woodland-3/3. Only the visible cap flag is added to world snapshots.

The common merchant UI reads the catalog and submits an operation, key and expected revision. The host checks sender, session, location, posture and cast state. Tackle.exchange stages changes on a deep copy and validates the final inventory, including slots released by consumed ingredients. Fish operations take a unique instance ID. The host updates its in-memory projection and replies with the operation and timestamp. The owner reproduces the result and commits one local revision. Prices, results and recipient IDs cannot be set by requests. Equipment changes require ownership. No transfer operation exists.

Host UTC determines patch availability. Clocks more than five minutes apart can end a session on exchange confirmation. Local profile edits and clock manipulation remain possible. A failed local commit ends the session and reloads from the last valid disk generation on rejoin. This is a cooperative save model with no shared ledger.

### Same-PC joins

Joining a loopback address or an address assigned to this machine uses the persistent test_guest profile. The game restores the primary profile and input bindings on exit. Explicit debug guest launches keep their own slot. The Join screen previews the selected name and save type. Admission still rejects duplicate character IDs. Client saves occur after welcome to avoid a failed join invalidating another writer’s revision.
