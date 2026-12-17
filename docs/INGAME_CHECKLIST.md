# In-game checklist

Simulated tests can't see the game. Before a version is tagged as a release, walk through this on
a low-level character (about 20 minutes) and record the result in `docs/HANDOFF.md` and the
changelog entry. Anything not checked ships as a beta tag (`v0.7.0-beta.1`), which CurseForge
labels as beta, or is named in the changelog as not seen.

Since 0.12, Everfrost notes many of these itself the first time they happen in game: run
`/everfrost proof`, or read the saved-variables file with `scripts/evidence.cjs` (see
[RELEASING.md](RELEASING.md)). That proves something was drawn or detected, not that it looked
right: the look, the wording and anything marked "by eye" below still need a person.

## Every release

1. **Loads cleanly.** Log in with Lua errors shown (`/console scriptErrors 1`). No error on login,
   on opening bags, or on `/everfrost`.
2. **HUD.** `/everfrost preview`: the spells are right for the character. Hover a spell: tooltip and
   hint. Unlock, drag the HUD, `/reload`, and it is where it was left.
3. **Detection.** `/everfrost status` shows the right class, tree and talent split.
4. **Combat.** Fight something: no errors; cooldown sweeps show; changes made in combat apply after.
5. **Bags.** An upgrade in the bags has a thin green border and a green percentage (see item 26),
   and its tooltip says Clear or Minor upgrade with a reason. A non-upgrade has none. Equip the upgrade: the highlight goes.
6. **Settings.** All four tabs open and fit; sliders and tick boxes work; the minimap button
   drags and opens settings.

## When gear code changed

7. **Quest rewards.** A quest with a choice of rewards: the best is marked, or the best seller in gold.
8. **Vendor.** An affordable upgrade is marked; one you can't afford says so in its tooltip.
9. **Empty slots.** Unequip a piece: the Gear Upgrades page counts it; no weapon shows on the panel.
10. **Group loot.** In a group, on a roll: Need pulses for an upgrade, Greed for a non-upgrade,
    and the pulse sits tidily on the round button.
11. **Armour.** Two pieces with similar stats and different armour: the tooltip mentions armour.

## Once

12. **Spell IDs.** Now collected automatically: `scripts/evidence.cjs` prints the IDs each
    character's spellbook had for guide spells with no ID on record. Add them to `baseIDs` in
    `addon/Everfrost/Core.lua` (`/everfrost spellids` still prints them in game).
13. **Levels 31–60.** On a higher-level character, the new abilities show once learned and plate or mail counts as wearable from 40.
14. **Key bindings and new characters.** Key Bindings > AddOns > Everfrost: show/hide the HUD, step through modes, and AUTO/ST/CLV/AOE each work. A new character starts with the size, opacity and HUD layout last used on another.
15. **Talent window.** Open talents (N) with a point to spend.
    - One talent is impossible to miss: a thick ice-blue outline, a pulsing ice-blue glow around
      it and the word NEXT above it, clearly different from the game's gold border on talents
      you already have points in. NEXT doesn't hide a neighbouring talent or its rank number.
      It is the next point of the Icy Veins build you can actually take. The icon and its rank number stay clear, and the game's own
      tooltip and clicks work as normal. `/everfrost talents` names the same talent.
    - Hover it: Everfrost lines say how many points the build puts there, at which levels, and
      "Your next point goes here" with its build pick number. Hover a talent you have finished,
      one outside the build, and a locked one: they say "Done", "not in the build" and why it is
      locked (a prerequisite, points needed in the tree, or a level).
    - Stage a point (click it, don't apply yet): the outline moves to the next pick within a
      moment. Undo or apply, close and reopen the window a few times: still one outline, never a
      thicker or doubled one.
    - With no points to spend, nothing glows; the summary says when the next point comes.
    - Switch to the other spec tab (dual spec): no outline there. `/everfrost talents off` clears
      it; `on` brings it back.
    - Spend a point off the build, or reset talents: the outline goes to the build's next point
      you can take, and if that is locked the tooltip on the suggested talent says why.
    If nothing shows, note the talent window's frame name (`/fstack`) and one talent's exact name.
16. **Resize.** Unlocked, drag the HUD's bottom-right corner: it grows and shrinks from the top-left, stays
    put after `/reload`, and the settings slider shows the same size. No corner while locked.

## Rotation HUD (first time, then whenever Combat.lua, HUD.lua or Main.lua change)

Use a Protection Paladin in a dungeon if possible, with `/console scriptErrors 1` and **enemy
nameplates on** (Interface > Names, or V).

17. **Out of combat.** The HUD is hidden, unless a buff is missing: without Righteous Fury or a
    seal, a small reminder icon shows. `/everfrost preview` shows the whole HUD; again hides it.
18. **NOW.** Pull something. A large icon with the ice-blue border; it changes as you play, with
    a soft pulse. `/everfrost status` ends with "Blizzard assistant: available" or the game's
    reason it isn't. Hover the HUD out of combat: the tooltip says where NOW comes from. Note
    whether NOW matches the spell the game's own Assisted Highlight would light up.
19. **Upcoming.** Three smaller icons to the right, sliding left when the first one becomes NOW. A
    spell you can't afford turns bluish grey; cooldown sweeps show on all icons. No Lua errors
    during a long fight.
20. **Automatic mode.** Pull one enemy: `Auto · Single target ~1`. Pull a pack of three or more: `Auto · AoE
    ~3` within about a second, and Consecration moves up. Kill all but one: back to single target about 1.5
    seconds later, not instantly flickering. `/everfrost enemies` in combat prints the estimate.
    If it shows `?`, note it: the game isn't sharing nameplate data in that place (boss fights,
    dungeons) and Everfrost stays on single target.
