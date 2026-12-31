# Acceptance and test strategy

See [Phase 0 diagnostics](PhaseReports/Phase0.md), [Phase 1 results](PhaseReports/Phase1.md), [Phase 2 evidence](PhaseReports/Phase2.md) [Phase 3 results](PhaseReports/Phase3.md) and [Phase 4 results](PhaseReports/Phase4.md). Run from the repository root with Godot 4.7 on PATH. The Phase 1 suite uses a fixed fixture seed in Landing and fixed simulation steps. The two-process test uses real elapsed time.

```sh
godot --headless --path . --import
godot --headless --path . --fixed-fps 60 --script res://tests/run.gd
godot --headless --path . --fixed-fps 60 --script res://tests/fishing.gd
godot --headless --path . --fixed-fps 60 --script res://tests/lab_ui.gd
godot --headless --path . --fixed-fps 60 --script res://tests/progression.gd
godot --headless --path . --fixed-fps 60 --script res://tests/pier.gd
godot --headless --path . --fixed-fps 60 --script res://tests/economy.gd
python3 tests/loopback.py
```

Use a minimal SceneTree runner with nonzero failure status, per-case identifiers, seed, pass/fail/skip counts and isolated temporary profiles. Inject a fake clock, deterministic streams, simulated packet delay/drop and failing storage. Reproduce any failure from seed and recorded inputs. Pair pure rule tests with actual scene and separate process checks.

| Gate | Automated checks | Manual evidence required |
|---|---|---|
| 1 | Schema round trip, invalid/future data, backup recovery, sender mismatch, rate, stale sequence, duplicate identity, join/version errors, despawn | Disable network and Steam, start solo, walk/sprint/dodge/sit/orbit. Restore loopback, host and join from a second process with separate profile. Check mutual visibility, UI click suppression and clean leave. |
| 2 | Same fish, gear and seed for each mode. Tracking 15/0/100, bite lock, cancel, bad habitat, net ignores familiarity, spear misses | Rotate mode order. Record attempts, time, success, catches/hour, fatigue, clarity, skill and progression effects. Check relaxed is slowest, skilled fly faster, and audio-off cues readable. |
| 3 | Replay after crash before/after write and ACK, full bag, XP caps, all skills attainable, record ties, independent counters, clock rollback, period rollover, migration | Two players at one hole, exhaust one stock, reconnect and compare persisted collection, XP and level unlocks. Skip discovery without losing catch. |
| 4 | Insufficient funds, overflow, forbidden purchases, recipe rollback, repeated sale, no transfers | Catch through upgrade, compare before/after, recover with empty wallet and no bait. |
| 5 | Boss total below/at/above T, D at 0/T/2T/3T, timeout, late join, lost ACK, rain expiry, chat routing | Fresh solo and two-person full loop. Observe nonblocking discoveries, local vs island bubbles, moderation, emotes, monster success/escape. Log fun, goals, fatigue and pacing. Run 8/16 load. |
| 6 | Travel rollback, locked passenger, ferry without boat, reconnect at sea, damaged boat and zero funds | Split host and guests across land and sea, pilot, fish, collide, repair, recover from whirlpool. |
| 7 | Constant T at 1/8/16, invalid damage, independent loot, tremor boundaries, doubled bounded storm chance, weather overlap | Verify warnings, dragon exchange, consent withdrawal, safe release and no player damage. |
| 8–9 | Catalog references, reachability, net batch replay, spear eligibility, completion and home permissions | Visit each island offline and hosted, complete all goals from existing profile, check guest isolation. |
| 10 | Release excludes debug commands, compatibility, full lobby and 17th rejection, malformed data, long sessions | Windows release offline and Steam lobbies/invites, controller, remapping, accessibility, licenses, backup restore and end-to-end regression. |

## Performance proposal

Reference PC for approval is Windows 11 x64, Ryzen 5 3600, GTX 1650 4 GB, 16 GB RAM and SSD. Target 1080p at 60 FPS (16.67 ms/frame), proposed p95 frame time ≤16.67 ms, host simulation ≤5 ms per tick at a trial 30 Hz, process memory ≤4 GiB. No measurement yet.

Use a fixed camera route and seed, warm up one minute and capture three five-minute runs per population of 1, 2, 8 and 16 including host. Cluster at one hole then distribute across available zones from Phase 6. For one player traverse sequentially. Record build, driver, settings, CPU/GPU frame times, p50/p95/p99, memory, per-peer bandwidth, RTT, dropped updates, errors and duplicated or missing commits. Compare loopback with latency/loss trials. Distinguish bots, same-machine clients and independent rendered PCs. Simulations cannot establish real client frame rate.

Development-only tools should expose approved test teleports, fish fixtures, stock, seed, weather, time, levels, inventory and bots. At every gate report commands, exact counts, environment, manual observations, omissions and remaining risks.

## Phase 4 regression coverage

Run the commands above. The motor fixture compares real travel against sprint over the same physics ticks. Economy tests use fixed time and exercise price calculation, level and ownership gates, inventory boundaries, exact fish conversion, cooldowns, boosts and migration. The pier suite drives a new character from spear fishing through a confirmed sale, purchase, harvest, crafting, a relaxed catch and reload. Its separate all-method fixture starts with both alternate rods and 10 XP so even four minimum XP fish reach the level 3 kit. The first loopback scenario opens two game windows against the same temporary save folder and exercises local join, leave and rejoin. The last scenario replays simultaneous purchases on independent profiles. Follow the [Windows walkthrough](PhaseReports/Phase4.md) to evaluate the feel of the burst, recipe costs and UI.
