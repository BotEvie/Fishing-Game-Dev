# Woodland slice inventory • proposed for Phase 5

One compact hand-built scene. Spawn at a signed village path with a visible pond, merchant, tavern seating and dock. Loop past a stream and marsh back to the village. Show a labeled ferry preview only. Use the following editable planning table to test habitat separation. Names and tiers are candidates pending ecological and balance review.

| Hole | Common | Uncommon | Rare | Methods |
|---|---|---|---|---|
| Camp pond | Bluegill, common roach | Largemouth bass | Common carp | Bobber, fly |
| Forest stream | Common dace, European minnow | Brown trout | Brook trout | Bobber, fly |
| Marsh pool | Yellow perch, pumpkinseed | Chain pickerel | Bowfin | Bobber, fly in designated freshwater |

- Twelve regular entries, each with length and weight ranges, three rewards, discovery line, icon, model reference and price. Include a tiny minnow and large carp to exercise record feedback. One separate original marsh monster, solo-feasible timer, stone and sling, voluntary cooperation and individual loot. Keep monster out of provisional mastery.
- One original modular animal rig with two head/ear variants, palette choices and accessory slot. Idle, walk, sprint, dive, sit, cast, hook, reel, catch, wave and cheer. Chat bubbles and local/regional channels. One skippable custom quip plus generic fallback. No coordinated skit.
- One merchant buying fish and selling bait, components, slot expansion and standard gear. Two gatherables (reeds, grubs), starter rod, fly rod, upgrade, stock bait and fly. Trial recipes for minnow bait, improved bait and a craft-only rod. Keep a no-money route to bait. Master purchase prohibition tested with a fixture.
- Three small XP tracks by player, style and species, sample skills for control and recovery, inventory and record views, first-catch feedback, session settings, save/resume. Day/night and rain affect selected rows. Distinct shape, motion and sound for bite, failure and monster warning. No reliance on color alone.
- Separate Phase 2 test fixtures for rod A/B/C, freshwater fly, coastal batch net with materials, spear shadows and forbidden-method cases. Production net/spear, boats, other islands, extensive weather, final art, home and story remain outside the slice.

## Authoring workflow after approval

Create a typed Resource with a unique namespaced ID and display key. Add fish to compatible hole rows. Place holes with water tags, access volumes and table refs. Define item permissions before referencing items in shops or recipes. Give events eligibility, schedule and bounded effects. Give bosses fixed timer, threshold, tools and loot. Register islands with scene, safe spawn, ports, unlock level, travel edges and permitted methods. Add one positive and one rejected fixture for each change. Run catalog validation before loading and in headless tests. Reject missing references/assets, duplicate IDs, invalid ranges, unreachable required species, contradictory methods, invalid weights and unavailable ingredients.

Use one Godot unit per meter as a proposal. Start with simple silhouettes, shared skeleton, sockets, readable water edges and low-cost geometry. Keep collisions independent of art. Check line visibility, cue contrast and character scale at normal camera distance. Import original glTF scenes and record creator, source, license and edits for every visual and audio asset. Prioritize bite and warning cues over ambience. Replace placeholders after playtest approval.

## Phase 2 lab fixtures

The [catalog](../data/fishing/trials.tres) defines two trial waters with a shared graybox dock. Cedar Pond supports rod, fly and spear with bluegill, yellow perch and largemouth bass weighted 5/3/2. Saltwind Cove supports rod, net and spear with Atlantic mackerel and Atlantic herring weighted 2/5. The rod comparison uses the pond. These fixtures do not establish the Woodland production roster.

To add an example, assign a stable species key, title and positive difficulty, then add its weight to a compatible water. Match each method to a tool and bait string. Empty bait means no supply is charged. Validate with the fishing suite, inspect the seeds and update the comparison table if changed. The lab adds procedural meshes, geometric HUD elements and synthesized effect cues. No external assets were added.

## Phase 3 • live catch fixtures

The [species definitions](../data/fishing/trials.tres) now carry measurement ranges, XP triples, stock and discovery text. These are balance fixtures and have not been verified as biological reference data.

| Water | Species | Length (mm) | Weight (g) | Player / style / species XP | Daily cap |
|---|---|---:|---:|---:|---:|
| Cedar Pond | Bluegill | 95–280 | 30–490 | 10 / 8 / 8 | 40 |
| Cedar Pond | Yellow perch | 120–390 | 40–920 | 14 / 12 / 8 | 32 |
| Cedar Pond | Largemouth bass | 220–670 | 190–5100 | 22 / 20 / 12 | 20 |
| Saltwind Cove | Atlantic mackerel | 180–520 | 75–1550 | 16 / 14 / 10 | 32 |
| Saltwind Cove | Atlantic herring | 100–360 | 15–490 | 10 / 8 / 8 | 40 |

When adding species to a released catalog, migrate existing book entries and validate stored records against any new bounds. Keep ID changes explicit. Update the session content version alongside incompatible changes.

## Phase 4 • Cedar Landing

[Pip’s stock and recipes](../data/commerce/tackle.json) use the live species IDs. Pip is a river otter with a striped stall, a buying counter, a workbench and a loadout screen. The new merchant, props, harvest patches and gold cap use original geometry and engine materials. No external assets added.

| Source | Items and access |
|---|---|
| Personal harvest | Reeds, flax for fiber and worms. Net catches also yield fiber. |
| Buy or sell | Worm, dry fly, reed, fiber and chum stack separately. Sell individual fish by ID. |
| Permanent purchases | Brass reel at player level 2, creel extension and Marigold cap. |
| Workbench | Clockwork and Willow rods, Tide reel, scented chum and tied dry flies. Use Sell to cut individual bluegill or herring. |
| Reserved | Grandfather’s rod and Keepsake lure are rejection fixtures. No production mastery rewards yet. |

All recipes use Pip’s stall. New players own the Pond rod, fly rod, net and spear. The [balance sheet](BalanceSpecification.md) records exact costs. Gear has no durability or resale.