21. **Manual mode.** Click the mode text: Auto, Single target, Cleave, AoE in turn; it stays through several
    pulls. Right-click: back to AUTO. The key bindings do the same.
22. **Defensive row.** Below the track (Protection): Hammer of Justice, Divine Protection and the
    others you've learned, with cooldown sweeps; the big ones dimmed. Nothing flashes or nags.
    Tank layout always shows it; `/everfrost utility off` hides it in other layouts.
23. **Layouts.** Settings > HUD: Sliding Track, Classic, Minimal and Tank all show the same NOW
    spell; Minimal has two upcoming icons.
24. **Controller.** With gamepad mode on (or Steam Deck / ConsolePort): pick up the controller and
    use it. Within a second the HUD uses its saved position and grows (64 px NOW). Touch the
    mouse briefly: it doesn't flicker back. Use the keyboard properly: it returns to its own
    position and size. Move the HUD in each layout; both positions survive `/reload`.
25. **Clicks.** In combat, clicking or right-click-dragging through the HUD still turns the camera
    and selects enemies behind it. The mode text stays clickable.
26. **Upgrade percentage.** With simulator weights, a bag upgrade shows a green number such as `+48%` in the icon's
    bottom-right corner, readable against a busy icon and not clipped; a minor upgrade's is softer.
    An item for an empty slot says `NEW`. No arrow. The same on vendor buttons and quest reward
    icons. The tooltip's percentage matches the icon's.
27. **Hit and Crit units.** Find an item with "Improves your chance to hit by 1%" (or crit). Its
    tooltip verdict should treat that 1% as roughly 10 to 50 points of your main stat, not as one
    point and not as hundreds. If it looks wildly off, note the item: the client may report these
    stats differently from the tooltip.
28. **Stat weights page.** Settings > Gear & Loot > Stat weights (or `/everfrost weights`): 21
    stats in three columns, none overlapping or cut off; the source line names wowsims or says
    estimate. Type a new Stamina value and press Enter: the label turns gold, bag marks change,
    and the Gear & Loot page says "your own weights". Escape abandons an edit. Reset to defaults
    restores it. `/reload`: a saved change is still there.
29. **Need and Greed.** On a group loot roll for an upgrade, the Need button has a bright green
    glowing ring (pulsing for a clear upgrade) that you notice at once, and the item's icon in the
    roll window shows a green border and percentage. For an item you wouldn't wear, Greed has a
    steady gold ring. The rings sit around the buttons and don't spill over the item's name.
