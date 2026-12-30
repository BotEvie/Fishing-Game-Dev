# Phase 1 • Playable foundation review

**2026-12-30 · Archived checkpoint.** The owner subsequently authorized [Phase 2](Phase2.md). The following evidence describes Phase 1.

![Pinewater menu](MainMenu.png)

## Acceptance evidence

| Gate | Delivered and checked |
|---|---|
| Start without network or Steam | Solo command queue creates no ENet peer. Headless test ran with restricted sockets. No Steam dependency. |
| Playable movement and camera | Camera-relative walk and sprint, directional or facing dodge, sit/stand, mouse orbit, collision arm, zoom, invert and sensitivity. Remappable keyboard controls and contextual sign. |
| Host and independent guest | Real Godot processes on loopback with separate identities. Both observed remote motion, name and sit state, received their own sign response and handled departure. |
| Basic validation | Host binds peer to participant and checks version, identity, rate, session, sequence, movement ranges, interaction distance and action state. Clients consume bounded JSON snapshots. |
| Persistence and recovery | Schema 1 saves UUID, name, camera settings and keys in two local generations. Tests cover stale revisions, malformed input, interrupted writes, backup recovery and future versions. |

[Launch and test steps](../../README.md) cover the Windows debug executable, source workflow, two instances and export. For manual review, start solo, read the sign with both inputs, walk and sprint down the pier, try a stationary and directional roll, sit, orbit and zoom. Check that Esc suppresses world actions and changes to bindings survive restart. Follow the two-player steps in the README. Check labels, motion, sitting, private prompts and both departure orders.

![Cedar Landing](CedarLanding.png)

## Verification

Ubuntu 26.04.1 x86-64, Godot 4.7.stable.official.5b4e0cb0f, Python 3.14.4. No physical GPU exposed. The final checks used the following commands with the 4.7 executable in place of godot.

| Command | Pass | Fail | Skip |
|---|---:|---:|---:|
| `godot --headless --fixed-fps 60 -s tests/run.gd` | 29 | 0 | 0 |
| `python3 tests/loopback.py` | 4 | 0 | 0 |
| Total | 33 | 0 | 0 |

Inspected the menu, solo camera and settings with a virtual display and Mesa llvmpipe. Verified the corrected sign and lighting in Forward+ Vulkan. A separate injected-key diagnostic exercised W, Shift, Space, E and Ctrl. Import and debug export succeeded. Inspected x86-64 PE executable and export log. The owner confirmed the original Phase 1 project runs on Windows 11. This revision reduces character and collision dimensions by 10% while keeping the camera, map and movement speeds unchanged. The revised build still needs a Windows runtime check. No human cooperative playtest, WAN, 8/16-player load, target hardware benchmark or Steam test performed. The 16-player limit includes the host. It is a configured cap only.

Early checks exposed a sign obstruction, an unsupported ENet property and a test fixture reusing the same profile. These were corrected before final checks. Editor sockets and loopback required execution outside the restricted network sandbox.

## Implementation and limits

- Added project.godot, export_presets.cfg, build/.gdignore, bootstrap and player scenes, typed scripts under scenes and scripts, lake shader, tests and Godot UID files. Updated README, roadmap, design status, test plan and phase reports. Original design and implementation inputs preserved.
- Pinewater and Cedar Landing are working names. The placeholder animal, mesh pieces, animation, sign, water and interface were authored for this prototype using Godot primitives, shader code and the engine font. The terrain is a fixed test layout with seeded decoration. No downloaded artwork, audio or plugins.
- Movement is simulated on the host with interpolated guest views. There is no prediction yet, so longer network latency can feel delayed. Connection identity is session-local. Rejoining creates a fresh actor. Session resume credentials, persistent rewards and transactional recovery are deferred until those systems exist. Save revision checks are not an interprocess lock.
- Visual placeholders have simple collisions and may clip through foliage or other players. Water is bounded and the dock is walkable. The test scene supports a single sign and a single appearance. No fishing, production island, inventory, social chat or progression systems were added.
- Review the camera speed, control feel, working names and placeholder proportions. The next phase would compare all three bobber modes and prototype fly, net and spear using controlled fixtures. No winner has been selected.

**Gate request** Approve Phase 1 or request revisions. Explicit Phase 2 authorization is required before the fishing laboratory begins.
