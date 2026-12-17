# Everfrost — Spell Rotation & Gear Upgrade Guidance

**Built with new players in mind.** Everfrost started while playing alongside brand-new players and people trying WoW for the first time. It keeps basic spell rotation references and gear stat priorities close at hand while you learn your class.

A lightweight, standalone addon for **WoW Forever 1.60.1**, covering **levels 1–60, nine classes and 27 talent trees**. Built with AI assistance. No third-party addon libraries are required.

## What's new in 0.13.0

- **Four settings tabs.** Find enemy detection under Rotation, controller placement under HUD and stat weights under Gear & Loot. A gold tick marks the active choice.
- **Clearer spell suggestions.** The blue border marks NOW. The mode uses plain language, and settings explain whether Blizzard or Everfrost is suggesting a spell.
- **Shorter item tooltips.** See the verdict, why it matters and where the weights came from. Important notes about weapon partners and unscored effects stay visible.
- **Talent guidance.** See when you get your next point and which earlier guide picks you can catch up on.

Your saved settings carry over. The gallery shows edited previews. This update has passed simulated tests and still needs in-game verification. Use `/everfrost report` if you spot an issue.

## Included from 0.12.1

Every Icy Veins WoW Forever levelling guide and rotation page was rechecked on 17 December.

- **Enhancement Shaman talents:** the levelling build follows the 7 December update (Shamanistic Focus and Anticipation instead of Elemental Weapons, Improved Reincarnation, Convection). The other 26 builds are unchanged.
- **Fire Mage:** for the Combustion build, Arcane Blast (once for its buff) and Arcane Missiles with Missile Barrage now come before Fireball.
- **Assassination and Combat Rogue:** Rupture is out of both rotations (and Riposte out of Combat's). Assassination spends on Eviscerate from three combo points; Combat at five, or four with daggers.
- **Enhancement Shaman:** Lightning Bolt waits for five Maelstrom Weapon stacks, because casting it earlier resets your swing timer.

Not yet checked in game; please report anything odd with `/everfrost report`.

## Included from 0.12.0

- **New spells are introduced.** When you learn a spell your guide uses, chat names it once with the guide's tip, its icon on the HUD is tagged **NEW** for your next three fights, and Everfrost tells you if it isn't on your action bars yet. `/everfrost soon` lists guide spells your spellbook shows for later levels.
- **Honest numbers for estimated stat weights.** Mage, Warlock, Holy and Protection Paladin and Restoration Druid and Shaman have no simulator weights, only a stat order. Their upgrades now say **Likely upgrade** and show **UP** instead of an exact percentage.
- **Each guide shows its own date** in the HUD tooltip and `/everfrost status`.
- **`/everfrost report`** gives you one line to copy into a bug report on GitHub (no character, realm or account names).
- **`/everfrost proof`** shows which parts of Everfrost have been seen working in your game. It's kept in your saved settings and never sent anywhere.

Not yet checked in game; please report anything odd with `/everfrost report`.

## Included from 0.11.0

Every Icy Veins WoW Forever rotation and levelling page was rechecked on 6 December.

- **Protection Paladin:** Holy Wrath and Hammer of Wrath for when you're not the active tank.
- **Discipline and Holy Priest:** Greater Heal to land just after a big hit; Flash Heal kept for emergencies; an Inner Fire reminder for all Priests when it's missing.
- **Survival Hunter (melee):** Mongoose Bite and Strider Kick before Raptor Strike, plus a tip for melee weaving with Multi-Shot.
- **Fury Warrior** (Gore Drinker) and **Enhancement Shaman** (Improved Stormstrike resets) tips.
- **Talent builds:** seven levelling builds updated (Survival, Frost, Fury, Subtlety, Shadow, Balance, Enhancement), including the reworked Balance Druid tree.
- **Stat weights:** wowsims numbers refreshed after the 4 December hotfixes for Protection Warrior, Hunters, Shadow, Balance, Feral and Enhancement.

Not yet checked in game; please report anything odd.

## Included from 0.10.2

- **Safer with a controller:** the talent highlight is now drawn directly on the talent button and no longer adds anything inside the game's talent window. Forever's built-in controller navigation reacts when an addon adds a frame to an open window, which can leave the controller stuck in menu navigation until a reload. If your controller stopped responding after opening talents, please update.

Not yet checked in game; please report anything odd.

## Included from 0.10.1

- **The HUD no longer jumps to the middle of the screen when you pick up a controller.** The controller layout starts where you put the keyboard one.
- **Place each layout separately:** Settings → HUD → Controller and keyboard has **Place keyboard HUD** and **Place controller HUD** buttons. Pick one and drag the HUD with the mouse; it stays on that layout until you press Done or close settings.
- **Much bolder Need and Greed marks:** a bright green glowing ring on Need for an upgrade (pulsing for a clear one) and a gold ring on Greed for an item you wouldn't wear. The item's icon in the roll window shows the same green border and percentage as an upgrade in your bags.
- **A talent pick you can't miss:** the next talent in the build has a thick ice-blue outline, a pulsing glow and the word NEXT above it, instead of a thin gold outline that looked like the game's own border.

The 0.10.1 changes have not been checked in game yet either.

## Included from 0.10.0

- **Measured stat weights:** gear is now scored with numeric stat weights for your spec instead of a simple "this stat beats that one" order. Seventeen talent trees use the weights published by the [wowsims Forever simulator](https://wowsims.com/forever): Arms, Fury and Protection Warrior, all Rogue and Hunter trees, Retribution, all Priest trees, Balance, Feral (Cat and Bear), Elemental and Enhancement. They are level 60 raid values, so treat them as a guide while levelling; Everfrost adds a small allowance for Stamina and armour. No simulator publishes weights yet for Mage, Warlock, Holy and Protection Paladin, Restoration Druid or Restoration Shaman, so those keep an estimate from the Icy Veins stat order, and say so.
- **A green percentage replaces the upgrade arrow:** bag, vendor and quest-reward upgrades show how much better they are, such as **+48%**, in the icon's corner. An item for an empty slot says **NEW**.
- **Your own stat weights:** Settings → Gear & Loot → Stat weights (or `/everfrost weights`) lists the value of every stat for your spec, says where the numbers come from, and lets you change them. Changes save per character and per spec; Reset to defaults undoes them.
- Off-hand weapons are scored at the off-hand's own value where the simulator gives one. Hit, Crit, Haste, Dodge and Parry are valued per 1%, as items show them.

The 0.10.0 changes have not been checked in game yet either.

## Included from 0.9.0

- **Rotation HUD:** the reference panel is replaced by a compact HUD. A fixed **NOW** icon shows the spell to press, from Blizzard's own rotation assistant where the game offers it, otherwise the top guide spell that's ready. Up to six upcoming spells slide towards it in guide priority order. Layouts: Sliding Track, Classic, Minimal and Tank. Combat-only by default, with a preview to place it; clicks pass through in combat.
- **Automatic single target, cleave and AoE:** an estimate from enemy nameplates switches at 2 and 3 enemies (adjustable per spec) and shows as `~3`, or `?` when the game won't share it. Click the mode, use `/everfrost mode` or a key binding for AUTO, ST, CLV or AOE.
- **Controller and keyboard layouts:** the HUD follows the game's input style (gamepad mode, Steam Deck, ConsolePort): bigger icons above the gamepad bars, and each layout keeps its own position and size.
- **Defensive row:** interrupts, taunts and defensive cooldowns, on by default for tanks; big cooldowns are marked situational, never urgent. Missing buffs such as Righteous Fury show as a reminder out of combat.
- **All 27 rotations re-read** from Icy Veins' new rotation pages (24 November 2026). Protection Paladin gets Holy Shield; every tree changed.
- **Gear marks reworked:** one scoring engine for bags, loot rolls, quest rewards and vendors, with clear and minor upgrades, sidegrades and downgrades. A thin green border replaces the glow. Tank scoring focus: Balanced Tank, Survivability, Threat or Solo Levelling. Two-handers are compared with weapon and shield together. The best quest reward is labelled **Recommended**.
- **Talent highlights fixed:** the next build talent you can actually take, with the reason when a pick is locked.
- **Settings** gained separate pages for layout and detection in this version. In the new four-tab window, use Rotation → Enemy detection and HUD → Controller and keyboard.

The 0.9.0 settings, HUD (out of combat) and tooltips have been seen in game; the HUD in combat, the enemy estimate and controller layouts have not.

## Included from 0.8.0

- **Talent recommendations:** Everfrost now knows the Icy Veins levelling talent build for all 27 trees, point by point from level 10 to 60. In the talent window the talent to take next is highlighted, and each talent's tooltip says how many points the build puts there and at which levels. The panel's hover text, the Specialisation settings page and `/everfrost talents` name your next talent. `/everfrost talents off` turns it off. Everfrost never spends points for you.
- **Resizable panel:** drag the corner of the rotation panel to make it bigger or smaller.

## Included from 0.7.0

- **Levels 31 to 60:** guides and gear hints now run to level 60, following Icy Veins' updated levelling guides. Each new ability shows once you've learned it.
- **Armour counts for every spec,** and plate or mail counts as wearable from level 40.
- **Equip effects count:** "Increases damage and healing done by magical spells and effects" and similar passive lines are scored (English clients).
- **Tidier upgrade highlight:** a thin outline on the slot's edge and a gentle pulse; Need and Greed buttons pulse without a box around them.
- **Key binding** to show or hide the panel, and new characters start with your panel size and opacity.
- **Smoother at login and when zoning.**

## Included from 0.6.9

- **Clearer spec menu note:** below level 10, the Choose a Spec menu now says "Full stat priorities need talents."

## Included from 0.6.8

- **Gear hints from level 1:** below level 10, each class uses a short starter stat list. These are Everfrost's own estimates, not guide rankings. Talent-based priorities still start at level 10.
- **Best quest reward:** quest screens mark the best choice, or the one that sells for the most if none is an upgrade. You still pick the reward.
- **Merchant upgrades:** vendors highlight upgrades you can afford, and tooltips say when you can't yet.
- **Plain-word tooltips:** for example, "Better because it has more Strength".
- **Empty slot reminders:** settings counts empty armour slots, and the panel mentions it if no weapon is equipped.

## Included from 0.6.7

- **Need/Greed highlights:** fixed so they reach Forever's loot-roll buttons, and hiding the UI no longer removes the highlight from an open roll.
- **Fairer gear scores:** Attack Power now counts properly for Agility specs such as Rogues, plain wands count for Priests, Mages and Warlocks, and a second copy of a Unique-Equipped item is no longer flagged as an upgrade.
- **Steadier bags:** bag buttons keep their glow when bags open, the glow keeps pulsing through bag changes, and rescans do less repeated work.
- **Tidier interface:** the Survival role button stays hidden until it can change something, and the interface uses Australian spelling.

## Included from 0.6.6

- **Armour upgrades:** more armour now counts as an upgrade when you lose no useful stats, so a plain mail belt beats a plain leather one instead of showing "No useful stats". These items also highlight **Need** on group loot. (From 0.7.0 armour counts in every comparison.)
- **Green up arrow:** bag upgrades now show a green up arrow alongside the glow.

## Included from 0.6.5

- **Tidier text:** the panel header and settings footer share one format ("Elemental Shaman", "Level 18 / Auto", "Shaman / Level 18"), help text uses two consistent greys, and the "start at level 10" note no longer repeats in item tooltips once your gear is being scored.

## Included from 0.6.4

- Brings the 0.6.3 improvements below to CurseForge. The 0.6.3 upload was rejected for a packaging mistake (an extra repository file); addon behaviour is the same.

## Included from 0.6.3

- **Subtlety Rogue gear fix:** Attack Power was counted twice and could beat Agility. Upgrades now follow the guide's order, with Agility above Attack Power.
- **Lighter background work:** bags are no longer rescanned whenever item details load for characters whose gear isn't scored yet (below level 10 or no talent tree). Turning gear highlights off now skips item reading entirely.

## Included from 0.6.2

- **Cleaner specialisation menu:** the panel title opens **Choose a Spec**, with compact single-line choices. Automatic shows the detected tree inline. Repeated descriptions and the generic saved-choice footer are removed; level-10 and combat notices appear only when relevant.

## Included from 0.6.1

- **Adjustable panel opacity:** open `/everfrost` → Rotation Panel and choose 10%–100%. Changes apply immediately and save per character. `/everfrost opacity 60` sets 60%; settings, guide menus and tooltips stay readable.
- **Native WoW styling:** the compact rotation reference now uses WoW dialog textures, gold title text, standard buttons and quickslot spell borders. Position, size and guide choices are preserved; Reset position & size retains opacity.

## Included from 0.6.0

- **Native-style settings:** type `/everfrost` or use the minimap button or the game's AddOns settings launcher. Specialisation, Rotation Panel and Gear Upgrades tabs keep the controls together.
- **Clearer upgrade hints:** a prominent border fades in and out in the item's rarity colour. Tooltips show **UPGRADE**, the estimated score change and any required weapon partner. Passive equipment is no longer rejected for lacking a usable action.
- **Levelling gear guidance from level 10:** keep the general Levelling spell guide while the active talent tree with the most points determines your gear priorities. Manual specialisation choices can override detection. Talent-based priorities start at level 10; spell guides remain available from level 1.
- **Corrected Forever talent detection:** use the native talent window's trait-group totals, refresh after talent changes and show the detected split in settings. Ties, unspent points and unavailable data leave Levelling gear unscored.

## Rotation HUD

- A fixed NOW icon (Blizzard's rotation assistant where available, otherwise the top guide spell that's ready), with upcoming spells in guide priority order and native cooldown sweeps.
- Automatic single target, cleave and AoE from an enemy-nameplate estimate, or a manual mode that stays until you change it.
- Separate controller and keyboard layouts, four HUD layouts, and a defensive and utility row for tanks.
- Learned-spell-aware, with automatic class, level and talent-tree detection, plus Automatic, Levelling and manual specialisation choices, and healing, Feral and Survival role views.

Forever hides much of combat from addons, so the upcoming icons are a priority, not a promise, and the enemy count is an estimate. Everfrost never casts, rolls or clicks for you.

## Gear upgrades and Need/Greed

Standard bag items get a thin green border and a green percentage (such as +48%) or UP for estimated trees when their estimated stat score beats an equipped replacement. Below level 10 this uses a simple starter priority for your class; from level 10 it uses stat weights for your talent tree: measured by the [wowsims Forever simulator](https://wowsims.com/forever) for 17 trees, and an estimate from the guide's stat order for the rest. You can change any weight under Settings → Gear & Loot → Stat weights. Tooltips explain why in plain words. Armour counts for every spec, and passive "Equip:" effects such as extra spell damage and healing are scored too. Hover for the verdict, reason and weight source. Gear & Loot shows the full stat order. Rings and trinkets consider both slots. Complete one-hand/off-hand combinations can compare against two-handers; pair tooltips name the partner, and **both items must be equipped** for that recommendation to apply.

Quest screens mark the best reward choice, or the one that sells for the most if none is an upgrade. Merchants highlight upgrades you can afford. You still choose and buy for yourself. Settings counts empty armour slots, and the panel reminds you if no weapon is equipped.

Standard dungeon and raid loot-roll windows highlight **Need** for estimated upgrades and **Greed** for known non-upgrades or class-irrelevant items. Disabled choices are respected. You choose and click the roll, following your group's loot rules. Missing or restricted data stays unscored; refreshes defer during combat. Custom bag/loot replacements are not integrated.

Priorities are informed by [Icy Veins Forever guides](https://www.icy-veins.com/wow-forever/) and manually maintained. The 27 stat orders were checked on November 11, 2026. Numeric weights are Everfrost estimates, not Icy Veins simulation weights or guaranteed best-in-slot results. Weapon speed, dual-wield penalties, procs, set bonuses, enchants, sockets and hit caps are not simulated.

## Getting started

Install through CurseForge or extract the release ZIP's `Everfrost` folder into `Interface/AddOns` while the game is closed. Keep the folder and saved-variable names as Everfrost; existing Everfrost preferences remain per character.

- `/everfrost` — open settings.
- `/everfrost preview` — show the rotation HUD out of combat to place it.
- `/everfrost mode auto` / `st` / `cleave` / `aoe` — rotation mode.
- `/everfrost layout track` / `classic` / `minimal` / `tank` — HUD layout.
- `/everfrost gear` — print the current stat order; add `on` or `off` to toggle hints.
- `/everfrost minimap on` — restore a hidden minimap button.
- `/everfrost refresh` — refresh cached metadata outside combat.
- `/everfrost status` — report class/spec/level, cached talent totals and detection source.

Left-click the minimap logo for settings, right-click to show or hide the HUD, or drag it around the minimap. The four tabs are Rotation, HUD, Gear & Loot and Talents. Open Rotation → Enemy detection or HUD → Controller and keyboard for more controls.

## Releases and verification

The original **0.5.0** introduced gear guidance. Consolidated **0.5.1** includes the guide selector and complete weapon-pair comparisons. **0.6.0** adds the settings window, rarity-colour pulse, clearer tooltips, level-10 guidance and native talent-detection fixes. **0.6.1** adds panel opacity controls and native WoW panel styling. **0.6.2** tidies the specialisation picker into a compact single-line menu. **0.6.3** fixes Subtlety Rogue Attack Power scoring and reduces background bag scans; it reached CurseForge as **0.6.4** after a packaging fix. **0.6.5** tidies status text, grey text and repeated tooltip notes. **0.6.6** counts more armour as a tie-break and adds a green up arrow to bag upgrades. **0.6.7** fixes Need/Greed highlights on Forever's loot-roll buttons, bag tracking and several gear-score cases. **0.6.8** adds starter priorities below level 10, quest reward and merchant marks, plain-word tooltips and empty slot reminders. **0.6.9** clarifies the spec menu note below level 10.

**0.7.0** extends guides and gear hints to level 60, counts armour and Equip effects, and tidies the upgrade highlight. **0.8.0** adds talent recommendations in the talent window and a resizable panel. **0.9.0** replaces the panel with a rotation HUD (automatic single target, cleave and AoE; controller layouts; a defensive row), re-reads all 27 rotations, reworks gear marks and fixes talent highlights. **0.10.0** scores gear with simulator stat weights, shows upgrades as a green percentage and adds a stat weights page. **0.10.1** lets you place the keyboard and controller HUD separately and makes the Need/Greed and talent marks much bolder. **0.10.2** draws the talent highlight without adding frames to the game's talent window, for controller players. **0.11.0** rechecks every guide (December 6), updates seven talent builds including the reworked Balance tree, and refreshes the simulator stat weights.

Lua 5.1 syntax and simulated-client regression tests pass. User testing confirmed the passive-equipment glow fix, rarity pulse, settings layout, armour tie-break and the earlier green arrow. The 0.10.1 layout placing and bolder marks, the 0.10.0 stat weights, upgrade percentage and stat weights page, the 0.9.0 HUD in combat, the 0.8.0 talent recommendations and resize corner, the 0.7.0 changes (levels 31–60, armour and Equip-effect scoring, the new highlight) and the 0.6.8 quest and merchant marks have not yet been checked in game. English guidance; some Forever-specific spells depend on English spellbook names.

**MIT licensed. Third-party addon-manager distribution is enabled.** Everfrost is independent and is not affiliated with or endorsed by Blizzard, Icy Veins or OpenAI.

[GitHub source and full documentation](https://github.com/mckenna654/Everfrost) · [Latest GitHub release](https://github.com/mckenna654/Everfrost/releases/latest) · [Report an issue](https://github.com/mckenna654/Everfrost/issues) · [Gear scoring details](https://github.com/mckenna654/Everfrost/blob/main/docs/GEAR.md)
