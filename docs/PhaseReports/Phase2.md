# Phase 2 • Fishing lab review

**2026-12-30 · Archived revision 2.** The owner subsequently verified the changes in the Windows 11 project and executable and authorized [Phase 3](Phase3.md). The goal is to compare capture mechanics before committing to permanent rewards.

[Launch instructions](../../README.md) · [Trial catalog](../../data/fishing/trials.tres) · [Balance](../BalanceSpecification.md) · [Next gate](../DevelopmentRoadmap.md)

![Main menu with the Fishing lab button](LabMenu.png)

## What changed

- Reduced character and capsule dimensions by another 10% in scenes/player/angler.gd. The resulting scale is 0.81. Camera distance, map and movement speeds are unchanged. [View the walking scene](Angler81.png).
- Added the Fishing lab entry in scenes/ui/interface.gd and a separate local scene, controller and display under scenes/fishing. The test dock has pond and coast fixtures. The normal walking and hosted scenes remain available.
- Added scripts/gameplay/fishing and data/fishing for an independent simulation and tunable catalog. All three rod alternatives share the same seed, eligibility rules, gear, bait, wait and species selection. A target is reserved when it bites. Fly hooks into tracking, net reserves four candidates and spear validates the throw against the moving target.
- Added tests/fishing.gd and tests/lab_ui.gd. Updated README, tracker, test plan, decision log, balance, catalog, architecture and review evidence. Rebuilt the local Windows x64 debug executable in build/Pinewater.exe.

![Tracking trial](Tracking.png)

## Playtest protocol

1. Open **Fishing lab**. Keep starter equipment, unpracticed style, familiarity off and Assist off. Leave the other options unchanged. Each deployment uses one of 30 worms or dry flies as applicable. Setup can refill them for free.
2. Run three rounds in the order below. Click Cast or press Space. Ignore small nibbles. Click or press Space at **!**. Try mouse and arrow controls on separate tracking casts. For timing, aim for one click per lap. Relaxed mode reels automatically to land 15 seconds after casting.
3. Open **Results** and save the local JSON log before exiting. Rates pool the whole visit. Start a fresh visit to separate settings, or group the saved rows by configuration. Record enjoyment, fatigue, clarity, difficulty and accessibility on a 1–5 scale after each round. Repeat the preferred modes over a longer session to check repetition.
4. Repeat seed 42 with one modifier at a time. Compare target width, motion, success and time. Try Assist with sound muted. Compare equipment, practice and familiarity independently.
5. Try fly by holding and releasing to maintain position, then keep holding left click to move left and releasing to move right when the zone starts moving. Mouse position and arrow keys only steer mode A. Net first without pulling, then with single-float clicks and finally with the group option. Compare fish counts with familiarity on and off. Try spear on coast and pond with a hit, deliberate miss and timeout.
6. Cancel a cast, let a bite expire and start a new trial. Check one cost per accepted deployment, no duplicate result, clean controls and no permanent profile reward.

| Seed | Rod species | Order |
|---|---|---|
| 42 | Yellow perch | A → B → C |
| 73 | Bluegill | B → C → A |
| 5 | Largemouth bass | C → A → B |

![Net trial](Net.png)

## Scripted comparison

These are simulation measurements with 60 fixed steps/s and precise scripted inputs. Each row covers three seeds. Time includes deployment, acquisition and capture or retrieval. It excludes menu time. Fish/hour is an extrapolation. It cannot establish player enjoyment or actual sustained human throughput.

| Mode | Successful attempts | Mean seconds | Fish/hour | What to evaluate |
|---|---:|---:|---:|---|
| A · Tracking | 3/3 | 7.73 | 465.5 | Continuous steering and fatigue |
| B · Timing | 3/3 | 9.27 | 388.3 | Rhythm, missed laps and repeat clicks |
| C · Relaxed | 3/3 | 15.00 | 240.0 | Low input versus waiting |
| Fly | 3/3 | 5.50 | 654.5 | Transition between hold and steering |
| Net | 3/3 | 10.88 | 1323.1 | Four fish per ideal cast and float workload |
| Spear | 3/3 | 2.07 | 1741.9 | Readability and generous target access |

Rod scripts react to a bite after 0.25 s. Fly control updated every 12 simulation ticks averaged 7.46 s with 3/3 successes. Every 36 ticks averaged 19.17 s with 1/3 successes. These represent different control frequencies only. Net and spear have unusually high ideal rates with immediate repeat deployments. No economy was tuned using these values. No bobber winner has been selected.

## Verification and limits

Godot 4.7.stable.official.5b4e0cb0f on Ubuntu 26.04.1 x86-64 with Python 3.14.4. Run from the repository root after importing with Godot 4.7.

| Command | Pass | Fail | Skip |
|---|---:|---:|---:|
| `godot --headless --fixed-fps 60 -s tests/run.gd` | 29 | 0 | 0 |
| `godot --headless --fixed-fps 60 -s tests/fishing.gd` | 57 | 0 | 0 |
| `godot --headless --fixed-fps 60 -s tests/lab_ui.gd` | 22 | 0 | 0 |
| `python3 tests/loopback.py` | 4 | 0 | 0 |
| **Total** | **112** | **0** | **0** |

- Simulation checks include rejected water/gear/bait, alternate cost timing, stale input, reservation, both tracking thresholds, circle laps, passive delay, both fly stages, net count and familiarity exclusion, materials, spear hit/miss/timeout, modifiers and cleanup.
- Viewport event tests exercise menu navigation, clicks, steering, Space, Esc, cancellations, spear hit, modal isolation and JSON round trip. Loopback tests cover the existing multiplayer foundation. Fishing runs only in the local laboratory.
- Inspected Forward+ Vulkan screenshots on Mesa llvmpipe with a virtual display. The first UI test used physical coordinates in a scaled headless window. It now injects viewport coordinates. Seed 5 replaced 119 to cover all three pond species. The table shows the final run.
- Verified import, export and inclusion of the lab and fixture in the Windows package. The owner previously confirmed the Phase 1 project on Windows 11. Windows execution of this revision, audio playback, physical hardware performance and human feel remain unverified.
- Lab bait, attempts, target records and catches reset on exit. Saved trial logs remain local. No stock, capacity, XP, permanent item awards or cross-session fishing exist yet. Spear uses immediate point-and-click with a visual throw. Charge is deferred. The two waters share a graybox scene.

## Owner decisions

A, B and C are retained. Future crafted equipment will determine the mode. The owner accepted the simplified spear trial for now. The [decision log](../DesignDecisionLog.md) records the intended shoulder camera and right-button focus. Compare individual net pulls against group pulls. Review whether accepted deployment should consume bait even when cancelled, or whether to charge at the bite. Before permanent catches, decide whether to require capacity before casting or allow an explicit release when full.

Approval of the lab and explicit authorization for Phase 3 are required to start persistent inventory, personal stock, collection and RPG progression.
