-- Forever/Spells.lua
-- Spell IDs Nock uses on WoW Forever, the tracked-cooldown catalog and the
-- cooldown-row layout. Vanilla IDs carry over (Raptor Strike 2973 measured
-- 2026-09-21); every entry below is confirmed against `/nock probe spells`
-- before it ships, and the Forever-only spells are added from that dump.

local Nock = LibStub("AceAddon-3.0"):GetAddon("Nock")

local Spells = {
  AUTO_SHOT = 75,
  ATTACK    = 6603,    -- melee Attack (the IsCurrentSpell probe for the auto-attack toggle)
  RAPTOR_STRIKE = 2973, -- rank 1; the melee range probe (IsSpellInRange)
  STRIDER_KICK = 1317257, -- Survival talent (Forever): the two-key weave's stock out-press cast
  IMMOLATION_TRAP = 13795, -- rank 1; the two-key weave's "With trap" quick fill
  HUNTERS_MARK = 1130,  -- rank 1 (ranks map to it through C_Spell.GetBaseSpell)
  HUNTERS_MARK_DURATION = 120,
  -- Multi-Shot rank 1: its name finds every rank. Its cast is hidden: the
  -- spell data reports 0 ms (build 70938; 500 on the beta) while the shot
  -- leaves ~0.5 s after the press, so the cast bar seeds that and learns the
  -- rest from the player's own presses (Forever/CastBar.lua).
  MULTI_SHOT = 2643,
  MULTI_SHOT_CAST = 0.5,
  -- Aimed Shot rank 1 (2 s cast): its name finds every rank. Auto Shot keeps
  -- winding up and firing through it (Forever/SwingTimer.CastLetsShotThrough).
  AIMED_SHOT = 19434,
  -- Sniper Shot (MM talent, 3.5 s cast, ~51 yd): Auto Shot fires through it
  -- too (user 2026-12-26: the bar froze at the wind-up mark during the cast).
  SNIPER_SHOT = 1310687,
  -- Rapid Fire: +40 % ranged speed for 15 s; a wind-up not begun when it is
  -- cast (or when it ends) changes speed (Forever/SwingTimer).
  RAPID_FIRE = 3045,
  FEIGN_DEATH = 5384,   -- icon only (the wizard's No HUD card); the cooldown is the FD row below
  -- Aspects by base id (vanilla ids; Forever/Auras.lua). A cast or aura of
  -- a higher rank resolves to the base id by name.
  ASPECT_HAWK = 13165,  -- the corner icon's "no aspect" face
  ASPECT_CHEETAH = 5118, -- icon only (Quickstarts > Weaving, the One key recipe: the key runs you)
  -- Pet Growl (rank 1): its localized name finds the pet-bar slot.
  GROWL = 2649,
  -- Eyes of the Beast (vanilla id): its channel drives the pulse timer
  -- (Forever/EotbPulse.lua); a rank under another id is matched by name.
  EYES_OF_THE_BEAST = 1002,
  -- The generic eating / drinking auras (vanilla ids, name source only: every
  -- food applies its own id under one of these names). Forever/Auras.lua
  -- falls back to "Food" / "Drink" while the client has not resolved them.
  FOOD  = 433,
  DRINK = 430,
  ASPECTS = {
    [13163] = "monkey", [13165] = "hawk", [5118] = "cheetah",
    [13159] = "pack",   [13161] = "beast", [20043] = "wild",
  },
  -- Aspect ring (Forever/AspectRing.lua): slot order clockwise from straight
  -- up. Hawk and Cheetah on the vertical, the two swapped to most.
  ASPECT_RING = { "hawk", "monkey", "wild", "cheetah", "pack", "beast" },
  -- GCD probe: an instant on the GCD with no cooldown of its own (Serpent
  -- Sting rank 1). Blizzard's whitelisted GCD spell 61304 returns no cooldown
  -- data on this client, so it is not usable here.
  GCD_PROBE = 1978,
  -- Pet spells (level-10 dump, 2026-09-23). Call Pet shows as "Call <family>"
  -- (883 is vanilla's Call Pet id).
  PET = {
    MEND_PET = 136, FEED_PET = 6991, FEED_PET_EFFECT = 1539,
    REVIVE_PET = 982, DISMISS_PET = 2641, CALL_PET = 883, TAME_BEAST = 1515,
  },
  -- Lone Wolf (Marksmanship talent, new on Forever: more damage while no pet
  -- is active; the forever-hunter wiki). Spell id read from the talent tree
  -- with `/nock probe talents` (2026-09-26: node 105007, tree 1091). The
  -- no-pet warning stands down while it is talented (Forever/Warnings.lua).
  LONE_WOLF = 415370,
  -- Trueshot Aura (Marksmanship talent; `/nock probe talents` 2026-09-26). A
  -- self buff with no duration: the warning fires while it is talented and
  -- not up (Forever/Auras.lua reads it, Forever/Warnings.lua warns).
  TRUESHOT_AURA = 1299346,
  -- Tracking (vanilla ids; Forever/Tracking.lua). Track spells by base id,
  -- and the wheel's slot order clockwise from straight up.
  TRACKING = {
    [1494]  = "beasts",     [19883] = "humanoids", [19884] = "undead",  [19878] = "demons",
    [19879] = "dragonkin",  [19880] = "elementals", [19882] = "giants", [19885] = "hidden",
  },
  TRACKING_RING = { "beasts", "humanoids", "undead", "demons", "dragonkin", "elementals", "giants", "hidden" },
  -- Creature type id (the client's CreatureType table: Beast 1, Dragonkin 2,
  -- Demon 3, Elemental 4, Giant 5, Undead 6, Humanoid 7; Critter 8,
  -- Mechanical 9, Not specified 10 and the rest have no Track spell) -> the
  -- Track spell that covers it.
  TRACK_BY_CREATURE_TYPE = { [1] = 1494, [2] = 19879, [3] = 19878, [4] = 19880, [5] = 19882, [6] = 19884, [7] = 19883 },
  -- English creature type names -> id: the fallback while the client offers
  -- no C_CreatureInfo list to learn the localized names from.
  CREATURE_TYPE_EN = { Beast = 1, Dragonkin = 2, Demon = 3, Elemental = 4, Giant = 5, Undead = 6, Humanoid = 7 },
  -- Improved Tracking (Survival talent: more damage to the creature types you
  -- track): spell id from the trait tree (`/nock probe tracking`, 2026-09-28).
  -- The name is the fallback lookup should the id ever miss.
  IMPROVED_TRACKING = 24293,
  IMPROVED_TRACKING_NAME = "Improved Tracking",
  -- The wrong-tracking warning INSIDE instances, where the target's creature
  -- type is a secret Lua may not compare but a FontString may render: two
  -- fonts per Track spell (Media/NockTrackMark-<kind>.ttf and -back.ttf,
  -- from Tests/tools/track_mark_font.py) draw a whole warning square -- the
  -- amber ring, initial and word label in the front font, the dark fill in
  -- the back font -- for that type's marker letter and nothing for any
  -- other character. "Demon" and "Dragonkin" share their initial: every
  -- font advances 'D' by TRACK_MARK_SHIFT em, and those two pairs sit that
  -- far left of the clip window so their second letter's picture is in view
  -- only after a D. The marker letters are English; other locales get no
  -- warning inside. The numbers are the generator's: the whole picture
  -- (square and label) sits inside ONE em -- the line box the client lays
  -- out as declared -- so the font is used at TRACK_MARK_FONT times the
  -- square's pixel size, and the rest is in em of that font.
  TRACK_MARK = {
    [1494] = "beasts", [19883] = "humanoids", [19884] = "undead", [19878] = "demons",
    [19879] = "dragonkin", [19880] = "elementals", [19882] = "giants",
  },
  TRACK_MARK_SHIFTED = { [19878] = true, [19879] = true },
  TRACK_MARK_FONT = 1000 / 650, -- font px per square px (the square is 650 units)
  TRACK_MARK_SHIFT = 3.2,       -- the 'D' advance
  TRACK_MARK_WIDTH = 1.85,      -- the clip window's width (the "TRACK <type>" label is wider than the square)
  TRACK_MARK_MARGIN = 0.6,      -- the square starts this far into the window
  TRACK_MARK_LOCALES = { enUS = true, enGB = true },
}
Nock.Spells = Spells

-- Tracked cooldowns, keyed by the rank-1 (base) spell id. A cast's
-- UNIT_SPELLCAST_SUCCEEDED carries the rank's own id; Forever/Cooldowns.lua
-- maps it to the base id (C_Spell.GetBaseSpell) before it touches the ledger.
-- `shared` names a shared-cooldown group: every member is its OWN catalog
-- entry and its own tile, all timed by one cooldown (Engine.Link in
-- Forever/Cooldowns.lua). Three groups exist: `arcaneHawk` (Arcane Shot,
-- Summon Hawk, Hydra Shot), `aimedMulti` (Multi-Shot, Aimed Shot, plus the
-- AimMulti pair tile below, kept as an extra placeable option) and `traps`
-- (every trap: one trap tile on the grid covers them all). Nothing takes
-- over another tile; the user places whichever member(s) they want.
-- A `pair` entry is ONE tile for two spells that share a cooldown (Multi on
-- the left half, Aimed on the right): `ids` in that draw order, the second
-- id is the one the range tint follows. A `texture` gives the tile its own
-- art instead: one icon, no halves, no seam.
-- Cooldowns are discovered from the client (Forever/CooldownDiscovery.lua) and
-- remembered per character (Forever/Cooldowns.lua); `lv` marks spells not
-- trained by level 20, used only for hint text.
-- Guardians a cast summons for a fixed time. The client reports no count, so
-- Forever/Cooldowns.lua tallies own casts and shows the number out on `tiles`.
Spells.SUMMONS = {
  { id = 1293241, life = 18, max = 2, tiles = { "Hawk", "ArcHawk" } },  -- Summon Hawk: each hawk lasts 18 s, two at most (user, 2026-10-03)
}

Spells.TRACKED = {
  { key = "Raptor",   id = 2973,  name = "Raptor Strike", label = "Raptor", melee = true, cat = "Class", row = 1 },                    -- Raptor Strike (range = the melee probe)
  { key = "Arc",      id = 3044,  name = "Arcane Shot", label = "Arc", cat = "Class", row = 1, shared = "arcaneHawk" },  -- Arcane Shot; shares the arcaneHawk cooldown group with Summon Hawk and Hydra Shot
  { key = "AimMulti", ids = { 2643, 19434 }, names = { "Multi-Shot", "Aimed Shot" }, label = "Multi + Aimed", shared = "aimedMulti", cat = "Class", row = 1, -- one shared cooldown
    texture = "Interface\\AddOns\\Nock\\Media\\MultiAimed" },             -- its own art (Media/MultiAimed.tga), not a split tile
  { key = "Hawk",  id = 1293241, name = "Summon Hawk", label = "Hawk",  talent = true, cat = "Talent", row = 1, shared = "arcaneHawk" },  -- BM talent; shares the cooldown with Arcane Shot and Hydra Shot
  { key = "Hydra", id = 1293020, name = "Hydra Shot",  label = "Hydra", lv = 60, cat = "Class", row = 1, shared = "arcaneHawk" },   -- Forever id (user, 2026-09-28); shares the cooldown with Arcane Shot and Summon Hawk
  { key = "ArcHawk", ids = { 3044, 1293241 }, names = { "Arcane Shot", "Summon Hawk" }, label = "Arcane + Hawk", cat = "Class", row = 1, shared = "arcaneHawk",
    texture = "Interface\\AddOns\\Nock\\Media\\ArcaneHawk" }, -- one tile on the shared cooldown with its own art (Media/ArcaneHawk.tga); listed after the singles so their own casts keep resolving to them
  { key = "Multi", id = 2643,  name = "Multi-Shot", label = "Multi", cat = "Class", row = 1, shared = "aimedMulti" },   -- shares the cooldown with Aimed Shot and the AimMulti pair tile
  { key = "Aimed", id = 19434, name = "Aimed Shot", label = "Aimed", cat = "Class", row = 1, shared = "aimedMulti" },   -- shares the cooldown with Multi-Shot and the AimMulti pair tile
  { key = "Conc",     id = 5116,  name = "Concussive Shot", label = "Conc", cat = "Class", row = 2 },                                 -- Concussive Shot
  { key = "RF",       id = 3045,  name = "Rapid Fire", label = "RF",     lv = 26, cat = "Class", row = 1, buff = 15 },                                -- Rapid Fire
  { key = "FD",       id = 5384,  name = "Feign Death", label = "FD",     lv = 30, cat = "Class", row = 2 },                                 -- Feign Death
  -- Catalog additions (cooldown grid picker, 2026-09-27). Keyed by ID and name for
  -- locale-safe matching; lv marks spells not trained by level 20.
  { key = "Mongoose",  id = 1495,  name = "Mongoose Bite",      label = "Mongoose", cat = "Class",  row = 2, melee = true },
  { key = "Disengage", id = 781,   name = "Disengage",          label = "Diseng",   cat = "Class",  row = 2, melee = true },
  { key = "FrzTrap",   id = 1499,  name = "Freezing Trap",      label = "Trap",     cat = "Class",  row = 2, shared = "traps" },
  { key = "Scare",     id = 1513,  name = "Scare Beast",        label = "Scare",    cat = "Class",  row = 2 },
  { key = "Flare",     id = 1543,  name = "Flare",              label = "Flare",    lv = 32, cat = "Class",  row = 2 },
  { key = "Tranq",     id = 19801, name = "Tranquilizing Shot", label = "Tranq",    lv = 60, cat = "Class",  row = 2 },
  { key = "BW",        id = 19574, name = "Bestial Wrath",      label = "BW",       talent = true, cat = "Talent", row = 2, buff = 18, buffUnit = "pet" }, -- the buff lives on the pet
  { key = "Intim",     id = 19577, name = "Intimidation",       label = "Intim",    talent = true, cat = "Talent", row = 2 },
  { key = "Scatter",   id = 19503, name = "Scatter Shot",       label = "Scatter",  talent = true, cat = "Talent", row = 2 },
  { key = "Deter",     id = 19263, name = "Deterrence",         label = "Deter",    talent = true, cat = "Talent", row = 2, buff = 10 },
  { key = "Counter",   id = 19306, name = "Counterattack",      label = "Counter",  talent = true, cat = "Talent", row = 2, melee = true },
  { key = "Sniper",    id = 1310687, name = "Sniper Shot",     label = "Sniper",  talent = true, cat = "Talent", row = 2 },               -- MM talent (Forever)
  { key = "Strider",   id = 1317257, name = "Strider Kick",    label = "Strider", talent = true, cat = "Talent", row = 2, melee = true }, -- SV talent (Forever)
  { key = "ImmoTrap",  id = 13795,   name = "Immolation Trap", label = "Immo",    cat = "Class", row = 2, shared = "traps" },
  { key = "FrostTrap", id = 13809,   name = "Frost Trap",      label = "Frost",   lv = 28, cat = "Class", row = 2, shared = "traps" },
  { key = "ExploTrap", id = 13813,   name = "Explosive Trap",  label = "Explo",   lv = 34, cat = "Class", row = 2, shared = "traps" },
  -- Trinket slots (user request 2026-11-19): a tile per slot shows whatever is
  -- equipped there, its cooldown read live from GetInventoryItemCooldown (plain
  -- in combat, probed). No spell id: Forever/Cooldowns.lua tracks `slot`.
  { key = "Trinket1", slot = 13, title = "Trinket 1", label = "Trinket 1", cat = "Class", row = 2 },
  { key = "Trinket2", slot = 14, title = "Trinket 2", label = "Trinket 2", cat = "Class", row = 2 },
  -- Stings. `debuff` marks a tile whose timer is the sting on the current
  -- target, drawn over the tile by the client (Forever/StingTiles.lua);
  -- Serpent and Scorpid have no cooldown of their own, Viper keeps its under
  -- the timer. `under` names the unified tile that covers a single one.
  { key = "Viper",     id = 3034,    name = "Viper Sting",     label = "Viper",   lv = 36, cat = "Class", row = 2, debuff = true, under = "Sting" },
  { key = "Serpent",   id = 1978,    name = "Serpent Sting",   label = "Serpent", cat = "Class", row = 1, debuff = true, under = "Sting" },
  { key = "Scorpid",   id = 3043,    name = "Scorpid Sting",   label = "Scorpid", lv = 22, cat = "Class", row = 2, debuff = true, under = "Sting" },
  -- The unified sting tile (user, 2026-09-30): one tile for whichever of
  -- your stings is on the target (`stings`: the catalog keys it covers; a
  -- hunter keeps one sting on a target). Idle it is Serpent Sting's tile
  -- (icon, range, mana, no cooldown); `title` is its name on the board.
  -- Listed after the singles so their casts and typed names keep resolving
  -- to them.
  { key = "Sting",     id = 1978,    name = "Serpent Sting",   label = "Sting",   title = "Sting (any)", cat = "Class", row = 1, debuff = true,
    stings = { "Serpent", "Scorpid", "Viper" } },
  -- The pet's Frenzy (user request 2026-11-29): a passive talent whose tile is
  -- timed by the Frenzy effect on the pet (8 s, +30% attack speed), drawn over
  -- the tile by a client container on `pet` (Forever/StingTiles.lua), greyed
  -- while down. `petAura` = the effect ids (Constants.REACT_BUFFS.FRENZY);
  -- this catalog is Forever's id table. Probed 2026-11-28 (`/nock probe
  -- frenzy`). Not on the default grid: added from the board.
  { key = "Frenzy",   id = 19621,   name = "Frenzy",          label = "Frenzy",  talent = true, cat = "Talent", row = 2, petAura = { 19615 } },
  -- Racials of the races that can be hunters on Forever (human, dwarf,
  -- night elf, orc, tauren, troll; the Skyborne actives are glides and
  -- regen buffs, not combat cooldowns). Forever reworked the racial kits
  -- (every race: two actives, two passives) and gave reworked ones NEW
  -- spell ids (Elune's Light is 1259799), so a racial is keyed by its
  -- NAME and resolved from the character's spellbook at login
  -- (Forever/Cooldowns.lua UpdateKnown); an id here is only a known one.
  -- `racial` marks the tile as gated on the spellbook: it shows only
  -- while the character HAS the spell, so a human never sees the night
  -- elf pair (2026-09-23). The class spells above always show, learned
  -- or not, so a level-1 grid keeps its shape (user, 2026-09-23).
  -- `buff` seeds the length of the racial's own buff: the tile lights and
  -- counts it down while it is up, and the aura read out of combat teaches
  -- the real length. `untilBroken` is a buff with no expiry (Shadowmeld: up
  -- until the hunter moves or acts). A racial with neither still lights
  -- while the aura cache finds a buff of its name out of combat.
  { key = "Elune",    id = 1259799, name = "Elune's Light",   label = "Elune",  buff = 15, racial = true, cat = "Racial", row = 1 }, -- night elf (Forever): +10% crit 15 s
  { key = "Meld",     id = 20580,   name = "Shadowmeld",      label = "Meld",   untilBroken = true, racial = true, cat = "Racial", row = 1 },  -- night elf: 10 s from the break
  { key = "Stone",    name = "Stoneform",       label = "Stone",  buff = 8, racial = true, cat = "Racial", row = 1 },     -- dwarf
  { key = "Percep",   id = 20600,   name = "Perception",      label = "Percep", buff = 20, racial = true, cat = "Racial", row = 1 }, -- human (level-1 dump 2026-09-23)
  { key = "WillSurv", id = 1259718, name = "Will to Survive", label = "Will",   racial = true, cat = "Racial", row = 1 }, -- human (Forever): removes stuns
  { key = "Fury",     name = "Blood Fury",      label = "Fury",   buff = 15, racial = true, cat = "Racial", row = 1 },    -- orc: +10% AP/SP 15 s
  { key = "Shatter",  name = "Shatter Curse",   label = "Shatter", buff = 8, racial = true, cat = "Racial", row = 1 },    -- orc (Forever): curse immunity 8 s
  { key = "Stomp",    name = "War Stomp",       label = "Stomp",  racial = true, cat = "Racial", row = 1 },               -- tauren
  { key = "Zerk",     name = "Berserking",      label = "Zerk",   buff = 10, racial = true, cat = "Racial", row = 1 },    -- troll: +10% haste 10 s
  { key = "FastRegen", name = "Fast Regeneration", label = "Regen", racial = true, cat = "Racial", row = 1 },             -- troll (Forever): 50% health
}

-- Ledger buffs for the React buff row (Forever/Buffs.lua): base id, key and
-- a seed duration; the aura's real duration is learned out of combat and
-- remembered per character. Since 2026-09-23 the player's OWN short buffs
-- (Rapid Fire, Quick Shots and every other proc) are drawn by the client's
-- aura container (Forever/AuraRow.lua) with their true countdowns, so this
-- list holds only what the container cannot reach: buffs living on the pet.
-- `units` lists where the buff lands (default the player); `aura` is the
-- buff's own spell id when it differs from the cast's.
Spells.BUFFS = {
  -- Pet upkeep, cast by you, living on the pet: learned from the pet's auras
  -- out of combat, stamped from the cast in combat (spec: pet health is a
  -- sink, pet auras are never read while secret).
  { id = 136,  key = "Mend", dur = nil, units = { "pet" } },                 -- Mend Pet
  { id = 6991, key = "Feed", dur = nil, units = { "pet", "player" }, aura = 1539 }, -- Feed Pet -> Feed Pet Effect
}

-- The vanilla rank ids behind each sting tile, by catalog key: the ids its
-- aura on the target may carry. Forever renumbered some ranks (only Scorpid's
-- rank 1 kept its name, probe 2026-09-30), so Forever/StingTiles.lua keeps a
-- rank only while the client names it like the sting and adds the
-- spellbook's own id.
Spells.STING_RANKS = {
  Serpent = { 1978, 13549, 13550, 13551, 13552, 13553, 13554, 13555, 25295 },
  Scorpid = { 3043, 14275, 14276, 14277 },
  Viper   = { 3034, 14279, 14280 },
}

-- Cooldown-row layout (same shape as Constants.REACT_CD_ROWS).
Spells.ROWS = {
  { h = 32, stretch = true, keys = { "Arc", "AimMulti", "Sting", "Raptor", "RF", "Elune", "Meld", "Stone", "Percep", "WillSurv", "Fury", "Shatter", "Stomp", "Zerk", "FastRegen" } },
  { h = 24, w = 32,          keys = { "Conc", "FD" } },
}

-- On Forever the shared constants point at the Forever catalog, so the React
-- grid view and the options tree list Forever entries without a change.
if Nock.Flavor and Nock.Flavor.forever then
  local C = Nock.Constants
  local tracked = {}
  for i, e in ipairs(Spells.TRACKED) do
    local t = { type = "spell" }
    for k, v in pairs(e) do t[k] = v end
    tracked[i] = t
  end
  C.TRACKED_COOLDOWNS = tracked
  C.REACT_CD_ROWS = Spells.ROWS
end
