# Balance and transaction policies

Phase 2, revision 2. [Scripted baseline](PhaseReports/Phase2.md) recorded. Human tuning pending. All numbers marked proposed are fixtures pending review. Keep named, versioned policy Resources and pure functions with injected clocks and seeded random streams. Log policy revision, seed, inputs and outcomes in development builds.

## Attempts and stock

1. Idle → eligible → cast/deploy → wait/acquire → bite/hook → capture → success, failure or cancel → cleanup. Validate location, water, method, gear, input context, bait and capacity at entry and before irreversible changes. Proposed bait policy debits once on accepted deployment keyed by attempt. Rejected requests cost nothing. No refund after deployment. Cancel on disconnect before settlement. Release holds on all exits.
2. At bite or equivalent acquisition, filter table rows by species, method, habitat, time, event, bait and available personal stock. Draw from positive finite weights normalized after modifiers. An empty table disables deployment if known, otherwise end with a clear no-target result. A unique encounter reserves species, measurements and difficulty before familiarity applies. Replays reuse the reservation. Batch net targets are reserved individually before resolution.
3. Proposed stock key is character × hole × species × period. Start with a simulated clock. For portable production counters consider UTC days from the local profile clock with monotonic period watermark, pinned for a session and advanced by elapsed time. Never roll back on clock reversal. Clock edits and cross-host fairness remain limitations. Compare species-wide caps and game-day resets before Phase 3. Proposed world day lasts 30 real minutes, pauses only on explicit solo pause, runs continuously while hosted. Keep stock time independent.
4. Available = max(0, effective cap − catches − reservations). Proposed event bonuses add bounded increments to base, evaluated on reservation. Honor outstanding reservations in their original period through expiry. Retain that period until settled. Ending rain cannot erase catches or reset counts. Depleted rows disappear only for that player. Simulate typical and expert sessions to tune exhaustion.
5. Reserve one slot per unique catch and enough space for maximum batch outputs including materials before casting. Show needed space. No silent overflow. Success converts holds into fish, stock counts, collection, records and all XP in one revision. Failure releases holds without XP. Release-for-credit is undecided and disabled in this proposal.

## Capture, progression and commerce

- Tracking starts at 15% before modifiers and ends at 0% or 100%. For circle trials propose +25 percentage points per hit, a missed revolution on a miss and a six-revolution limit. Relaxed catches take 15 seconds from deployment, including the bite wait and hook response. Fly uses hold-left and release-right in both stages. Compare skilled throughput. Net score controls quantity without familiarity. Spear uses host-validated target, range and timing.
- Per landed fish award configured player, actual style and species XP. Higher tiers grant more style XP. Derive levels from strictly increasing cumulative thresholds. Cap each track separately. Validate total available points at maximum player level covers all skill ranks. Only player level gates islands. Compare threshold−1, threshold and threshold+1.
- Calculate each parameter from base species/style, then additive gear, skills and familiarity where applicable, then bounded event multipliers, then clamp to authored limits. Keep zones reachable, speeds finite, gain positive and starting progress strictly between endpoints. Never exclude a rod by tier alone. Measure starter feasibility. Proposed records store maximum length and weight independently with first-on-tie.
- Proposed currency uses nonnegative whole coins. One slot per fish or tool, stack identical consumables and materials up to item limits. Use fixed species sale prices initially. Standard crafted purchase price = rounded-up component purchase total × markup factor, rounding the final product once. Exclude unpriced recipes from automatic pricing. Validate permissions, quantities, prerequisites, currency, output space after removals and arithmetic bounds on a copy. Commit all or nothing. Test resale loops and ensure an empty wallet and no bait still allow gathering and recovery.

## Cooperative encounters

Fixed positive threshold T and deadline. If total valid damage at expiry is below T, everyone receives zero. Continue accepting contributions after reaching T until timeout. Successful participant multiplier = min(D/(2T), 1), activator = min(D/T, 3), with nonnegative individual damage D. No global cap, population scaling or activation bonus. Proposed caps affect rewards only. For each base quantity multiply by the multiplier, grant whole units plus one with probability equal to the fractional remainder using a stored, single seeded roll per encounter, participant and item. Replays cannot reroll. Compare fractional carry if small contributions frequently yield nothing. Approve before Phase 5.

## Phase 2 fixture revision 2

All values below are for comparison. The defaults live in [FishingFixture](../scripts/gameplay/fishing/fixture.gd) and the editable [trial catalog](../data/fishing/trials.tres). Run the deterministic suite after changing either.

