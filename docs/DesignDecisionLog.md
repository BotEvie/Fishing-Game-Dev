# Decision register • Phase 3 review

[Confirmed baseline](GameDesignDocument.md) and [prompt §2.4](FishingRPG_DevelopmentPrompt.md) take precedence. The owner approved Phase 0 planning on 2026-12-30, including decisions 01–06 as a working baseline. Phase 1 implementation was explicitly authorized. Approval of a prototype permits evaluation only. Record owner choice, date, affected data and test evidence here at each gate.

## Phase 0 decisions

| ID | Recommendation | Alternative and consequence |
|---|---|---|
| 01 | Pin 4.7 stable standard, typed GDScript, Forward+ trial, native Resources and minimal test runner | Compare Mobile renderer if water and shadows exceed budget. A framework adds a dependency but may improve reporting. |
| 02 | Local queue and host authority, ENet for development, optional Steam adapter later. Strict version matching. End on host loss. | A compatibility window needs translation tests. Host migration adds state transfer and recovery complexity. |
| 03 | One portable local profile, single active writer, validated deltas, durable receipt cursor. Accept friendly peer trust and loss of uncommitted work. | Separate offline and hosted characters reduce crossover but split progress. A central service needs separate approval. |
| 04 | Simulated stock clock first, trial per-hole species limits, independent 30-minute world day and solo-only pause | Global species limits discourage hole hopping but reduce travel incentives. Game-day resets are easier to see and easier to accelerate. |
| 05 | Keep phases 1–10 in order. Review 12 Woodland fish, two styles and one monster before expanding. | Ten fish lower authoring cost. Fifteen improve variety but increase balance work. |
| 06 | Use the [provisional PC and test budget](TestPlan.md), keyboard/mouse first and localization keys from day one | A lower graphics floor may require earlier renderer changes. Confirm available test hardware and release languages later. |

## Decisions deliberately left open

| Review by | Proposed experiment and tradeoff |
|---|---|
| 1 | Shared placeholder rig and swappable features vs multiple body rigs. Confirm input priorities, appearance scope and reconnect grace period. |
| 2 | Compare net group steering vs individual float selection. |
| 2–3 | Debit bait at deployment vs hook. Reserve maximum capacity vs explicit keep/release. Decide release XP, stock and records before enabling release. |
| 3 | Compare daily UTC and simulated resets, per-hole and global scope. Tune caps, XP thresholds, unlocks, skills and modifier bounds. Compare independent records vs one trophy fish and correlated measurements vs simple ranges. |
| 3–4 | Unique fish and stackable supplies vs broader stacking. Flat prices vs fixed size bands. Portable crafting vs stations. Review upgrade tiers, markups and starter recovery. |
| 5 | Confirm day length, rain bonuses, skippable local first catches, chat limits and boss interpolation, reward-only caps and fractional rolls vs saved remainder. Review solo viability. |
| 6 | Simple boat handling vs buoyancy simulation. Start with one hull and consenting passengers. Compare nearest unlocked port vs last departure, repair fees and free recovery work. Require repair even when broke. |
| 7 | Tune hazards, event stacking and cooperative tools. Defer stacked skits while carrying. Require immediate opt-out and safe release. |
| 8 | Compare island table overlap and unique unlock paths before replacements. Review raft, trawler, net areas, authored canyon spear access and deep-sea base separately. No general scuba. |
| 8–9 | Confirm real/fantasy mix, mastery list and monster eligibility. Decide toolset acquisition, home permissions, decorations and optional story. |
| 10 | Confirm platform SDK, controller mapping, languages, accessibility, hardware and release scope with measured evidence. |
| Deferred | Cooking effects, ferry activities, donation boxes, prestige, Arctic/Caribbean additions, dedicated runtime, LAN discovery and host migration each require a later decision. |

Phase 1 uses the provisional title Pinewater, Cedar Landing test map, one raccoon rig, remappable movement/actions and a direct UDP session. A disconnected peer rejoins as a fresh participant. Live session resume is deferred. Committed local progression now survives a fresh join. See the [review report](PhaseReports/Phase1.md). The owner authorized Phase 2 after requesting another 10% size reduction. The actor now uses 0.81 of original size. [Phase 2](PhaseReports/Phase2.md) leaves net controls and bait policy open for review. The owner confirmed Windows 11 project and executable compatibility, accepted the requested Phase 2 revisions and authorized Phase 3.

## Phase 2 owner revisions

- Retain all three bobber techniques. The lab continues to present equivalent gear for direct comparison. The future crafting system should let players choose the technique through equipment they make. Recipes and costs remain open.
- Relaxed fishing now targets 15 seconds from cast to landing. This replaces the original 34-second reel plus casting and waiting time.
- Fly fishing keeps the moving target after the hook. Hold the left mouse button to move the indicator left and release to move right throughout both stages.
- The current spear trial remains a simplified placeholder. For production, hold the right mouse button with the spear equipped to focus. Zoom over the character’s shoulder and allow free look while waiting for fish shadows to appear. Keep aimed throws and the authored shore or shallow-water setting. No camera or focus changes are required for this lab.

## Phase 3 defaults awaiting review

- The walking session keeps catches. The separate lab remains reversible practice. Two parts of one test pier represent the two waters.
- Use one bait at accepted deployment. Reject casts that lack capacity for the largest available result. Allow deliberate release after landing. Keep XP, personal stock usage and records.
- Give each character a separate daily UTC allowance per hole and species. Pin the day at deployment. Retain the highest period seen on clock rollback. This assumes a cooperative local profile and clock.
- Use independent length and weight records. Track all five fixture species for completion. Keep gear outside catch slots. Two bait types and fiber stack by type.
- Use a seven-level player curve, two ranks in each of three skills, four-level style and species curves, and a reversible tuned kit at level 3. See [balance](BalanceSpecification.md). These are trial values.
- Use session-scoped host simulation and an owner-side save revision. A disconnect cancels the active attempt and keeps costs already saved. No cross-session delivery queue or automatic resume.


## Phase 4 • 2026-12-31

- Owner confirmed Phase 3 Windows testing, requested a faster roll and authorized commerce. Retain the three alternatives through equipment crafting. Keep practice unrestricted.
- Provisional choices include a free A rod, immediate access to crafting B and C, automatic equipment selection, chum priority and one fixed offer per species. This lets a fresh character choose a preferred rod without grinding for coins.
- Keep the last selected rod on migration. Earlier saves only record one method. Granting both alternatives to every existing player would skip their crafting tutorial.
- Keep gatherable timers personal so a guest cannot deplete another player’s supply. Host time controls eligibility. Review these defaults with [Phase 4](PhaseReports/Phase4.md) before the Woodland slice.
