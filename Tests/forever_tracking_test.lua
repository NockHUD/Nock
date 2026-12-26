-- Tests/forever_tracking_test.lua
-- Forever/Tracking.lua: the hunter's tracking as state (which Track spell is
-- on, which one the target's creature type wants, Improved Tracking's rank)
-- and the wrong-tracking warning in Forever/Warnings.lua over it.
-- Run from the repo root: luajit Tests/forever_tracking_test.lua

local pass, fail = 0, 0
local function ok(c, n) if c then pass = pass + 1 else fail = fail + 1; print("FAIL: " .. n) end end

local now = 100
_G.GetTime = function() return now end
local NAMES = {
  [1494] = "Track Beasts", [19883] = "Track Humanoids", [19884] = "Track Undead", [19878] = "Track Demons",
  [19879] = "Track Dragonkin", [19880] = "Track Elementals", [19882] = "Track Giants", [19885] = "Track Hidden",
}
local Nock = {
  -- A secret is the string "SECRET" or a { secret = <value> } table (the
  -- in-instance flare hands such a value to a FontString).
  Flavor = { forever = true, Plain = function(v) if v == "SECRET" or (type(v) == "table" and v.secret ~= nil) then return nil end return v end },
  API = { SpellIcon = function(id) return 1000 + id end, SpellName = function(id) return NAMES[id] end },
  db = { profile = {} },
  Constants = {},
}
local modules = {}
function Nock:NewModule(name) local m = { name = name, events = {}, msgs = {} }
  function m:RegisterEvent(ev, h) self.events[ev] = h or ev end
  function m:RegisterMessage(mm, h) self.msgs[mm] = h or mm end
  modules[name] = m; return m end
function Nock:GetModule(name) return modules[name] end
_G.LibStub = function() return { GetAddon = function() return Nock end } end
dofile("Core/State.lua")
dofile("Forever/Spells.lua")
dofile("Forever/Traits.lua")
dofile("Forever/Tracking.lua")

