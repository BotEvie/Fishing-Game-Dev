# Development tracker

Phase 0 approved on 2026-12-30. The owner authorized Phase 2 following the [Phase 1 review](PhaseReports/Phase1.md). The owner confirmed the [Phase 2](PhaseReports/Phase2.md) updates on Windows 11 and authorized Phase 3. The owner confirmed [Phase 3](PhaseReports/Phase3.md) on Windows and authorized Phase 4. [Commerce](PhaseReports/Phase4.md) awaits review. Phases 5–10 are unstarted and individually gated. Dependencies indicate technical prerequisites. Explicit owner approval is required after every phase even when a prerequisite is already met. Full [prompt §5](FishingRPG_DevelopmentPrompt.md) acceptance criteria remain in force.

| Phase | Depends on | Delivery and exit evidence |
|---|---|---|
| 0 Planning | Sources | Review architecture, tooling, assumptions, scope, sequence and tests. Record approval or revisions. |
| 1 Foundation | 0 | Offline launch, separate host/client, safe spawn, movement, camera, sitting, interaction and teardown. Reject invalid input. Demonstrate profile round trip and recovery. |
| 2 Fishing lab | 1 | Reproduce matched bobber A/B/C trials, fly stages, net quantity and spear hits. Test cancellation and locked selection. Retain all three bobber modes. |
| 3 RPG | 1–2, mode decision | Commit unique catches once, persist personal stock, records, three XP layers and skills. Verify capacity, migration and level-only unlocks in UI. |
| 4 Commerce | 3 | Sell, replenish, gather, craft, upgrade and equip. Let players select A, B or C by crafting the corresponding equipment. Demonstrate changed fishing behavior and atomic rejection of invalid transactions. |
| 5 Woodland | 1–4 | Fresh solo and cooperative sessions through catch, craft and resume. Verify chat, emotes, independent stock, rain, boss success/escape and 8/16 connections. Owner evaluates enjoyment before expansion. |
| 6 Travel | Approved 5 | Second graybox, ferries, shipyard, piloting, docking, offshore fishing, damage, repair and safe recovery. Verify independent zones and passenger access. |
| 7 Cooperation | 5–6 | Fixed bosses, storm and quake windows, lightning, water dragon, consent and safe release. Review risk intensity. |
| 8 Content | 6–7 | Review Jungle, Bayou, Tropical and Mediterranean individually. Check distinct tables, routes, vendors, production net/spear including right-button focus and free look, raft, ocean habitats and performance. Separate base approval. |
| 9 Goals | 3–8 | Complete qualifying collection, master tools and retreat. Test optional story, saved layout, guest permissions and old profiles. |
| 10 Release | Approved content and goals | Windows offline and Steam testing, controller/accessibility, art, licenses, migration, load, recovery and packaging. Headless feasibility report. Publishing requires separate authorization. |

## Phase 4 review and next steps

1. Check the roll burst and the merchant walkthrough on Windows 11. Test an upgraded profile and a separate guest.
2. Review prices, harvest time and the crafted rod unlocks in the [balance specification](BalanceSpecification.md).
3. Await explicit Phase 5 approval before integrating the Woodland slice and testing larger groups.

## Highest risks

- Profile divergence or duplicate rewards would undermine every later system. Exercise write failures and lost acknowledgments before introducing real rewards.
- Input conflicts and repetition can undermine relaxed play. Use controlled, counterbalanced trials before committing to production mechanics.
- A rendering host may monopolize simulation time. Keep views separate, profile concentrated populations early and repeat across zones before world expansion.
- Content volume can hide inaccessible species or economic traps. Validate small catalogs and zero-funds recovery before multiplying islands.