| Parameter | Baseline |
|---|---|
| Rod | 0.6 s deploy, seeded 2.4–3.6 s wait, 1.55 s hook window. One worm on accepted deployment. |
| A | 15% start, 29% base width, +22 or −10.5 percentage points/s, 20 s timeout |
| B | Top start, 23% base arc, 1.65 s base lap, +25 points/hit, six laps. A miss consumes the current lap. |
| C | After a valid hook, reel automatically for the remainder of the 15 s cast-to-landing interval unless cancelled. |
| Fly | One dry fly on deployment. Hold/release at 0.38 bar lengths/s. 1.65 s ideal hook, 12 s timeout. After hooking, hold/release at a provisional 0.85 bar lengths/s with unchanged target motion and 1.2× gain. |
| Net | 1.5 s deploy, 8 s drift, 1.35 s lift. Fraction of float-time inside × 4.6 rounded down and capped at four. 35% fiber chance on success. No familiarity. |
| Spear | One throw at an outlined moving target. Wait 1 s after deployment, then 5 s to hit. |
| Modifiers | Equipment and practiced style affect applicable widths, gains or drift. Species familiarity adds 4.5 percentage points to eligible target widths. Assist extends selected windows, slows motion and broadens targets. |

No trial imposes real currency, inventory, stock or XP effects. The generated rates omit menu downtime. Review all numbers before adopting production rules.

## Phase 3 • persistent pier trial

These defaults apply to live sessions. The [progression table](../data/balance/progression.json) and [species table](../data/fishing/trials.tres) are editable. The lab retains Phase 2 settings.

- Player thresholds are 0, 20, 50, 95, 155, 235 and 335 XP. Earn one point per level after level 1. Spend all six to cap Extra pockets (+4 slots/rank), Steady hands (+0.25 s hook window/rank) and Line control (+6% tracking gain/rank).
- Style thresholds are 0, 24, 72 and 150. Species thresholds are 0, 16, 48 and 96. The first style rank above novice activates the practiced modifier. Further ranks widen applicable targets. Each earned rank adds 2.5 points to starting tracking progress, capped at 40%. Familiarity first widens eligible targets by 4.5 points, then by 1.4 points per additional rank. Net capture ignores familiarity. Target width stays within 12–65%.
- Start with 12 bag slots, 30 worms and 30 dry flies. A permanent starter kit supports all six methods in valid water. At player level 3, the tuned kit can be equipped or removed. Island eligibility depends only on level. Woodland, Jungle, Bayou, Tropical and Mediterranean require levels 1, 2, 4, 5 and 7 respectively. Only the test shore exists.
- One length percentile per fish drives a correlated weight using the percentile raised to 2.5. Store integer millimeters and grams. The cast seed fixes the measurements, which are materialized at settlement. Each net landing grants individual awards plus at most one fiber. When fewer than four fish remain, reserve only available targets.
- Daily counts advance on accepted deployment to the later of the host UTC date and the saved period. Changing sessions does not refresh the counters. At the day boundary an active cast finishes against the original period. Clock manipulation remains possible.

## Phase 4 • provisional prices and movement

Use the [editable catalog](../data/commerce/tackle.json). Start with zero coins. Pip pays 8 per bluegill or herring, 12 per perch, 14 per mackerel and 20 per bass. Records and size do not affect price. Every catch pays for at least two standard baits.

| Item | Buy / sell per unit | Other source or effect |
|---|---|---|
| Worm | 2 / 1 | Four per patch |
| Reed | 3 / 1 | Three per patch |
| Fiber | 4 / 2 | Three per flax patch, also found by net |
| Dry fly | 3 / 1 | One fiber + one reed produces three |
| Chum | 3 / 1 | One worm + one reed produces two. One bluegill or herring produces four. |
| Clockwork / Willow | Craft only | Two reeds + one fiber for B, one reed + two fibers for C |
| Brass reel | 24 / — | Level 2, rank one |
| Tide reel | Craft only | Level 3 and Brass owned, three reeds + three fibers, rank two. Keep Brass. |
| Creel extension | 32 / — | Four permanent slots, maximum 24 with both pockets ranks |
| Marigold cap | 16 / — | Cosmetic only |

Dry fly and chum unit prices round up the total component purchase cost times 1.15 divided by yield. Fish cutting is a separate alternative. Chum is used first and multiplies bite delay by 0.70. Mode C retains its 15-second total. Each reel rank adds 0.3 seconds to the base hook window and 0.045 to applicable target width before clamping. These bonuses coexist with the tuned kit. Each personal patch regenerates after 25 real seconds.

The previous roll used 8 units/s. The revised roll starts at 14.5 and tapers toward 9 over 0.32 seconds. Sprint remains 5.8 and cooldown remains 0.95 seconds. Collisions can shorten travel.
