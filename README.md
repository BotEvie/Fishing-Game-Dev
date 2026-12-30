# Fishing-Game-Dev
Cozy fishing game.

## Pinewater • Phase 3 review

[Phase report](docs/PhaseReports/Phase3.md) · [Design](docs/GameDesignDocument.md) · [Architecture](docs/TechnicalDesignDocument.md) · [Decisions](docs/DesignDecisionLog.md) · [Roadmap](docs/DevelopmentRoadmap.md)

![Fishing at Saltwind Cove](docs/PhaseReports/CoveCatch.png)

### Play

Open the local Windows x64 review build at `build/Pinewater.exe` or import `project.godot` in [Godot 4.7 stable standard](https://godotengine.org/download/archive/4.7-stable/) and press F5. The executable is a local, unsigned debug export with embedded resources. It is ignored by Git. For a fresh checkout, use the editor or rebuild below. No Steam account, plugins or connection required for solo play.

Choose **Play solo**, **Host** or **Join** for saved progress. The separate **Fishing lab** remains a practice area with repeatable seeds. It never modifies your character.

### Fish and keep your catch

1. Walk forward from spawn onto the pier. At the prompt, press **E** or click. The first section accesses Cedar Pond (three rod modes, fly and spear). Continue to the far end for Saltwind Cove (three rod modes, net and spear).
2. Pick a method and cast with Space or the gold button. See the control table below. Esc cancels the cast. After a catch, the game saves automatically. Press Esc again or choose Leave to return to the pier.
3. Open the journal with **Q** while walking or between casts. Use Fish bag to inspect catches, Field guide for records and daily stock, Skills to spend points and Equipment to check styles or switch kits at level 3.
4. You start with 12 slots including two bait stacks. Increase capacity through Extra pockets. Release a stored fish with two clicks to free a slot. Release preserves XP and records and does not restore stock. A net needs room for up to four fish and a new fiber stack.
5. Each accepted rod or fly cast spends one bait, including cancelled attempts. Net and spear use no bait. Each character has independent stock, resetting by UTC date. Bait purchases and crafting are planned for Phase 4.

The first session or settings save migrates an older profile. Back up the profile folder before testing if you want to go back to a Phase 2 build. Earlier builds cannot read the new schema.

### Fishing controls and practice lab

Select a method and click the gold action button or press Space. Esc cancels an attempt, closes a panel or returns to the menu when idle. Click in the water area for fishing inputs.

| Method | How to play |
|---|---|
| A · Tracking | Wait for ! and click or press Space. Follow the bracket with the mouse or left/right arrows. |
| B · Timing | Hook at !, then click or press Space as the pointer crosses the arc. One chance per lap. |
| C · Relaxed | Hook at !. A successful catch lands 15 seconds after casting. |
| Fly | Hold the left mouse button to move left and release to move right. Use the same controls when the target starts moving. |
| Net | Click the floats to pull them inward. Setup lets you switch to pulling all four with one click. |
| Spear | Wait for a shadow and click inside its outline. Switch coast/pond in Setup. |

All three bobber modes remain available. The lab uses direct selection. The future crafting system will let players choose a mode through their equipment. Spear is a simplified aiming prototype.

**Setup** also controls the repeatable seed, equipment, practiced style, familiarity, assist, sound and free bait refills. **Results** summarizes all attempts this visit, including cancellations. Choose **Save trial log** before leaving to keep a JSON file under the Godot user folder (normally `%APPDATA%\Godot\app_userdata\Pinewater\`). Lab catches are temporary and do not affect your character. See the [comparison protocol](docs/PhaseReports/Phase2.md#playtest-protocol) for a repeatable playtest.

### Cedar Landing controls

| Action | Default |
|---|---|
| Walk / sprint | WASD / hold Shift |
| Look / zoom | Mouse / wheel |
| Dodge | Space with direction, otherwise facing |
| Sit / stand | Ctrl |
| Open journal | Q |
| Read sign or fish on the pier | E or left click when prompted |
| Pause solo or open online menu | Esc |

Settings allow rebinding the nine keyboard actions, adjusting sensitivity and inverting vertical look. Losing focus while walking opens the session menu. Online simulation continues. Settings save on Done and session start. Gameplay changes save on each accepted transaction. Files live under `user://profiles/local/`, normally `%APPDATA%\Godot\app_userdata\Pinewater\profiles\local\` on Windows. Two alternating generations preserve the prior valid revision. Avoid concurrent writers to one character.

### Two players on one PC

1. Launch normally, choose **Host**, enter a name and start on UDP 24567.
2. Start a second debug process from the repository root with `build\Pinewater.exe -- --guest` on Windows or `godot --path . -- --guest` from source. This uses a separate test profile.
3. Choose **Join**, enter a distinct name, host address `127.0.0.1` and the same port. Resume after switching windows. Walk, sit and read the sign in each window. The second player may need to step closer.
4. Leave the guest and confirm the count drops. Rejoin and end the host session to return the guest to its menu.

For two PCs on a trusted local network, use the host's local IPv4 address and separate local profiles. Hosting listens on available interfaces. Direct development sessions have no authentication, encryption, discovery or matchmaking. Keep them on a trusted network.

### Develop and verify

Run from the project root. Substitute the full path to your Godot 4.7 executable if needed. The optional loopback test uses Python 3 and accepts a `GODOT` environment variable pointing to the executable. On Windows use the console binary for captured test output.

```sh
godot --headless --path . --import
godot --path .
godot --headless --path . --fixed-fps 60 --script res://tests/run.gd
godot --headless --path . --fixed-fps 60 --script res://tests/fishing.gd
godot --headless --path . --fixed-fps 60 --script res://tests/lab_ui.gd
godot --headless --path . --fixed-fps 60 --script res://tests/progression.gd
godot --headless --path . --fixed-fps 60 --script res://tests/pier.gd
python3 tests/loopback.py
```

Close the game before running the checks. The loopback test uses UDP 24671 by default. Pass a different port as the first argument if needed. See the [test plan](docs/TestPlan.md).

### Windows review export

Install matching 4.7 stable standard export templates through Manage Export Templates. Keep the build folder present. Run from the project root.

```sh
godot --headless --path . --export-debug "Windows Desktop" build/Pinewater.exe
```

The preset embeds the PCK. The debug guest flag is excluded from normal release behavior. Do not distribute this development build as a release.
