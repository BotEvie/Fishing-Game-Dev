# Phase 3 • Persistent fishing and progression

**2026-12-30 · Owner confirmed Windows testing and authorized Phase 4.** The owner confirmed the revised Phase 2 project and executable on Windows 11 and authorized Phase 3.

[Launch and control guide](../../README.md) · [Balance defaults](../BalanceSpecification.md) · [Technical details](../TechnicalDesignDocument.md) · [Decision log](../DesignDecisionLog.md) · [Roadmap](../DevelopmentRoadmap.md)

![Four fish, two discoveries and a level-up at Saltwind Cove](CoveCatch.png)

## What to review

1. Launch the local Windows debug build at `build/Pinewater.exe` or run project.godot with Godot 4.7. Back up an old profile before upgrading if you need to run Phase 2 again. Choose **Play solo** for saved catches. **Fishing lab** is still isolated practice.
2. Walk onto the pier. Use **E** or click at Cedar Pond. Try A, B, 15-second C and fly. Try a cancellation and check the bait count. Leave the station and continue to Saltwind Cove for net and spear. The spear prototype still uses direct aim. The future focus camera remains deferred.
3. Land a new species. Check the measurement, XP and discovery notice. Click to dismiss or let it fade. Press **Q** between casts. Compare Fish bag to Field guide, then inspect skill points and style proficiency. Learn Extra pockets and check the capacity. Equip the tuned kit at level 3. Review eligibility in Skills. This build has no travel.
4. Fill the bag and attempt another cast. Expect a clear space requirement before any debit. Confirm a release and check that stock, discovery and XP remain unchanged. Leave and relaunch. Verify retained gear, inventory, counters, XP and records.
5. Repeat with the two-process instructions in the README. Use separate profiles and the same build. Check that each player can catch at the same spot independently. Disconnect during deployment, then rejoin and verify that a saved cost stays spent and an unfinished attempt awards nothing.

![Field guide with stock and records](FieldGuide.png)

[Bag view](FishBag.png) · [Skills and eligibility](Skills.png)

## Gate evidence

| Requirement | Evidence |
|---|---|
| Fish, selection and stock | Five editable species with measurement ranges. Eligible targets lock at acquisition. Per-character, per-water, per-species counters survive reload. Tests cover rollback, rollover, depleted rows, final net batch and familiarity after selection. |
| Progression | All six methods run through the pier. Individual fish award player, actual style and species XP. Net awards familiarity XP without a familiarity advantage. Tests cover all caps, skill affordability, gear modifiers and island eligibility based only on player level. |
| Capacity and collection | Slot checks precede deployment. Unique instances, release confirmation, retained records, first catches and personal bests appear in a private journal and local notices. Tests verify multi-fish settlement, materials and duplicate protection. |
| Persistence and sessions | Schema migration, write rollback, invalid data recovery, stale revisions and rejoining with a loaded profile tested. Two real local processes exercised independent settlements, stale input replay and abandonment during a cast. |

## Test results

Godot 4.7.stable.official.5b4e0cb0f on Ubuntu 26.04.1 x86-64, Python 3.14.4. Run from the repository root after `godot --headless --path . --import`. The loopback suite requires UDP socket access.

| Command | Passed | Failed | Skipped |
|---|---:|---:|---:|
| `godot --headless --fixed-fps 60 -s tests/run.gd` | 29 | 0 | 0 |
| `godot --headless --fixed-fps 60 -s tests/fishing.gd` | 57 | 0 | 0 |
| `godot --headless --fixed-fps 60 -s tests/lab_ui.gd` | 22 | 0 | 0 |
| `godot --headless --fixed-fps 60 -s tests/progression.gd` | 33 | 0 | 0 |
| `godot --headless --fixed-fps 60 -s tests/pier.gd` | 21 | 0 | 0 |
| `python3 tests/loopback.py` | 8 | 0 | 0 |
| **Total** | **170** | **0** | **0** |

A migration check caught an existing Q binding being overwritten because JSON numeric values were compared as different types. Migration now chooses an unused alternative. Corrected test fixtures that entered fly instead of rod and compared raw integer versus JSON floating-point types. All final checks passed.

Clean import and launch succeeded from a separate source copy. Exported the Windows x64 executable with embedded data, verified the balance JSON and game scripts in the export log and started the exported resource pack on Linux. Reviewed the pier, discovery notice and all four journal tabs in Forward+ via Vulkan and Mesa llvmpipe. This is software rendering. No supported-hardware benchmark, Windows runtime check of Phase 3, human multiplayer session, WAN, 8/16-player load, abrupt power loss or Steam test was performed.

## Changes and limits

- Added data/balance/progression.json, scripts/gameplay/progression.gd, scripts/network/fishing_channel.gd, scenes/ui/journal.gd and associated Godot UIDs. Extended the fish catalog, fishing rules, bootstrap, session, transport, profile store, HUD and fishing scene.
- Added tests/progression.gd, tests/pier.gd and tests/fishing_peer.gd. Updated the baseline and loopback runners. Refreshed README, design decisions, phase status, tracker, test plan, content, balance and architecture.
- Provisional choices include the two pier zones, UTC daily reset, 12–20 slots, one bait at accepted deployment, seven player levels, a reversible level-three gear upgrade and post-catch release with retained credit. Both net controls remain available.
- Hosted casts use local presentation and independent host simulation. Committed local results survive disconnects. There is no automatic restoration of in-flight casts. Direct sessions assume trusted peers. Bait is finite until Phase 4 commerce. Spear and net need no bait. The five-species completion measure covers only this fixture catalog.
- The two waters are placeholder fishing zones. Final island art, traveling, selling, crafting and equipment-based mode selection remain later work.

**Gate request** Review the saved loop, progression pace, stock reset, capacity and bait policy. Approve Phase 3 or request revisions. Explicit Phase 4 authorization is required before NPC commerce, gathering and crafting begin.
