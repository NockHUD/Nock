# Nock — Changelog

A combat HUD for Hunters on TBC Classic Anniversary realms.

## 2.1.9

### WoW Forever

- **Tracking in dungeons and raids**: where the game hides a mob's type, Nock now works it out (from your spells' and items' range checks, the mob's model, a list of names and, if needed, a quiet whisper to yourself), so the tracking square and the auto-switch work on dungeon trash too. A new key binding, "Switch tracking to target" (or /nock track), switches it in one press. The detection comes from AppelSwingsForever, with the author's permission. Settings under Utilities → Tracking wheel.
- **Ammo switcher**: a new Ammo page in the sidebar. A small ammo button shows the arrows or bullets you have loaded; hover it for a pop-out of the other ammo in your bags and click one to load it, in combat too. Pick a boss ammo and an everyday ammo and Nock loads the boss ammo when you target a raid boss or a pull countdown starts, then the everyday ammo again when the fight ends, so the expensive ammo is saved for bosses. Idea by Adrym (Adam) and FunDinosaur — thanks!

### Both clients

- **A profile per spec**: with dual spec, Profiles → Dual spec lets you pick a profile for your Primary and your Secondary spec, so a melee and a ranged layout can each have their own HUD. Nock swaps profiles when you change spec. By request.

### WoW Forever

- **Melee hit and Windfury sounds**: under Alerts → Sounds → Weaving, a clip of your choice can play when your own melee swing lands and when Windfury procs, so you hear a weave land. Misses, dodges and parries stay quiet. Off by default.
- **Sniper Shot on the range finder**: with Sniper Shot talented, the range finder gets a Sniper step for the stretch only Sniper Shot reaches, and the weave helper's text reads "SNIPER SHOT" there instead of out of range.
- **Auto Shot fires through Sniper Shot**: the swing bar no longer stops at the wind-up mark during Sniper Shot's long cast, and the shot lands on the mark again.

### Both clients

- **What's new after an update**: the first time you log in on a new Nock version, a window lists what was added and changed for your client since the version you had, each entry's headline with its full notes a click away. It shows once and stays shut after you close it. Reopen it any time with /nock news or the What's new link next to the version in the settings window, or switch it off on the General page.

## 2.1.8

### WoW Forever

- **Pet buffs bar**: your pet's short buffs (Mend Pet, Feed Pet, Frenzy and anything else lasting a minute or less) get a bar of their own above the buff row, with the game's own countdowns, in combat too. Permanent buffs such as Spirit Bond stay out. On by default; switch it off, change the icon size or move it under Nock HUD → Buff Row → Pet buffs.
- **Frenzy tile**: a new Cooldown Grid tile for the Frenzy talent, greyed while the proc is down and lit with its countdown while it is up. Add it from the grid's catalog.
- **Two-key weave key**: Utilities → Weave key has a second style with an In key and an Out key. In runs you forward and Raptors, letting go stops you. Out runs you out, kicks and turns the camera, and letting go faces you back and shoots. The four macros are yours to edit, with quick fills to start from, and Quickstart has a Two keys recipe. The camera turn now happens on the press that runs you out, so a Raptor on cooldown no longer costs you the turn, and there is no turn away from a dead target.
- **Auto Shot fires through Aimed Shot and Multi-Shot**: as it does in the game, the swing bar no longer holds the shot while you cast either. The held shot is also smoother: spamming Auto Shot never slows the fill, and a press that brings the shot sooner glides the bar onto it. Much of this comes from AppelSwingsForever, with the author's permission.
- **Hawk bars on the tile**: a Summon Hawk tile on the Cooldown Grid shows one bar per hawk, each draining over its 18 seconds, instead of the count. On by default. It only shows on a Summon Hawk tile, which you add from the grid's catalog; switch it off under Nock HUD → Cooldown Grid → Grid.
- **Breath, fatigue and Feign Death timers** on the cast bar fill and drain smoothly instead of twitching, a refill when you surface fills up instead of jumping, and they read in whole seconds.

## 2.1.7

### WoW Forever

- **Binds / Grounded**: a new page under Utilities makes press/release key binds, the way the Grounded addon did. One key runs one macro when you press it and another when you let go, so a spell that is not ready never blocks the next one the way a single macro does (Raptor Strike on press, Mongoose Bite on release, say). Make as many as you like: the list shows each bind's key and the icons of the spells it casts, the macros save as you type, and a key that chat, the game menu, another bind or the weave key already uses is refused with the reason. By request.
- **Breath, fatigue and Feign Death on the cast bar**: a new switch under Nock HUD → Size & Elements → Cast bar (off by default) shows these timers on Nock's cast bar while you are not casting, in the game's own colours, and hides the game's bars. A cast takes over and the timer comes back after it. By request.
- **Trinkets on the cooldown grid**: Trinket 1 and Trinket 2 tiles show whatever you have equipped in each slot and its cooldown, in combat too. Swap a trinket and the tile follows. By request.
- **Traps share their cooldown**: as in the game, every trap now starts the cooldown of all of them, so one trap tile on the grid is enough. By request.
- **Cooldowns out of combat**: Feign Death's tile (and sometimes others) stayed empty out of combat and only showed once a fight started. Cooldowns are now read whenever the game updates them, and through the rank you actually cast.
- **Hunter's Mark in dungeons and raids**: where the game hides which mob is which, the mark icon now shows the game's own mark on your target, with its real time left, after you switch away and back.
- **No Trueshot Aura warning on a flight path.**

### Both clients

- The TBC and Forever addon files now carry the same version number again (2.1.6 shipped two of them as 2.1.5).

## 2.1.6

### Both clients

- **Spacing between warning squares**: a new Spacing slider under Alerts → Warnings → Appearance sets the gap between the squares when several warnings are up. The default is the gap you have today, so nothing changes unless you move it. By request.

### WoW Forever

- **Multi-Shot cast bar is back**: the live client reports Multi-Shot as having no cast time, so its bar never showed. The bar now runs from your press until the arrow leaves, and follows your haste from your own shots.
- **Hunter's Mark survives a target switch**: in combat, switching away from the mob you marked and back again showed it as unmarked. The mark now comes back with its real time left. In dungeons and raids the game hides which mob is which, so there it still shows as unmarked after a switch.

## 2.1.5

### WoW Forever

- **Profiles no longer reset on launch**: if another addon shipped a newer copy of the AceDB library (RXPGuides does), a profile you selected or imported was saved where Nock did not look for it, so every launch dropped you back on Default. Your selection and per-character data now follow your character itself, whichever addons you run. The first launch finds a profile that was stranded this way, restores it and tells you in chat; your Default profile stays in the Profiles list. On Anniversary the per-character data moves over the same way, with no visible change.
- **Held Auto Shot on the swing bars**: when a shot cannot start its wind-up (you are moving, jumping or casting, or the target is out of range), the bar now holds at the wind-up line and dims instead of running on to a shot that will not fire, then runs one wind-up from the moment you can shoot. Works on the React, Fluffy and Classic bars, the inverse bar included.
- **More of what moves the swing bars**: getting up from Feign Death and swapping your ranged weapon restart the reload, Quick Shots shortens the reload it lands on, and a parry cuts your main hand swing.
- **Hide idle swing bars**: a new switch under General → Visibility (off by default) hides the Auto Shot and melee bars between fights. A bar stays while its swing is running or that attack is switched on, so a shot started before the pull still shows. Their space stays reserved so the HUD does not move at a pull, and they always show while frames are unlocked or practice mode is on. By request.
- **AUTO SWAP warning**: an optional square (off by default, under Alerts → Warnings) for when the game's Auto Attack/Auto Shot option is on, which swaps between Auto Shot and melee by range on its own and works against weaving. To turn that option off: Options, Combat, scroll to the bottom and untick it.
- **/nock probe windup** also logs melee on and off, range changes and that game option, for bug reports.

## 2.1.4

### WoW Forever (beta)

- **Auto Shot wind-up mark**: the mark drifted (reported as marks sitting about a third of the way into each half of a converge bar). The band behind it was a running maximum of interrupt reads, and one read taken from a fresh Auto Shot press on a new target set the mark a second and a half early for good. A dummy session settled the model: the wind-up scales with your reload, and the server retries a held shot every half second. Nock now reads the wind-up from your own pulls, as a share of the bar: Auto Shot pressed on an idle bar while standing still, and the time to the first shot. The share is kept per character and per ranged weapon and only moves when your pulls say so, so a new weapon steps it once and nothing creeps. The mark, the inverse auto bar's second phase and the cast-bar wind-up are there from the first frame, with a stand-in until your first pull. Reads saved by 2.1.3 are dropped at login. /nock probe windup script walks a five-leg dummy run for bug reports, and /nock probe windup now reads it back with a haste verdict.
- **Sting tiles: grey until applied**: a new Grid option (off by default). Your sting's tile is greyed out while the sting is not on the target and lights in full colour the moment it lands, so the grid tells you what is missing rather than what you have. Its swipe then drains as the sting runs out instead of filling like a cooldown. The timer stays the client's own. By request.
- **Range colours**: a new option under Range text on the strip (off by default): Text colours the bracket on the weave strip the way the Range Finder colours its segments (8-20 teal, 20-30 blue, 30-35 indigo, 35-40 purple, out of range red); Bar background puts that colour behind the whole bar instead. The weave words and the sweet spot's green keep their own look. The five colours are pickers under Skin → Range colours (Advanced), and the Range Finder reads the same ones. By request.
- **Melee bar with the weave cue off**: with Weave cue takes over the melee bar off, the melee bar no longer shows the stage words in small text; the weave strip is the cue, and the Weave helper switch owns the strip and the leg learning only. The weaving quickstart says NO CUE when both the melee-bar cue and the strip are off.

## 2.1.3

### Both clients

- **Settings: Step aside**: a new footer button hides the settings window without closing it, so you can drag the HUD into place and come straight back to the page, tab and search you were on. A pill at the top of the screen brings the window back and carries a Lock / Unlock frames toggle of its own; the lock is otherwise left as you had it. The same cycle (open, step aside, back) is on a keybinding, Settings: open / step aside / back, under Key Bindings → Nock.

### WoW Forever (beta)