30. **Placing each layout.** Settings > HUD > Controller and keyboard: the controls fit without overlap.
    Press Place controller HUD. The HUD grows to controller size and can be dragged
    with the mouse even if it is locked; drag it somewhere, press Done. Do the same with Place
    keyboard HUD, somewhere else. Now fight with the controller, then with keyboard and mouse:
    the HUD sits where each was placed and never jumps to the middle of the screen. `/reload`:
    both positions are still there.
31. **Controller after the talent window.** Playing with a controller, with a talent point to
    spend: open talents, look at the NEXT highlight, spend the point, close the window with the
    controller. Movement, the D-pad and the face buttons all still work, and no "Interface action
    failed because of an AddOn" line appears in chat. Repeat after closing bags and a vendor.
32. **December guide refresh.** On a Balance Druid at level 10 or more, open talents: the NEXT
    highlight lands on a talent, and its tooltip names the same talent (Starlight Wrath, Moon and
    Stars and Dreamstate are the renamed ones). If no highlight shows, the game names them
    differently. On a Priest without
    Inner Fire, the HUD shows an Inner Fire reminder; with it up, the reminder goes. Healing as
    Discipline or Holy, Greater Heal shows after Heal once learned. `/everfrost spellids` lists
    Inner Fire and Greater Heal with IDs.

## Evidence and new spells (0.12)

33. **New spell.** Train a guide spell (or level into one): chat says "New spell: …" with its
    tip, once. Its HUD icon has a small NEW strip along the top that doesn't hide the icon, and
    the line under the HUD out of combat names it. If you didn't put it on a bar, chat says so a
    few seconds later; if the game placed it there itself, nothing. After three fights the NEW
    strip is gone. Logging in on an existing character announces nothing.
34. **Report box.** `/everfrost report`: a small box with one line, already selected; Ctrl+C
    copies it, typing doesn't change it, Escape and the close button shut it. With a controller,
    nothing gets stuck after closing it.
35. **Proof.** `/everfrost proof` after a fight lists the HUD in combat as seen. After `/reload`,
    the saved-variables file has an `evidence` section and `scripts/evidence.cjs` reads it.
36. **Likely upgrade.** On a Mage or Warlock, a bag upgrade shows `UP` (not a percentage) and its
    tooltip says Likely or Possible upgrade with the "Estimated weights" label. A Warrior still
    sees a percentage.
37. **Guide date.** Hover the HUD out of combat: the tooltip names your tree's page date.
38. **December 17 guides.** Enhancement Shaman's talent window marks Shamanistic Focus, then
    Anticipation, where the old build had Elemental Weapons. A Fire Mage with Arcane Blast sees it
    in the HUD's upcoming list above Fireball; an Assassination or Combat Rogue no longer sees Rupture.

## Four-tab UI and gallery refresh

39. **Rotation and HUD.** At two UI scales, check that the active gold tick, mode, role and
    enemy estimate fit. Compare automatic and manual guides, including a different detected
    tree. Open the picker with the HUD hidden. Check selecting, clicking outside and Escape.
    Switch Blizzard suggestions off and on. The source note should match the displayed NOW
    icon, with no overlap or internal error code. Check the fallback when unavailable.
40. **Nested pages.** Open Enemy detection from Rotation, Controller and keyboard from HUD
    and Stat weights from Gear & Loot. The parent tab stays selected. Back, a different tab
    or closing settings should end layout placement. Check the sliders and placement after reload.
41. **Talents and items.** Try a character behind the build and one with a blocked prerequisite.
    Check that the next available point and original guide levels are distinct. At 60, there is
    no promise of a level 61 point. Verify short item verdicts, weight sources, unscored effects
    and weapon partners. Check the full priority order under Gear & Loot.

### Replacement gallery order

Capture in Forever with other tooltip addons hidden. Use consistent scale and crops, exclude
player names and record the build used. Keep gallery uploads separate from testing.

1. Locked HUD during combat with a visible enemy estimate and separate defensive row.
2. Spell tooltip outside combat with NOW guidance.
3. Bag upgrades with a simulator percentage and a separate estimated UP example.
4. Need and Greed hints on standard roll buttons.
5. NEXT highlight and the talent tooltip.
6. Rotation with the guide and current source clearly visible.
7. HUD layout, size and opacity.
8. Gear & Loot with the stat order, plus the Stat weights page.
