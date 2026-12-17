# Guide sources

Icy Veins WoW Forever PvE guides. Levels 1–30 were reviewed October 15, 2026 and levels 31–60 on November 11, 2026 (see the last section). All 27 linked guides were accessible, including the full Arcane guide. This audit compares the current rotation and relevant leveling sections with the addon's learned-spell-aware references for levels 1–30 (levels 31–60: see the last section). It does not reproduce gearing, professions or full talent builds.

Guide conditions remain manual hints: Everfrost does not evaluate procs, resources, enemy counts or target debuffs in combat.
- [holy paladin healer](https://www.icy-veins.com/wow-forever/holy-paladin-healer-pve-guide)
- [protection paladin tank](https://www.icy-veins.com/wow-forever/protection-paladin-tank-pve-guide)
- [retribution paladin melee dps](https://www.icy-veins.com/wow-forever/retribution-paladin-melee-dps-pve-guide)
- [beast mastery hunter ranged dps](https://www.icy-veins.com/wow-forever/beast-mastery-hunter-ranged-dps-pve-guide)
- [marksmanship hunter ranged dps](https://www.icy-veins.com/wow-forever/marksmanship-hunter-ranged-dps-pve-guide)
- [survival hunter melee dps](https://www.icy-veins.com/wow-forever/survival-hunter-melee-dps-pve-guide)
- [arcane mage ranged dps](https://www.icy-veins.com/wow-forever/arcane-mage-ranged-dps-pve-guide)
- [fire mage ranged dps](https://www.icy-veins.com/wow-forever/fire-mage-ranged-dps-pve-guide)
- [frost mage ranged dps](https://www.icy-veins.com/wow-forever/frost-mage-ranged-dps-pve-guide)
- [arms warrior melee dps](https://www.icy-veins.com/wow-forever/arms-warrior-melee-dps-pve-guide)
- [fury warrior melee dps](https://www.icy-veins.com/wow-forever/fury-warrior-melee-dps-pve-guide)
- [protection warrior tank](https://www.icy-veins.com/wow-forever/protection-warrior-tank-pve-guide)
- [assassination rogue melee dps](https://www.icy-veins.com/wow-forever/assassination-rogue-melee-dps-pve-guide)
- [combat rogue melee dps](https://www.icy-veins.com/wow-forever/combat-rogue-melee-dps-pve-guide)
- [subtlety rogue melee dps](https://www.icy-veins.com/wow-forever/subtlety-rogue-melee-dps-pve-guide)
- [discipline priest healer](https://www.icy-veins.com/wow-forever/discipline-priest-healer-pve-guide)
- [holy priest healer](https://www.icy-veins.com/wow-forever/holy-priest-healer-pve-guide)
- [shadow priest ranged dps](https://www.icy-veins.com/wow-forever/shadow-priest-ranged-dps-pve-guide)
- [affliction warlock ranged dps](https://www.icy-veins.com/wow-forever/affliction-warlock-ranged-dps-pve-guide)
- [demonology warlock ranged dps](https://www.icy-veins.com/wow-forever/demonology-warlock-ranged-dps-pve-guide)
- [destruction warlock ranged dps](https://www.icy-veins.com/wow-forever/destruction-warlock-ranged-dps-pve-guide)
- [balance druid ranged dps](https://www.icy-veins.com/wow-forever/balance-druid-ranged-dps-pve-guide)
- [feral druid melee dps and tank](https://www.icy-veins.com/wow-forever/feral-druid-melee-dps-and-tank-pve-guide)
- [restoration druid healer](https://www.icy-veins.com/wow-forever/restoration-druid-healer-pve-guide)
- [elemental shaman ranged dps](https://www.icy-veins.com/wow-forever/elemental-shaman-ranged-dps-pve-guide)
- [enhancement shaman melee dps](https://www.icy-veins.com/wow-forever/enhancement-shaman-melee-dps-pve-guide)
- [restoration shaman healer](https://www.icy-veins.com/wow-forever/restoration-shaman-healer-pve-guide)

API reference: [Blizzard UI source mirror](https://github.com/Gethe/wow-ui-source/tree/live/Interface/AddOns/Blizzard_APIDocumentationGenerated) and [Vanilla specialization compatibility wrapper](https://github.com/Gethe/wow-ui-source/blob/live/Interface/AddOns/Blizzard_DeprecatedSpecialization/Deprecated_Specialization_Vanilla.lua).


## October 15 audit

All nine classes and 27 trees were checked. Changes include corrections to existing adaptations as well as information on recently updated pages; a page's update date alone does not identify when a particular recommendation changed.

| Class / trees reviewed | Result |
| --- | --- |
| Paladin: Holy, Protection, Retribution | Kept healing and tank priorities. Refined shared damage-seal selection for weapon on-hit effects and Command Judgement's stun interaction. |
| Hunter: Beast Mastery, Marksmanship, Survival | Added the ranged Disengage threat reminder. Preserved Beast Master's two-hawk mana condition and Survival's learned melee build at 30. |
| Mage: Arcane, Fire, Frost | Restored early Missiles and Frostbolt pulling after learning Blast; added stack-clearing Fire Blast. Split Arcane/Frost AoE from Fire's template. Corrected Fireball/Fire Blast ordering and clarified Frostbite versus Fingers of Frost. |
| Warrior: Arms, Fury, Protection | Corrected Fury's Rend/Overpower order. Added Protection's Charge, Rend and Shield Block; retained Arms' Slam timing and Spearing Strike conditions. Added Bloodrage preparation reminders. |
| Rogue: Assassination, Combat, Subtlety | Added Mutilate with builder fallbacks; Combat's Garrote alternative, Blade Flurry and Riposte. Clarified five-point Slice and Dice and poison preparation. Subtlety's Hemorrhage/Rupture rules still agree. |
| Priest: Discipline, Holy, Shadow | Discipline still agrees. Added Holy's conditional Searing Light/Holy Nova healing reminder; Shadow's Plague and Smite fallback before Mind Flay. |
| Warlock: Affliction, Demonology, Destruction | Added Affliction's Siphon Life; incorporated Amplify Curse in the Agony hint to preserve the compact row limit. Clarified Immolate pre-casting, Destruction's opening Bolt and shard-cap Shadowburn, plus safe Life Tap reminders. |
| Druid: Balance, Feral, Restoration | Core priorities still agree. Clarified Bear's preferred Omen of Clarity spender. |
| Shaman: Elemental, Enhancement, Restoration | Elemental and Restoration still agree. Updated Enhancement's Rank 1 pull, group shocks, threat alternative and fire-totem choices. |

### Source ambiguities and limits

- Arcane's spell explanations say 1–2 Blasts while its rotation says 2–3 before Fire Blast. The hint therefore says a short burst rather than asserting a universal stack threshold.
- Protection Warrior's priority list says Victory Rush is learned at 30, while its own utility section and the other Warrior guides say 20. The existing level-20 minimum remains, with actual learned-spell/rank checks still required.
- Frost's general explanation says to finish Frostbolt on a target freeze, but separately distinguishes Fingers of Frost as an on-cast proc requiring prompt interruption of the next cast. Hints preserve that distinction.
- Some pages retain earlier level-cap wording. Learned spells remain authoritative for availability; a guide mention never makes an unlearned ability appear.
- This is a compact reference, not an exhaustive spellbook or automatic next-cast queue. Totem preparation, resource management and some utility remain in notes/hints.
- Lua regression tests and mocked APIs do not establish Forever client compatibility. Actual client testing remains outstanding, including localization aliases and new spell icons.

## October 20 gear-priority audit

Stat/gearing sections of all 27 linked guides were rechecked for the new gear feature. Their orders are stored separately in GearProfiles.lua; rotation rules retain their October 15 review. Gear scores use Everfrost ordinal estimates, not numeric weights published by Icy Veins. Missing item data remains unscored; loot choices are manual. Full stat table, scoring formula and limitations: https://github.com/mckenna654/Everfrost/blob/main/docs/GEAR.md

## November 25 gear stat weights

Seventeen talent trees now score gear with numeric stat weights from the **wowsims WoW Forever simulator** instead of rank weights: https://wowsims.com/forever, source https://github.com/wowsims/forever (MIT licence; the project asks for a visible link back, which the README, the settings page and tooltips carry). Values were copied on November 25, 2026 from commit `d45287b64a140010800d631852ccc1f1a1bf91e2` (November 24):

- `ui/specs/warrior/dps/presets.ts` (Pre-BiS Arms, Pre-BiS Fury), `ui/specs/warrior/protection/presets.ts` (Pre-BiS Balanced, Pre-BiS Offensive)
- `ui/specs/rogue/dps/presets.ts` (Assassination, Combat Sinister, Subtlety)
- `ui/specs/hunter/dps/presets.ts` (Turret, Melee)
- `ui/specs/paladin/retribution/presets.ts` (Unsealed Wrath)
- `ui/specs/priest/healer/presets.ts` (Disc Single-Target, Holy Single-Target), `ui/specs/priest/dps/presets.ts` (Shadow)
- `ui/specs/druid/balance/presets.ts` (Pre-BiS), `ui/specs/druid/feral_ep.ts` (Cat, Bear)
- `ui/specs/shaman/elemental/presets.ts` (Default), `ui/specs/shaman/enhancement/presets.ts` (Pre-BiS)
- `ui/sim/constants/mechanics.ts` for rating per 1% (Hit 10, Crit 14, Haste 10, Expertise 10, Dodge 12, Parry 15, Block 5)

At that commit the simulator had no weights for Mage, Warlock, Holy Paladin, Protection Paladin, Restoration Druid or Restoration Shaman (`epWeights: new Stats()` in their `spec.ts`). Wowhead's Forever stat pages for those specs were read in the browser the same day: they give a stat order without numbers, and the Fire Mage page describes its order as speculative. Those ten trees keep the Icy Veins order as an Everfrost estimate. Other Forever tools that publish weights (Pawn's defaults, MythicSim, several small addons) were found but not used: wowsims is the only one with open, per-preset measurements and a licence that allows copying. Check the simulator again before each release; presets change as it is corrected. The full table and how the numbers are converted are in docs/GEAR.md.

## December 17 guide review

All 27 levelling guides (embedded talent calculators and page dates) and rotation pages were checked on December 17, 2026 in the agent browser. Changed since December 6:

| Page | Change | Everfrost |
| --- | --- | --- |
| Enhancement levelling and rotation (7 Dec, "Maelstrom Weapon hotfixes") | New talent build for game build 71309; Lightning Bolt only at five Maelstrom Weapon stacks, because fewer resets the swing timer. | TalentData.lua; Lightning Bolt hint. The 71309 Shaman talent list matches 70755's. |
| Fire rotation (13 Dec, "Fixed Fire Rotation") | Frostfire Bolt build: Pyroblast, Scorch to five Improved Scorch stacks, then Pyroblast at three Heating Up, Fire Blast, Frostfire Bolt, Scorch upkeep; Fingers of Frost batching. Combustion build: Arcane Blast once for its buff (18 s), Arcane Missiles with Missile Barrage, Fireball filler. AoE unchanged. | Arcane Blast and Arcane Missiles added as `proc` steps above Fireball; Fire Blast and Scorch hints. |
| Assassination rotation (8 Dec) | Rupture removed; Slice and Dice reapplied whenever it fades; Eviscerate at three or more points; Shank keeps Venom up. | Rupture removed; Eviscerate and Shank hints. |
| Combat rotation (8-9 Dec) | Rupture removed; Eviscerate at five points, four or more with the dagger build. Riposte is not mentioned. | Rupture and Riposte removed; Eviscerate hint. |

The other 26 talent builds match the December 6 data. Stat pages and wowsims weights were not rechecked.

## December 6 guide review

All 27 rotation pages (`<spec>-pve-rotation-cooldowns-abilities`), levelling guides and stat pages were checked on December 6, 2026 in the user's browser, using each page's date and Changelog section. Changed since the November 24 review:

| Page | Change | Everfrost |
| --- | --- | --- |
| Protection Paladin rotation (27 Nov, "Rotation updated") | Hammer of Wrath and Holy Wrath when not actively tanking; Holy Wrath in the AoE list for Undead/Demons; Shieldsworn makes Holy Strike a defensive to time with boss mechanics. | Holy Wrath and Hammer of Wrath added as `proc` steps; Holy Strike hint. |
| Discipline and Holy Priest rotation (29 Nov, Inner Fire and Greater Heal) | Inner Fire before combat; Greater Heal timed to land after a big hit; Flash Heal for emergencies only. | Inner Fire as an upkeep reminder (all three Priest trees); Greater Heal after Heal (ID 2060, rank 1); Inner Fire ID 588 (rank 1). |
| Survival rotation (30 Nov, weaving) | A weaving list: Mongoose Bite, Strider Kick, Raptor Strike, then 3 yards out for Multi-Shot and one Auto Shot. The melee list uses the same order. | Melee list reordered; a weaving Multi-Shot step (`proc`). |
| Fury levelling (16 Nov, Gore Drinker) | Space out Gore Drinker activators; two stacks before Whirlwind. | Berserker Rage hint and Fury note. |
| Enhancement levelling (21 Nov) | React to Improved Stormstrike resets. | Stormstrike hint. |
| Balance levelling (26 Nov, "Balance-tree revamp") | New build for game build 71139's Balance talents. | TalentData.lua (see `scripts/talent-data.py`). |

Talent builds: seven of the 27 embedded calculators changed (Survival, Frost, Fury, Subtlety, Shadow, Balance, Enhancement). Only the Balance talent list changed (Starlight Wrath, Moon and Stars, Dreamstate, Improved Starfire 2 ranks); every other class's list matches the November 11 data. The other rotation pages are still dated November 4 to 20 and were read on November 24. The Stats sections of the ten estimated trees' levelling guides and the Holy Paladin stat page (27 Nov) still give the orders in GearProfiles.lua. Other levelling-guide changes since November 11 are zones, gear and professions.

## December 6 stat weight refresh

The wowsims presets were copied again on December 6, 2026 from commit `010d84c697afa6943ec62a0eb5cf1ff67ec136c7` (game build 1.60.1.71309 and the December 4 hotfixes). Changed: Protection Warrior (Balanced and Offensive), all three Hunter presets, Shadow, Balance, Cat, Bear and Enhancement. Unchanged: Arms, Fury, the three Rogue presets, Retribution, Discipline, Holy Priest and Elemental. Notes:

- Mage, Warlock, Holy and Protection Paladin, Restoration Druid and Restoration Shaman still have no weights (`epWeights: new Stats()`), so they stay Everfrost estimates.
- Shadow's haste is now -0.09 per rating point in the simulator. Everfrost counts it as 0 rather than marking items down for it.
- The Hunter default is now a new "Weave" preset (melee weaving). Beast Mastery and Marksmanship keep Turret, because the Icy Veins guides keep them at range.
- Balance has a single Pre-BiS preset now (P1 was removed). Enhancement splits its spell damage evenly between Fire and Nature.

## November 11 level 60 update

WoW Forever launched on November 4, 2026 with a level cap of 60, and all 27 guides were updated for it (pages dated November 4 to 9). The Rotation, Stats and Milestones sections of every levelling guide (`https://www.icy-veins.com/wow-forever/<spec>-<class>-leveling`) and the priority table of every stat page were read on November 11.

- **Rotation, levels 31–60:** added Hammer of Wrath and Light's Vigil (Paladin); Explosive Trap, Volley, Sniper Shot and Survival's Arcane Shot weave (Hunter); Arcane Wrath, Frostfire Bolt, Scorch and Ice Barrier (Mage); Mortal Strike, Sweeping Strikes, Whirlwind, Bloodthirst, Shield Slam, Execute and Thunder Clap (Warrior); Cheap Shot, Ghostly Strike and Shank (Rogue); Penance (Priest); Wrack, Searing Pain for Demonic Brand and Incinerate (Warlock); Starfire, Hurricane, Ravage, Rake, Faerie Fire, Lacerate, Tranquility and Innervate (Druid); Chain Lightning, Lightning Mastery, Water Shield, Rage of the Farseer, Riptide, Chain Heal and Mana Tide Totem (Shaman). Slam now appears from level 20, as the Arms guide has it. The level 1–30 entries keep their October 15 review and order.
- **Not added:** abilities the guides name only as utility, cooldown tables or milestones (Divine Shield, Adrenaline Rush, Shadowform, Recklessness and similar), and their advice on totems, pets, poisons and stances, which stays in notes and hints.
- **Stats:** see docs/GEAR.md for the orders now used. Some guides still mark level 60 advice as untested (Arms rage at 60, Destruction in raids); the levelling sections were used throughout.
- **Seven new spells have no ID on record** (Arcane Wrath, Light's Vigil, Lightning Mastery, Rage of the Farseer, Shank, Sniper Shot, Wrack), so they match by English name only until `/everfrost spellids` is run in game.

## November 11 talent builds

Each levelling guide embeds a talent calculator with the guide's build as an ordered list of talent points, level 10 to 60 (the `data-talentcalculator-pointsurl` attribute), and each class has a calculator page listing its talents (`https://www.icy-veins.com/wow-forever/<class>-talent-calculator`). Both were read on November 11, 2026 for all 27 trees and nine classes. The data and the script that checks it (51 points per build, no talent over its maximum rank) are in `scripts/talent-data.py`, which writes `addon/Everfrost/TalentData.lua`. Talent names are matched to the game's by name, ignoring case, spaces and punctuation; a talent the game names differently is skipped rather than recommended. These are the guides' levelling builds, not their level 60 dungeon or raid builds.

## November 24 review (rotation pages)

Icy Veins added a separate *Rotation, Cooldowns and Abilities* page for every tree on 4 November 2026; ten were updated later (Retribution 14 Nov, Survival 20 Nov, Arcane and Fire 10 Nov, Frost 9 Nov, Fury 16 Nov, Shadow 17 Nov, Affliction 16 Nov, Elemental 7 Nov, Enhancement 13 Nov). All 27 were read on 24 November 2026 in the user's browser and every tree's list was rebuilt from them (end of Profiles.lua). The level 31–60 levelling-guide steps that the max-level pages don't mention were kept, below the fillers, marked "Levelling" in their hints.

Because the lists now drive the rotation HUD, fillers sit below the spells they wait for, and steps that depend on something the addon can't see in combat (a proc, a debuff running out, mana) are marked `proc` and never become NOW on the guide's word alone. Highlights:

| Class | Main changes |
| --- | --- |
| Paladin | Protection: Holy Shield added; Judgement as often as possible; Exorcism only on Undead/Demon packs. Holy: Oath of Light, Seal of Wisdom, Light's Vigil before Flash of Light; its damage list follows the guide. Retribution: Hammer of Wrath first, Consecration on one target too, Holy Wrath for Undead packs, Unsealed Wrath and Shockadin seals. Divine Shield is an emergency button (it drops your threat). |
| Hunter | Rapid Fire, Bestial Wrath, Immolation Trap and the Aspects added; Marksmanship rebuilt (Sniper Shot first); Survival's melee list per the 20 Nov update; Disengage moved to the defensive row. |
| Mage | Pyroblast at Heating Up and Fire Blast first for Arcane and Fire; Fire's own AoE; Frost rebuilt around Winter's Chill, Fingers of Frost and Frigid Power, with Cold Snap. Blink in the defensive row. |
| Warrior | All three rebuilt: Arms (Overpower, Mortal Strike, Execute, Slam, Spearing Strike, Hamstring), Fury (Whirlwind first, Bloodthirst, Reckless Swings, Berserker Rage), Protection (Shield Block, Shield Slam, Revenge, Thunder Clap on one target too). Concussion Blow, Disarm and Intimidating Shout in the defensive row. |
| Rogue | Expose Armor, Rupture, Shank, Cold Blood and Adrenaline Rush added; Garrote opens; Subtlety rebuilt around Death Mark, Ghostly Strike and Premeditation. Blind in the defensive row. |
| Priest | Shadow rebuilt (Shadowform, Shadow Word: Death, Vampiric Embrace, Inner Focus); Discipline's Penance and Holy Nova moved per the guide. |
| Warlock | Fillers below damage effects; Life Tap; Bane of Doom; Bane of Havoc counts for cleave; Hellfire before Rain of Fire. Shadow Ward and Howl of Terror in the defensive row. |
| Druid | Balance's Insect Swarm first and Hurricane at five or more; Cat's Ferocious Bite and Faerie Fire; Bear's Demoralizing Roar; Restoration's Wild Growth and Regrowth-first healing. Rebirth and Nature's Grasp in the defensive row. |
| Shaman | Elemental rebuilt around totems, Flame Shock and Lightning Mastery; Enhancement drops Flametongue Totem for Magma and keeps Lightning Bolt for five Maelstrom stacks; Restoration's Riptide and Mana Tide hints. Earthbind Totem and Nature's Swiftness in the defensive row. |

Spell IDs for new and Forever-only spells come from the pages' own spell links (Icy Veins' Forever database), rank 1 where known. They only translate names for other languages; check them with `/everfrost spellids`. Sniper Shot's link (7032) looked wrong, so it still matches by English name.

### Ambiguities in the November pages

- Elemental says to cast Chain Lightning "outside the Lightning Mastery buff window"; the hint keeps only the Clearcasting part.
- Retribution's seal swaps depend on weapon speed; the hint gives the slow-weapon case.
- Fire and Combat each describe two builds the addon can't tell apart; hints name the build.
- Survival's text swaps the Frost Trap and Freezing Trap names.
- Affliction puts the Curse before the Bane; Demonology and Destruction put the Bane first. Each list follows its own page.
