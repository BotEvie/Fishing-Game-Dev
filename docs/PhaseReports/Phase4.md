# Phase 4 • Pip’s Tackle

**2026-12-31 · Ready for owner review.** The owner confirmed Phase 3 Windows testing and authorized commerce and a faster dodge. Phase 5 awaits approval.

[Launch and controls](../../README.md) · [Balance](../BalanceSpecification.md) · [Decisions](../DesignDecisionLog.md) · [Roadmap](../DevelopmentRoadmap.md)

![Pip on the left of the path and reeds on the right](Pip.png)

## Acceptance and implementation

The gate requires a playable catch, sale, replenishment, gathering, crafting and equipment loop. Invalid actions must leave the entire profile unchanged. No player trading or purchasable master gear.

- The stall at Cedar Landing offers fixed prices, material purchases, individual fish sales, a workbench, loadout, bag expansion and a wearable cap. See scenes/world/market.gd, scenes/ui/merchant.gd and scenes/bootstrap/main.gd.
- [Catalog](../../data/commerce/tackle.json), scripts/gameplay/tackle.gd and progression.gd define prices, ownership, recipes, gathering and atomic inventory checks. Fish sales and cuts ask for confirmation. Craft-only and reserved entries reject direct purchases. Permanent gear consumes no bag slots.
- The pier supports owned rods, reel bonuses and improved bait. The practice lab retains direct A/B/C selection. See scenes/fishing/lab.gd, scripts/gameplay/fishing/trial.gd and scenes/ui/journal.gd.
- scripts/persistence/profile_store.gd, scripts/network/fishing_channel.gd and scripts/core/session.gd handle migration, exchanges and visible cap replication. See [technical notes](../TechnicalDesignDocument.md).
- scripts/gameplay/motor.gd and scenes/player/angler.gd implement a 0.32-second burst and matched roll animation. The automated movement check confirms more than twice the sprint distance over the first 12 physics ticks and over 3.6 units per unobstructed roll.

![Workbench showing costs for both alternative rods and bait](Workbench.png)

Screenshots use a funded level 3 test character. Fresh characters start at level 1 with no coins.

## Windows 11 walkthrough

1. Back up the profile folder in the [README](../../README.md) if you plan to run older builds. Launch build/Pinewater.exe or import project.godot in Godot 4.7 and press F5. Choose Play solo.
2. Sprint along clear ground using Shift and WASD. Press Space while moving. Check the initial burst, taper, return to sprint and collision at the stall.
3. Walk to the pier and press E. Spear a shadow, then leave. Walk to the striped stall left of spawn. Press E, select Sell, choose the fish and confirm. Verify the offer and retained journal record. Buy a worm and a reed. Try an unaffordable purchase.
4. Gather reeds by the water and flax farther inland across the path. Try harvesting again immediately. Craft both rods, then use the purchased reed and a worm to make chum. At the pier try B for circular timing and C for an automatic finish 15 seconds after casting. Check that chum is spent before worms.
5. Cut a bluegill or herring for four chum. Fill the bag and try to add a missing stack. Check for unchanged coins, then free space by selling. Buy the creel extension and cap on Buy page two. At level 2 buy Brass, then at level 3 gather three reeds and three fibers to craft Tide. Compare hook windows with and without the reel.
6. Quit and reload. Verify ownership, coins, bag and equipped items. Repeat with the [two-process setup](../../README.md#two-players-on-one-pc) and verify independent supplies, purchases and visible cap changes.

## Executed verification

Ubuntu 26.04.1 LTS, Godot 4.7.stable.official.5b4e0cb0f, Python 3.14.4. [Commands](../TestPlan.md) use godot --headless --path . --import followed by godot --headless --fixed-fps 60 -s tests/NAME.gd for each suite. Run python3 tests/loopback.py with GODOT pointing to the same engine.

| Suite | Passed | Failed | Skipped |
|---|---:|---:|---:|
| run | 33 | 0 | 0 |
| fishing | 57 | 0 | 0 |
| lab_ui | 22 | 0 | 0 |
| progression | 33 | 0 | 0 |
| pier | 31 | 0 | 0 |
| economy | 40 | 0 | 0 |
| loopback, six independent host/guest runs | 12 | 0 | 0 |
| **Total** | **228** | **0** | **0** |

The new solo scene test completed the catch-to-craft loop, landed a Willow catch and reloaded. The UDP test verified independent balances after replaying purchase requests. The economy suite exercised missing materials, capacity, insufficient funds, invalid IDs, master and unique exclusions, cooldowns and migration. Windows x64 debug export succeeded. A separate Windows preset resource pack booted under Linux and rendered the stall, tabs and crafted rod in a 960×540 virtual display with Vulkan llvmpipe. No native Windows run, hardware frame-time measurements or physical two-PC playtest of Phase 4 here.

## Same-PC connection fix

The original loopback fixtures supplied different characters. A new two-process regression in tests/local_peer.gd opened the same temporary profile directory through the real Host and Join screens. It reproduced “This character is already connected” before the fix. The updated Join screen selects a persistent guest for this computer’s addresses. The host and remote joins keep their primary profiles. The joining client waits for admission before saving. Duplicate character rejection remains active.

The test now passes two consecutive guest joins, primary profile restoration and a subsequent host save. The automatic slot supports one guest per local user. Test the updated executable on Windows using the [two-window instructions](../../README.md#two-players-on-one-pc).

## Review decisions and limits

- I recommend keeping one harvest of each plant sufficient for both alternative rods. Higher costs would extend progression and delay player preference. Current prices and 25-second regrowth are provisional.
- Chum is used automatically. A manual bait selector would let players save it for particular casts at the cost of another control. Returning players keep the last selected rod where available. Earlier profiles lack an ownership history.
- This is one prototype stall. Master and unique items are restricted fixtures. Spear remains the earlier aiming prototype. Hosted play assumes trusted profiles and synchronized clocks. Large groups and hostile save editing were outside this gate.

**Please approve Phase 5 or request adjustments.** The next gate integrates Woodland habitats, expanded fish, social features, weather, a cooperative monster and 8/16-player tests. No Phase 5 work has begun.
