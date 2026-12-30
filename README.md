# Fishing-Game-Dev
Cozy fishing game.

## Pinewater • Phase 2 review

[Phase report](docs/PhaseReports/Phase2.md) · [Design](docs/GameDesignDocument.md) · [Architecture](docs/TechnicalDesignDocument.md) · [Decisions](docs/DesignDecisionLog.md) · [Roadmap](docs/DevelopmentRoadmap.md)

![Fishing lab](docs/PhaseReports/Tracking.png)

### Play

Open the local Windows x64 review build at `build/Pinewater.exe` or import `project.godot` in [Godot 4.7 stable standard](https://godotengine.org/download/archive/4.7-stable/) and press F5. The executable is a local, unsigned debug export with embedded resources. It is ignored by Git. For a fresh checkout, use the editor or rebuild below. No Steam account, plugins or connection required for solo play.

Choose **Fishing lab** at the main menu for the six local trials. Choose **Play solo** for free movement at Cedar Landing. The lab runs separately from walking and multiplayer.

### Fishing lab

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
| Read nearby sign | E or left click when prompted |
| Pause solo or open online menu | Esc |

Settings allow rebinding the eight keyboard actions, adjusting sensitivity and inverting vertical look. Losing focus opens the session menu. Online simulation continues. Changes save on Done and session start. Files live under `user://profiles/local/`, normally `%APPDATA%\Godot\app_userdata\Pinewater\profiles\local\` on Windows. Two alternating generations preserve the prior valid revision. Avoid concurrent writers to one character.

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
python3 tests/loopback.py
```

Close the game before running the checks. The loopback test uses UDP 24671 by default. Pass a different port as the first argument if needed. See the [test plan](docs/TestPlan.md).

### Windows review export

Install matching 4.7 stable standard export templates through Manage Export Templates. Keep the build folder present. Run from the project root.

```sh
godot --headless --path . --export-debug "Windows Desktop" build/Pinewater.exe
```

The preset embeds the PCK. The debug guest flag is excluded from normal release behavior. Do not distribute this development build as a release.
