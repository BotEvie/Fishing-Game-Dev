# Design baseline for review

The [original GDD](FishingDesignDocument.md) describes the intended experience. The [implementation prompt](FishingRPG_DevelopmentPrompt.md) records owner decisions and governs delivery. This index preserves both sources. Confirmed choices below come from them. [Phase 0 planning](DesignDecisionLog.md) was approved on 2026-12-30. Later tuning and creative choices remain open.

Players explore handcrafted islands as customizable animal anglers, fish in third person, socialize, sell to NPCs, gather, craft and improve their skills. A short session should feel worthwhile even if the player sits by a pond and never joins a fight. Long-term progress leads to a qualifying-species collection, a purchased personal retreat and grandfather’s complete toolset. Give each goal visible progress. Optional story and cooperative danger never gate ordinary island access.

| GDD ambiguity or tension | Governing interpretation |
|---|---|
| Human or animal, reference games | Original low-poly anthropomorphic animals, expressive animation and gentle slapstick. No borrowed assets or exact implementations. |
| Quest or level gates, boat travel | Level alone unlocks islands and the second island opens the shipyard. Ferries serve eligible nonowners. A personal boat can gate the remote base only. |
| Rod anywhere, coastal net, offshore exceptions | Explicit zone methods win. School and mountain allow rod only. Canyon, reef and shallows allow rod and spear. Fly requires suitable freshwater. Net needs an explicitly enabled coastal area. Diving bell access requires later review. |
| Optional capture game, real fish vs fantasy | Compare tracking, circle and relaxed modes. Keep fly's tracking stage independent. Support both real and original fantasy species with separate mastery eligibility. |
| Buy crafted goods vs exclusive upgrades | Fixed NPC prices with configurable markup for standard items. Reserve best gear generally for crafting and exclude master/unique purchases. Permanent tools, consumable bait, repairable boats. |
| Private offline, cross-server progression, dedicated hosting | Same rules offline and player-hosted, portable character proposed. 8–16 configured online capacity, hard limit 16 including host. Smaller populations allowed. Dedicated hosting later. |
| Shared boss vs individual stock | Voluntary, fixed encounter thresholds. Independent damage awards with no extra activation bonus. Ordinary stock belongs to each player. |
| Social disruption vs safety | No PvP, gifts, trading or shared economy. Local and island chat, overhead bubbles, cooperative emotes. Friend antics require mutual permission and immediate exit. |
| Whirlpool penalty vs gentle respawn | Preserve character progress. Affected boat takes full damage and requires repair. Always provide a viable recovery route. |

The first integrated experience is [Woodland](ContentCatalog.md) in Phase 5. The [roadmap](DevelopmentRoadmap.md) separates laboratory work, that slice and later content. No mandatory network, survival system, ranked competition, procedural island substitutes, monetization or backend service is planned.