- **Auto Shot wind-up**: the client now has a wind-up before each Auto Shot, and the game reports nothing about it, so Nock measures it from your own shots: a move that begins inside the wind-up interrupts it, and from those interrupts Nock learns where the wind-up starts (the game's 0.5 s plus your latency, so about 0.6 s). The wind-up mark on the Auto Shot bar and the inverse auto bar's second phase move to the measured spot (the spell-queue window stands in until the first measurement), and the React cast bar shows the wind-up the way it does on TBC: standing still it runs up to the shot; after a late stop it runs from the stop. Moving before the mark is free; moving past it holds the shot until about a second after you stand still again. The measurement is kept per character. Auto Shot wind-up on cast bar (Nock HUD → Size & Elements) switches the cast-bar part off, which you will want with the inverse auto bar, since the two would show the same window twice; the switch now sits in Simple mode. /nock probe windup shows what Nock measured, for bug reports.
- **Learned spells only**: a new Grid option (off by default) leaves a cooldown tile out of the grid while you have not trained its spell, instead of showing it greyed; the row closes up, and the tile returns the moment you learn the spell. The cooldown board still lists the spell, greyed, so it can be placed ahead of time. By request.

## 2.1.2

### Both clients

- **OmniCC GODMODE**: Nock's own timer digits now stand down when OmniCC GODMODE is loaded, as they already did for OmniCC, tullaCC and ncCooldown, so you no longer get two countdowns on the same icon.

### WoW Forever (beta)

- **Eyes of the Beast pulse, out of combat**: a new option, Also out of combat (Alerts → Eyes of the Beast pulse, off by default), shows the pulse bar while you channel Eyes of the Beast outside combat too.
- **Eyes of the Beast pulse follows the pet's beat**: the countdown now starts when you begin the channel and keeps running through the pull and after combat ends, which is what in-game measurements showed. If your bar falls out of step right after a pull, the new Restart at the pull option brings back the old behaviour. A /reload mid-fight no longer leaves the bar empty until a resync, and /nock pulse log shows what the timer saw for bug reports.
- **Fix: Lua error after leaving Eyes of the Beast**: with a sting timer on the cooldown grid, exiting Eyes of the Beast after a kill could throw "calling 'SetFont' on bad self". The sting countdown is now left alone once the game has taken it over.

## 2.1.1

### WoW Forever (beta)

- **Pet abilities in the cooldown grid**: a new Pet tab on the cooldown board lists the abilities of all your pets, active and stabled: Bite, Claw, Dash, Prowl, Growl, Swipe and the rest, one chip per ability whatever its rank, with its cooldown and which of your pets have it. Abilities the pet you have out has not learned yet are greyed and marked "not learned", but can still be placed. A placed pet tile shows on the HUD only while your summoned pet knows that ability: swap to a pet without it, or dismiss your pet, and the tile hides and the row closes up; call it back and the tile returns. Timers work in combat, in the open world and in dungeons. /nock petcd shows what Nock reads from your pet, for bug reports.
- **Range text on the weave strip**: a new option, Range text on the strip (Nock HUD → Size & Elements, and the Weaving quickstart), hides the Range Finder and puts its text on the weave strip's bar instead. Out of range it reads OUT OF RANGE, in range it names your bracket (8-20, 20-25, ...), and the weave words (dead zone, melee, sweet spot, the stages) take over as soon as a weave starts. Off by default.

## 2.1.0

### Both clients

- **Cooldown grid tile size**: the Icons card on the Grid tab (Advanced) now sets the size of the tiles. Top row height, whether the top row fills the HUD width or keeps a tile width of your choice (centred), and the height and tile width of the rows under it; FluffyHUD's row gets its own height. Unset, the grid looks as before. A width the HUD cannot fit fills it instead, icon zoom crops the art to any shape, and the HUD below moves to make room. By request.
- **Cast bar, pixel-exact**: the React cast bar is laid out in whole screen pixels, like the rest of the HUD, so its fill now meets the right border at any UI scale and its seams stay one pixel.

### WoW Forever (beta)

- **Eyes of the Beast pulse timer**: while you control your pet with Eyes of the Beast, it pulls nearby mobs on a fixed beat counted from the pull. A new row stacked on the React cast bar counts that beat down in combat while Eyes of the Beast is channelled, so you can time your moves between pulses. Right-click it, or type /nock pulse, to resync when the pet's pulse drifts. The interval is 5.6 s by default and adjustable. Off by default: Alerts → Eyes of the Beast pulse. After the "EotB Pet Combat Pulse" WeakAura by Rubot; by request.
- **Trueshot Aura warning**: an amber TSA square when Trueshot Aura is talented but not on you, or has under a minute left on its 30 minutes (the square then counts it down; the lead is a slider, 0 turns it off). In and out of combat, so it shows before the pull; a Where setting limits it to dungeons and raids, or raids only. The game hides your auras in combat, so there Nock goes by your own casts and the buff's 30 minutes: casting it clears the square, /cancelaura Trueshot Aura brings it back, and a right-click on the buff is seen when combat ends. Alerts → Warnings → Combat. By request.
- **Active timers on Rapid Fire, Bestial Wrath and Deterrence**: like the racials, these cooldown tiles now light up with their buff's countdown before the cooldown takes over. Bestial Wrath's is read from your pet.
- **Aspect after /cancelaura**: cancelling your aspect with /cancelaura in combat now clears it from the HUD at once, instead of when combat ends.

## 2.0.12

### Both clients

- **Redtuzk corner icons**: a second look for the React HUD's corner icons (Size & Elements → Corners → Corner icon style). "Nock" keeps the corner squares; "Redtuzk" draws wide rectangles centred above the cluster: your aspect in the middle, joined by Hunter's Mark only while it is on your target, the pair growing out from the centre. Each style keeps its own dragged positions, and the mark previews while the HUD is unlocked. Idea and look by redtuzk.
- **Latency zone on the cast bar**: an optional red zone at the right end of the React cast bar, as wide as your latency, the way Quartz shows it. Once the fill reaches it, a move or your next press arrives at the server after the cast has already landed. Channels and the Auto Shot wind-up get none. Off by default: Size & Elements → Cast bar → Latency zone; colour under Skin.
- **Crisper borders**: bars and tiles that share a border now always draw exactly one pixel of it, at any UI scale. Before, some scales hid the line entirely (and cut a pixel off the tile, so a grid row looked clipped by the one above) or drew it doubled. Fixed across the React grid, the React and Fluffy bar stacks, the Fluffy cooldown row, the buff row and the pet lamps.

## 2.0.11

### Both clients

- **Mana bar text without the % sign**: the mana bar text dropdown (Classic, React and Fluffy HUD) has a new choice, "Percent, no % sign", which shows 73 instead of 73%. The default is unchanged. By request.
- **Smaller count on the tiles**: the number in a tile's bottom-right corner (stack counts, item counts, the new hawk count) is drawn a little smaller than the tile's timer, so the two no longer crowd each other.

### WoW Forever (beta)

- **Summon Hawk count on the cooldown grid**: the Hawk tile and the combined Arcane + Hawk tile show how many hawks you have out, 1 or 2, in the tile's corner. The game reports no count for them, so Nock keeps its own from your casts: each hawk counts for its 18 seconds, two at most. A hawk that dies early stays counted until its time is up.

## 2.0.10

### WoW Forever (beta)

- **Auto Shot delay readout**: the +0.00 late-shot readout now works on Forever. After every Auto Shot it shows how much later than the bar's due moment the shot fired, green on time, yellow from 0.10 s, orange from 0.25 s, red from 0.50 s; it rests at 0 out of combat and the first shot of a fight only sets the baseline. A melee hit that restarts your reload is measured from the restart, not counted as a clip. Off by default: Bars → Delay readout, which also holds its own font, size, thick outline, anchor (left, centre or right of the Auto Shot bar) with pixel offsets, and the four colours. After AppelSwingsForever's clip timer (thanks Appel!).
- **Wrong-tracking warning inside instances**: the amber TRACK square now fires in dungeons and raids too. The game hides creature types from addons there, so the client itself draws the square from the hidden name through a set of picture fonts; Nock only decides when the warning is allowed to show (Improved Tracking, a live hostile target, the gate, the Track spell learned and not on). English clients only.
- **Tracking auto-switch**: Utilities → Tracking wheel → Automatic. With the switch on, targeting something hostile out of combat casts the Track spell its creature type wants. One switch per target, so a tracking you pick by hand afterwards stays; a new target must hold a moment first, so tabbing through a pack never fires a cast per mob. Never in combat (every switch is a cast); the end of combat arms one switch for the target you are left with. Not while casting, stealthed or Shadowmelded, and not inside instances, where the warning above shows what to pick and the wheel does the rest. Off by default.

- **Inverse Auto Shot bar**: a fourth fill direction for the Auto Shot bar on the React and Fluffy HUDs (Bars → Fill direction → Inverse). The two halves are full at the shot, drain to the centre over the reload, then grow back out in a wind-up colour and are full again at the release. The wind-up colour is a swatch under Skin (red by default). The wind-up mark is not drawn in this mode since it would sit on the centre; the Steady and Multi-Shot ticks keep their places on the drain.

## 2.0.9

### WoW Forever (beta)

- **No HUD**: General → Visibility → HUD switches off the cluster and everything glued to it (bars, Range Finder, cooldown grid, cast bar, pet row, corner icons and buff row). Nock then runs for its alerts and tools alone: warnings, the aggro flash, range cues, the eating pill, the aspect ring, the tracking wheel, the weave key and the camera flip keep working. The setup wizard offers it as a "No HUD" choice.
- **Sweet spot on the weave strip (thanks sldo23!)**: the strip turns green and reads SWEET SPOT while you stand in the rest band, the narrow stretch just outside the dead zone where Auto Shot already reaches (about 8 to 10 yd). It lights the moment you are there and gives way to the glide while you run toward the target.
- **Aspect ring: no-mana tint.** A learned aspect you lack the mana for is painted in the cooldown grid's no-mana blue, so you see it before you flick. Always on.
- **Tracking wheel: tiles no longer overlap.** The eight tiles sit on a wider ring of their own, so the hovered tile no longer covers its neighbours. The pick is by angle, so the flick is no longer than before.
- **Setup wizard: Restock ammo.** The wizard now offers the ammo restock switch next to the other vendor helpers.

- **Sting timers on the cooldown grid**: a new Sting tile counts down your sting on the current target, whichever sting it is. The tile is lit while the target has no sting of yours, and shows the sting’s icon with the time left once it lands; it follows the target you have selected, so two stung mobs each show their own time, and a miss leaves the tile lit. The Sting tile joins the default grid and the Leveling pack; Serpent Sting, Scorpid Sting and Viper Sting also have a tile each on the cooldown board. If you arranged your own grid, add the tile from the board ("Sting (any)").
- **Quickstarts → Weaving**: one page for everything a weave needs. Pick how you weave (turret, your own macros, or one key), then five cards (HUD, camera, weave key, macros, sounds) show what is ready and what still needs you, each with the switch or button that fixes it. The switches are the same ones as on their own pages.
- **Weave helper: the glide follows your movement keys.** The bar used to run on the client's "moving" flag, which is also true while you hold W and S together or strafe, so it marched while your range did not. It now reads the bound movement keys (and both mouse buttons): W+S and a strafe freeze it, S in the middle of a run-in walks it back, and a turned character running W reads as running out. Forward and backward are projected onto the target's bearing (a strafe is left to the range ladder); a backpedal out learns its own leg time beside the run-out, a white swing landing on the way out no longer resets the bar, and any hit inside reach starts the way out. GO is offered from the rest band inside 10 yd, the bar draws from your first step, and backing out past that band tints the strip's border amber.
- **Weave key**: an optional way to weave beside your macros. One held key runs you toward the target through the Movement Pad, letting go in melee strikes with Raptor Strike (a white hit when Raptor is on cooldown) and arms the camera flip, the next hold runs you back out on the turned character, and letting go in range turns the shot back on. Both bodies the key runs are yours to edit, with a reset to stock and a Movement pad switch; a stuck pad toggle after a lost release gets a one-line fix in chat; `/nock weavekey` for the report. Off by default: the wizard's new Weave key step (for weavers) or Utilities → Weave key, where the key is bound; also under Nock in the game's Key Bindings.
- **Camera flip: arms on the Raptor hit.** The turn away now waits for your Raptor Strike landing (or the next melee hit) for one melee swing plus half a second instead of a fixed 1.5 s, so a white swing that lands on arrival no longer strands the turn.
- **Weave cue sounds**: Alerts → Sounds → Weaving has a clip for STRIKE and one for RELEASE, the melee bar's "let go" moments, so your eyes can stay on the fight. Off by default. Two short clips ship with it: Nock Pop (the stock STRIKE sound) and Nock Click, both in every sound dropdown.
- **Camera flip: turn back when in range.** On the way out the character now turns back on its own once Auto Shot reaches the target again and you let go of the movement key, so the shot key finds you already facing. Never while you are still running (a turn under a held key would run you straight back in, and addons cannot stop movement); the macro's face line stays as the fallback. On by default while the camera flip is on; Utilities → Camera flip → Turn back when in range.
- **Weave helper: turning round reverses the glide.** The glide bar only knew that you were moving, so running back out mid-crossing kept it marching toward the melee end until you were back in range. Now a turn of more than 100° while moving (the camera flip, a mouse turn) flips the leg: the bar slides back the way you came at your measured pace, the melee bar says BACK OUT (or GO IN when you turn back toward the target), and a reversed crossing is never learned as a pace.

## 2.0.8

### Both clients

- **Restock ammo**: a third switch under Utilities → General → At a vendor. At any vendor that sells the ammo you have loaded, Nock fills your quiver or ammo pouch with it: empty slots and partial stacks, until the bag is full or the money runs out. Other ammo in the bag keeps its slot and your regular bags are never touched; one chat line with the count and the cost. Off by default.

### WoW Forever (beta)

- **Tracking wheel**: the aspect ring's mechanism for your Track spells. Hold a key and a wheel of the eight trackings opens at the cursor (Beasts up, then clockwise: Humanoids, Undead, Demons, Dragonkin, Elementals, Giants, Hidden); flick toward one and let go to switch, in or out of combat. Unlearned ones are greyed and the one that is on glows. Utilities → Tracking wheel for the key and the size; also bindable under Nock in the game's Key Bindings.
- **Wrong tracking warning**: with points in Improved Tracking, an amber TRACK square shows the Track spell your target's creature type wants whenever that tracking is learned and not the one on (or none is on). Quiet without the talent, for creature types no tracking covers, and until the wrong tracking has sat for a second. Alerts → Warnings → Combat, with a gate: Always (the default), Dungeons and raids, Raids only. `/nock probe tracking` for the diagnostic.
- **Weave camera flip**: the SoD "smart camera" weave on Forever. With one line at the end of each macro (`/run NockCamFlip()` after Raptor Strike, `/run NockCamFace()` after Auto Shot) the character turns away on the melee hit and back for the shot while the camera stays fixed on the target. Off by default and raids only until you say otherwise (Utilities → Camera flip, or the wizard's weave step); `/nock camera setup` opens a three-step window that saves the reversed camera view with a live bullseye track, tests it, and hands you both macros.
- **Your sounds**: Alerts → Sounds → Your sounds takes your own sound files (a file in `Interface\AddOns\NockSounds\`, any `Interface\AddOns` path, or a FileDataID) and lists them as "Custom: <name>" in every sound dropdown, kept per account. Along the way a settings-window fix: clicking a button now commits the text box you were still typing in.
- **Weave helper**: coaching for a Raptor Strike weave through the wide dead zone. After each Auto Shot the melee bar says GO IN (or WAIT with a countdown when the white swing would not be ready on arrival), the leg countdown runs while you cross, STRIKE in melee, BACK OUT after the hit, RELEASE as you re-enter range with the shot ready. Under the melee bar a new weave strip: the Auto Shot icon with the swing as a swipe, a glide bar that crosses the dead zone at your measured pace, the Raptor Strike icon with its cooldown. Nock measures how long your crossings take from the range ladder's edges (no speed, no distance) and remembers them per character. Off by default: the setup wizard's new **How do you play?** step turns it on (I weave / I stand and shoot), or Nock HUD → Size & Elements → Weave helper, where the start window and the leg seed live too; `/nock probe weave` for the diagnostic.

## 2.0.7

### WoW Forever (beta)

- **Cooldown grid picker**: build the cooldown grid without typing spell IDs. Nock HUD → Cooldown Grid now shows a catalog of every cooldown your character has (spells, talents and your own racials, read from the spellbook and talent tree; untrained and untaken ones greyed with when they unlock), one-click packs (Leveling, BM raid, MM raid, Survival, Minimal, Everything I know, with undo), and drag-to-reorder for the two rows. A search field finds anything by name or ID and can add a spell outside the catalog as a custom tile. Spells that share a cooldown (Arcane Shot / Summon Hawk / Hydra Shot, Multi-Shot / Aimed Shot) each get a tile plus a combined one. On the HUD, unlock frames and turn on **Edit tiles** to drag tiles, add one with "+" or move/remove one from its menu; editing ends when combat starts.
- **Eating / drinking pill**: the centre-screen pill from TBC now runs on Forever too: the food or drink icon, EATING / DRINKING and the seconds left while you sit, and WELL FED in green when the buff lands. Settings under Alerts → **Eating pill** (on/off, chime, size, reset position); move it like any other frame while unlocked.

## 2.0.6

### WoW Forever (beta)

- **Pet happiness lamps**: Nock HUD → Size & Elements → **Pet happiness lamps** puts three small lamps under the cooldown grid: green while your pet is Happy, amber when it's Content, red and pulsing when it's Unhappy, with FEED NOW under them and the Feed Pet timer while it eats. Hidden with no pet, a dead pet or Lone Wolf. Off by default.
- **Cooldowns you only use in combat**: a spell you added to the grid yourself that can only be cast in combat (Disengage, Mongoose Bite) showed just a swirl, with no number and no grey, because Nock never got to read its cooldown out of combat. Now the tile counts down from the first cast, and Nock learns the length for next time. A cooldown that ends early (a reset) now also ends on the tile right away.
- **Mongoose Bite and Counterattack glow**: when a dodge or a parry makes them usable, their tile always lights with the action-button glow, whatever glow style you picked for active tiles.

## 2.0.5

### WoW Forever (beta)

- **Aspect ring in combat**: Blizzard fixed secure frames, so the aspect ring now works in combat too. Hold the key, flick toward an aspect and let go to cast it. Letting go in the middle casts nothing, in or out of combat (the old in-combat tap for Aspect of the Hawk is gone).
- **No pet warning and Lone Wolf (thanks Shekza!)**: with Lone Wolf talented, fighting without a pet is the build, so the NO PET square stays off.
- **Cooldown Grid knows what you can use (thanks Shekza!)**: Mongoose Bite and Counterattack go grey while they wait for a dodge or a parry, instead of looking ready. **Dim while unavailable** and **No mana: blue** now work on Forever too.
- **Hide Blizzard's cast bar**: Nock HUD → Size & Elements → Cast bar can hide the default player cast bar so only Nock's shows. It stays hidden even when Edit Mode would bring it back.

### TBC Classic Anniversary

- **Reactive spells**: Mongoose Bite and Counterattack also go grey on the grid while they can't be used, whatever Dim while unavailable says.
- **Hide Blizzard's cast bar** is now also on the React HUD's Size & Elements page (the same setting as General → Cast bar).

## 2.0.4

### WoW Forever (beta)

- **Buff row: pin and hide (idea by Redtuzk — thanks!)**: the buff row has its own page, Nock HUD → Buff Row. **Buffs up now** lists the buffs on you (out of combat) with a Pin and a Hide button each, so you never have to look up an ID. **Pinned buffs** always show after the short ones, however long they last and whoever cast them (a flask, your aspect, a totem); **Hidden buffs** never show. Both lists also take a name or a spell ID. The row still shows every buff of yours lasting 60 seconds or less by itself.
- **Multi-Shot + Aimed Shot tile**: the shared-cooldown tile has its own artwork instead of two half icons.
- **Cooldown Grid**: four TBC-only settings (always show consumables, both Kill Command glows, the Raptor GO IN glow) no longer show on Forever, where they did nothing.

### Both

- **Icon zoom (idea by Shekza — thanks!)**: Cooldown Grid → Icons sets how much of each icon's edge is trimmed, from 0 to 15 %. The default 8 % is the old look; lower shows more of the icon, which suits upscaled icon packs that are already cropped close.
- **GCD swipe (idea by Shekza)**: Cooldown Grid → Grid can show a light swipe on every tile whose spell is on the global cooldown, the way Blizzard's action bars do. Spells off the GCD and items never swipe. Off by default.

## 2.0.3

### TBC Classic Anniversary

- **Auto Shot bar on haste changes**: popping Rapid Fire or gaining or losing a haste proc mid-swing no longer makes the React Auto Shot bar flash full and restart from empty; it now moves straight to the shot's true position. Practice mode had the same twitch and is fixed too.
- **Swing bars close smoothly**: the Classic HUD's ranged and melee swing bars and the FluffyHUD Auto Shot bar now slide shut at the shot and restart from empty, like the React bars, instead of snapping back.

## 2.0.2

### WoW Forever (beta)

- **Setup wizard**: now that the beta keeps settings across restarts, Nock opens a short guided setup once on a fresh install. It puts one part of the HUD on screen at a time (the bars, the Range Finder, the corner icons and buff row, warnings, range cues, the aspect ring key, quality-of-life switches) so you can place and size it before moving on. Run it again from Settings → General.
- **Range Finder, Detailed**: each segment is labelled with its far edge only (20, 25, 28 ...), melee and dead zone as M and D, so the labels fit; Compact keeps the full brackets.
- **Dual wield**: with a weapon in each hand the melee bar splits in two: the main hand on top (green while Raptor Strike is ready), the off hand below in white (Skin → Melee colours). One weapon keeps the single bar.
- **Aspect ring size**: Utilities → Aspect ring → Ring size scales the ring from 75 % to 200 %; the cancel circle in the middle grows with it.
- **Buff row size**: Nock HUD → Size & Elements gains a Buff row card, with a size slider that scales your buffs and the pet line together.

### Both

- **Corner icons and bar heights**: the corner size and distance sliders and the five bar heights moved from Skin to Size & Elements (Corners and a new Bar heights card), where Simple mode shows them.

## 2.0.1

### WoW Forever (beta)

- **Aspect ring**: bind "Aspect ring (hold)" (Key Bindings → Nock). Out of combat, hold it for a ring of your aspects at the cursor: flick toward one and let go to cast it, or click it. In combat the key casts Aspect of the Hawk. Set the key and arrange which aspect sits in each direction under Settings → Utilities → Aspect ring.
- **Range finder ladder**: the range bar reads the distance checks Forever still answers in combat and shows the bracket you are in (melee, dead zone, 8-20, 20-40, out of range), compact by default or one segment per bracket.
- **Racial tiles**: Elune's Light, Blood Fury, Berserking and the other racial buffs light their tile while they run; Shadowmeld stays lit until it breaks and its cooldown starts from the break. New "Inset glow" style for a lit tile (the Forever default).
- **Ranks**: aspects and Hunter's Mark are recognised whatever rank you have trained. Hunter's Mark's corner icon tints out of range, and a Growl warning joins the warnings row.
- **Multi-Shot cast bar**: Multi-Shot now shows on the cast bar, from the press until the arrow leaves.
- **Multi + Aimed range tint**: the tile greys out of range before level 20 too (it asked Aimed Shot only, which you do not have yet).
- **Error messages** (Settings → Utilities → General): hide the red error text ("You have no target", "Can't do that yet" ...) that lands on the warnings row, and mute the voice line that comes with it.
- **Cooldown grid settings**: racials your character does not have are no longer listed; Up/Down step over them. The Multi + Aimed entry names both spells.
- **Custom cooldown entries**: spells added under Cooldown Grid → Add an entry now track on Forever (the cast starts them, the first cast out of combat teaches the length).

### Both

- **Cooldown grid page**: the rows sit in their own Rows card with a working + per row, custom entries list under Custom entries, and the page keeps its layout after an add or a reorder.
- **Settings text boxes** save when you click away, not only on Enter; Escape still discards.

## 2.0.0

The 2.0 line is the release now, on Anniversary and on the WoW Forever
beta from one file. Everything below is new since 1.1.10; the two alpha
entries in CHANGELOG.md on GitHub carry the detail. The 1.1.x file stays
on CurseForge for anyone who wants the old settings dialog back.

### Anniversary

- **A new settings window.** `/nock`, the minimap button and Interface →
  AddOns → Nock open Nock's own window: pages grouped as General, HUD &
  Bars, Alerts, Trackers and Utilities, tabs per page, every setting on a
  titled card with a one-line explanation. Simple / Advanced pill, live
  search across every page, preset strips on the warnings, HUD looks,
  trackers and helpers, scrolling dropdowns, and the old dialog kept
  behind a "Legacy dialog" button.
- **Guided setup.** The first-run wizard reveals Nock one page at a time
  and lets you drag only that page's frames; a replay highlights instead.
  Edit focus singles out one frame while unlocked.
- **Profiles you can share.** Profiles → Sharing exports your whole setup
  as one string and imports another player's into a new profile; bundled
  starter profiles apply the same way. `/nock share export | import |
  apply <key>`.
- **PvP mode** (Off / On / Auto for battlegrounds and arenas) puts the
  raid furniture away and adds the escape-trinket nag and a PvP debuff
  set; the **incoming CC alert** shows FD! with the cast counting down
  when a Fear, Polymorph, Seduction, Mind Control or Roots is cast at you.
- **Aggro warning** (on by default): a red starburst at screen centre
  while a mob is on you, with a cue.
- **Skin controls.** Font style (none / outline / thick), text shadow,
  countdown offsets for the buff row's numbers, the cooldown grid's own
  font size and a whole-second cooldown switch. Defaults keep the
  reference look; "Reset skin to reference look" restores it.
- **Utilities → General.** Auto repair, sell greys, the glow switch, and a
  Camera & world card: fog on/off, the game's hidden camera following
  style, and the max camera zoom with Near and Far presets, live on the
  game's own settings.
- **Also:** weave sound cues, the React position strip and the sapper
  whisper (all experimental, off), buff tracker and Misdirection panel
  show-when rules, clip ticks can be hidden, the Leviathan tranq entry,
  shorter warning titles, and the legacy Shot Bars look and the V3
  medallion removed.

### WoW Forever (beta)

**Work in progress.** The Forever side of this release is unfinished and
grows with the beta; it ships so early testers can run it, not because it
is done.

Nock now loads on the WoW Forever beta as the same addon: one download,
one profile, one settings window. Forever is a different client under
the hood (most combat numbers are hidden from addons while you fight), so
this is a trimmed Nock, built from what the client still tells us. Expect
rough edges; the Anniversary version is unchanged by any of this.

- **One HUD.** The React look only, renamed "Nock HUD": Auto Shot bar
  driven by the client's own swing events, melee bar, cast bar, mana bar
  with the tick spark, a four-zone range strip (melee, dead zone, sweet
  spot, out of range), the aggro row, aspect and Hunter's Mark corner
  icons, and the cooldown grid with a Multi-Shot + Aimed Shot pair tile.
  A spell-queue mark on the Auto Shot bar replaces the wind-up model:
  there is no clip band to model on Forever, so no clip ticks, brackets
  or delay readout.
- **Buff row.** Your own short buffs and procs (Rapid Fire, Quick Shots,
  Elune's Grace, ...) are drawn by the client itself, in combat too, with
  a bare-second countdown; Mend Pet, Feed Pet and the pet's happiness face
  sit on a smaller line above it.
- **Warnings.** Ammo low, pet dead, no pet in combat, pet unhappy, pet HP
  low (decided by the client and faded in on its own, so it has no sound
  and sits last in the row), not attacking, not in range, pet not
  attacking.
- **Spoken range cues.** Short voice clips when your target changes zone:
  dead zone, melee, in range, out of range, each with its own switch,
  sound and gate (solo, party, raid). Off outside raids by default;
  Alerts → Sounds → Range.
- **Look.** A new display face, LEMON MILK (bundled with the author's
  permission), as the Forever default for the HUD numbers and the warning
  labels, with new Skin controls that also exist on Anniversary: font
  style, text shadow, countdown offsets, a separate cooldown-grid font
  size and whole-second cooldown countdowns. "Reset skin to reference
  look" returns to the Forever baseline on Forever.
- **Utilities → General.** Auto repair, sell greys, the glow switch, and a
  new Camera & world card: fog on/off, the game's hidden camera following
  style, and the max camera zoom with Near and Far presets.
- **Not on Forever (yet or ever).** Rotation coaching and the practice
  mode, weave binds and the garment autopilot, the helpers row, the
  buff/debuff/Misdirection trackers, the mailbox and shopping tools, the
  Steam Tonk guard, PvP mode, the Auto Shot cast bar and the Blizzard
  cast-bar hide. Some of these will follow as the character levels and
  the client shows what it allows; others have no subject on Forever.
- **Known.** Saved settings do not always survive a full client
  restart on the beta (a client bug, not Nock's); `/reload` is fine.
  Mend Pet cast in combat does not stamp its tile (the cast bar shows
  it). For anything else, `/nock probe` opens a report you can paste
  into an issue.

## 2.0.0-alpha.2

- **Alpha of the 2.0 line.** Everything below is new since 1.1.x and not all
  of it has been seen on a real raid night. Report anything odd on the
  CurseForge page or the GitHub issues; the stable 1.1.x file stays the
  default download until 2.0.0 ships.
- **Profiles you can share.** Profiles → Sharing exports your whole setup
  (settings, weave macros, every frame position) as one text string; Import
  pastes one from another player into a new profile under a name you pick,
  with a way back to your own. Starter profiles bundled with Nock can be applied the same way, and the
  setup wizard then opens with "Start from scratch" or "Start from <name>'s
  layout". Your own profile is never overwritten: every apply is a new named
  profile. `/nock share export | import | apply <key>`. Session flags (the
  profiler overlay, debug prints) never travel with a string.
- **React HUD: clip ticks can be hidden.** React HUD → Bars → `Clip ticks`
  switches the red/orange Steady and Multi tick pairs off; the wind-up mark
  and the GCD divider keep their own switches.
- **Tranq alert knows the Black Temple Leviathan.** Electric Spur (spell
  40076), which a nearby mob puts on the Leviathan, is on the built-in list.
- **Settings search glass drew broken.** The magnifier icon was drawn at
  14 px and lost most of its strokes; it is 16 px now, like the nav icons.

## 2.0.0-alpha.1

- **Alpha of the 2.0 line.** Everything below is new since 1.1.x and not all
  of it has been seen on a real raid night. Report anything odd on the
  CurseForge page or the GitHub issues; the stable 1.1.x file stays the
  default download until 2.0.0 ships.
- **Guided setup.** The first-run wizard now reveals Nock one step at a time:
  the screen starts empty, each page puts its own frames on it (HUD, then
  warnings, then trackers, then helpers) and only that page's frames can be
  dragged, with the first one already selected. Earlier frames stay where you
  put them. The wizard window docks to the right edge, drags, and remembers
  its spot. A replay from Settings (`Run setup wizard`) shows everything and
  highlights each page's frames instead; `Guided walkthrough` (or
  `/nock wizard guided`) runs the step-by-step version again. A new
  Helpers & alerts page switches on the helpers row, the eating/drinking pill,
  the retry timer and the PvP tag, and the aggro flash joined the Warnings
  page.
- **Edit focus.** While frames are unlocked, clicking a frame in the element
  list singles it out: everything else hides until you click that row again
  (or lock). Rows stay listed, so you can hop from one frame to the next.

- **A new settings window.** `/nock`, the minimap button and Interface → AddOns
  → Nock now open Nock's own window instead of the stock addon dialog: a
  sidebar of pages grouped as General, HUD & Bars, Alerts, Trackers and
  Utilities, tabs per page, and every setting on a titled card with an icon
  and a one-line explanation. The window is draggable by its title band,
  scales in four steps (General → Frames → Settings window), remembers its
  spot per profile, and closes on Escape. The old dialog stays reachable from
  the AddOns panel's "Legacy dialog" button.
- **Simple and Advanced.** A pill under the search box picks how much you see.
  Simple keeps switches, pickers, keys and the headline numbers; Advanced adds
  colours, opacities, textures, fonts, sizes and offsets. The footer counts
  what a page hides. Your choice is kept per profile.
- **Search.** Two characters in the box find settings by name, explanation,
  card, tab or page, with a hit count per page in the sidebar. Results are
  live controls grouped per card; the card's title is a link back to its
  page, Enter opens the first hit, Escape clears. Advanced settings are found
  in Simple mode too, marked ADV, and opening one shows that page in Advanced
  for the visit.
- **Presets.** Warnings (Quiet / Raid night / Everything), each HUD look
  (Compact or Lean or Minimal / Full), the buff and debuff trackers and the
  Helpers row carry a preset strip at the top of their first tab. A tick
  marks the one you are on, the tooltip lists what each turns on and off, and
  a HUD preset switches to that look first. Every minimal HUD keeps its cast
  bar; the Full looks leave the eWS brackets and lane icons off; no warnings
  preset switches on the experimental Slammer button.
- **Every page redrawn.** Tables for per-bar backgrounds, tick colours and
  tracker panels; the cooldown-grid rows as side-by-side cards with one pill
  per spell (position, icon, name, toggle, up/down/remove) and a "+" to add;
  bar order as pills; the Shopping list as one table plus a form for custom
  items; Mailbox recipients, tank names, zones and custom spell IDs as chips;
  Weave Bind's macros behind Quick fill Default / Natty / Clever; Cast Bar
  split into Bar and Look; the Totem Tracker as a Classic HUD tab.
- **Alerts → Sounds.** Every cue on one page, one tab per family: the
  dead-zone enter/leave cues (moved from Classic HUD → Range Finder, they fire
  in every look), the six warning sound pickers with previews (mirrored from
  the warnings' own pages) and the Well Fed chime.
- **Use this look.** Each HUD's overview page gets a button that switches the
  HUD to that look, next to the look picker.
- **Buff tracker and Misdirection panel can hide themselves.** Each gets a
  Show-when card: hide while rested (an inn or a city), hide when not in a
  group, and which group types bring it back (dungeon group, raid group). An
  unlocked panel always shows so you can place it. Everything off by default.
- **Sapper column: whisper the next hunter** (Experimental, off). After your
  own MD + Sapper opener, the hunter after you in the group's hunter list by
  name gets a whisper that they are next; the last wraps to the first. Only
  your own opener, so each hunter passes the rotation along.
- **Removed: the legacy Shot Bars look.** The pre-1.0.14 multi-lane bar and
  its "Use legacy Shot Bars" switch are gone; everyone gets the single-lane
  bar with the GCD shade and clip ticks. Removed: the experimental V3
  medallion (`/nock v3`, its Experimental page and the wizard's Medallion
  card).
- **Aggro warning** (Alerts → Aggro, on by default). A red starburst pulses at
  screen centre while a mob is on you (threat status: tanking), with a cue
  the moment it happens. The cue is Auto: WeakAuras' Power Auras "aggro" clip
  if you have that addon installed, else the game's text-to-speech saying
  "Aggro", else a sound you pick, else the raid-warning kit; each tier can
  also be forced. Nock ships no clip and no art of its own: the flash is the
  client's starburst and both the texture and the sound file are paths you
  can point anywhere. Drag the flash while frames are unlocked; a Reset puts
  it back; a Preview shows the art for three seconds. "Only in a group" is
  on by default: solo, everything you fight is on you.
- **React position strip** (Experimental, off). A thin two-segment strip
  welded under the React range bar: the left half lights while Auto Shot is
  usable (RANGED), the right half while you are in melee (MELEE), straight
  from the range probes, so you still know where you stand while the bar
  says RESYNC. Dark with no target; 10 px with RANGED / MELEE labels by
  default (2 to 14 px, labels from 9), and every colour is yours to set. The rows below shift
  down by its height.
- **Weave sound cues** (Alerts → Sounds → Weaving, off). A sound when your
  Raptor Strike lands and one when Windfury grants extra attacks, each with
  its own pick and preview, on the dead-zone output channel. Nock ships a
  lightsaber-ignition clip as the Windfury pick ("Nock Windfury" in any
  sound picker); the switch stays off until you turn it on.
- The settings window's dropdown lists scroll: a long list (every shared
  sound or font) shows fourteen rows at a time, the mouse wheel moves it,
  it opens on your current pick and a thin thumb on the right shows where
  you are. Before, a long list was cut off at the bottom and could not be
  scrolled.
- **PvP mode** (new sidebar section PvP). Off, On, or Auto for battlegrounds
  and arenas; `/nock pvp` toggles it and a small PVP tag on screen says it is
  on. While it is on: the Misdirection tracker (and its sapper column) goes
  away, the raid-only warnings stay quiet (boss marks, DO NOT RELEASE,
  Slammer, Ripper, Devilsaur Tooth, Karabor neck, the garment gate, drums,
  lust cooldowns, sapper AoE), the aggro flash is off, the live weave macro
  loses its Movement Pad backpedal line, and the PvP escape trinkets stop
  counting as a bad trinket. A new warning nags there instead when one sits
  in your bags with neither slot holding it. The target debuff grid gets its own
  PvP set (Serpent Sting and the scorpid pet's poison join the catalog, off
  outside the mode) and a filter that only lists debuffs a class in your
  party or raid can apply. Every one of those is its own switch; the buff
  tracker and the helper row stay by default.
- **Incoming CC alert** (PvP mode). A hostile you can see starts casting
  Fear, Polymorph, Seduction, Mind Control or Entangling Roots at you: the
  warnings row shows FD! with the cast counting down and a sound plays once,
  so you can Feign Death before it lands. The spells sit in a table, icon,
  sound, preview and switch per row, and an add line puts your own spell in
  with its own sound. The stock sound is the ringing phone WeakAuras
  registers ("Phone"); without it a row is silent until you pick another.
- `/nock classic`, `/nock react` and `/nock fluffy` now set that look
  outright instead of toggling back to Classic. The Setup Check's
  SpellQueueWindow row offers 200 ms and the 400 ms default; the 100 ms
  button is gone.
- **Utilities → General.** Three baseline switches, all off: auto repair at a
  repair vendor (own money, cost printed), sell every grey item at any vendor
  (a few at a time, total printed), and remove the full-screen glow (the
  ffxGlow CVar, also the drunk blur) at login.
- Seven long warning titles are shorter on their settings tiles (the on-screen
  squares are unchanged). Interface 20506.

## 1.1.10

- **The warnings row can be moved.** `/nock unlock` (or the Unlock button)
  now shows a bordered box where the alert squares appear, draggable and
  with the usual nudge pad, name tag and element-list entry; the spot is
  saved per character. Warnings → Appearance gains a Reset position button
  that puts it back at the stock top-centre spot. Until now the row was the
  one panel that ignored unlock.
- **Own color for the Auto Shot wind-up on every cast bar.** Each HUD's cast
  bar gets a second fill color used while it shows the Auto Shot wind-up
  instead of a real cast: Classic HUD → Cast Bar → Auto Shot wind-up color,
  React → Skin → Cast: Auto Shot wind-up fill, FluffyHUD → Skin → Cast: Auto
  Shot wind-up fill. Each defaults to that bar's cast color, so nothing
  changes until you set it.
- **Mana tick on every HUD, and FluffyHUD gets a mana bar.** Each mana bar
  can show a thin spark riding the server's mana regen tick, opt-in per HUD
  (Classic HUD → Mana Bar, React → Bars, FluffyHUD → Bars, with a color under
  each Skin). In combat it sweeps the bar every 2 seconds and lands on the
  far edge as the tick arrives. Out of combat a spend starts the five-second
  rule instead: one sweep landing on the first regen tick at or after 5
  seconds, then the 2-second tick keeps sweeping until you are full. Each
  state has its own direction setting (stock: left to right in combat, right
  to left out of it). It is never shown at full mana. Gains and losses the
  combat log attributes to something else (a potion, Judgement of Wisdom,
  Mana Spring, a drink, a mana burn) are ignored so they cannot throw the
  tick off. Logic follows the "Tick Mana" WeakAura (wago a3MaLWYVn).
  FluffyHUD gains the thin React-style mana bar at the bottom of its stack,
  on by default, with its own height, fill color and center-text setting.
- **FluffyHUD's stack is reorderable.** FluffyHUD → Bars gains React's
  Up/Down bar-order editor over the five rows (Auto Shot bar, shot windows,
  weave lane, range finder, mana bar), with a reset to the built-in order.
  The cast bar is not a row: it keeps floating above whatever sits on top.
  New reference sizes for the stack: Auto Shot bar 14, shot lane 24, weave
  lane 10, font 10 (cast, range and mana bars stay at 14 / 12 / 12). *Reset
  skin* writes them back; a profile that already overrode a height keeps its
  own value.

## 1.1.9

- **The buff and debuff grids' "missing" border is their own, and off by
  default.** The border around a greyed (missing) slot was the rotation's
  next-action highlight, borrowed wholesale, so its only controls were three
  tabs away under Rotation → Next-action highlight and restyling one restyled
  the other. Both grids gained a *Missing highlight* block under their
  Background settings — Effect (none, static border, pixel ring, spell-proc
  sparkle, auto-cast) and Color — and the baseline is *None*: the greyed icon
  says missing on its own, the border is opt-in. Existing profiles lose the
  green ring on missing slots until they pick an effect there. A restyle now
  applies to the slots at once instead of on the next buff change.
- **Fix: the rotation label never checked the spec, so a Survival hunter was
  told to play the Beast Master rotation.** rotationtools' Short French,
  `5:4:1:1`, "only ever appears for survival hunters without the 20% haste out
  of the BM talent tree": without Serpent's Swiftness the swing is slow enough
  to hold seven casts over four autos, and the label used to land in the
  `5:5:1:1` bracket regardless. The HUD now reads the talent-tab majority
  (BM / MM / SV, re-read on every talent change) and a hunter without the BM
  haste gets `5:4:1:1` with nothing up, `5:5:1:1` on a Hawk or DST proc (the
  reference's own rule; a Survival Hawk proc used to show the BM-only Long
  French), and the live bracket for Rapid Fire and Bloodlust (`1:1` under
  Rapid Fire + Hawk, Skipping only with Lust on top). A Beast Master's labels
  are unchanged, spec unread resolves as before, and the new notation has its
  paper string, its rename/color row and its practice drill like the others.
- **Fix: the buff and debuff grids showed no timer without OmniCC.** Each
  slot's Cooldown frame has its own countdown hidden, and the buff grid only
  ever showed an empty text layer when no cooldown-text addon was there to
  paint it; the debuff grid had no fallback at all. Without OmniCC, tullaCC
  or ncCooldown both grids now write the seconds themselves (tenths under
  ten, minutes past ninety); with one loaded they stay quiet and leave the
  Cooldown frame to it, as before.
- **Fix: drink-walking could leave the DRINKING pill up for good.** Sit, sip
  a tick, run, repeat every two seconds: the Drink aura is applied and
  cancelled over and over, often inside one frame. The same-frame fold is the
  EATING fix below; on top of it, a cancel the client never reports now ends
  on its own once the drink's thirty seconds would have run, instead of
  waiting for the next aura change to notice.
- **Fix: the arrow counter ignored every arrow type except the one loaded.**
  With a full quiver and a second kind of arrow in the bags, the info row and
  the shopping list stopped at the quiver's 4800. Phase 3 makes that the
  normal case: Mysterious Arrows from Karazhan and Timeless Arrows from the
  Caverns of Time are both bind-on-pickup, so they sit next to the maker's
  Adamantite Stingers. The bag pass now counts every projectile of the loaded
  kind (arrows for a bow, bullets for a gun), whatever the item. `/nock arrows`
  opens its dump in the copybox instead of BugSack.
- **Fix: the EATING pill could stick after a food click while moving.** A
  food used on the run is applied and cancelled inside one frame, and the
  client reports both edges in a single aura event. The aura cache took the
  removal before the addition, so the addition stayed behind as a record
  nothing ever removed, and the pill sat at zero until the next full aura
  rebuild. The cache now applies additions, then updates, then removals
  (the order the client's own aura frames use), and an eating or drinking
  record whose time has run out no longer counts as eating at all.
- **Fix: a feign broken the instant it lands no longer leaves a six-minute
  bar (and black Classic shot bars).** An FD + trap macro, or an ability
  queued right behind Feign Death, stands you up before anything has seen you
  down, so 1.1.8's end signals (the combat log's removal, the aura seen then
  gone, the client's feign flag seen then dropped) never armed and the feign
  record sat on its six-minute cap. The Classic shot bars clip at that
  lockout, hence a bar with nothing on it. A feign record with no evidence of
  a feign after 0.6 s is now ended, and the bookkeeping runs even while the
  cast that broke the feign holds the cast bar, so the ghost cannot come back
  when that cast lands.
- **Fix: the React buff row's weave slot now follows the move-in cue toggle.**
  1.1.8 showed the GO IN / HOLD / BACK OUT / RELEASE slot whenever the weave
  coach ran, even with "Weave cue takes over the melee bar" off. That toggle
  (React HUD → Size & elements, off by default) is the one switch for the
  whole cue: off hides the slot too, on shows it, and the Buff Row entry
  stays the per-slot hide under it.

## 1.1.8

- **Fix: Helpers click-to-apply used a scroll on your target.** A plain
  consumable click was a bare item use, which the client aims at the
  current target when the item can be targeted -- with a mob selected the
  scroll went to the mob. Every click is now a macro with an explicit unit:
  scrolls and food on you, pet food on the pet, stones on the named hand.
- **Helpers click-to-apply: expiring badges click too.** A countdown badge
  (buff about to run out) now takes a click and reapplies, like a missing
  one; with both scrolls or both stones up it names the sooner one and the
  click refreshes exactly that. EATING keeps the click (mage food gives no
  Well Fed, the real food replaces it); APPLYING still does not.
- **Helpers badges sweep the item's cooldown.** The refill item's cooldown
  (and the global cooldown it triggers) runs on the badge, so a click that
  did nothing reads as not-ready instead of silence.
- **React HUD: move-in cue on the melee bar.** The weave coach's stage now
  takes over the melee bar instead of swapping its 9px text: the bar fills
  in the stage colour, triangles march the way to move (in on GO IN, out on
  BACK OUT), the word stays over them, and RELEASE enters with a flash. React
  HUD → Size & elements → "Weave cue takes over the melee bar" (off by
  default; off = the small text as before). Needs the hold-to-weave key,
  like the coach.
  A session-only "Preview: cycle the weave stages" toggle next to it runs
  the four stages on the bar, the Raptor glow and the buff row's weave slot
  out of combat; practice drills show the real cue.
- **React buff row: weave stage slot.** The row carries the coach's stage as
  a slot too: Raptor Strike's icon (the plain Attack icon on an auto-only
  weave, Raptor on cooldown) with GO IN / HOLD / BACK OUT / RELEASE under
  it, first in the row. Hide it per entry under Buff Row like the
  other utility slots. (MOVE IN stays what it was: the ranged alert for a
  target beyond Auto Shot range, with the Auto Shot icon.)
- **React HUD: Raptor Strike glow on GO IN** (Cooldown Grid → Glows & tints,
  off by default, shared with the FluffyHUD row). The Raptor tile gets the
  action-button glow while the coach says GO IN.
- **Helpers row reworked.** The label sits in a band inside each icon, a
  muted PRE-PULL caption sits under the row, scroll badges say which scroll
  is missing (AGI / STR) with a YOU or PET strip along the top, and "ask
  friend?" became NO FOOD / NO FLASK / NO SCROLL style labels. Text is Nock's
  Plex Mono face, colours come from the skin palette.
- **Click to apply** (Helpers tab, on by default). A badge whose consumable
  is in your bags pulses gold with a pointer and uses it on click: scrolls on
  you or your pet, stones on your main hand. Out of combat only, one item per
  press.
- The expiring warning now defaults to 3 minutes (was 5), the slider goes up
  to 30, and the Demonslaying badge caps its own window at the last minute
  since the elixir itself lasts five.
- `/nock helpers test` bypasses the instance and raid gates for the session
  so the row can be tried on a dummy; `/nock helpers test demon` or `undead`
  also makes any target count as a boss of that type, for the Demonslaying
  and consecrated-stone badges. `/nock helpers test off` clears it.
- **Eating / drinking pill.** A small centre-screen capsule (above the boss
  alert, movable) while the Food or Drink aura is on you: round icon under
  a draining swipe, EATING / DRINKING, seconds left; a buff food adds a
  WELL FED IN Ns line counting down the ten seconds, and the pill flashes
  WELL FED in green when the buff lands, with an optional chime. On by default and
  shown wherever you eat or drink; size and chime in the Helpers tab.
- **Weapon stones on both hands.** For dual wielders the stone badge (and
  the consecrated one vs Undead) now covers the off hand too: the top strip
  says MAIN or OFF, the click applies to that hand, and the stone offered
  matches the weapon (sharpening stone on a blade, weightstone on a mace).
  2H weapons stay skipped: that hand carries Windfury.
- **Cast bar: the Feign Death bar no longer outlives the feign.** After
  standing up, the six-minute feign bar could stay in place and come back
  after every later cast, and the shot bars treated it as a six-minute
  lockout; a mount pressed right after a quick feign (the aggro drop) got
  no bar at all. The bar's on/off now follows the combat log's own
  apply/remove edges for Feign Death (with the client's feign flag and the
  aura scan as fall-backs) instead of trusting the aura scan alone, and a
  cast started while the feign record is still up displaces it, since a
  cast is what breaks a feign.

## 1.1.7

- **New stock weave macros — the battle-tested pair.** The shipped weave
  bind now presses Snowball poke → Raptor Strike → Kill Command (on your
  pet's target) → `/startattack`, and re-arms with Kill Command +
  `!Auto Shot` on release. No `/stopcasting` — the step-in's own movement
  already cancels a running Steady, and Kill Command rides both edges so
  the proc is never wasted. Fresh installs and never-edited profiles get
  the pair automatically; an edited or older stock pair is left alone
  until you re-pick "Default" in the wizard, which upgrades it and keeps
  your shirt-gate choices. The shirt gate now covers the press-side
  `/startattack` too.
- **Auto-backpedal as a settings switch.** Options → Weave Bind: a
  toggle that adds the movement-pad backpedal to both macro bodies (the
  wizard's "Clever" option, now flippable any time) and removes it
  cleanly again.
- **Anetheron helper reworked: Sleep is instant.** Videos and logs show
  no cast bar — the whole cast machinery is gone and the button now runs
  on the real mechanic: the next Sleep window opens 20 s after a cast
  (slider 10–30). While the window is closed a small wait bar under the
  icon fills toward the opening (red for the last 3 s); CLICK NOW plus
  the Glass sound when it opens, with a configurable leeway (default 1 s)
  to drink a moment early. The air horn now ships silent — it only ever
  fired when it was already too late — and the button hides when you
  carry no Slammer (a mid-raid buy brings it back with the timer right).
  `/nock slammer sim` runs a practice boss on the real numbers.
- **FluffyHUD: spell icons on the lanes (opt-in).** A new toggle under
  Fluffy HUD → Size & Elements draws each window's ability icon at the
  left edge of its span — Steady, Multi, Arcane, Raptor Strike and the
  melee Attack fist on the weave lane. The queue window and the clip
  band stay bare, and spans too narrow for the icon show none. Off by
  default.

## 1.1.6

- **Cast bar after weaves, fixed twice** (thank you to everyone who reported
  the 1.1.5 regression!). First: a Steady Shot cancelled by the weave
  step-in could leave a ghost cast behind that swallowed the bar for the
  rest of the cycle — the bar now double-checks the client one frame later,
  so a real cancel clears instantly while button-spamming still can't hide
  a running cast. Second: after the weave, the Auto Shot wind-up bar could
  be born already full and just fade out — a weave re-arm starts its
  wind-up almost exactly on the predicted shot, and the bar anchored to
  that prediction however close it was. The wind-up always takes its full
  haste-scaled time (about 0.5s divided by your haste), so the bar now
  refuses an implausibly short span and fills over the real wind-up again,
  while normal turret cycles keep ending the bar exactly as the arrow
  leaves.

## 1.1.5

- **FluffyHUD — a third HUD mode.** `/nock fluffy` (or the HUD mode picker):
  a compact flat stack — a cast bar that appears only while something casts,
  the React-style converging Auto Shot bar with clip ticks and the full set
  of auto-bar options (notation, delay readout, brackets, GCD divider, fill
  direction), the shot-window lanes as two rows (ranged windows and the
  melee weave lane), the range finder, and an opt-in cooldown icon row
  welded under the stack. Its own options branch (Size & Elements, Cooldown
  Grid, Buff Row, Skin) and a card in the setup wizard.
- **The Fluffy cooldown row is editable.** Same editor as the React grid —
  hide, reorder, remove, add anything the engine tracks, plus custom
  entries. The default row is Kill Command, both trinkets, Raptor Strike,
  your spec cooldown and Rapid Fire (trinket idea: TeamSpeakUser — thanks!).
- **Restyle the active-state highlight.** People asked to tone down the blue
  borders that light up a cooldown tile while its proc or buff is running.
  Every HUD now has its own "Active highlight" block on its Cooldown Grid
  settings: style (highlight border / animated action-button glow / none),
  border color, thickness, and whether it hangs over the tile's edges or
  stays inside them. A "Preview: light every tile" toggle shows the look
  live while you dial it in (session-only, pauses in combat). The Kill
  Command tile's own proc-glow toggle still wins on that slot.
- **Auto Shot bars survive mid-fight haste changes.** Dummy-verified over
  three logging rounds: this client never re-times an Auto Shot already
  scheduled — a Rapid Fire, Bloodlust or trinket proc (or their fall-off)
  mid-cycle applies from the *next* shot, except that the wind-up itself
  runs at the current speed. The swing bars now model exactly that, so the
  bar reaches full as the arrow leaves even when haste flips mid-cycle.
  `/nock swinglog` records a fight's shots, releases and speed edges into a
  copyable log if you want to check it yourself.
- **Karabor Medallion warning.** Wearing the Black Temple quest neck
  (either Medallion of Karabor) inside the raid shows a red warning square —
  except around Mother Shahraz, where its Shadow Resistance is wanted: the
  warning stands down when she is seen alive and returns once she dies so
  you remember to swap the real neck back in. Ships on; Warnings → Gear.
- **Cast bar: spamming the button no longer hides the bar.** A re-press of
  a spell already being cast (a mount, Steady Shot) fired failure events
  that took the running cast's bar down at half way. The bar now re-checks
  the client before clearing — a real cancel or interrupt still clears it.
- **React bar tick marks sit on the pixel grid.** Breakpoint ticks and
  dividers snap to physical pixels, so they render crisp at any UI scale.

## 1.1.4

- **Raid memory fixed.** Nock could climb to ~100 MB in a 25-man (Black
  Temple report — thank you!). The cause: on this client every aura read
  allocates ~2 KB whatever the API, and a dozen modules were walking your
  buffs, your pet's and the boss's debuffs ten times a second. Auras now
  live in one shared store that updates only when something actually
  changes, and every module reads it — measured idle churn dropped ~40x
  and a full raid night sits at a few MB instead of a hundred.
- **Less busywork everywhere.** Cooldown probes that allocated every frame
  are event-driven or read from tracked state; the buff/debuff trackers do
  nothing while switched off; the pre-pull Helpers panel and several
  warning checks stopped re-scanning things that hadn't changed; entering
  or leaving combat no longer re-applies every font and texture.
- **A performance panel.** `/nock profile show` (or Options → General →
  *Performance panel*): a small draggable readout of all addons' vs Nock's
  CPU and memory, with a **Capture** button that records what Nock spends
  and allocates per module for up to 60 s and opens the report in a
  copyable window. `/nock profile cpu on` (plus a `/reload`) enables the
  client's per-addon CPU accounting for the CPU cells.
- **Credit where due:** the Movement Pad backpedal and shirt/tabard
  swapping techniques that Weave Bind implements were discovered by
  **Joosy** of the Hunter Discord (Joosiest @ Dreamscythe) — now credited
  in the Weave Bind panel and ATTRIBUTION.md.

## 1.1.3

- **Edit-mode grid.** `/nock unlock` now draws a raster behind every frame
  (lines every 16 units from the screen centre, the centre cross brighter) and
  a small control bar at the top of the screen — drag it anywhere: raster
  size (4–64), grid on/off, **Snap** (off / on release / while dragging, where
  a green ghost outline shows where the frame will land), **Snap by** (nearest
  edge or centre per axis, or the top-left corner) and a Lock button. Snapping
  is off by default; while it is on, a nudge-pad step is one raster. The same
  switches sit in Options → General beside Lock/Unlock.
- The Cooldown Grid's *Reference-WA extras* header is now *Glows & tints*.

## 1.1.2

- **React HUD: five reference-WA extras, all off by default** (React HUD →
  Cooldown Grid → *Glows & tints*). **Kill Command proc glow** puts the
  animated action-button glow on the KC tile while the proc is up (the static
  border stays the default). **Kill Command glow on the action bar** lights the
  real bar button(s) holding Kill Command — or a macro casting it — while the
  proc is up; Blizzard bars, Dominos, Bartender4 and ElvUI are found, it works
  in combat, and it is not tied to the HUD mode. **Out of range** tints a grid
  tile whose spell cannot reach the target, per spell like the WA — shots in the
  dead zone or beyond max range, Raptor Strike outside melee — as a red tint or
  greyed out; item tiles are never tinted. And the rest of that WA's icon
  conditions as two more toggles: **Dim while unavailable** (on cooldown or
  not usable → greyed at 60 %) and **No mana: blue**. The Kill Command proc is
  read the way the WA reads it — the spell usable, off cooldown, and a live pet
  (the client reports Kill Command usable with no pet out).

## 1.1.1

- **Licence.** Nock is released under the WTFPL (`LICENSE`); the source lives
  at https://github.com/NockHUD/Nock. `ATTRIBUTION.md` now reads as it should
  have: the Shot Bars are Nock's own implementation *inspired by* Fluffy
  Hunter Bars, not a derivative of its code, so no NonCommercial term applies.
- **Ripper countdown: a "Wrong debuff?" card.** A small card under the
  numeral for the whole cast, so the plan is read before the ALT F4 moment.
  Its text follows your engineering specialization: Gnomish — the World
  Enlarger clears the small debuff for another try; Goblin — an arena
  skirmish resets your debuffs; unspecialized — the pitch for the Enlarger.
- **Practice: pages lay out right on smaller screens.** On a 1080p screen
  the Keys page could build while the window was being rescaled to fit, and
  its two columns landed on top of each other; every page now sizes off the
  workbench's own width.
- **Slammer button: remove the drunk effect.** A checkbox on the Anetheron
  Slammer warning that is the `ffxGlow` console variable itself: ticked sets
  it to 0 (no drunk blur), unticked sets it to 1. It reads the live value, so
  it shows ticked if you already run `ffxGlow 0`.
- **Slammer button: the stand-down reads `WINDOW CLOSED`** (was `SLEEP IN`)
  over its countdown, and the cover-margin slider runs 1.3–3 s in 0.1 s
  steps (default still 2 s).

## 1.1.0

The practice release. `/nock practice` grew from a graded drill into a
workbench that teaches the rotation — a stage, a lesson, a ladder, a replay
— and alongside it: the Anetheron Slammer button, the Grounded weave-key
import, the Ripper countdown and a batch of HUD fixes. Everything under this
heading is new since 1.0.27; the practice panel, picker and review described
towards the end of the list are the pieces the workbench now hosts.

- **Practice: the workbench.** Practice opens one window in its own skin
  (black ground, the hunter's green as the only accent, three shipped
  fonts): a rail on the left — Stage, Scenarios, Ladder, Lesson, Keys, Style
  — and the toolbar over the stage (scenario picker, state chip, fight
  clock, streak, metronome, Lesson / Focus / Expert / Start). **Focus** pulls
  the stage alone onto the HUD for a fight; **Expert** drops the stage and
  keeps two panels — a combat log of what you actually did (MOVE / AUTO /
  CAST / MELEE / CD lanes, the buff row to click procs up, the scenario
  picker in its head) and the weave log. Both have keybinds and slash forms
  (`/nock practice focus|expert`). The window caps its own scale to fit the
  screen; the practice scale slider reaches 3.0. Closing the window (X,
  Esc) leaves practice. The fight review stays behind an OFF switch
  (`practiceReviewEnabled`) while its verdicts are tuned.
- **Practice: every note is judged.** Each press against the paper gets one
  verdict — PERFECT / GOOD / LATE / CLIP / MISSED / OFF — with a running
  streak and a best streak, and the grade is built on *cycles on paper*: how
  many auto-to-auto cycles held every note the rotation asked for and
  nothing extra. The old "vs paper" damage percentage is gone. A clip the
  paper itself schedules (5:5:1:1 waits behind its own Multi) is amber and
  never a fault; only a clip your hands caused paints the auto red.
- **Practice: the stage.** One row per ability the paper uses — its icon,
  its name and the key you have it bound to (`NO KEY` in red) — scrolling
  past a NOW column; the next press wears a `NEXT <key>` chip, the weave row
  carries an amber move-in ramp from the release, a four-dot metronome
  ticks the auto and the weave gap. Notes keep their identity through haste
  changes (they glide, never blink). Nine style levers under Practice →
  Colours & style, and a Style page that previews them live with a ghost
  hunter. `/nock practice demo` runs that ghost on any paper.
- **Practice: one oracle.** The medallion, the stage's NEXT and the coach
  line read one plan. The planner puts the paper on the hand's clock: a
  press inside the wind-up is queued to the release, a paper that clips by
  design clips where the paper clips, the release a weave lands on belongs
  to the weave (weave → Arcane, never Arcane → weave), a shot never starts
  inside a weave's walk and a weave never walks inside a cast. A paper that
  clips by design or asks a knife-edge weave says so — an amber C / W on its
  Scenarios card, a banner under the lesson, the ARMED coach line.
- **Practice: replay.** Stop opens the stopped fight for scrubbing: the
  wheel over the stage (Shift 2 s, Ctrl 0.05 s, Alt = next delayed auto), a
  transport over the coach row (skip / prev clip / play / next clip / skip,
  a track with a marker per delayed auto), `/nock practice replay`. The
  whole HUD scrubs with it — swing bar, cast bar, cooldowns, range bar, the
  medallion — so a clip can be read off the real frames.
- **Practice: Lesson and ladder.** The Lesson page draws the paper's whole
  period — every wind-up, release, cast, instant, weave and wait — over
  five narration steps (wind-up start, Steady deadline, weave gap) with
  `Play slowly` / `Play`, and beside them the Drop: notes falling onto
  keycaps that are your real binds. The Ladder is ten rungs on three tracks
  — TURRET (beat, multi, arcane, french), WEAVE (weave-beat, -out, -shot,
  -full), MASTERY (rhythm, opener) — each the rung under it plus one more
  thing, one-minute attempts graded against the rung's pass line, nothing
  locked. `/nock practice lesson|ladder`, `ladder reset`.
- **Practice: Scenarios, at your haste.** The Scenarios page is an
  accordion — Turret / Weave / Mine / Drills + ladder / Free play, one box
  open at a time. A paper drill runs at your own measured haste when it
  lies in the rotation's bracket, and the basic papers (1:1, 1:2, 2:3, 2:5)
  carry a Multi whenever it is off cooldown, as rotationtools intends. A
  paper drill rolls no crit, so no Kill Command window appears that the
  paper never stated (`kc=on` in a script keeps it).
- **Practice: the Keys page and proc keys.** The weave key first (with the
  Grounded import beside it), then every rotation key as detected on your
  bars with a capture button to override it, then PROC KEYS — Lust, Drums,
  Pot, DST, RF, QS — practice-only binds that pop the proc from the
  keyboard. The buff tiles cycle: one click pops it, two hold it for the
  fight, three (or right-click) clear it; QS's right button toggles its
  roll.
- **Practice: the weave log.** A small panel, one row per weave — Ishri's
  numbers (A-W: last ranged cast ends → melee hit; W-A: hit → next ranged
  cast starts; T, coloured by his steps) with the verdict's icon, a FAILED
  row in red when a weave landed no hit. The toolbar's Log button shows it
  in practice; `/nock weavelog panel` (Options → Weave Bind) shows the live
  one in real fights.
- **Practice: Options is five tabs.** Practice / Opener / Keys / Advanced /
  Colours & style instead of 89 controls on one scroll, an EXPERIMENTAL
  line at the top, and Start practice from Options closes Options.
- **Weave Bind: the weave-key dialog and the Grounded import.** A paper that
  weaves, graded with no weave key, now says so everywhere (the ARMED line,
  a red K on the card, the lesson banner) and the toolbar carries a **Set
  weave key** / **Import weave key** button that opens a two-step dialog:
  your macros (Default / Clever / Natty / From Grounded, the wizard's own
  cards), then your key. Users of Grounded (Gello) can move their weave bind
  into Nock in one click — key and both macro bodies, Grounded's copy
  removed so the key is Nock's at once, with Undo, and a separate Disable
  Grounded step (reloads the UI) once it holds nothing. Offered on the
  wizard's weave-macro page, in Setup Check, under Options → Weave Bind and
  on the Keys page.
- **Weave Bind: the release re-arm, and honest flips.** With the Snowball
  poke gated behind a garment, the release macro gets `/startattack` gated
  the other way round, so the attack state is re-checked whichever garment
  you wear; stock macros are upgraded once at login, custom ones are never
  touched. Flipping the garment (Shirt / Tabard) or the direction now
  rewrites every bracket in both bodies — including imported ones — instead
  of leaving a stale `[equipped:Shirt]` behind.
- **Warnings: the Anetheron Slammer button — EXPERIMENTAL, off by default.**
  A boss warning you click: a secure button that drinks a Sulfuron Slammer
  (the Midsummer drink whose burn breaks Anetheron's Sleep) — `CLICK NOW`
  in red when the Sleep window opens (16 s after engage / 16.5 s after each
  Sleep, the PTR-tested numbers of the "Sleep & Slam" WeakAura), a cast bar
  along the icon's edge when the boss shows one, `COVERED` in green while
  the burn will outlast the landing, a Glass chime at the window and an air
  horn at a cast you are not covered for. Shown while Anetheron is in view
  or the fight runs (secure frames cannot appear mid-combat). `/nock
  slammer test|cast|sim [secs]|off`. Warnings → Boss; test it on a real
  pull before trusting it. The shopping list's curated restock gains 20
  Slammers. (`Modules/SlammerEngine.lua`, `Modules/SlammerWatch.lua`,
  `UI/Frame_SlammerButton.lua`.)

- **Warnings: the Ripper / Transporter ALT F4 countdown.** Casting the
  Dimensional Ripper - Area 52 or the Ultrasafe Transporter: Toshley's
  Station puts big centre-screen text up: the whole seconds (9 … 1) down to a
  moment just before the cast ends, then a red pulsing **ALT F4** at that
  moment. Close the client
  right there and you keep the trinket's side effect (a bigger character is a
  real help in a raid) without the trip. Nock only counts — it never closes
  anything. The lead (1 s by default), the text size and an optional sound at
  the flip are under Warnings → You; unlock frames to place it.
  `/nock ripper test [secs]` runs a fake cast, `/nock ripper off` ends it,
  `/nock ripper` dumps what the watcher resolved. On by default — it only ever
  triggers on those two trinkets' casts. (`Modules/RipperEngine.lua`,
  `Modules/RipperWatch.lua`, `UI/Frame_RipperCountdown.lua`;
  `Tests/ripper_engine_test.lua`.)
- **Warnings: quiver almost empty.** A red square with your ammo's icon and
  the count when the arrows (or bullets) physically IN your quiver or ammo
  pouch drop below the threshold (400 by default, slider 50-2000) — a
  different number from the info row's arrow counter and the shopping list's
  ammo total, which add the stacks in your regular bags and your arrow makers'
  charges. In and out of combat. No quiver equipped, no warning.
  (`Modules/Warnings.lua`.)
- **Shopping list: show stocked items, and Fel Mana.** A tick in the panel's
  top-left corner (also Options → Shopping → "Show stocked items too") lists
  every tracked item, the stocked ones greyed with a green count, so the panel
  doubles as an inventory check. The mana-potion line now also counts Fel Mana
  Potions. (`Modules/ShoppingList.lua`, `UI/Frame_ShoppingList.lua`,
  `Core/Constants.lua`.)
- **Debuff tracker: Scorpid Sting and Insect Swarm, and an order.** Both
  mitigation debuffs are in the preset list, OFF until you switch them on
  ("Restore preset defaults" puts them back off). Every tracked debuff —
  presets and your custom ones — now has Up / Down buttons in Options, plus a
  "Reset order". (`Modules/DebuffTracker.lua`, `Core/Constants.lua`,
  `Config/Options.lua`.)
- **Classic HUD: the Spec cooldown row hides when you don't have the spell.**
  Readiness / Silencing Shot / Bestial Wrath is picked by your most-pointed
  talent tab; a hunter without the 41-point talent used to see it anyway, ready.
  The row is now dropped from both grids while the spell is unknown, and the
  Classic grid finally rebuilds on a respec. (`Modules/Cooldowns.lua`,
  `UI/Frame_ReactCooldowns.lua`.)
- **React proc row: pet Frenzy, a MOVE IN alert, and nothing important lost on
  a boss pull.** The pet's Frenzy proc has a slot (its own toggle under React →
  Buff rows) — and a mode: *Missing on bosses* (the default) keeps the slot
  there for the whole fight while a raid boss is targeted, bright while Frenzy
  is up, greyed while down and MISSING once it has been down 2 seconds (a
  dropped proc, not the gap between two); on trash and in dungeons it shows
  when up. *When up* and *Missing always* are the other two. Needs the Frenzy
  talent and a live pet. A live target outside Auto Shot range shows a greyed Auto Shot
  icon labelled MOVE IN (toggle `movein`; works at a dummy too). And the row —
  ten slots, anything past that dropped — now fills alerts → Windfury → pet →
  your own procs, so a Lust + Drums + RF + trinkets pull drops a trinket proc
  instead of Windfury or the Grace alert, which is what "missing on bosses"
  was. (`UI/Frame_ReactBuffs.lua`.)
- **Classic HUD: the Buff Row.** The React proc row — procs, utility buffs,
  Windfury, the pet's Frenzy, MOVE IN — floats above the Classic HUD too, in
  the React look: just above the cast bar by default, draggable anywhere when
  unlocked (or via its nudge pad; the pad's reset puts it back), HUD-relative
  so it follows the HUD's scale and drags (Layout → HUD elements → Buff row,
  on by default; its own scale under Per-element scaling).
  Its settings live on a new **Classic HUD → Buff Row** page that is the same
  page as React HUD → Buff Row: one implementation, one set of profile keys,
  so a change on either side is the other's. Only the on/off switch, the
  placement and the scale are per HUD mode. (`UI/Frame_ReactBuffs.lua`,
  `UI/HUD.lua`, `Config/Options.lua`.)
- **Unlocked frames say their name.** While the HUD is unlocked every movable
  frame — the HUD box, each row, the cast bar, the buff row, the medallion,
  the Misdirection panel, the trackers, the shopping list, the side panels,
  the corner icons — wears a small green name tag in its corner, so a
  screenshot of an unlocked layout says which panel is which even when they
  overlap. Rows are named in plain words (Rotation, Swing Timers, Cooldown
  Grid, …). (`UI/EditMode.lua`, `UI/HUD.lua`.)
- **Minimap icon.** The Nock mark on the minimap: left-click opens the
  settings, right-click locks / unlocks all frames. General → "Minimap icon"
  or `/nock minimap` hides it. (`Core/Minimap.lua`.)
- **"Hide out of combat" — two refinements.** Practice mode keeps the HUD up
  whatever the switch says. And the same switch now also hides the buff
  tracker and the Misdirection panel while you are RESTED (an inn, a city) —
  not merely out of combat, where both are wanted between pulls.
  (`Core/State.lua`, `UI/HUD.lua`, `UI/Frame_BuffTracker.lua`,
  `UI/Frame_Misdirect.lua`.)

- **Practice: movable panel and review window, `/nock practice reset`.** The
  practice panel and the fight review now drag by their title bar whenever no
  fight is running — locked only while a fight is on — regardless of the
  global lock, since these are tools rather than HUD chrome. The review window
  rides above the panel and the HUD (HIGH strata, toplevel); the panel is
  toplevel too. `/nock practice reset` re-centres both windows and drops
  their saved positions. (`Modules/Practice.lua`, `UI/Frame_Practice.lua`,
  `UI/Frame_PracticeTimeline.lua`.)

- **Practice: the conveyor.** Three lanes — SHOTS, WEAVE, PROCS — scroll
  smoothly right to left past a fixed gold hit line (30% of the lane width by
  default): shot blocks sized to their own cast time, a weave band that
  appears once the swing is ready, and proc icons with their remaining time.
  A clip turns the crossing auto red as it hits the line, with the verdict
  toast anchored right there. Docked, it's a strip built into the practice
  panel; the panel's Undock/Dock button pops it into its own movable window
  at the timeline width, dragged by its lane-label gutter whenever no fight
  runs. New Options under Utilities → Practice → Conveyor & review: speed
  (px/s), past and lookahead seconds, hit line position, and the docked
  toggle (flips live via `NOCK_PRACTICE_DOCK_CHANGED`).
  (`UI/Frame_PracticeConveyor.lua`, `Core/PracticeTimeline.lua` `T.Strip`,
  `UI/Frame_Practice.lua`, `Config/Options.lua`, `Config/Defaults.lua`.)

- **Practice: scenario catalog and picker.** `Practice.BuildCatalog` turns
  every turret bracket from `Rotations/Profiles.lua` and every weave
  notation into a 60 s paper drill with its haste pinned (`lock=`/`ews=`)
  and its procs HELD to match the notation each drill claims — so the
  rotation can't rename itself mid-drill — alongside the built-in proc
  scripts, your own scenarios and Free play (no auto-stop, procs roll live).
  A scenario whose name a paper drill or script already owns is dropped with
  an error rather than silently shadowed, and a weave notation with no
  drill mapping is skipped the same way. `/nock practice scenarios` (also
  wired to the panel's scenario card) opens a window listing the whole
  catalog as cards in five groups, current pick gold-bordered, Free play and
  "+ New..." dashed; a card click sets the scenario and closes,
  "+ New..." jumps to Options. The scenario DSL keeps `hold=` (pin a proc up
  without rolling it) and `len=0` (open-ended, i.e. Free play) from earlier
  tasks. (`Modules/Practice.lua`, `UI/Frame_PracticeScenarios.lua`,
  `Config/Defaults.lua`.)

- **Practice: icon proc palette.** The five text proc buttons and the QS
  checkbox are now seven React icon tiles — RF, Lust, Drums, DST, Pot, QS,
  KC — captioned underneath, desaturated while down, each with a Cooldown
  child that sweeps backwards for a proc's remaining duration and forwards
  for its cooldown; KC takes no clicks since only a crit opens its window.
  In a paper drill the tiles stay visible but inert and read "locked" since
  the scenario pins the haste. The per-slot cooldown swipe sits on its own
  text-layer child (the `textLayer` pattern from `UI/Widgets.lua` /
  `UI/Frame_PetStatus.lua`) so it no longer paints over the slot's own time
  and label text. (`UI/Frame_Practice.lua`, `Modules/Practice.lua`.)

- **Practice: panel restyle.** The practice panel is rebuilt at 560 px on
  the current visual system: a title bar (grip, gold PRACTICE, a state chip
  — READY / FIGHT m:ss / FIGHT OVER — and an eWS/notation/latency info
  chip, then Start/Stop, Review and leave), a scenario card that opens the
  picker (swatch, name, sub-line, change chip) beside the NOW/NEXT slots and
  a fit/wait hint line, the conveyor strip, five stat tiles (auto/GCD
  efficiency, clips, weaves, kill command), the proc palette, and a footer
  with the keys summary and Keys/Options/Undock buttons. The old recent-press
  tile strip, plain score/footwork/status lines and the scenario dropdown are
  gone — the conveyor and the tiles carry what they showed.
  (`UI/Frame_Practice.lua`, `Modules/Practice.lua` `CurrentCatalogItem`.)

- **Practice: review restyle, letter grade, live mode removed.** The fight
  review window is rebuilt the same way: a title bar (grip, gold FIGHT
  REVIEW, a chip naming the fight on screen — scenario, length, seed, an
  infinity sign for Free play — and an eWS/notation/latency chip, then Copy
  report and close), a grade block (a 95%+ A down to an F, with a plus for
  the top third of a band) beside six stat tiles (auto/GCD efficiency,
  clips, weaves, kill command, opener), and fault rows whose verdict is now
  a severity chip (bad/warn/good) instead of coloured text, with the Top fix
  in a gold-bordered box. Copy report carries the grade. Live mode — the
  playhead, the lookahead ribbon, and the `practiceTimelineLive` /
  `Lookahead` / `Head` options — is gone; the conveyor is the live surface
  now. (`UI/Frame_PracticeTimeline.lua`, `Modules/PracticeGrader.lua`
  `G.Grade`, `Modules/Practice.lua`.)

- **Practice mode (phase 2, turret drills).** `/nock practice` runs a
  simulated fight on your real HUD: no target, no casts. Your Steady /
  Multi / Arcane keys drive a simulated hunter (swing grid, wind-up, clip
  band, GCD, spell queue, your live latency) and a toast grades every press
  — CLIP, LATE, STEADY WON'T FIT, CATCH-UP MULTI MISSED, GOOD — with a
  scorecard on Stop fight (auto/GCD efficiency, clips, damage vs the paper
  rotation). Keys fall back to your real buttons the moment combat starts.
  Settings under Utilities → Practice. Weaving, procs, scenarios and the
  fight timeline are next. The panel now guides the drill — NOW/NEXT icons
  from the rotation engine, a strip of your last presses tinted by verdict,
  a live score line — and mashing a key is never a fault (mashing the spell
  already casting is ignored; only a different key pressed too early counts).
  The weave key stands down while practice is on — it stays bound and runs an
  empty macro, so a mob that pulls mid-drill hands it straight back (weave
  drills come in the next phase). `/nock practice keys` dumps what
  key detection saw, and the options key fields capture the combo you
  press. (`Core/PracticeModel.lua`, `Modules/PracticeEngine.lua`,
  `Modules/PracticeGrader.lua`, `Modules/Practice.lua`,
  `UI/Frame_Practice.lua`; live producers yield on `state.sim.active`.)

- **Practice mode (phases 4–5): procs, scenarios, Kill Command, opener,
  timeline.** Haste now moves during a drill, cooldowns are graded like the
  shot keys, and a timeline lets you walk the fight back. Broken out below.

- **Practice: procs and scenarios.** Panel buttons for RF, Lust (Bloodlust),
  Drums, DST (Dragonspine Trophy) and Pot (Haste Potion), plus a Quick Shots
  toggle, fire the same haste sources a real fight would. A scenario
  dropdown picks one of five built-ins (Clean French, Rapid Fire at 5 s,
  RF + Quick Shots, Lust + RF + Drums, Raid pull) or a scenario typed into
  Options in the DSL `Name: rf@5 lust@20 drums@20 dst@30 pot@21 qs@5
  ews=2.17 lock=5:5:1:1 len=90 qs=off` — procs at seconds, `ews`/`lock` pin
  the speed or notation, `len` auto-stops the fight, `qs=off` disables the
  roll. A seeded RNG (`Seed` in Options) makes Quick Shots rolls and crits
  repeatable, so two attempts at the same seed and scenario differ only in
  what you pressed. (`Modules/PracticeEngine.lua`, `Modules/Practice.lua`,
  `UI/Frame_Practice.lua`.)

- **Practice: Kill Command windows.** Any crit — auto, Steady, Multi or a
  melee hit, rolled on the same seeded RNG at your live crit chances —
  opens a 5 s Kill Command window. The tracked cooldown slot glows while a
  window is open, and the report/scorecard gains `KC: windows n · used m`.
  (`Modules/PracticeEngine.lua`, `Modules/PracticeGrader.lua`,
  `Modules/Practice.lua`.)

- **Practice: cooldown keys and opener grading.** Rapid Fire, Bestial
  Wrath/spec, both trinket slots (`/use 13` / `/use 14`), Drums and the
  Haste Potion are taken over the same way the shot keys are, each with its
  own Options key field. The opener now grades against a selectable anchor
  — pull, Bloodlust, Drums, Haste Potion or Rapid Fire — checking each
  listed cooldown against it; a cooldown fired before the anchor lands is
  called `EARLY` rather than credited. The report's `Opener (anchor): …`
  line marks Steady timing, Multi-on-pull and every cooldown.
  (`Modules/PracticeEngine.lua`, `Modules/PracticeGrader.lua`,
  `Modules/Practice.lua`.)

- **Practice: per-haste-window scorecard.** The scorecard now cuts a
  window per haste state, each with the expected notation next to the one
  you actually played, its own auto/GCD efficiency, and paper damage for
  that window — the haste-adaptation grade the phase-4/5 design asked for.
  (`Modules/PracticeGrader.lua`, `Modules/Practice.lua`.)

- **Practice: report Analysis block.** `/nock practice report`'s copybox
  now opens with a `scenario/seed` header and gains an Analysis block: a
  `Top fix` line (fault code, count, cost, advice) followed by each fault's
  you did / expected / cost. (`Modules/Practice.lua`.)

- **Practice: timeline window.** `/nock practice timeline`, a panel
  button, or Stop fight (auto-opens) brings up a window with five lanes —
  paper, auto, cast, melee, procs — painted with spell icons, verdict marks
  with You did/Expected tooltips, and expected-cast ghosts. Analysis rows
  below the lanes jump the view to the fault when clicked; Copy report
  opens a copybox with the plain-text report. A live-scrolling mode (Live
  in Options → Timeline) keeps a playhead and a lookahead ribbon on every
  lane while a fight runs, tunable alongside px/s, width and the ✓-marks
  toggle. (`UI/Frame_PracticeTimeline.lua`, `Modules/Practice.lua`.)

- **Practice: Options — Procs & scenarios / Opener / Timeline.** Three new
  sections under Utilities → Practice: Procs & scenarios (Quick Shots
  toggle, seed, scenario dropdown, custom-scenario editbox), Opener (anchor,
  opener GCD count, opener Steady cast time, per-cooldown checkboxes) and
  Timeline (px/s, width, live, lookahead, playhead position, ✓ marks), plus
  six new cooldown key fields (Rapid Fire, Bestial Wrath/spec, Trinket 1,
  Trinket 2, Drums of Battle, Haste Potion). (`Config/Options.lua`.)

- **Practice: the auto bar holds through a clip.** A Steady fired into the
  clip band used to re-anchor the auto bar to the pushed shot the moment the
  cast began — a jump back of the whole overlap. The bar now fills to the
  grid and sits full as a held shot until the late auto fires, exactly as
  live (`Nock.AutoSwingLive` treats a practice fight as combat).
  (`Core/State.lua`, `Modules/PracticeEngine.lua`.)

- **Practice: `/startattack` is range-aware.** A `/startattack` in a
  Steady/Arcane macro used to switch the sim's auto to melee mode on every
  press (Arcane spam "reset" the timer; after one weave the autos died). As
  live, at range it now starts Auto Shot (never re-basing a running grid) and
  only inside melee reach — or on a held weave key — starts the melee auto.
  `/stopattack`, Raptor and the poke still count only on the weave key
  (`/nock practice keys` lists them as `(weave-only)`).
  (`Modules/PracticeEngine.lua`, `Modules/Practice.lua`.)

- **Practice: no dead sliver between melee and Auto Shot.** The sim's Auto
  Shot minimum was 5.01 yd against a 5.0 yd melee reach, so one backpedal
  tick could park you at 5.00–5.01 — painted PERFECT, but unshootable — where
  a wind-up stuck forever and every Steady queued behind it ("auto just
  stops"). Minimum is now the melee reach, as live. A weave held before the
  first auto no longer reports a nonsense WEAVE SLOW budget.
  (`Core/Constants.lua`, `Modules/PracticeEngine.lua`.)

- **Practice: stepping in no longer kills the auto.** Entering melee without
  the weave key pauses the shot (too close) and it resumes on the way out;
  it used to disarm the auto outright, blanking the auto bar and the weave
  lane until the next Steady re-armed it. Only `/startattack` switches the
  auto to melee. (`Modules/PracticeEngine.lua`.)

- **Practice: Arcane never touches the auto timer.** An instant no longer
  counts as a cast for the clip rule (it used to push a wind-up that had not
  started), fires at once even inside the wind-up when the GCD is free, and
  a shot press during a weave hold no longer re-arms the auto — only
  `!Auto Shot` switches the auto back to ranged (and switches the melee auto
  off). Spamming Arcane mid-weave used to reset the grid.
  (`Modules/PracticeEngine.lua`.)

- **Practice assumes the Snowball poke.** A `[noequipped:Shirt]`-gated
  `/use Snowball` line used to be resolved against the shirt you practise
  in, silently dropping the poke from the drill. The sim now strips garment
  gates and grades the boss-fight macro. (`Modules/Practice.lua`.)

- **Practice: `/startattack` inside melee swings at once.** Without a
  Snowball poke the sim always waited for the server's 0.5 s re-check from
  the moment you stepped in, so a key pressed inside melee and a quick
  backpedal never landed. Starting the attack from inside range swings
  immediately, as live; the pulse applies only when you start attacking from
  outside and walk in. The first auto of a fight is no longer measured
  against a grid that did not exist yet. (`Modules/PracticeEngine.lua`.)

- **Practice grades the way-out weave fairly.** Stepping into melee before
  the key no longer closes the weave window (it read as WEAVE MISSED), a
  weave begun inside melee gets a zero step-in leg instead of none, and
  DEAD ZONE now means "still inside when the auto's wind-up wanted to
  start" rather than "a Steady no longer fits" — the gap you weave in.
  `/nock practice debug` captures every engine event; `/nock practice
  debuglog` opens them in a copybox. (`Modules/PracticeEngine.lua`,
  `Modules/Practice.lua`.)

- **Practice credits fast weaves on the way out.** The sim applied your weave
  key with your live latency but moved you instantly, so a poke-and-backpedal
  weave found you already out of melee and nothing landed. The engine now
  judges melee the way the server does — against where you were when the
  press was made — so a hit earned inside melee lands even after you've
  backed out. (`Modules/PracticeEngine.lua`.)

- **Practice footwork is speed-only.** The weave drill no longer tracks a
  target position or your facing (the geometry anchor put the virtual target
  behind you). Running closes, backpedalling retreats, standing holds —
  nothing moves you but your keys, so the bar stops the instant you do. The
  bar is your pixel finder: creep until the thumb sits on the melee divider,
  then a tap forward is in and a tap back is out, exactly the pixel weave you
  do live. (`Modules/PracticeEngine.lua` `Reckon`, `Modules/Practice.lua`.)

- **Practice range bar reads the real distance.** The drill maps its known
  distance straight onto the bar (same states and border values as the live
  glide, continuous everywhere), so the thumb moves smoothly with your feet
  and never snaps or RESYNCs. Past 10 yd it
  resolves the finding ladder from the virtual distance (with your Hawk Eye
  / Scatter rungs) instead of going blank. (`Core/PracticeModel.lua`
  `RangeProg`/`LadderBracket`, `Modules/Practice.lua`.)

- **Practice keeps your auto-backpedal.** With a "Clever" weave macro
  (`/click MovePadBackward` in both bodies) the weave key now still runs the
  Movement Pad step-out during a drill — hold backs you out, release stops
  you — while the attack lines stay simulated. The button runs practice
  bodies (`Core/WeaveMacro.lua` `PracticeBody`) instead of an empty macro;
  key-only footwork runs nothing, as before. (`Modules/WeaveBind.lua`.)

- **Practice mode (phase 3, weaving).** The drill now models the melee
  weave. A virtual target stands `Start distance` yards out at the pull,
  and either your real footwork (`UnitPosition`, or dead-reckoning off your
  run/backpedal speed where that's unavailable) or the engine's own timer
  ("Weave key only" footwork) carries you toward and away from it. Hold
  your real weave key to step in — the sim reads your actual Weave Bind
  macro to know whether the hold presses Raptor Strike or just melee
  attacks, so it lands a Raptor hit (off cooldown) or a plain white hit at
  the swing's own instant, and charges the same re-arm cost for an early
  release that the live retry grid does. Five new verdicts: WEAVE ✓, WEAVE
  SLOW (a leg over the slow-leg threshold), WEAVE MISSED (a free window
  with no weave), RE-ARM (an early release), DEAD ZONE (still in melee
  past the point a Steady would fit). The panel gained a footwork caption
  and weave counts on the score line; new settings under Utilities →
  Practice → Weave (footwork, start distance, step time, melee/re-arm
  retry pulses, slow-leg threshold). `/nock practice pos` dumps the sim's
  read on your position for troubleshooting. (`Modules/PracticeEngine.lua`,
  `Modules/PracticeGrader.lua`, `Modules/Practice.lua`,
  `UI/Frame_Practice.lua`, `Config/Options.lua`.)

## 1.0.27

- **Every classic bar's background is now colourable.** The track behind each
  bar -- the part that shows through wherever the fill hasn't reached -- was
  hardcoded to black with a black 1px edge, which is why the classic HUD read
  as a stack of black boxes. The Auto Shot, Melee and GCD bars (Classic HUD ->
  Swing Bars), the mana bar, the range finder, the Shot Bars timeline (Classic
  HUD -> Shot Bars) and the cast bar each gained their own **Bar background**
  block: fill colour + opacity and border colour + opacity. Per bar, not
  global, so you can leave the ones you like alone. Defaults reproduce the old
  look exactly, so nothing changes until you touch one. Note the cast bar now
  has two blocks -- *Background* skins the panel around the icon and bar,
  *Bar background* skins the bar itself.

- **Bar mark widths are now real screen pixels, and the marks are pixel-snapped.**
  A "pixel" in `SetWidth` is a logical unit the UI scale multiplies into actual
  screen pixels, and the two diverge hard: at a UI scale of 0.5333 (1440p on
  the 768-line default) a 2-logical-pixel tick is only 1.07 real pixels. That
  is why every mark on the Auto Shot bar rendered as the same dim hairline no
  matter what width it was given, and why they appeared to change width once
  you started shooting -- the measured swing duration and wind-up replace the
  seeded ones, moving every mark to a different fractional offset, where a
  solid quad straddles two pixel columns at half brightness each. Widths are
  now specified in device pixels and converted through the bar's effective
  scale, and mark positions are snapped so the quad's edges land on device
  pixel boundaries. Applies to both the React and classic Auto Shot bars, and
  re-applies automatically when the effective scale changes.

- **Every mark on the React Auto Shot bar is now styleable.** The Steady clip
  tick, the Multi clip tick, the wind-up commit landmark and the eWS brackets
  each gained a width and a colour under React HUD -> Skin, joining the GCD
  divider and the gold fill. Defaults reproduce the reference constants
  exactly, so nothing changes until you touch one, and all of them are in
  "Reset skin to reference look". These are React-scoped keys: the classic HUD
  keeps its own clip tick colours, so the two HUDs can be styled apart.
- **The classic Auto Shot bar's clip ticks gained widths too.** It already had
  colour control for its three ticks but no width; `clipTickSteadyWidth` /
  `clipTickMultiWidth` / `clipTickWindupWidth` sit beside those colours, each
  defaulting to the hardcoded 2px.
- **The React bar legend now shows your colours, not the reference ones.**
  Three of its swatches were hardcoded because the tick colours used to be
  fixed constants; they follow the profile now, and the miniature's ticks
  follow your configured widths as well.

- **GCD divider on the React Auto Shot bar (off by default).** The reference
  WeakAura draws the global cooldown onto the swing bar as a moving divider;
  Nock can now do the same. It is not a threshold like the red/orange clip
  ticks — it runs the GCD's *own* progress across the bar the way the gold
  fill runs the swing, and it follows the Auto Shot bar's fill direction:
  Converge puts one purple line in from each edge, left/right a single line
  from the fill's origin edge. Nothing is drawn while you're off the GCD.
  Switch it on under React HUD → Bars; width and colour live under Skin.
  (`UI/Frame_ReactCluster.lua`, `UI/Widgets.lua`, `UI/AceGUI_BarLegends.lua`,
  config.)
- **The auto bar's marks now share one projection.** The "fraction of the
  cycle → point on the bar" arithmetic existed twice in
  `Frame_ReactCluster.lua` (the clip/wind-up pair and the eWS brackets) and
  the GCD divider would have made three. It is now `Nock.UI.ReactAxisPoint`,
  used by all of them and covered by `Tests/react_gcd_divider_test.lua` — the
  same lesson the clip threshold taught.

- **The React buff row can be moved.** It was welded above the cluster with no
  way to shift it; it is now freely placeable, dragged by its edit border while
  unlocked or nudged a pixel at a time from the pad. Resetting the pad re-welds
  it to the default position above the cluster, where it still lifts itself
  around the cast bar.

- **Helpers panel overhaul — buffs are now matched by spell ID.** The old
  matcher compared aura *names*, which quietly never worked for several
  helpers: a scroll's aura is named just "Agility" / "Strength" (not "Scroll
  of Agility"), so both scroll reminders were stuck on "missing" forever no
  matter what you drank. Elixir auras have the same problem — they use short
  names like "Major Agility" and "Greater Armor", not the item names. Every
  ID now lives in a new `Core/ConsumeData.lua` and is matched by ID across all
  ranks.
- **Three more ID bugs fell out of verifying that list against Wowhead.** The
  Undead reminder checked your bags for item 12404 believing it was the
  Consecrated Sharpening Stone — that's the plain Dense stone; the consecrated
  one is 23122, which was sitting in the *regular* stone list. Gift of Arthas
  was tracked by 11374, which is the disease it procs onto whoever hits you,
  not the buff you wear (11371). And four of the seven tracked "hunter foods"
  were the wrong items — three of them plain vendor food that grants no Well
  Fed buff at all, and one (31672) Mok'Nathal Shortribs rather than the Spicy
  Hot Talbuk it was labelled as.
- **Food and pet food both got wider and more accurate.** The food list now
  leads with Ravager Dog (+40 attack power — the actual hunter food, which
  wasn't tracked at all) and includes Spicy Hot Talbuk, Grilled Mudfish,
  Spicy Crawdad and Fisherman's Feast. Pet food now also recognises Sporeling
  Snack alongside Kibler's Bits, so the badge is labelled "Pet food". Your
  pet's food aura is named "Well Fed" exactly like your own, which is one more
  thing name matching could never have separated.
- **New "expiring soon" state.** A buff that's still up but under a
  configurable threshold (default 5 minutes) now surfaces in colour with a
  countdown, instead of staying invisible until it falls off mid-pull. Set the
  threshold to 0 for the old missing-only behavior.
- **The panel is a proper floating panel now.** Drag it while unlocked, nudge
  it a pixel at a time, and it keeps its position per profile. It carries the
  standard Background block (fill + LSM border) and icon size / gap / scale
  sliders. Since it's hidden outside instances and in combat, unlocking shows
  a preview row so there's actually something to grab.
- **New `/nock helpers` diagnostic.** Dumps every gate verdict, each helper's
  status, which tracked buff IDs are on you, and which tracked items are in
  your bags — so a helper that disagrees with reality names its own bug.
  (`Core/ConsumeData.lua`, `Modules/Helpers.lua`, `UI/Frame_Helpers.lua`,
  config; guarded by `Tests/consume_data_test.lua` and
  `Tests/helpers_engine_test.lua`.)

## 1.0.26

- **Free placement is now Classic-only.** The free layout toggle leaked into
  the React look, scattering the React cluster and cooldown strip to stale
  positions and tearing their seam apart. React now always uses its grid;
  saved free positions survive untouched for switching back to Classic. In
  free layout the classic HUD's backdrop box is hidden entirely (it no longer
  eats clicks), and the pet-status, repair and totem panels become
  independently placeable — transient panels hold a preview open while
  unlocked so they can be dragged. Guarded by `Tests/free_layout_test.lua`.

- **"Hide Blizzard's cast bar" toggle** in the shared cast bar settings
  (General → Cast bar and Classic HUD → Cast Bar, off by default). Hides the
  default player cast bar so only Nock's shows. Turning it back off restores
  the default bar live where the client allows; otherwise a chat note asks
  for a /reload. (`Modules/CastBar.lua`, `Config/Options.lua`,
  `Config/Defaults.lua`.)

- **Classic cast bar: padding, background and border settings.** Classic HUD →
  Cast Bar grows a Padding slider (the inset between the panel edge and the
  icon/bar — the panel resizes with it) and the same "Background" block the
  floating panels got: fill color + opacity, LibSharedMedia border style with
  thickness, color and opacity. Defaults reproduce the previous hardcoded
  look. Heads-up in the border tooltip: the panel sits flush against the HUD
  box, so a thick border breaks that seamless join. Guarded by
  `Tests/options_tree_test.lua`. (`UI/Frame_CastBar.lua`,
  `Config/Options.lua`, `Config/Defaults.lua`.)

- **The HUD Background section moved from General to HUD & Bars → Classic
  HUD.** The backdrop box only exists in the classic look (React draws no box
  — its styling is the React → Skin subtab), so its settings now live with
  that look. Same keys, nothing resets; a note on the page points React users
  at Skin.

- **Per-panel background styling for the classic floating panels.** The
  Misdirection tracker, Buff Tracker (both grids), Debuff Tracker, and
  Shopping List each get a "Background" section on their own options tab with
  the same depth as the HUD's Background page: fill color + opacity, and a
  LibSharedMedia border style with thickness, color and opacity. Defaults
  reproduce each panel's previous hardcoded look (the debuff grid stays
  invisible until you style it); the green unlock outline still always wins
  while repositioning. The MD tracker's existing background-opacity setting
  carries over — its border no longer auto-fades with the fill, it has its
  own opacity slider now. Guarded by `Tests/options_tree_test.lua`.
  (`UI/Widgets.lua` `ApplyUserPanelStyle`, the four panel frames,
  `Config/Options.lua` `panelStyleArgs`, `Config/Defaults.lua`.)

- **Experimental: Retry-Timer** (Experimental → Retry-Timer, off by default,
  both HUD looks). A weave-release timing bar glued under the HUD while the
  weave key is held: after `/cast !Auto Shot` the client re-checks on a ~0.5s
  pulse counted from your press (Aerthax's "retry grid", Classic Hunter
  Discord 2022), so a release mid-recharge delays the shot by up to half a
  second — unless it lands on a green free notch (exactly 0.5s/1.0s before
  ready) or anywhere after ready. The bar draws the cost boxes reddening
  toward each notch, the latency-shifted free zone, a sweeping playhead and a
  color-coded "+0.32" cost readout, and dims once a release is free. Height,
  readout and notches are configurable; preview while unlocked. For the
  trial period "Always show (testing)" ships ON — the bar stays on screen
  whenever the Retry-Timer is enabled, even between swings; turn it off for
  hold-only.
- **The Retry-Timer answers "did my !Auto Shot press register?"** — a status
  chip on its left edge: green FIRING while the wind-up runs (the shot is
  committed, nothing can clip it), AUTO ON when auto-repeat is armed (the
  press landed), neutral MELEE while the toggle is off mid-hold (expected —
  /startattack switched you), and a blinking red AUTO OFF when the toggle is
  dead in combat with no hold — the state that loses a whole swing cycle. The
  chip stays visible in always-show mode so a cancelled auto-repeat can't
  hide.
  Driven by START/STOP_AUTOREPEAT_SPELL and the measured wind-up; guarded by
  `Tests/release_arm_test.lua`.
  (`UI/Frame_ReleaseBar.lua`, `Core/State.lua`, `Core/Core.lua`,
  `Core/Constants.lua`, config.)
- **The model is unverified on Anniversary, so it ships with its own gate:**
  `/nock weavelog` (any mode) now prints `release->auto predicted +Xms,
  measured +Yms` for every weave — predicted is the new shared
  `Nock.ReleaseCost` sawtooth, measured is the swing timer's real `autoDelay`
  for that shot. If the pairs track on a dummy, the bar's promise holds; if
  not, the experiment stays off. Guarded by `Tests/release_cost_test.lua`.
  (`Modules/WeaveBind.lua`.)

- **`/nock weavelog report`** — every weavelog line is also captured (with a
  session-relative timestamp, 500-line cap keeping the newest) and the report
  command exports the whole session to the copyable text window with a
  context header (version, eWS, wind-up, latency). Works during or after a
  session; starting a new one resets the buffer. (`Modules/WeaveBind.lua`,
  `Core/Core.lua`, `Tests/weavelog_report_test.lua`.)

## 1.0.25

- **Settings reorganized: HUD & Bars now splits into Classic HUD and React
  HUD.** The active look is marked "(active)" in the list, and the HUD & Bars
  landing page carries the look picker. Where did things go?
  - Layout, Swing Bars, Mana Bar, Range Finder, Cooldown Grid → Classic HUD.
  - Rotation → Classic HUD → Shot Bars (same settings, honest name).
  - The React HUD page is now six subtabs: Size & Elements, Bars, Range Bar,
    Cooldown Grid, Buff Row, Skin.
- **Shared settings now show up in every home that needs them** (same setting,
  multiple doors): the HUD look picker (General, HUD & Bars, React), the weave
  engine tunables (Classic → Shot Bars and React → Bars), non-combat casts
  (General, Classic → Cast Bar, React → Size & Elements), and custom cooldown
  entries (both grid pages — one list, editable from either side).
- **New: Classic HUD → Cast Bar page** — the classic cast-bar settings in one
  place, behavior and styling together.
  (`Config/Options.lua`, `Tests/options_tree_test.lua`.)
- **`/nock diag` now opens in the copyable text window** (like `/nock fonts`)
  instead of printing to chat, so the whole report pastes back in one Ctrl+C.
  (`Core/Core.lua`.)
- **Classic cast bar and swing bars are now styleable.** Classic HUD → Cast
  Bar gains a styling section: bar height (icon and panel resize with it), its
  own LSM texture, fill color, and a spell-icon toggle (off stretches the bar
  full width). Swing Bars gains fill color pickers for the Auto Shot and melee
  bars plus the three clip-tick colors (Steady clip, Multi clip, wind-up
  mark). Defaults reproduce the original look exactly. (`Config/Options.lua`,
  `Config/Defaults.lua`, `UI/Frame_CastBar.lua`, `UI/Frame_SwingTimers.lua`.)
- **Experimental split into sub-pages** — V3 Medallion (icon + countdown
  dial), Sapper Column, Zoomed Weave Bar — one experiment per page instead of
  one scroll. (`Config/Options.lua`, `Tests/options_tree_test.lua`.)
- **Warnings page reorganized into themed sub-pages.** Instead of one endless
  scroll, the sidebar under Warnings now lists Appearance & Preview plus five
  themed pages — You, Pet, Combat, Gear & Binds, Boss — each a short list of
  the familiar warning boxes. Warnings carry their category in the catalog, so
  new ones file themselves (unknown categories land under "Other" rather than
  disappearing). Helpers keeps its short flat list. (`Config/Options.lua`,
  `Modules/Warnings.lua`, `Tests/options_tree_test.lua`.)

## 1.0.24

- **The React Hunter's Mark icon names the hunter who cast it.** With several
  hunters on one boss, "is the mark up" was only half the question — the other
  half is whose it is and whether anyone is going to refresh it. The caster's
  name now sits along the bottom of the icon, under the countdown. Nothing is
  shown when the client won't name the caster (a hunter outside your group, or
  one who has moved out of range), so an unlabelled mark means "unknown", never
  "unowned". No new setting: the corner icons are already opt-in on the React
  HUD tab. (`Modules/Auras.lua`, `UI/Frame_ReactCorners.lua`, `UI/Widgets.lua`,
  `Core/State.lua`.)
- **Steam Tonk settling delay: 0.50s floor, default and minimum.** 0.40s was
  inherited from the community WeakAura, and it is a gamble — it sits close
  enough to the transform landing that one bad frame or latency spike welds you
  in place for the rest of the pull. The slider now stops at 0.50s, that is the
  shipped default, and **existing profiles set below it are raised on login**
  rather than grandfathered. Anything you have set at 0.50s or higher is left
  exactly where it is. (`Core/Constants.lua`, `Core/State.lua`, `Core/Core.lua`,
  `Modules/TonkGuard.lua`, `UI/Frame_TonkDial.lua`, config.)
- **Fixed: the React HUD tab ending at "Bar texture", with every setting below
  it missing.** Nock's texture and font dropdowns were being drawn by a library
  Nock doesn't ship — it only exists if some *other* addon supplies it, at
  whatever version that addon froze, and ElvUI is the one people kept hitting
  this through. Old copies of it error the moment you open a media dropdown,
  and every copy mistook the React Font row's "Reference (built-in)" label for
  a font filename. Either fault aborts the options panel mid-build, and
  everything below the point of failure then silently never appears — which is
  all you could see from the outside. Nock now always draws its own media
  dropdowns, and the "Reference (built-in)" / "Inherit (global)" rows can no
  longer be mistaken for a file, on every dropdown rather than just the one
  that broke. **Your saved settings are untouched — nothing needs re-picking.**
  (`Config/Options.lua`, `UI/AceGUI_LSMDropdown.lua`,
  `Tests/options_lsm_values_test.lua`.)
- **New `/nock diag`.** Reports which widget is drawing the media dropdowns and
  at what version, alongside the AceGUI and LibSharedMedia state. An options
  panel that stops halfway is silent by nature — if it ever happens again, this
  turns the report into one line. (`Core/Core.lua`, `UI/AceGUI_LSMDropdown.lua`.)

## 1.0.23

- **DO NOT RELEASE — the wipe-with-lust banner.** When you lie dead with the
  Sated/Exhaustion debuff still on you (the raid burned Bloodlust/Heroism
  this attempt), the boss-mark centre banner reads DO NOT RELEASE with the
  Sated icon, until you release, get resurrected, or the debuff runs out.
  Same banner, position and size as the Teron/Archimonde alert; boss marks
  keep priority. On by default (it can only ever appear while you're dead
  after a lusted attempt); toggle on the Warnings tab. `/nock norelease`, or
  the "Preview DO NOT RELEASE banner" button in the Warnings tab's Preview
  section, holds the banner open for 5 seconds so it can be placed without
  wiping (the sample-squares demo can't show it — it isn't a square).
  (`Modules/Warnings.lua`, `UI/Frame_BossBanner.lua`, `Core/State.lua`,
  `Core/Core.lua`, `Core/Constants.lua`, config.)
- **Devilsaur Tooth warning (off by default).** For carriers of the Un'Goro
  quest trinket: an amber square when a boss is targeted, the tooth is
  equipped, your pet is alive, and the pet's guaranteed crit (Primal
  Instinct, the buff the trinket's Use loads onto the pet until its next
  crit consumes it) is not up. Deliberately ignores the trinket's 2-minute
  cooldown — the warning means the crit isn't loaded, whether or not you can
  re-pop yet. Enable on the Warnings tab. The tooth also joins the
  wrong-trinket warning's default ID list (pop it pre-pull, swap a real
  trinket in; delist it in the Options box if you deliberately wear it) —
  note AceDB never re-delivers a changed default, so profiles that already
  edited that list keep theirs and must add 19992 by hand.
  (`Modules/Warnings.lua`, `Core/Constants.lua`, config,
  `Tests/wrong_trinket_ids_test.lua`.)
- **React range bar: the centre divider is yours now.** The melee-boundary
  tick in the middle of the React HUD's range bar gets a width slider
  (1-8px) and a colour picker on the React HUD tab → Skin, reference look
  1px white as before. Both participate in "Reset skin to reference look".
  (`UI/Frame_ReactCluster.lua`, config, `Tests/options_tree_test.lua`.)

## 1.0.22

- **Zoomed weave bar (experimental, idea by Erda).** New toggle on the
  Experimental tab (off by default; applies to the classic Range Finder and
  the React range bar alike). It crops the glide view: the outer part of each
  side is shaven off and the middle stretched across the full bar — same
  layout, same centered melee-boundary tick, but every step moves the bar
  further, so it reads faster and more directly. A zoom-level slider picks
  the magnification (1.5x-8x, default 2x = 25% shaven per side; 4x shows only
  the middle quarter). Beyond the zoom window the fill pegs empty/full. The
  40-8yd finding ladder is unchanged. One shared mapping in the range engine
  (`Nock.RangeEngine.ZoomFill`), LuaJIT-tested.
  (`Modules/RangeEngine.lua`, `UI/Frame_RangeFinder.lua`,
  `UI/Frame_ReactCluster.lua`, config, `Tests/range_engine_test.lua`.)

## 1.0.21

- **The Misdirection panel: charges, background, title.** Three additions,
  all defaulting to the current look:
  - **Remaining MD charges (3→1) on the active row's icon**, buff-stack
    style. The tracker was already reading the caster's Misdirection buff to
    detect the early three-shots fade — it now keeps the stack count it used
    to throw away. Only readable for grouped hunters the roster can inspect;
    when the client reports no count, no number renders.
  - **Background opacity slider** (Misdirection tab → Panel). Default 0.85 =
    the shared panel backdrop, exactly as today; the panel's outer border
    fades with it, so 0 leaves only the rows — no floating black outline. The
    green unlock border stays full-strength (you still need to find the panel
    to drag it). The old auto-pulse stays gone — this is a static,
    user-chosen alpha.
  - **"MISDIRECTION title" toggle.** Off hides the header and gives its
    height back to the panel; safe to flip in combat (the resize defers to
    the next out-of-combat tick, like every other MD geometry change).
  (`Modules/Misdirection.lua`, `UI/Frame_Misdirect.lua`, `Core/State.lua`,
  config.)
- **Rotation labels can carry a custom color.** The Rotation tab's rename
  section gains a color swatch per notation (teal "French", anyone?), applied
  everywhere the label renders — the React notation, the classic Auto Shot
  bar and the Shot Bars — always keyed on the built-in notation, so renames
  and colors compose. "Reset all colors" returns every site to its own
  default. (`Rotations/Profiles.lua` `DisplayColor`, the three label views,
  `Modules/ShotPredictor.lua`, config, `Tests/profiles_display_test.lua`.)
- **The React mana bar text is configurable.** React HUD tab → "Mana bar
  text": percent (the reference look, default), the actual value, both, or
  nothing — same formatter the classic mana bar uses.
  (`UI/Frame_ReactCluster.lua`, `UI/Widgets.lua` shared `FormatManaText`,
  `Tests/mana_format_test.lua`.)
- **The React HUD accepts your bar texture, font and font size.** React HUD
  tab → Skin gains React-scoped "Bar texture" and "Font" pickers
  (LibSharedMedia) plus a "Font size" slider (reference 9; all React text
  shifts together, keeping its proportions), everything defaulting to the
  fixed reference skin, exactly as before. They restyle the cluster fills, the glued cast bar, and the buff-row
  and corner-icon text; the chosen font also takes over the cooldown grid,
  which follows the classic HUD's global Font while the picker sits on
  Reference (that was the one React text that already obeyed the global
  option — the inconsistency is now a rule). Separate from the classic HUD's
  global Bar texture / Font on purpose; "Reset skin" restores Reference.
  (`UI/Widgets.lua`, `UI/Frame_ReactCluster.lua`, `UI/Frame_ReactCastBar.lua`,
  `UI/Frame_ReactBuffs.lua`, `UI/Frame_ReactCooldowns.lua`, config.)
- **The React cluster's bars can be re-ordered.** React HUD tab → Bar order:
  Up/Down per bar (Auto Shot / melee / range / mana), reset restores the
  reference stack. The cast bar keeps gluing to whatever ends up on top, the
  buff row above that; hidden bars keep costing zero height. Stored order
  self-heals through a sanitizer, so a damaged profile value can't wedge the
  layout. (`UI/Frame_ReactCluster.lua`, `UI/Widgets.lua`, `Config/Options.lua`,
  `Tests/react_order_test.lua`.)
- **The React corner icons (Aspect / Hunter's Mark) are movable in
  `/nock unlock`.** Drag one wherever you like, or click it for the nudge pad;
  the border turns green while unlocked to say it's grabbable. Positions are
  saved per icon and stay cluster-relative, so a moved icon still follows the
  HUD, scales with it, and vanishes in classic mode. The pad's reset re-welds
  the icon to its mirrored corner (the X/Y sliders keep driving un-moved
  icons). (`UI/Frame_ReactCorners.lua`, `Config/Defaults.lua`.)
- **The React proc row previews itself in `/nock unlock`.** The row is
  invisible whenever nothing procs — exactly when you're laying out the HUD —
  so while unlocked it now shows three placeholder procs (Rapid Fire, Quick
  Shots, Bloodlust) inside a green frame marking its footprint.
  (`UI/Frame_ReactBuffs.lua`.)
- **The turret rotation label now understands haste procs.** It used to be a
  raw effective-weapon-speed bracket lookup, which the 12-second Improved Hawk
  proc often fails to move across a bracket edge — at base eWS 2.17 the proc
  only reaches 1.89, still inside "5:5:1:1", so "5:6:1:1" never appeared (and
  on slightly slower gear it appeared by accident). The resolver now divides
  the known proc multipliers (Quick Shots ×1.15, Rapid Fire ×1.40,
  Bloodlust/Heroism ×1.30) back out to find your STATIC tier, and on
  no-static-haste gear answers from the rotationtools proc ladder: Hawk proc →
  "5:6:1:1" (Long French), Rapid Fire + Hawk or + Bloodlust → "5:9:1:1"
  (Skipping), all of it stacked → "2:5". Without a proc up nothing changes,
  and your custom label names apply to the proc labels like any other.
  (`Rotations/Profiles.lua`, `Core/Core.lua`, `Tests/turret_resolver_test.lua`.)
- **Bestial Wrath now shows in the React proc row.** The buff lives on the
  pet, not the player (the player only carries an aura when talented The Beast
  Within), and the pet scan matched three utility names by localized name only —
  Bestial Wrath is now matched on the pet by exact spell ID (19574), so Big Red
  pops an icon with its duration like any other proc.
  (`UI/Frame_ReactBuffs.lua`.)
- **PvP trinkets now trigger the "Wrong trinket equipped" warning out of the
  box.** The warning only checked the editable ID list, whose seed was Riding
  Crop and Carrot on a Stick — the PvP insignias the help text advertised were
  never in it. Every TBC-era PvP escape trinket (Insignia and Medallion of the
  Alliance/Horde, all 28 class/faction variants, Wowhead-verified) now ships as
  a built-in family that is unioned with your list, so it also reaches profiles
  whose ID list was edited before this fix. Your own additions keep working
  unchanged. (`Core/Constants.lua`, `Modules/Warnings.lua`,
  `Tests/wrong_trinket_ids_test.lua`.)
- **Archimonde's Air Burst joins the Feign Death banner, and the warning is now
  "Boss mark" rather than Teron's alone.** The 1.7-second cast (spell 32014)
  ends in a knockback, and it is the landing that kills you — Feign Death saves
  it. Same banner, same position, same cue as Teron's Shadow of Death: one
  warning that fires whenever a boss aims its single-target mark at you.
  - **Archimonde's fallback is gated on the cast; Teron's still isn't, and that
    difference is the point.** Teron stands still and marks one person, so
    "he is looking at me" is evidence on its own — gating it behind
    `SPELL_CAST_START` would make it useless in exactly the case it exists for
    (a client that logs no destination). Archimonde is tanked, and fear and
    doomfires move his target all fight, so his check only counts while an Air
    Burst is actually in flight. He is confirmed by NPC id (17968) out of a
    nameplate or your target, same as Teron (22871).
  - With Feign Death on cooldown the banner reads `AIR BURST - NO FD`, so the
    two mechanics stay distinguishable at the moment you can't answer either.
  - **Each boss has its own on/off switch** under Warnings → Boss mark; they
    share the banner, its size and position, and the sound.
  - `/nock bossmark` now dumps both encounters — what the last cast of each
    spell carried and what the unit lookup can see. `/nock bossmark test`
    previews it, and `/nock bossmark test archimonde` picks the encounter.
    `/nock teron` still works.
  - **Your 1.0.20 settings carry over.** The profile keys were renamed
    (`warnTeronMarkEnabled` → `warnBossMarkEnabled`, and the banner's size,
    position and sound with them); a one-shot migration copies the stored values
    forward, so a banner you have already dragged into place stays there.
  (`Modules/BossMarkEngine.lua`, `Modules/BossMarkWatch.lua`,
  `UI/Frame_BossBanner.lua` — all renamed from their `Teron*` originals —
  `Modules/Warnings.lua`, `Core/State.lua`, `Core/Core.lua`,
  `Core/Constants.lua`, `Config/Defaults.lua`, `Nock.toc`,
  `Tests/boss_mark_engine_test.lua`.)
- Neither encounter has been seen by this code yet, which is why both detection
  paths ship for both bosses and why the diagnostic exists.
- Thanks to **Erda, Haanpaa and Predern** for the bug reports and feature
  requests behind this round — the proc-row and rotation-label fixes, the
  React styling asks and the Misdirection panel tweaks all came from their
  feedback.

## 1.0.20

- **Teron Gorefiend: a full-screen FEIGN DEATH NOW when Shadow of Death is
  aimed at you.** Feign Death *during* the 1.5-second cast makes it fail
  outright — you never take the debuff, never become a ghost, and he doesn't try
  again for ~30 seconds. The window is short enough that a 44px square in a row
  of twelve is no use, so this alert gets its own large banner at screen centre
  and is the only cue in Nock that defaults to audible.
  - **Two independent detections.** The combat log naming you as the target of
    Shadow of Death (spell 40251) is the certain one. As a fallback, Nock also
    watches whether Teron's own unit target is you — found by NPC id (22871)
    from his nameplate or your target, so no other boss can raise it. The
    fallback is deliberately *not* gated behind the cast event; if this client
    logs no target for that cast, gating it there would leave you with nothing.
  - **A cast the log says is aimed at someone else silences the fallback** for
    the length of that cast, so you are not warned on all five casts.
  - Feign Death on cooldown? The banner reads `MARKED - NO FD` instead — it will
    not tell you to press something you can't.
  - Drag it while frames are unlocked (it holds itself open there, so a banner
    that only exists for two seconds can still be placed), or nudge it with the
    pad. `/nock teron test` previews the banner and the sound.
  - The cue defaults to **Air Horn**, which comes from DBM's or BigWigs' media
    library — Nock ships no audio. Without one of those installed it falls back
    to the client's raid-warning sound rather than warning you silently.
  (`Modules/TeronEngine.lua` (new), `Modules/TeronWatch.lua` (new),
  `UI/Frame_TeronBanner.lua` (new), `Modules/Warnings.lua`, `Core/State.lua`,
  `Core/Constants.lua`, `Config/Defaults.lua`, `Tests/teron_engine_test.lua` (new).)
- **The Steam Tonk now steps you out in combat too — the thing 1.0.18 said was
  impossible.** Use the tonk from any button you like, on its own, with no
  `/cancelaura` anywhere near it. Nock gets you out a settling delay later,
  whether or not you are in a fight.
  - **Credit for the mechanism goes to Big Chungus in the Classic Hunter
    Discord.** The tonk is a *charmed creature*, not a buff you happen to be
    wearing — which is why `Call Pet` refuses with "You already control a
    charmed creature" while you are in it. Dismiss the creature and the
    transform goes with it, and pet control, unlike every aura-cancel function
    on this client, is not blocked in combat. 1.0.18 established the charm and
    then spent its whole investigation attacking the *aura*, concluded (truly)
    that no addon can cancel an aura in combat, and quietly promoted that into
    the false claim that nothing could exit the tonk in combat.
  - **The hold key is gone**, and so is the HOLD / RELEASE cue. Both existed
    only because a human finger was the sole available source of the delay. If
    you had the key enabled, it releases back to whatever you had bound before,
    exactly as disabling it always did. A plain two-line macro (`/use [nopet]
    Call Pet` then `/cast [pet]Steam Tonk Controller`) does the press half if
    you want it.
  - **A countdown dial replaces the cue**: the tonk's own icon with a radial
    sweep running down to the moment you step out, so it is never a surprise.
    Movable and resizable like every other Nock frame, and it can be turned off
    without changing anything about the exit itself.
  - The Settings page lost two thirds of its controls along with the key: a
    switch, the settling delay, and the dial.
  - `/nock tonk` no longer refuses in combat, because there is nothing left for
    it to refuse.
  (`Modules/TonkGuard.lua`, `UI/Frame_TonkDial.lua`, `Modules/TonkBind.lua` and
  `UI/Frame_TonkCue.lua` removed, `Modules/BindCheck.lua`, `Modules/Warnings.lua`,
  `Modules/Onboarding.lua`, `Core/Core.lua`, `Core/State.lua`,
  `UI/AceGUI_BarLegends.lua`, `Config/Defaults.lua`, `Config/Options.lua`,
  `Tests/bind_conflict_test.lua`, `Tests/onboarding_test.lua`.)
- **The Snowball poke and its garment gate are now switches, in the wizard and
  in the settings.** They were always just lines in the weave macro; now you
  don't have to know that to use them.
  - **A new "The Snowball trick" step in the setup wizard**, right after the
    macro-shape cards, explaining *why* the poke is there: a Snowball is free
    and off the global cooldown, so throwing one as you step in forces the
    server to update where you are standing — and the white auto-attack you
    weaved for lands instead of being eaten as out of range.
  - **"Only for bosses" gates the poke behind your shirt or tabard**, so trash
    pulls and questing don't burn the stack. Shirt or tabard, and either
    direction (fires while it's off — the shipped convention — or while it's
    on). Only the poke is gated: Raptor Strike and `/startattack` always fire.
  - **The same four switches sit above the macro boxes in Weave Bind.** They
    read their position out of the stored macro text and write straight back to
    it, so hand-editing the box moves the switches and vice versa — there is no
    second copy of the setting to drift.
  - Picking "Default" on the macro-shapes page now keeps your poke and gate
    answers and strips only the auto-backpedal line, so the two pages can't
    undo each other.
  - **Wizard switch rows now grow to fit their explanation.** They advanced by a
    fixed height, which only ever looked right because every description so far
    happened to fit one line; a longer one ran under the next row's label.
  (`Core/WeaveMacro.lua` (new), `Modules/Onboarding.lua`, `UI/Frame_Onboarding.lua`,
  `Config/Options.lua`, `Core/Constants.lua`, `Tests/weave_macro_test.lua` (new).)

## 1.0.19

- **The Misdirection panel can now track Sapper Charges too, and call out the
  MD + Sapper opener.** Experimental and off by default — turn it on under
  Experimental → Sapper column.
  - **A sapper square on every row**, tanks and hunters alike, next to the
    existing icon. Your own square is read from the item itself, so it is
    exact. Everyone else's is combat-log evidence: a square only lights up once
    you have actually *seen* that person use one, and someone who saps out of
    log range — or before you zoned in — reads as ready when they are not. A
    dim square means "no evidence they're an engineer", not "ready". Goblin and
    Super Sapper Charge share one 5-minute cooldown, and the square knows it.
  - **The opener gets announced to raid chat** — `Sapper + MD -> Tank` — when a
    sapper goes off inside that hunter's own 30-second Misdirection window. A
    sapper with no MD behind it says nothing. By default it announces for every
    hunter in the group, which means a raid with three Nock users posts the
    line three times; switch to "Only me" if that gets noisy.
  - **An orange speaker button on each hunter row** calls that hunter out as
    next up in the MD + Sapper rotation, for running the opener as a set order.
  - The two extra columns cost row width. At the default 200px the name gets
    cramped — widen it under Trackers → Misdirection → Row width.
  (`Modules/SapperTracker.lua`, `UI/Frame_Misdirect.lua`, `Modules/Misdirection.lua`,
  `Core/Constants.lua`, `Config/Options.lua`, `Tests/sapper_test.lua`.)
- **The Steam Tonk hold key's two macros are now editable in Settings.** The
  press and release edges each run a macro body, and until now those were fixed
  — you could pick the key but not change what it did. Both are now text boxes
  under Utility → Steam Tonk, with a reset button back to the tested pair. Nock
  refuses a `/cancelaura` on the *press* edge, since that is the same-frame
  cancel that welds you in the first place, and the release box explains why its
  `[combat]` gate matters: out of combat the automatic cancel already owns the
  exit, and letting both fire is its own way to get stuck. Edits made mid-fight
  are stored and applied the moment combat ends — the client locks the secure
  attributes a bound key uses. (`Config/Options.lua`.)
- **The clip-zone safety margin is gone.** The slider and its three presets
  ("Cautious", "Some slack", "None") let you pad the clip tick with extra
  leeway, and every non-zero value moved the tick *away* from the truth: since
  1.0.17 the tick already includes the Auto Shot wind-up as a real term measured
  from your own shots, which is the only thing the margin was ever standing in
  for. The ticks are now cast time + measured wind-up + your latency, full stop,
  and a value left over in an existing profile is cleared on login rather than
  quietly skewing the bars. (`Config/Options.lua`, `Core/State.lua`,
  `Modules/ShotPredictor.lua`, `Core/Core.lua`, `Config/Defaults.lua`.)
- **Misdirection tracking is lighter and no longer silently switchable off.**
  It used to skip its combat-log work entirely when the panel was hidden, which
  would have killed the sapper announce for anyone with the tracker section
  off, and it rebuilt a table per hunter on every frame. It now publishes
  regardless of what is on screen, at 10Hz instead of every frame, reusing its
  rows. (`Modules/Misdirection.lua`.)

## 1.0.18

- **Nock now tells you when one of its keybinds has taken over a key you were
  already using.** The Weave Bind and the Steam Tonk hold key both claim their
  key as a *priority override*, which means Nock silently wins it: whatever was
  on that key — an action-bar spell, a macro, another addon's button, a normal
  game binding — just stops happening for as long as the feature is on, and
  comes back the moment you disable it or clear the key. Nothing said so.
  - **Under each key picker in Settings**, a live line now names what the key
    currently does, or confirms in green that it is free.
  - **A warning square out of combat** when an enabled bind is sitting on a key
    that actually does something, naming the Nock key and showing the icon of
    the action being suppressed. A key bound to an *empty* action-bar slot costs
    you nothing and never raises it. Out of combat only — bindings are locked
    mid-fight, so there is nothing to do about it then. Turn it off under
    Alerts → Warnings.
  - **Both Nock keys set to the same key is now caught** and flagged red. Only
    one of the two can own it and the other silently does nothing at all;
    nothing detected that before.
  - Nock still never edits your bindings. It only looks and reports.
  - `/nock binds` prints what each key resolves to.
  (`Modules/BindCheck.lua`, `Modules/Warnings.lua`, `Config/Options.lua`,
  `Core/State.lua`, `Core/Core.lua`, `Tests/bind_conflict_test.lua`.)
- **The Lust warning no longer tells you to pop a trinket you can't pop.** With
  a passive proc trinket equipped — Dragonspine Trophy, Tsunami Talisman — the
  "Pop RF+T1+T2" nag named its slot anyway: an equipped trinket with no
  cooldown to report reads as permanently ready, and the check only asked
  whether *something* was in the slot. It now asks whether that something has a
  **Use:** effect, so a proc trinket is left out of both the warning text and
  the spoken trinket-chain cue. `/nock trinkets` prints what each slot resolved
  to. (`Modules/Cooldowns.lua`, `Modules/Warnings.lua`, `Core/Core.lua`,
  `Tests/trinket_onuse_test.lua`.)
- **The Steam Tonk no longer gets you stuck.** Hunters use the Steam Tonk
  Controller to save a pet from a boss mechanic — transforming dismisses it, and
  stepping out lets you re-summon at full health with Call Pet. The obvious
  one-button macro cancels the transform in the same frame it requests it and
  the client regularly ends up welded: unable to move or cast until combat ends.
  It turns out the cancel is sent *before* the cast is even transmitted, so it
  is out of order rather than merely early. **Delete any
  `/cancelaura Steam Tonk Controller` line from your tonk macro.**
  - **Out of combat Nock cancels it for you**, 0.40s after it lands, and frees
    you the moment combat ends if you tonked mid-fight.
  - **In combat it can't** — this client blocks addons from cancelling auras
    there, and no amount of cleverness gets around it. So there's an optional
    **hold key**: press casts the tonk, release cancels it, and your hold is the
    delay. Off by default; set it under **Utilities → Steam Tonk**.
  - **A HOLD / RELEASE cue** in the middle of the screen shows when letting go
    is safe — amber while it would weld you, green once it won't. Combat only,
    and it drags and resizes like every other Nock frame.
  - A very fast release can still weld you and nothing can prevent that: secure
    code has no clock, so nothing is able to measure your hold and refuse it.
    The cue is the mitigation.
  - `/nock tonkdebug` traces the whole cycle if you ever need to report one.
  (`Modules/TonkGuard.lua`, `Modules/TonkEngine.lua`, `Modules/TonkBind.lua`,
  `UI/Frame_TonkCue.lua`, `Modules/Auras.lua`, config, onboarding.)
- **Nudge pads for placing frames exactly.** Unlock the HUD and click any
  movable Nock frame — the HUD box, a free-layout row, the medallion,
  misdirection panel, buff or debuff tracker, totem tracker or shopping list —
  and a small four-way pad appears beside it. Clicking a different frame moves
  the pad to that one, so only ever one pad is on screen.
  One click moves the frame a unit; shift-click moves
  ten; hold an arrow to repeat. The centre button resets that frame to its
  default position, and hovering the pad reads out the frame's current x/y, so
  two panels can be aligned to matching numbers instead of by eye. Dragging is
  unchanged. Free-layout rows only get a pad in free layout — in grid mode the
  cascading layout owns their position. The misdirection panel can't be moved
  during combat (it parents secure click-cast buttons); its pad says so.
- **The cast bar can be placed on its own in free layout.** It used to be welded
  to the HUD box's top edge by two anchors, which is what made it stretch to the
  box width and read as one piece with it — so it moved only when the box did.
  In free placement it now drags and nudges independently, at a fixed width.
  Grid mode is untouched: the bar stays welded there, as before. Nothing moves
  until you move it, and **Reset element positions** (or the pad's reset button)
  welds it back. While you are unlocked in free placement the bar stays on
  screen showing a placeholder, since it is otherwise visible only mid-cast —
  there would be nothing to grab.
- **Lock / Unlock HUD buttons on the Layout page.** The same global lock as
  General → Lock all frames, put on the page you are actually on while placing
  things.
- **React HUD: optional aspect and Hunter's Mark corner icons.** Parity with the
  reference WeakAura, which flanks its cluster with the active aspect (top-left)
  and Hunter's Mark (top-right). Both are purely informational — no glow, no
  pulse — and both ship **off**: Nock's Aspect warning already covers the first,
  in combat only and at center screen. Toggles live on the React HUD tab under
  Elements, with size and offset sliders under Skin; the setup wizard offers
  them once on a React run, badged NOT RECOMMENDED. (`UI/Frame_ReactCorners.lua`,
  `UI/Widgets.lua`, `UI/Frame_ReactBuffs.lua`, `Modules/Onboarding.lua`,
  `UI/Frame_Onboarding.lua`, config.)

## 1.0.17

- **The Shot Bars melee weave lane is resizable.** A new **Melee lane height
  (px)** slider sits under the existing bar-height slider (Rotation → Shot
  timing bars). The weave strip used to be a fixed 4px no matter how tall you
  made the bar — every extra pixel went to the ranged lane — which left the
  two-tone green/white weave state hard to read. Its pixels come out of the
  ranged lane, so the overall bar height never changes and nothing below it on
  the HUD moves. Defaults to 4, so your bar looks exactly as it did. The legacy
  Shot Bars keep their proportional split and ignore the slider.
- **The rotation text label works on the simplified Shot Bars again.** The
  **Rotation text label** toggle only ever did anything on the legacy bar — the
  simplified bar dropped the notation unconditionally, a leftover from when it
  was an off-by-default experiment, so the toggle sat there enabled and inert
  once simplified became the default. The toggle now decides in both modes; if
  you preferred the geometry-only look, switch it off.
- **One lock for everything.** The per-panel lock toggles (Misdirection, buff
  and debuff trackers, shopping list) are gone; a **Lock all frames** /
  **Unlock all frames** button pair at the top of General — and `/nock lock` /
  `/nock unlock` — now locks or unlocks every movable Nock frame at once,
  including the medallion and free-layout rows. The button matching your
  current state is greyed out, so the pair doubles as the state readout and
  never shifts under your cursor. If you had left some frames unlocked, they start locked after this
  update: one `/nock unlock` frees everything again. Switching profiles now
  also re-applies every panel's position and lock state immediately (previously
  they kept the old profile's placement until a `/reload`).
- **The setup wizard handles locking for you.** Frames unlock the moment the
  wizard opens, so you can drag everything into place while previewing; closing
  it any way (the **Lock & finish** button, Skip, X or Esc) locks them again.
  The wizard can now also be re-run from **General → Run setup wizard** — the
  button its finish page always promised.
- **Boss Garment gets its own settings section.** The shirt/tabard autopilot
  toggles moved out of Weave Bind into a dedicated section (same settings, new
  home) with a proper explanation of how the macro conditionals drive it.
- **The settings tree is reorganised into families.** Instead of 19 flat tabs,
  the sidebar now reads General / HUD & Bars / Alerts / Trackers / Utilities /
  Experimental / Profiles, with each feature one level down. General now uses
  subtabs (HUD look / Visibility / Background / Cast bar / Media / Setup
  Check) with the lock, wizard, scale and reset controls always visible above
  them; Layout and Rotation are regrouped into titled sections instead of one
  long scroll. Every setting kept its place in the profile — nothing to
  reconfigure.
- **Fixed: the Auto Shot cast bar emptied before the arrow left.** It was
  guessing how long the wind-up lasts from a formula with a hardcoded +15%
  quiver factor baked in, and the guess came out short — so the bar hit zero
  while the shot was still in the air. It no longer guesses: it asks the swing
  timer when the shot actually fires and runs to that moment, which lands within
  ~15ms of the arrow at any haste. (In-game measurement also settled what the
  wind-up really is: not the flat 0.5s everyone assumed, but 0.5s at *base*
  weapon speed, shortening with haste — 0.37s unbuffed down to 0.23s with Rapid
  Fire and Quick Shots up.) The bar also clears on the real release instead of
  lingering, and can no longer inherit another cast's timing when the wind-up
  begins while something else is in flight.
- **New: a wind-up mark on the auto-shot bars.** A neutral mark on both the
  classic swing bar and the React converge bar showing where the next Auto Shot
  *commits* — the point its wind-up begins. That wind-up sits **inside** the
  weapon-speed cycle, so the shot is locked in before the bar reaches 100%,
  which is why the cast bar looks like it fires early. It doesn't; the bar just
  runs one wind-up past the commit point. The mark's position is measured from
  your own shots rather than assumed, so it stays correct under Rapid Fire and
  on any bow. Toggle in **Rotation → Clip-zone ticks**. It's a landmark only and
  changes no clip verdict.
- **Shot bars use the real wind-up length.** The Steady-vs-Auto equilibrium that
  sizes the orange window was assuming a flat 0.5s wind-up; it now uses the
  measured, haste-aware value, so the windows are sized correctly during Rapid
  Fire instead of being pulled ~0.24s too far left.
- **Fixed: the clip warnings were telling you it was safe to cast when it
  wasn't.** Two errors, both pointing the same way. The clip zone was measured
  against the moment the arrow *leaves*, but the shot is locked in one wind-up
  earlier — so a cast that finished "just in time" still delayed it. And the
  modelled Steady cast time had a +15% quiver factor applied to it, which speeds
  up your swing but does nothing to a cast, making Steady look ~15% faster than
  it is. Together the red tick sat about **half a second too permissive**, and
  the rotation engine was recommending Steady inside that window. Multi-Shot was
  worse still — its cast time was never haste-adjusted at all. All fixed, and
  the clip deadline now has a single shared definition used by the rotation
  engine, both swing bars and the shot bars, so they can't drift apart again.
  Expect the red and orange ticks to sit noticeably earlier than before; that is
  the correction, not a bug. If a cast can't fit the cycle at all (common at
  high haste), the tick now pins to the start of the bar instead of vanishing.
- **Clip risk is now treated as a band, not a tail — Nock will stop nagging you
  during the queue window.** Press a shot in the last moments before the arrow
  leaves and the game holds it for you: the cast starts right after the shot and
  costs nothing. Nock used to flag that whole stretch as a clip, which is
  precisely the window an experienced hunter weaves into. The danger is only the
  band between the red tick and the wind-up mark — early enough that your cast is
  still in flight when the shot wants to go, but not late enough to be queued.
  Outside that band, in both directions, you are fine. Verified on a dummy: casts
  overlapping the wind-up delayed the shot by almost exactly the overlap, while
  presses inside the wind-up produced no delay at all.
- **The Weave Bind page opens on the controls, not on the manual.** The five
  paragraphs of explanation that used to sit at the top pushed the key box and
  both macro fields below the fold. They are now compacted into a **How it
  works** section underneath the macros — same information, roughly half the
  words, with the Snowball line, the backpedal option, the garment gates and the
  key-edge handling each called out on its own instead of buried in prose. Only
  the *Experimental* flag stays at the top.
- **The weave coach's sound cues are retired.** The whole **Weave coach**
  section — the header, the master toggle and both sound pickers — is gone from
  the Weave Bind page, and the cues are switched off once on update, so a
  profile that had a sound picked doesn't keep playing it with no switch left to
  reach. The setup wizard's weaver card no longer arms them either. The coach
  itself is untouched: the Range Finder bar still walks you through GO IN →
  HOLD → BACK OUT → RELEASE, and that explanation moved up into **How it
  works**. Your chosen sound names are still stored, so nothing is lost if the
  cues come back.
- **The settings now explain both Auto Shot bars with a picture.** Rotation → Shot
  timing bars opens with a labelled miniature of the bar itself: each colour
  drawn in your own configured shade, with pointers to the two breakpoints
  ("clip starts", "queue opens") and the shot. React HUD → Auto Shot bar gets the
  same treatment for the converge bar, showing where the Steady and Multi clip
  ticks and the wind-up mark sit relative to the closing halves. Rather than
  reading a colour list and mapping it onto a moving bar, you can see which
  stretch is which.
- **The shot bars now show the clip band as its own thing, and go green when it's
  safe to press.** The red block is the band — start a cast anywhere in it and it
  will still be in flight when the shot wants to go, which is the one place a cast
  actually costs you. The dim orange stretch after it is the queue window, and it
  **turns green the moment the wind-up starts**: green means press whatever you
  like right now, it's held and fires the instant the arrow leaves. Previously
  that stretch was drawn in the same bright orange as the ordinary Steady window,
  which made two very different things look identical. Both shades are
  configurable in Rotation → Shot timing bars. Note the white vertical line is the
  shot itself, not a warning.
- **Fixed: the shot timing bars went blank just before every shot.** The bars
  hide anything you can't press yet, and they were counting the Auto Shot
  wind-up as one of those things — so they dropped out for the last fraction of
  every cycle, which is exactly the moment you're looking at them. The wind-up
  doesn't stop you pressing anything (that's the queue window), so it no longer
  counts. Same fix applied to the medallion's lockout sweep and the mana
  suggestion, which were suppressed for the same wrong reason.
- **Clip safety margin re-baselined.** Now that the wind-up is accounted for
  properly, the margin is purely extra leeway for unstable latency rather than a
  manual stand-in for it. `0.0` is still the default and now genuinely means "no
  leeway". The old Safe (0.5s) and Balanced (0.25s) presets became Cautious
  (0.3s) and Some slack (0.15s); if you had either of the old presets selected
  it is reset to 0 once on upgrade, since keeping it would double-count the
  wind-up. A hand-tuned value that wasn't one of those two is left alone.

## 1.0.16

- **New: a setup wizard for first-time users.** A fresh install now opens a
  short, one-question-at-a-time wizard a few seconds after you log in (Hunters
  only, once per account, and it waits for you to leave combat). Every page
  drives the *real* HUD as you answer, so you pick your setup by watching it
  change rather than by reading a settings tree: choosing React swaps the
  cluster live, the shot-display cards swap the actual bars, the warnings page
  shows real sample alerts, and flipping a tracker on makes its panel appear.
  Choices apply the moment you make them — closing or skipping keeps
  everything you picked, and only the previews are cleaned up. It covers the
  client settings Nock can fix for you (with one-click fixes), HUD style, shot
  display, whether you melee weave, the headline warnings, the raid trackers,
  and the out-of-combat helpers, then finishes with a summary of what you
  chose. The Misdirection tracker and its click-to-MD tank buttons are now
  recommended on for new users; if you turn them off, re-running the wizard
  respects that. Run it again any time with `/nock setup`.
- **The wizard adapts to your answers.** The shot-display step is skipped when
  it can't apply — in React mode (React has its own fixed display and ignores
  those settings) and when you've turned the HUD off — and weavers get an extra
  step for the weave-key macros with three starting points: **Default** (Nock's
  tested press/release pair), **Clever** (the same plus
  `/click MovePadBackward`, so you auto-backpedal for exactly as long as you
  hold the key — Nock loads the Movement Pad for you and warns if your client
  can't provide it), and **Natty** (both macros emptied so you can write your
  own). A macro you have hand-edited yourself is never overwritten. Depending
  on your answers the run is 7 to 9 steps.
- **New: run Nock without a HUD.** The HUD style step gains a third choice,
  **No HUD**, and Layout gains a matching "Show the HUD" toggle. It hides the
  HUD box and everything in it — swing bars, shot display, cooldown grid, range
  finder, mana bar, info row, and the pet and repair panels glued to it — while
  leaving every free-floating feature running: warnings, the Misdirection /
  buff / debuff trackers, the helpers panel, the shopping list and the mailbox.
  For anyone who wants Nock's alerts and raid tools without a bar cluster on
  screen. Picking Classic or React again brings the HUD straight back.

## 1.0.15

- **New: Mailbox module — snowball logistics.** Thousands of raid snowballs
  living in mailbox mails no longer need manual shuffling before the 30-day
  expiry. At any mailbox, a panel under the mail frame (plus `/nock mail`)
  shows how many snowball mails / snowballs you have and when the earliest
  expires (red when under 5 days), and offers three one-click runs:
  **Return All** bounces every returnable snowball mail back to its sender,
  **Send All** loots snowball mails into your bags and auto-mails them
  (12 stacks = 240 per mail) to a chosen character — driving the default
  mail UI visibly, tab flips and all — and **Bags Only** ships just what's
  already in your bags without touching the inbox (for re-sending after an
  earlier loot). The panel also counts snowballs sitting in your bags. Recipients are an account-wide list (Options → Mailbox)
  with a per-character session pick, so the banker sends to the hunter and
  vice versa; a keep-in-bags amount reserves raid supply. Mail bounced to you
  once can't be returned again (it dies for good on its second expiry) — the
  panel counts those "bounce-dead" mails, and the Send run is the way to
  refresh them. COD and non-snowball mail is never touched. The module (and
  only it) also runs on non-Hunter characters, so a banker alt can work the
  other leg of the cycle. (`Modules/Mailbox.lua`, `UI/Frame_Mailbox.lua`,
  Options → Mailbox, `/nock mail report | send [name] | sendbags [name] | return | stop`.)
- **Aspect warning: optional raid-only gate.** The "Wrong aspect (not Hawk)"
  warning gets an "Only inside a raid instance" checkbox (off by default),
  matching the Pet Growl / Wrong Trinket gates: tick it and the nag stays
  silent everywhere but raid instances — open world, dungeons, battlegrounds
  and arenas included. (Options → Warnings → Wrong aspect,
  `warnAspectRaidOnly`.)

## 1.0.14

- **Fix: the React cast bar now shows the Auto Shot wind-up by default.** The
  0.5s wind-up was gated behind the General tab's off-by-default "Show Auto
  Shot in cast bar" toggle, so fresh profiles never saw it on the React HUD.
  React mode now has its own toggle — React HUD tab → Elements → "Auto Shot
  wind-up on cast bar" — which is **on** by default. The classic HUD keeps the
  existing General-tab opt-in (its swing timer covers Auto Shot there).
- **The simplified Shot Bars are now the default look.** The V3 bar from the
  Experimental tab — tall ranged lane, a dark GCD/cast shade sweeping from
  the fire edge (anything under it is unreachable), a hard red
  clip-breakpoint tick, the melee lane as a slim timeline strip — graduates
  to the baseline. The previous multi-lane look is one toggle away:
  Rotation tab → **"Use legacy Shot Bars"**. `/nock v3` now toggles just the
  (still experimental) next-action medallion.
- **New: a React HUD settings tab.** Every React-mode setting now lives in one
  place (between Layout and Warnings) instead of being split across General
  and the bottom of Cooldown Grid — and the tab adds real configurability
  while keeping the reference skin as the default look:
  - **Elements**: show/hide each piece (Auto Shot / melee / range / mana /
    cast bar, cooldown grid, buff row) with React-specific toggles. These no
    longer share the classic Layout → Rows settings — if you'd hidden, say,
    the mana bar before, it will reappear in React until you untick it here.
  - **Fill direction** for the Auto Shot bar (converge to center — the
    reference — or a plain left/right fill, with the clip ticks and eWS marks
    following) and the melee swing bar (left/right).
  - **Auto Shot bar**: the rotation notation can now be hidden (plus the
    existing delay readout and eWS bracket marks).
  - **Cooldown grid — now fully editable**: each of the three rows keeps its
    style (large rotation tiles / small utility tiles / consumables), but you
    choose what's in it — reorder with Up/Down, remove with X, add any
    ability Nock tracks (including custom spells/items defined on the
    Cooldown Grid tab), hide a slot without removing it, and reset to the
    built-in layout with one click. Plus "Always show consumables" keeps
    row 3 visible while idle. The add list also gains ready-made consumable
    slots: Dark/Demonic Rune (one slot — they share their cooldown),
    Healthstone (Master/Major ranks) and Grenade (Adamantite → Thorium),
    joining the existing Sapper entry.
  - **Buff row**: hide individual utility icons (Feed Pet, Windfury, …), turn
    the in-combat RANGE/MISSING labels off, and add your own proc buff spell
    IDs — trinkets the built-in list doesn't know now get an icon too.
  - **Skin**: a curated set of overrides — the five bar heights and ten fill/
    state colors — defaulting to the reference look, with a one-click "Reset
    skin to reference look". Seams, fonts, textures and the grid stay fixed.
- **Fixed: a stream of "unknown event" errors at login.** Nock registered a
  spell-learned event the Anniversary client no longer has
  (`LEARNED_SPELL_IN_TAB`), producing up to 11 AceEvent errors at login —
  often blamed on other addons that happened to share the library. The
  range finder now registers the modern event name with safe fallbacks.

- **New (experimental): a React HUD look.** A second skin for the whole HUD,
  replicating the React hunter WeakAura pack: a converge-to-center Auto Shot
  bar with clip ticks and gated eWS marks, a melee-readiness bar (carrying
  the weave coach's stage cues), the predictive range bar, a thin mana bar
  and a glued cast bar in one bordered cluster; below it a three-row
  cooldown grid (burst row — including your racial — utility row, and a row
  that only appears while something on it is active); above it the pack's
  two buff-icon rows (important procs, dynamic utility). Switch under
  General → "HUD look", or flip quickly with `/nock react`; the Classic row
  stack is untouched and stays the default. React mode is deliberately
  fixed-skin: position, width, scale and the grid toggles apply, the
  texture/color/height settings don't. (`UI/Frame_ReactCluster.lua`,
  `UI/Frame_ReactCastBar.lua`, `UI/Frame_ReactCooldowns.lua`,
  `UI/Frame_ReactBuffs.lua`.)
- **Range Finder rebuilt: finding ladder + predictive weave bar.** One bar,
  two phases. Beyond ~10yd it names your yard bracket ("25-30 YD", "HM OUT OF
  RANGE", Hawk Eye-aware) with a drain-style fill — full at max range, empty
  at the weave-zone handoff; a config toggle swaps to the color-block Range
  Check look. Inside ~10yd it becomes a clamp-and-snap predictive weave bar:
  fill glides toward the melee tick with your run speed, snaps exact at every
  range boundary, and recolors by zone — Out while closing, Sweet in the
  weave ring, Perfect at the melee edge, and a red Deadzone once you're in
  melee. RESYNC (orange, parked at the tick) still flags a degraded estimate.
  The old thumb/slider display and the experimental "smooth range glide" flag
  are gone; `rangeInColor` is now the Deadzone color (old default
  auto-migrates to red once). The glide state machine lives in a pure engine
  file with a standalone LuaJIT test suite. (`Modules/RangeEngine.lua`,
  `Modules/RangeFinder.lua`, `UI/Frame_RangeFinder.lua`,
  `Tests/range_engine_test.lua`, config.)
- **React HUD range bar now rides the same engine.** The React cluster's range
  bar dropped its own inline copy of the WA state machine and Range Check
  ladder and consumes the shared engine's state instead — full parity with
  the classic bar: finding ladder honors the Finding style setting (drain
  fill with bracket-colored labels, or solid color block), and the orange
  parked-at-tick RESYNC now shows in React mode too. Palette stays the
  hardcoded reference-WA look. (`UI/Frame_ReactCluster.lua`.)
- **New (experimental): a Weave Bind.** A hold-to-melee-weave keybind Nock owns
  natively, so the Grounded addon is no longer needed for it: hold the key to step
  in (stops your cast, Raptor Strike, melee auto on), release to step back out
  (melee off, back to shooting). Both the press and release macro bodies are
  editable in the new Weave Bind tab, with a one-click restore of the shipped
  defaults. Both key edges fire via the secure button's `useOnKeyDown` attribute
  (the modern per-button override of the `ActionButtonUseKeyDown` CVar), so the
  macros need no `/console` lines and the rest of your action bars are untouched
  while the key is held; a watchdog still restores the CVar for user-edited
  macros that flip it themselves. Nock also adds a cast-on-key-down Setup Check
  entry (a latency recommendation, not a weave requirement). Mechanism modeled on
  press/release binds from the Grounded addon by Gello (reimplemented, no code
  copied). Off by default. (`Modules/WeaveBind.lua`, options, Setup Check.)
- **New (experimental): a weave coach on the RangeFinder bar.** While the Weave
  Bind is enabled, the range bar walks you through the weave cycle with a border
  tint and a small left-side label: green **GO IN** when the weave window opens
  (Raptor ready, enough swing headroom, right distance — same conditions as the
  rotation helper's Raptor call), amber **HOLD** while you're holding the key
  waiting for the hit, blue **BACK OUT** the moment the melee hit lands — move
  out but *keep holding* — and cyan **RELEASE** once Auto Shot is back in range,
  so the release macro's `!Auto Shot` actually sticks instead of failing with
  "target too close" and leaving you standing idle. Two optional sound cues fire
  on the outcomes you can't watch for while moving (hit landed / clear to
  release), configurable in the Weave Bind tab. Happy-path only for now.
  (`Modules/WeaveCoach.lua`, `state.weave`, RangeFinder view.)
- **Weave macros can be garment-gated, and Nock understands the gate.** Macro
  lines carrying an `[equipped:...]` / `[noequipped:...]` conditional for
  Shirt or Tabard don't evaluate correctly on this client, so Nock resolves
  them itself when applying the weave macros and re-applies the moment the
  garment changes: wear a tabard to keep a `/use [noequipped:Tabard]
  Snowball` line quiet on trash, take it off to arm it for the boss — or
  gate the other way round with `[equipped:...]`. A red warning calls out a
  wrongly-set garment when you target a raid boss ("Tabard on!" or "Shirt
  off!", whichever direction your macros use), and `/nock shirt` dumps the
  full resolver state into a copyable window for bug reports.
  (`Modules/WeaveBind.lua`, `Modules/Warnings.lua`.)
- **The garment gate can work itself.** Two new Weave Bind toggles: "Set
  your shirt/tabard for bosses automatically" puts the gate garment in the
  state your macros need the moment you target a raid boss out of combat —
  off for `[noequipped:...]` lines, on (fetched from your bags) for
  `[equipped:...]` lines — checking bag space first and never fighting a
  change you make by hand; "Switch it back after the fight" restores the
  everyday state once no living boss is targeted, remembering the item
  across a `/reload`. That upkeep works anywhere, not just in raids: a
  garment left in its boss state (forgotten after a manual swap, say) is
  put right as soon as no boss is targeted, so gated lines can't burn
  Snowballs out in the world. In combat gear is locked, so the red warning
  still covers that case. Off by default.
- **`/nock weavelog`: a weave tuning diagnostic.** Logs your weave presses
  and outcomes — hold duration, melee-swing recharge, range zone and ping at
  each press, whether the hold ever reached true melee, plus per-cycle
  weave-delay metrics (ability→weave / weave→ability) — so a sluggish weave
  is attributable from the log alone. Metrics-only by default;
  `/nock weavelog full` prints every key edge, flagging switch bounce and
  lost releases.
- **The "pop cooldowns during Bloodlust" warning can speak the trinket
  chain.** An opt-in voice cue (off by default, under that warning's
  settings): with Bloodlust up and both equipped trinkets on-use, popping
  the first trinket makes the game's text-to-speech call out the other one
  ("Trinket 2"), once per Lust window — trinket chaining without taking your
  eyes off the boss.
- **Rotation engine: Raptor/weave calls now wait for the melee swing timer.**
  The engine (and therefore the weave coach's GO IN) used to suggest stepping in
  right after a weave, while your melee swing was still recharging and no hit
  could possibly land. It now requires the melee swing to be ready within half a
  second — matching the Shot Bars weave lane, which already hid itself for
  exactly this reason. (`Modules/Rotation.lua`.)
- **The Range Finder bar height is now configurable** (Range Finder tab, 10-48
  px, default unchanged at 16) — it's grown from a passive readout into the
  weave coach's display surface, so it can now be made as prominent as that
  role deserves. The HUD rows repack around the new height.
- **Fixed: switching settings profiles now repaints the HUD immediately.**
  Switching, copying, or resetting an AceDB profile used to leave the HUD
  drawn with the old profile's looks until a `/reload`; every view now
  re-reads its settings on the spot.

## 1.0.12

- **New: a pet-training helper.** Open Beast Training and Nock puts a live, per-raid
  checklist right beside the window: pick your raid from the selector along the top,
  and each ability your build wants shows as a row with its own icon. Rows you've
  already trained are ticked off; the ones still to do stay highlighted — click a
  to-do row to select it, then press the game's own Train button. Your unspent
  training points and the done/to-do counts update as you go, so you can fill an
  optimal build without alt-tabbing to a guide.
- **New: an unspent pet training-points warning.** A quiet downtime nudge — out of
  combat only — when your pet is sitting on unspent training points, which is exactly
  the thing you forget after an untrain or on a freshly-levelled pet. The square
  shows how many points are waiting and clears once you've spent them (there's a
  threshold under Warnings if you'd rather it only speak up past a certain amount).
- **Misdirection now announces when the shot actually lands, not when you click.** The
  chat callout used to fire on the button press, so a Misdirect that never went out —
  out of range, line of sight, moving, on cooldown — still told the raid it had. It
  now waits for the cast to succeed before announcing, and only announces the tank the
  shot actually went to. The clicker can also follow whoever holds the raid's Main
  Tank assignment, so it tracks the designated tank even when role tags are messy.
- **The Steam Tonk Controller is now on the consumables checklist.** Handy for the
  pet-reset trick (hop in the tonk to dismiss your pet, hop out and re-summon it at
  full health), so the checklist reminds you to keep one in your bags.
- **New: an Experimental tab, with an opt-in "next-action" display.** A new Options
  tab collects unfinished, opt-in features — everything there is off by default and
  may change between versions. The first one is a big, movable medallion near your
  character that always says *what* to press, with a countdown ring that drains to the
  moment you fire and turns red while your Auto Shot is winding up, paired with a
  decluttered Shot Bars lane that only says *when*. Toggle both with `/nock v3`.

## 1.0.11

- **Nock now ships its own bar texture and uses it by default.** The bars used to
  default to the plain Blizzard texture, which is why screenshots of the same HUD
  never quite matched. The new "Nock Clean" texture is bundled with the addon, so
  everyone gets the same look without needing SharedMedia or WeakAuras installed.
  If you've already picked your own bar texture, it's left alone — if you never
  changed it, your bars will look a little cleaner after this update.
- **New: a wrong-aspect warning.** Nags you when you're in combat with anything
  other than Aspect of the Hawk up, or with no aspect at all. The square shows
  whichever aspect you're actually in, so it reads at a glance. Viper is not
  exempt — forgetting to swap back out of it is exactly the mistake this catches.
  Out of combat it stays quiet, so travelling in Cheetah and topping up in Viper
  between pulls won't nag you.
- **New: a Dazed alert, with an optional sound.** Being dazed slows you and locks
  you out of casting, and the fix is time-critical, so it now gets a warning
  square and — if you want one — an audio cue. The sound fires once per daze
  rather than repeating, and is off by default; pick one under Warnings → Dazed,
  where there's a Preview button next to it.
- **Each swing bar can now have its own direction.** The Auto Shot, Melee and GCD
  bars were locked together on a single setting; they now each have their own,
  defaulting to "Inherit (global)" so nothing moves until you deliberately split
  one. The clip ticks follow the Auto Shot bar.
- **Rotation labels can be renamed.** Every built-in notation ("1:1",
  "6:9:1:1 3w", and the rest) now has a text box under Rotation → Rename rotation
  labels. Call them whatever reads better for you; leave a box blank to keep the
  built-in. Display-only — the rotation engine itself is unaffected.
- **The Pet Growl and Wrong Trinket nags can be limited to raids.** A Riding Crop
  or Growl on autocast is perfectly reasonable out in the world and only really a
  problem in a raid, so both warnings now have an "Only inside a raid instance"
  toggle. Off by default, so they still warn everywhere unless you say otherwise.
- **Mounts and other non-combat casts can now show on the cast bar.** Mounting,
  Hearthstone, First Aid and Cooking never appeared there, because the cast bar
  reads the combat log and the combat log doesn't record them. There's a new
  toggle in General to include them; it's off by default, and your combat casts
  behave exactly the same either way.
- Thanks to **Noobweaver!** for the swing-bar direction suggestion.

## 1.0.10

- **Nock no longer eats your framerate during boss fights.** Several parts of the
  HUD were re-reading your entire buff list on every single frame, so the cost
  grew with both your framerate and the size of the raid's buff stack — which is
  why it only bit on boss pulls, and why it hit high-FPS machines hardest. Those
  checks now run ten times a second instead of every frame. The swing bars, shot
  bars and cast bar still redraw at full speed, so nothing looks any less smooth.
  Measured in a live raid, this cut Nock's CPU use by about 60% and took the test
  character from 74 to 111 FPS.
- **The raid-buff checklist is much cheaper.** It used to scan your buffs from
  scratch once for every buff it tracks; it now reads them once and matches the
  whole list against that single pass. Same display, a fraction of the work.
- **New: `/nock profile`.** A built-in performance readout, in case Nock ever
  feels heavy again. `/nock profile start` followed by `/nock profile show` puts a
  small live overlay on screen with Nock's CPU use, its tick rate, and which parts
  are costing the most; `/nock profile report` prints the full breakdown to chat.
  It's off by default and costs nothing while it isn't running — if you ever see a
  slowdown, this is the thing to send me.
- Thanks to **Noobweaver!** for the report that started this.

## 1.0.9

- **Fixed a combat error spam from the Misdirection panel.** With the tank
  click-cast buttons in use, the Misdirect panel threw a stream of "action
  blocked" errors throughout combat (it was trying to resize itself while the
  secure buttons had it locked). The panel now leaves its size alone during
  combat and settles it the moment combat ends, so the errors are gone.
- **Fixed the "Pop cooldowns" Bloodlust warning erroring out.** When you were in
  Bloodlust/Heroism with a cooldown ready, the warning that tells you to pop it
  would throw a Lua error instead of showing. It now displays correctly.
- **Fixed the Feign Death resist warning — it never actually worked.** The alert
  that fires when an enemy resists your Feign Death was both erroring and, under
  the hood, never triggering at all. It now latches on and plays its sound as
  intended.
- Thanks to **prollyadhd!** for reporting all three.

## 1.0.8

- **Updated for the 2.5.6 client.** Blizzard's latest Anniversary patch bumped the
  game to 2.5.6, which made Nock show as "Out of date". It now matches the new
  client, so the warning is gone.
- **Fixed a startup error that could break the options panel.** On some load
  orders Nock failed to open its settings with an "AceGUI-3.0" library error. The
  bundled libraries now load in the correct order, so the settings window opens
  reliably.
- **Fixed the HUD background disappearing after a reload.** With "Show background"
  enabled, the backdrop box would vanish on login or /reload and only reappear
  after toggling the setting off and on. It now shows correctly from the start.

## 1.0.7

- **Weave rotation notation.** The rotation label can now show weave patterns
  (5:5:1:1 3w, 2:2 1w, 6:9:1:1 3w, 6:11:1:1 3w, 3:7 2w) instead of only the turret
  patterns. It auto-switches to the weave pattern while you're in weaving range
  with a two-hander, and back to the turret pattern at range — so turret players
  are unaffected. Off by default; enable it under Rotation. The weave pattern is
  chosen from your active haste procs/buffs (Rapid Fire, imp. Aspect of the Hawk,
  plus total melee haste for Bloodlust / Dragonspine / Abacus / Haste Potion).
  Thanks to **Gilly** for the suggestion.
- **Hide the rotation text per component.** New toggles to hide just the rotation
  notation (without hiding the bar) on the Auto Shot bar (Swing Bars tab) and on
  the Shot Bars (Rotation tab). Also thanks to **Gilly**.
- **Cast bar & pet status can now be hidden.** Neither had an off switch before —
  they each get their own visibility toggle now, handy if you run your own HUD but
  still want Nock's smart features. Thanks to **Wickoss** for the report.
- **One place to control visibility.** The Layout tab now toggles every element —
  HUD rows, swing/cast bars, the pet panel, and all feature panels — each kept in
  sync with its own tab, plus **Hide all / Show all** buttons. Hiding everything
  no longer leaves a thin residual bar on screen.
- **Tuning defaults.** The clip-zone safety margin now defaults to 0s (matching
  the real clip zone), and the Shot Bars lookahead window defaults to 6 seconds.

## 1.0.6

- **Click-to-Misdirect tank buttons.** The Misdirection panel gains an optional
  second section: a clickable button for every group member assigned the Tank
  role, where clicking casts Misdirection straight onto that tank. Tanks are
  auto-detected from their assigned role, with a manual name list as a fallback,
  and an optional raid/party announce on each cast. Off by default — enable the
  "Tank buttons" section under Misdirection.
- **Unified Misdirection panel.** The cooldown tracker and the new tank buttons
  now share one draggable, lockable panel — tracker on top, a divider, then the
  tank buttons below (their own "Misdirect Tank" title and violet bars so the two
  sections read apart) — with a single, reorganized settings page for both.
- Thanks to **Pjonkish** for testing.

## 1.0.5

- **Customizable swing bars.** The Auto Shot bar and the melee swing timer can now
  each be hidden on their own, drop their spell icon (the bar then stretches to
  full width), and take a custom height and their own bar texture — all while
  still respecting the overall Scale and the Swing-timers per-row scale.
- **New "Swing Bars" tab.** The per-bar options, the swing-bar direction, and the
  GCD bar settings now live together in their own settings tab instead of being
  scattered through General.
- **Shot Bars direction.** A new toggle flows the scrolling timeline left→right
  (fire edge on the right) instead of the default right→left.
- **Auto Shot delay readout (experimental).** Optionally show, on the right edge of
  the Auto Shot bar, how many seconds late each shot fired versus one full
  weapon-speed cycle — color-coded green (tight) to red (badly delayed), resets out
  of combat. Off by default; enable it under Swing Bars.

## 1.0.4

- **GCD bar.** A thin global-cooldown sweep now sits just above the Auto Shot
  bar, tracking the haste-scaled global cooldown so you can see at a glance when
  your next shot or ability is free to fire. It follows the same direction as the
  swing bars.
- **Configurable.** Toggle it on/off, set its height, and pick its fill color
  (with alpha) — all under the new "Global Cooldown bar" section in General.
- **Spoken "Pet idle" alert.** The "Pet not attacking" warning can now say
  "Pet idle" aloud via the game's text-to-speech, repeating every 5 seconds while
  your pet sits idle during a boss encounter. Off by default; enable it under
  Warnings → "Pet not attacking".

## 1.0.3

- **Removable / tunable HUD background.** The solid black backdrop can now be
  turned off, dimmed, or recolored — a show/hide toggle, an opacity slider, and a
  color picker (General → Background). Set the opacity to 0 with a border for an
  outline-only look.
- **Border styling.** Choose a LibSharedMedia border for the HUD box with its own
  thickness, color, and opacity.
- **Per-element scaling.** Independently scale the rotation/helper row, shot bars,
  swing timers, range finder, info row, and the totem panel — on top of the
  overall Scale. The HUD box grows to fit the largest row.
- **Side panels follow the background.** The totem, pet-status, and repair panels
  now match the HUD background styling instead of always drawing a black box.
- **Row alignment.** Pick Center (new default) or Left for all rows; swing timers
  and the info row are no longer left-pinned out of the box.
- **Free placement mode.** Drag each HUD row — and the totem panel — anywhere;
  positions are saved per character. Unlock the HUD to drag (rows show a green
  edit border); a Reset button restores the grid.
- **New Layout tab.** Alignment, free placement, row visibility, and per-element
  scaling now live together (with a Lock HUD toggle), decluttering General. The
  totem tracker visibility toggle is also surfaced here under Rows.
- **Saner defaults.** Rotation clip ticks default to the tight (0.0s) preset, and
  the shopping list seeds every Alliance and Horde capital out of the box.

## 1.0.2

- **State-aware Shot Bars melee weave lane.** Two-tone — green when Raptor Strike
  is ready (Raptor weave), white when only an auto-attack weave is possible — and
  hidden while your melee swing is recharging.
- **Fluffy Hunter Bars attribution.** The Shot Bars view is inspired by
  Fluffy Hunter Bars by fluffymoo4kra (see `ATTRIBUTION.md`).
