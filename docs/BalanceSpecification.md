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
