-- Tests/forever_track_detect_test.lua
-- Forever/TrackDetect.lua (copied from AppelSwingsForever's AutoTrack.lua) over Forever/AppelEnv.lua: the
-- silent answers, the name and model lists, when it may ask through chat and that it never hides others' lines.
-- Run from the repo root: luajit Tests/forever_track_detect_test.lua

local pass, fail = 0, 0
local function ok(c, n) if c then pass = pass + 1 else fail = fail + 1; print("FAIL: " .. n) end end

local SECRET = setmetatable({}, { __concat = function() error("secret joined") end })
_G.issecretvalue = function(v) return v == SECRET end

local now = 100
_G.GetTime = function() return now end
local timers = {}
_G.C_Timer = { After = function(d, fn) timers[#timers + 1] = { at = now + d, fn = fn } end,
  NewTimer = function(d, fn) local t = { at = now + d, fn = fn }; function t:Cancel() self.fn = function() end end; timers[#timers + 1] = t; return t end }
local function runTimers(upto)
  now = upto or now
  local guard = 0
  local i = 1
  while i <= #timers and guard < 500 do
    local t = timers[i]
    if t.at <= now then table.remove(timers, i); t.fn(); guard = guard + 1 else i = i + 1 end
  end
end

-- A permissive frame: any method answers, and returns nil.
local function frameStub()
  local f = { scripts = {} }
  return setmetatable(f, { __index = function(_, k)
    if k == "SetScript" then return function(self, s, fn) self.scripts[s] = fn end end
    if k == "CreateActor" then return function() return nil end end
    if k == "CreateFontString" or k == "CreateTexture" then return function() return frameStub() end end
    return function() end
  end })
end
_G.CreateFrame = function() return frameStub() end
_G.UIParent = frameStub()
_G.GetLocale = function() return "enUS" end
_G.GetCVar = function(k) if k == "whisperMode" then return "inline" end end
_G.GetNetStats = function() return 0, 0, 50, 50 end
_G.UnitClass = function() return "Hunter", "HUNTER" end
_G.UnitName = function(u) if u == "player" then return "Hunt", "Er" end return target.name end
_G.UnitGUID = function(u) if u == "player" then return "Player-1" end return SECRET end
_G.InCombatLockdown = function() return false end
_G.UnitAffectingCombat = function() return false end
_G.IsInInstance = function() return true, "party" end
_G.UnitIsDeadOrGhost = function() return false end
_G.IsMouselooking = function() return false end
_G.IsMouseButtonDown = function() return false end
_G.UnitChannelInfo = function() return nil end
_G.UnitCastingInfo = function() return nil end
_G.IsPlayerSpell = function(id) return known[id] == true end
_G.wipe = function(t) for k in pairs(t) do t[k] = nil end return t end

target = { exists = true, kind = SECRET, kindId = SECRET, name = SECRET }
known = {}
local itemAnswers, spellAnswers = {}, {}
_G.UnitExists = function(u) if u == "target" then return target.exists end return false end
_G.UnitCanAttack = function() return true end
_G.UnitIsPlayer = function() return false end
_G.UnitIsDead = function() return false end
_G.UnitIsVisible = function() return true end
_G.UnitCreatureType = function() return target.kind, target.kindId end
_G.UnitIsUnit = function() return false end
_G.C_Spell = { IsSpellInRange = function(id) return spellAnswers[id] end, GetSpellName = function(id) return "Spell" .. id end }
_G.C_Item = { IsItemInRange = function(id) return itemAnswers[id] end, IsItemDataCachedByID = function() return true end,
  RequestLoadItemDataByID = function() end }
local trackList = {}
local setCalls = {}
_G.C_Minimap = {
  GetNumTrackingTypes = function() return #trackList end,
  GetTrackingInfo = function(i) return trackList[i] end,
  SetTracking = function(i, on) setCalls[#setCalls + 1] = i end,
}
local sends, emotes = 0, 0
_G.SendChatMessage = function() sends = sends + 1 end
_G.DoEmote = function() emotes = emotes + 1 end
local filters = {}
_G.ChatFrame_AddMessageEventFilter = function(ev, fn) filters[ev] = fn end

local Nock = { db = { profile = { trackingDetectHidden = true, trackingAskChat = true, trackingAutoSwitch = false }, char = {} } }
Nock.state = { tracking = { rank = 1 } }
_G.LibStub = function() return { GetAddon = function() return Nock end } end

for _, f in ipairs({ "Forever/AppelEnv.lua", "Forever/TrackNames.lua", "Forever/TrackDetect.lua" }) do
  local chunk = assert(loadfile(f))
  chunk("Nock", {})
end
local TD = Nock.TrackDetect
local env = Nock.AppelEnv
ok(TD ~= nil, "TrackDetect published")
local answers = {}
TD.onAnswer = function(id) answers[#answers + 1] = id end
local function last() return answers[#answers] end

-- The lists.
ok(TD.ForName("Doomguard") == 19878, "name list: Doomguard -> Track Demons")
ok(TD.ForName("Molten Giant") == 19882, "name list: Molten Giant -> Track Giants")
ok(TD.ForName("Kobold") == nil, "name list: unlisted -> nil")
ok(TD.ForModel(123870) == 19878, "model list: felguard -> Demons")
ok(TD.ForModel(124952) == 19882, "model list: mountain giant -> Giants")

-- Items: only a Humanoid-only item answers.
itemAnswers = { [10726] = true }
ok(select(1, TD.ByItem()) == 19883, "item check: Humanoid-only item answers -> Track Humanoids")
itemAnswers = {}
local byItem, silent = TD.ByItem()
ok(byItem == nil and silent == true, "item check: no item answers -> nil, all silent")

-- Beast: Beast Lore known and its range check answers.
known[1462] = true
spellAnswers = { [1462] = true }
ok(TD.IsBeast() == true, "beast: Beast Lore's range check answers")
spellAnswers = {}
ok(TD.IsBeast() == false, "beast: no answer -> not a beast")
known = {}

-- A plain type wins (open world): Beast.
target = { exists = true, kind = "Beast", kindId = 1, name = "Wolf" }
TD.OnTarget()
ok(last() == 1494, "plain type Beast -> 1494 handed to Tracking")

-- Hidden type, item answers silently inside.
target = { exists = true, kind = SECRET, kindId = SECRET, name = SECRET }
itemAnswers = { [275347] = true }
TD.OnTarget()
ok(last() == 19884, "hidden type, Undead-only item -> 19884")
itemAnswers = {}

-- Hidden and silent, auto off, no press: nothing goes to chat (Review Focus 2).
TD.hover.dead = true
sends, emotes = 0, 0
TD.OnTarget()
runTimers(now + 3)
ok(sends == 0 and emotes == 0, "no auto, no press: no whisper and no /point")

-- Auto on: it asks (so the gate above is not vacuous).
Nock.db.profile.trackingAutoSwitch = true
now = now + 10
TD.OnTarget()
runTimers(now + 0.01)
ok(sends + emotes >= 1, "auto on, hidden silent target: asks the game")

-- Auto on but no Improved Tracking: no ask (nothing would switch).
Nock.state.tracking.rank = 0
sends, emotes = 0, 0
now = now + 10
TD.OnTarget()
runTimers(now + 3)
ok(sends == 0 and emotes == 0, "auto on without Improved Tracking: no ask")
Nock.state.tracking.rank = 1

-- Ask by chat off: silent answers only.
Nock.db.profile.trackingAskChat = false
sends, emotes = 0, 0
now = now + 10
TD.OnTarget()
runTimers(now + 3)
ok(sends == 0 and emotes == 0, "Ask by chat off: no whisper and no /point")
Nock.db.profile.trackingAskChat = true

-- An encounter: nothing goes to chat, press or not (Review Focus 4).
TD.SetEncounter(true)
sends, emotes = 0, 0
now = now + 10
TD.OnTarget()
TD.Apply()
runTimers(now + 3)
ok(sends == 0 and emotes == 0, "encounter: no whisper and no /point, even on a press")
TD.SetEncounter(false)

-- Someone else's whisper is never hidden (Review Focus 1).
local wf = filters.CHAT_MSG_WHISPER
ok(type(wf) == "function", "whisper filter installed")
now = now + 60
local hidden = wf(nil, "CHAT_MSG_WHISPER", "hi there", "Friend-Realm", nil, nil, nil, nil, nil, nil, 12345, "Player-2")
ok(not hidden, "a friend's whisper long after any ask is shown")

-- The whisper echo answers: a Demon by name.
now = now + 30
sends = 0
TD.OnTarget()
runTimers(now + 0.01)
ok(sends == 1, "auto on: one whisper sent")
env.Fire("CHAT_MSG_WHISPER_INFORM", "Doomguard", "Hunt Er")
ok(last() == 19878, "whisper echo 'Doomguard' -> Track Demons")

-- A press with no target, or a friendly one: no switch (Review Focus 5).
trackList = { { name = "Spell1494", active = true, spellID = 1494 }, { name = "Spell19883", active = false, spellID = 19883 } }
setCalls = {}
target = { exists = false }
TD.OnTarget(); TD.Apply(); runTimers(now + 3)
ok(#setCalls == 0, "press with no target: no SetTracking")
target = { exists = true, kind = "Humanoid", kindId = 7, name = "Guard" }
_G.UnitCanAttack = function() return false end
TD.OnTarget(); TD.Apply(); runTimers(now + 3)
ok(#setCalls == 0, "press on a friendly target: no SetTracking")
_G.UnitCanAttack = function() return true end
TD.OnTarget(); TD.Apply(); runTimers(now + 3)
ok(#setCalls == 1 and setCalls[1] == 2, "press on a hostile humanoid: SetTracking on Track Humanoids' row")

print(string.format("%d passed, %d failed", pass, fail))
if fail > 0 then os.exit(1) end