-- The trait tree (Forever/Traits.lua): one walk per loadout builds the map
-- of every node by spell id AND by name, so a talent whose id is not pinned
-- yet (Improved Tracking) is found by its name. Shared with Lone Wolf.
do
  local Tr = Nock.Traits
  local walks = 0
  local CT = { GetActiveConfigID = function() return 42 end }
  local T = {
    GetConfigInfo = function() return { treeIDs = { 1091 } } end,
    GetTreeNodes = function() walks = walks + 1; return { 105006, 105007, 105008 } end,
    GetNodeInfo = function(_, n) return { entryIDs = { n + 24664 }, activeRank = n == 105007 and 1 or (n == 105008 and 4 or 0) } end,
    GetEntryInfo = function(_, e) return { definitionID = e } end,
    GetDefinitionInfo = function(d)
      if d == 129671 then return { spellID = 415370 } end
      if d == 129672 then return { spellID = 999001, overrideName = "Improved Tracking" } end
      return { spellID = 19454 }
    end,
  }
  local nameOf = function(id) return ({ [415370] = "Lone Wolf", [19454] = "Hawk Eye" })[id] end
  Tr.Reset()
  ok(Tr.Rank(415370, CT, T, nameOf) == 1 and Tr.Rank(19454, CT, T, nameOf) == 0 and walks == 1, "two spells, one walk")
  ok(Tr.RankByName("Improved Tracking", CT, T, nameOf) == 4 and walks == 1, "found by the definition's override name, no new walk")
  ok(Tr.RankByName("Hawk Eye", CT, T, nameOf) == 0 and Tr.RankByName("Nope", CT, T, nameOf) == nil, "by the spell's name; an unknown name is nil")
  ok(Tr.Rank(77, CT, T, nameOf) == nil and Tr.Rank(415370, nil, T) == nil, "no such talent or no API: nil")
  local rows = Tr.Find("Track", CT, T, nameOf)
  ok(#rows == 1 and rows[1].name == "Improved Tracking" and rows[1].spellID == 999001 and rows[1].rank == 4, "Find: every talent whose name has the word, with id and rank")
  CT.GetActiveConfigID = function() return 43 end
  Tr.Rank(415370, CT, T, nameOf)
  ok(walks == 2, "a new loadout walks again")
  Tr.Reset()
end

-- The spell table: eight Track spells, seven creature types that have one.
local S = Nock.Spells
ok(S.TRACKING and S.TRACKING[1494] == "beasts" and S.TRACKING[19883] == "humanoids" and S.TRACKING[19885] == "hidden", "Track spells by id")
ok(#S.TRACKING_RING == 8 and S.TRACKING_RING[1] == "beasts", "eight wheel slots, Beasts up")
ok(S.IMPROVED_TRACKING == 24293, "Improved Tracking by its spell id (probe 2026-09-28)")
ok(S.TRACK_BY_CREATURE_TYPE[1] == 1494 and S.TRACK_BY_CREATURE_TYPE[7] == 19883 and S.TRACK_BY_CREATURE_TYPE[6] == 19884
   and S.TRACK_BY_CREATURE_TYPE[9] == nil, "creature type id -> Track spell (Beast 1, Humanoid 7, Undead 6; Mechanical 9 none)")

-- Pure: the Track spell a creature type wants. `typeNames` is the client's
-- localized list ([typeId] = name); without one the English names serve.
local T = Nock.TrackingForCreatureType
local de = { [1] = "Wildtier", [2] = "Drachkin", [3] = "Dämon", [4] = "Elementar", [5] = "Riese", [6] = "Untoter", [7] = "Humanoid", [8] = "Kleintier", [9] = "Mechanisch" }
ok(T("Wildtier", de) == 1494 and T("Untoter", de) == 19884 and T("Humanoid", de) == 19883, "localized names through the client's list")
ok(T("Kleintier", de) == nil and T("Mechanisch", de) == nil, "a type with no Track spell: nil")
ok(T("Beast", nil) == 1494 and T("Dragonkin", nil) == 19879 and T("Giant", nil) == 19882 and T("Elemental", nil) == 19880 and T("Demon", nil) == 19878, "no client list: English names")
ok(T("Critter", nil) == nil and T("Not specified", nil) == nil and T(nil, nil) == nil and T("", de) == nil, "critters, unspecified, nothing: nil")

-- Pure: the active Track spell from the minimap tracking list (spellID when
-- the client fills it, the entry's name otherwise; nil when none is on).
local A = Nock.TrackingActive
ok(A({ { name = "Track Beasts", active = false, spellID = 1494 }, { name = "Track Undead", active = true, spellID = 19884 }, { name = "Find Minerals", active = false } }) == 19884, "active by spell id")
ok(A({ { name = "Track Demons", active = true }, { name = "Track Beasts", active = false } }) == 19878, "active by name when the id is missing")
ok(A({ { name = "Track Beasts", active = false }, { name = "Find Herbs", active = true, spellID = 2383 } }) == nil, "no Track spell on: nil (a profession tracking is not one)")
ok(A({}) == nil and A(nil) == nil, "empty or no list: nil")

-- The module: state.tracking from plain reads.
local M = modules.Tracking
ok(M and M.refreshInterval == 0.2, "module Tracking on the slow lane")
local st = Nock.state.tracking
ok(st and st.activeId == nil and st.targetTrackId == nil and st.rank == nil and type(st.known) == "table", "state slot")

-- The reads are injected so the test needs no client.
local list = { { name = "Track Beasts", active = true, spellID = 1494 } }
local creature = "Beast"
local rank = 3
local learned = { ["Track Beasts"] = 1, ["Track Humanoids"] = 1 }
M.Reads = {
  trackingList = function() return list end,
  creatureType = function() return creature end,
  creatureTypeNames = function() return nil end,
  traitRank = function(id, name) return rank end,
  spellbook = function() return learned end,
  inCombat = function() return false end,
}
M:OnEnable()
ok(M.events.MINIMAP_UPDATE_TRACKING and M.events.SPELLS_CHANGED and M.events.PLAYER_ENTERING_WORLD and M.events.PLAYER_TARGET_CHANGED, "listens for tracking, spellbook, world and target changes")
now = 50
M:PLAYER_TARGET_CHANGED()
ok(st.targetSince == 50, "a target change is stamped for the in-instance flare's grace")
now = 100
M:Refresh(Nock.state)
ok(st.activeId == 1494, "Track Beasts on: activeId")
ok(st.targetTrackId == 1494 and st.targetTypeName == "Beast", "a beast target wants Track Beasts")
ok(st.known[1494] == true and st.known[19883] == true and st.known[19884] == nil, "known Track spells by spellbook name")
ok(st.rank == 3, "Improved Tracking rank")
ok(st.wrong == false, "tracking matches: not wrong")
creature = "Undead"
M:Refresh(Nock.state)
ok(st.targetTrackId == 19884 and st.wrong == false, "an undead target wants Track Undead, but it is not learned: not wrong")
creature = "Humanoid"
M:Refresh(Nock.state)
ok(st.targetTrackId == 19883 and st.wrong == true, "a humanoid target with Track Beasts on and Humanoids learned: wrong")
list = { { name = "Track Beasts", active = false, spellID = 1494 }, { name = "Track Humanoids", active = true, spellID = 19883 } }
M:MINIMAP_UPDATE_TRACKING()
M:Refresh(Nock.state)
ok(st.activeId == 19883 and st.wrong == false, "switching to Track Humanoids clears it")
list = { { name = "Track Beasts", active = false, spellID = 1494 }, { name = "Track Humanoids", active = false, spellID = 19883 } }
M:MINIMAP_UPDATE_TRACKING()
M:Refresh(Nock.state)
ok(st.activeId == nil and st.wrong == true, "no tracking on with a humanoid target: wrong")
creature = "Mechanical"
M:Refresh(Nock.state)
ok(st.targetTrackId == nil and st.wrong == false, "a mechanical target: nothing to track, not wrong")
creature = nil
M:Refresh(Nock.state)
ok(st.targetTrackId == nil and st.targetTypeName == nil and st.wrong == false, "no target: nothing")
-- The talent is read out of combat and held through a fight.
creature = "Humanoid"
rank = 0
M:Refresh(Nock.state)
ok(st.rank == 3, "the rank is held between rechecks")
M._rankAt = -100
M.Reads.inCombat = function() return true end
M:Refresh(Nock.state)
ok(st.rank == 3, "in combat: the out-of-combat rank holds")
M.Reads.inCombat = function() return false end
M:Refresh(Nock.state)
ok(st.rank == 0, "out of combat after the recheck: re-read")
ok(st.wrong == true, "wrong is about the tracking alone; the talent gate is the warning's")
-- Testing without the talent: `/nock probe tracking any` publishes rank 1.
M.ignoreTalent = true
M._rankAt = -100
M:Refresh(Nock.state)
ok(st.rank == 1, "ignoreTalent: rank 1 published whatever the tree says")
M.ignoreTalent = nil
M._rankAt = -100
M:Refresh(Nock.state)
ok(st.rank == 0, "off again: the tree's answer")
-- The spellbook decides the wheel's slots too.
learned = { ["Track Beasts"] = 1 }
M:SPELLS_CHANGED()
ok(st.known[19883] == nil and st.knownRev >= 1, "a spellbook change re-reads the known list and bumps the rev")

-- The auto-switch (profile.trackingAutoSwitch, off by default): a target
-- change or the end of combat arms ONE switch to the Track spell the target
-- wants, out of combat, after a short settle, through C_Minimap.SetTracking
-- with the spell's row in the tracking list. One per arming, so a tracking
-- picked by hand afterwards stays.
do
  local P = Nock.TrackingAutoPick
  ok(P(3, true, true, 19883) == 19883, "pick: talent, hostile target, wrong tracking -> the needed spell")
  ok(P(0, true, true, 19883) == nil and P(nil, true, true, 19883) == nil, "pick: no Improved Tracking -> nothing")
  ok(P(3, false, true, 19883) == nil, "pick: no live hostile target -> nothing")
  ok(P(3, true, false, 19883) == nil and P(3, true, true, nil) == nil, "pick: tracking already right, or no Track spell for the type -> nothing")

  local calls, busy, combat = {}, false, false
  learned = { ["Track Beasts"] = 1, ["Track Humanoids"] = 1 }
  M:SPELLS_CHANGED()
  list = { { name = "Track Beasts", active = true, spellID = 1494, index = 1 }, { name = "Find Fish", active = false, index = 2 },
           { name = "Track Humanoids", active = false, spellID = 19883, index = 3 } }
  M:MINIMAP_UPDATE_TRACKING()
  creature, rank = "Humanoid", 3
  M._rankAt = -100
  M.Reads.inCombat = function() return combat end
  M.Reads.busy = function() return busy end
  M.Reads.setTracking = function(index) calls[#calls + 1] = index; return true end
  Nock.state.target.exists, Nock.state.target.alive, Nock.state.target.friendly = true, true, false
  ok(M.events.PLAYER_REGEN_ENABLED ~= nil, "listens for the end of combat")

  -- off: a target change does nothing
  now = 200; M:PLAYER_TARGET_CHANGED(); now = 201; M:Refresh(Nock.state)
  ok(#calls == 0 and st.wrong == true, "toggle off: wrong, and left alone")
  Nock.db.profile.trackingAutoSwitch = true
  now = 202; M:Refresh(Nock.state)
  ok(#calls == 0, "turning it on does not switch by itself: it takes a target change")

  now = 210; M:PLAYER_TARGET_CHANGED(); now = 210.1; M:Refresh(Nock.state)
  ok(#calls == 0, "inside the settle: nothing yet (tabbing through targets)")
  now = 210.4; M:Refresh(Nock.state)
  ok(#calls == 1 and calls[1] == 3, "past the settle: SetTracking with the spell's ROW in the tracking list")
  now = 211; M:Refresh(Nock.state); now = 215; M:Refresh(Nock.state)
  ok(#calls == 1, "one switch per arming, even while the cast has not landed")

  -- a hand-picked tracking after the switch stays
  list[1].active, list[3].active = false, true
  M:MINIMAP_UPDATE_TRACKING(); M:Refresh(Nock.state)
  ok(st.wrong == false, "the switch landed")
  list[1].active, list[3].active = true, false
  M:MINIMAP_UPDATE_TRACKING(); now = 220; M:Refresh(Nock.state)
  ok(st.wrong == true and #calls == 1, "tracking changed by hand on the same target: left alone")

  -- in combat it waits; the end of combat arms it
  combat = true
  now = 230; M:PLAYER_TARGET_CHANGED(); now = 231; M:Refresh(Nock.state)
  ok(#calls == 1, "in combat: no switch")
  combat = false
  now = 240; M:PLAYER_REGEN_ENABLED(); now = 240.1; M:Refresh(Nock.state)
  ok(#calls == 1, "combat over: the settle runs again")
  now = 240.4; M:Refresh(Nock.state)
  ok(#calls == 2 and calls[2] == 3, "combat over: the pending target gets its tracking")

  -- busy (casting, stealthed, on a taxi): it waits, still armed
  busy = true
  now = 250; M:PLAYER_TARGET_CHANGED(); now = 251; M:Refresh(Nock.state)
  ok(#calls == 2, "busy: no switch")
  busy = false
  now = 252; M:Refresh(Nock.state)
  ok(#calls == 3, "free again: the armed switch goes out")

  -- a target the tracking already fits disarms without a call
  creature = "Beast"
  now = 260; M:PLAYER_TARGET_CHANGED(); now = 261; M:Refresh(Nock.state)
  ok(#calls == 3 and st.wrong == false, "tracking already right: nothing sent")
  -- the spell is not in the tracking list (not learned): nothing sent
  creature = "Humanoid"
  list[3] = nil
  now = 270; M:PLAYER_TARGET_CHANGED(); now = 271; M:Refresh(Nock.state)
  ok(#calls == 3, "no row for the spell: nothing sent")
  -- no Improved Tracking: nothing sent
  list[3] = { name = "Track Humanoids", active = false, spellID = 19883, index = 3 }
  rank = 0; M._rankAt = -100
  now = 280; M:PLAYER_TARGET_CHANGED(); now = 281; M:Refresh(Nock.state)
  ok(#calls == 3, "no points in Improved Tracking: nothing sent")
  rank = 3; M._rankAt = -100
  Nock.db.profile.trackingAutoSwitch = nil
  now = 100
end

-- The warning (Forever/Warnings.lua): reads.trackingRank > 0, a live hostile
-- target whose type has a learned Track spell that is not on, the gate.
local module
Nock.NewModule = function(_, name) module = { name = name }; return module end
dofile("Forever/Warnings.lua")
local W = module
local G = W.GateAllows
ok(G("always", "none") and G("always", "party") and G("always", "raid"), "always: everywhere")
ok(not G("dungeon", "none") and G("dungeon", "party") and G("dungeon", "raid"), "dungeon: dungeons and raids")
ok(not G("raid", "none") and not G("raid", "party") and G("raid", "raid"), "raid: raids only")
ok(G(nil, "none") and G("bogus", "none"), "unset or unknown reads as always")
local Ch = W.Checks
local base = { trackingRank = 3, targetHostile = true, trackNeeded = 19883, trackKnown = true, trackActive = 1494, instanceKind = "none" }
-- reads.now follows the test clock
local function with(t) local r = { now = now }; for k, v in pairs(base) do r[k] = v end; for k, v in pairs(t or {}) do r[k] = v end; return r end
now = 100
ok(Ch.wrongTracking(with()) == nil, "first sight: the grace holds it")
now = 101.1
local w = Ch.wrongTracking(with())
ok(w and w.id == "wrongTracking" and w.severity == "amber" and w.icon == 1000 + 19883 and w.text == "TRACK", "held 1 s: amber TRACK with the needed Track spell's icon")
ok(Ch.wrongTracking(with({ trackActive = 19883 })) == nil, "right tracking on: quiet")
now = 100; Ch.wrongTracking(with()); now = 101.1
ok(Ch.wrongTracking(with({ trackingRank = 0 })) == nil and Ch.wrongTracking(with({ trackingRank = nil })) == nil, "no points in Improved Tracking (or unknown): quiet")
now = 100; Ch.wrongTracking(with()); now = 101.1
ok(Ch.wrongTracking(with({ trackNeeded = nil })) == nil, "a type with no Track spell: quiet")
now = 100; Ch.wrongTracking(with()); now = 101.1
ok(Ch.wrongTracking(with({ trackKnown = false })) == nil, "the needed Track spell not learned: quiet")
now = 100; Ch.wrongTracking(with()); now = 101.1
ok(Ch.wrongTracking(with({ targetHostile = false })) == nil, "no live hostile target: quiet")
now = 100; Ch.wrongTracking(with()); now = 101.1
ok(Ch.wrongTracking(with({ trackActive = nil })) ~= nil, "no tracking on at all: fires")
Nock.db.profile.warnTrackingGate = "dungeon"
now = 100; Ch.wrongTracking(with()); now = 101.1
ok(Ch.wrongTracking(with()) == nil, "gate dungeon in the open world: quiet")
now = 100; Ch.wrongTracking(with({ instanceKind = "party" })); now = 101.1
ok(Ch.wrongTracking(with({ instanceKind = "party" })) ~= nil and Ch.wrongTracking(with({ instanceKind = "raid" })) ~= nil, "gate dungeon inside: fires")
Nock.db.profile.warnTrackingGate = "raid"
now = 100; Ch.wrongTracking(with({ instanceKind = "raid" })); now = 101.1
ok(Ch.wrongTracking(with({ instanceKind = "raid" })) ~= nil and Ch.wrongTracking(with({ instanceKind = "party" })) == nil, "gate raid: raids only")
Nock.db.profile.warnTrackingGate = nil
Nock.db.profile.warnTrackingEnabled = false
ok(Ch.wrongTracking(with()) == nil, "disabled: quiet")
Nock.db.profile.warnTrackingEnabled = nil
-- A retarget restarts the grace.
now = 100; Ch.wrongTracking(with()); now = 100.5
ok(Ch.wrongTracking(with({ trackNeeded = 19884 })) == nil, "a different need restarts the grace")
now = 101.6
ok(Ch.wrongTracking(with({ trackNeeded = 19884 })) ~= nil, "and fires after it")

-- Catalog entry with the gate select.
local cat
for _, e in ipairs(W.Catalog) do if e.key == "wrongTracking" then cat = e end end
ok(cat and cat.category == "combat" and cat.severity == "amber" and cat.enabledKey == "warnTrackingEnabled" and cat.description and cat.logic, "catalog entry")
ok(cat.selects and cat.selects[1].key == "warnTrackingGate" and cat.selects[1].values.always and cat.selects[1].values.dungeon and cat.selects[1].values.raid
   and cat.selects[1].default == "always", "gate select always / dungeon / raid, default always")
ok(type(cat.iconFn()) == "number", "catalog icon resolves")
-- The reads: the warning reads the tracking state and the instance kind.
Nock.state.tracking.rank, Nock.state.tracking.targetTrackId, Nock.state.tracking.activeId = 2, 19884, 1494
Nock.state.tracking.known[19884] = true
Nock.state.target.exists, Nock.state.target.alive, Nock.state.target.friendly = true, true, false
_G.IsInInstance = function() return true, "party" end
W.InInstance = function() return true end
local r = W:Reads(Nock.state)
ok(r.trackingRank == 2 and r.trackNeeded == 19884 and r.trackKnown == true and r.trackActive == 1494 and r.instanceKind == "party", "reads from state.tracking and IsInInstance")
_G.IsInInstance = function() return false, "none" end
ok(W:Reads(Nock.state).instanceKind == "none", "open world: none")
_G.IsInInstance = nil
ok(W:Reads(Nock.state).instanceKind == "none", "no API: none")

-- The in-instance flare (Forever/Warnings.lua TrackMark): the target's
-- creature type is a secret there, so its raw name goes to one FontString
-- per Track spell in a font that draws that type's pill or nothing. The
-- plain half decides here: the text (nil = everything dark) and which
-- strings may show (learned, not the one on). Nothing compares the name.
do
  ok(S.TRACK_MARK[1494] == "beasts" and S.TRACK_MARK[19878] == "demons" and S.TRACK_MARK[19885] == nil, "a font kind per Track spell that has a creature type; Hidden has none")
  ok(S.TRACK_MARK_SHIFTED[19878] and S.TRACK_MARK_SHIFTED[19879] and not S.TRACK_MARK_SHIFTED[1494], "demons and dragonkin sit a D advance to the left")
  ok(S.TRACK_MARK_SHIFT == 3.2 and S.TRACK_MARK_WIDTH == 1.85 and math.abs(S.TRACK_MARK_FONT - 1000 / 650) < 1e-9 and S.TRACK_MARK_MARGIN == 0.6
     and S.TRACK_MARK_LOCALES.enUS and S.TRACK_MARK_LOCALES.enGB, "the generator's shift, window, font scale and margin; English clients")
  ok(S.TRACK_MARK_SHIFT > S.TRACK_MARK_WIDTH, "the D advance carries a picture clear of the window")
  local T = Nock.state.tracking
  local rawName = { secret = "Humanoid" }
  local locale = "enUS"
  W.TrackReads = { creatureTypeRaw = function() return rawName end, locale = function() return locale end }
  local function reset()
    T.rank, T.targetTrackId, T.activeId, T.targetSince = 2, nil, 1494, nil
    T.known[1494], T.known[19883], T.known[19884] = true, true, true
    Nock.state.target.exists, Nock.state.target.alive, Nock.state.target.friendly = true, true, false
    Nock.db.profile.warnTrackingEnabled, Nock.db.profile.warnTrackingGate = nil, nil
    _G.IsInInstance = function() return true, "party" end
    rawName, locale = { secret = "Humanoid" }, "enUS"
  end
  reset()
  local m = W:TrackMark()
  ok(m.text == rawName, "the raw (secret) name is handed on untouched")
  ok(m.show[19883] == true and m.show[19884] == true, "learned Track spells that are off may show")
  ok(m.show[1494] == nil, "the tracking that is on: dark")
  ok(m.show[19878] == nil and m.show[19880] == nil, "unlearned Track spells: dark")
  ok(W:TrackMark() == m, "one scratch record, no allocation per tick")
  reset(); T.targetTrackId = 19883
  ok(W:TrackMark().text == nil, "the plain path resolved the type: the plain warning owns it")
  reset(); T.rank = 0
  ok(W:TrackMark().text == nil, "no Improved Tracking: dark")
  reset(); T.targetSince = now - 0.5
  ok(W:TrackMark().text == nil, "inside the grace after a target change: dark")
  T.targetSince = now - 1.1
  ok(W:TrackMark().text == rawName, "past the grace: the client draws again")
  reset(); Nock.state.target.friendly = true
  ok(W:TrackMark().text == nil, "a friendly target: dark")
  reset(); Nock.db.profile.warnTrackingGate = "raid"
  ok(W:TrackMark().text == nil, "gate raid in a dungeon: dark")
  reset(); Nock.db.profile.warnTrackingEnabled = false
  ok(W:TrackMark().text == nil, "warning off: dark")
  reset(); rawName = nil
  ok(W:TrackMark().text == nil, "no creature type at all: dark")
  reset(); rawName = "Humanoid"
  ok(W:TrackMark().text == nil, "a PLAIN name is the plain path's business: dark")
  reset(); locale = "deDE"
  local d = W:TrackMark()
  ok(d.text == nil and d.show[19883] == nil, "a non-English client: dark (the marker letters are English)")
  reset()
  ok(W:TrackMark().show[19883] == true, "and English again")
  -- The fonts ship: a front and a back file per kind (Tests/tools/track_mark_font.py).
  for _, kind in pairs(S.TRACK_MARK) do
    for _, suffix in ipairs({ ".ttf", "-back.ttf" }) do
      local f = io.open("Media/NockTrackMark-" .. kind .. suffix, "rb")
      ok(f ~= nil, "Media/NockTrackMark-" .. kind .. suffix .. " ships")
      if f then f:close() end
    end
  end
  Nock.db.profile.warnTrackingEnabled, Nock.db.profile.warnTrackingGate = nil, nil
  _G.IsInInstance = nil
end

-- Hidden types (Forever/TrackDetect.lua): with the creature type unreadable
-- (inside an instance) the detector's answer stands in, feeds `wrong` and
-- the warning, and an answer that arrives late arms ONE auto-switch for
-- that target. A readable type still wins.
do
  local calls, detected = {}, nil
  learned = { ["Track Beasts"] = 1, ["Track Humanoids"] = 1, ["Track Undead"] = 1 }
  M:SPELLS_CHANGED()
  list = { { name = "Track Beasts", active = true, spellID = 1494, index = 1 },
           { name = "Track Humanoids", active = false, spellID = 19883, index = 3 },
           { name = "Track Undead", active = false, spellID = 19884, index = 4 } }
  M:MINIMAP_UPDATE_TRACKING()
  rank = 3; M._rankAt = -100
  M.Reads.inCombat = function() return false end
  M.Reads.busy = function() return false end
  M.Reads.setTracking = function(index) calls[#calls + 1] = index; return true end
  M.Reads.detected = function() return detected end
  Nock.state.target.exists, Nock.state.target.alive, Nock.state.target.friendly = true, true, false

  creature, detected = nil, 19883
  now = 300; M:PLAYER_TARGET_CHANGED(); M:Refresh(Nock.state)
  ok(st.targetTrackId == 19883 and st.wrong == true, "hidden type: the detected answer is what the target wants")
  creature = "Undead"
  now = 301; M:Refresh(Nock.state)
  ok(st.targetTrackId == 19884, "a readable type wins over the detector")
  creature = nil

  -- a late answer arms one switch (auto on)
  Nock.db.profile.trackingAutoSwitch = true
  detected = nil
  now = 310; M:PLAYER_TARGET_CHANGED(); now = 310.4; M:Refresh(Nock.state)
  ok(#calls == 0 and st.targetTrackId == nil, "nothing known yet: the arming is spent, nothing sent")
  now = 312; detected = 19883; M:OnDetected(19883); M:Refresh(Nock.state)
  ok(#calls == 0, "late answer: the settle runs first")
  now = 312.4; M:Refresh(Nock.state)
  ok(#calls == 1 and calls[1] == 3, "late answer: one switch to the detected tracking")
  M:OnDetected(19883); now = 313; M:Refresh(Nock.state); now = 314; M:Refresh(Nock.state)
  ok(#calls == 1, "the same answer again for the same target: no second switch")
  -- the press without the detector: switches now, combat or not
  calls = {}
  list[3].active, list[1].active = false, true
  M:MINIMAP_UPDATE_TRACKING(); detected = 19883; now = 320; M:Refresh(Nock.state)
  Nock.state.target.friendly = true
  M:PressSwitch()
  ok(#calls == 0, "press on a friendly target: nothing")
  Nock.state.target.friendly = false
  M.Reads.inCombat = function() return true end
  M:PressSwitch()
  ok(#calls == 1 and calls[1] == 3, "press on a hostile target, in combat too: switches")
  ok(type(M:Diag()) == "string", "diag text")
  Nock.db.profile.trackingAutoSwitch = nil
  M.Reads.detected = nil
  now = 100
end

print(("forever_tracking: %d passed, %d failed"):format(pass, fail))
os.exit(fail == 0 and 0 or 1)
