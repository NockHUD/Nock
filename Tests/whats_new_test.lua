-- Tests/whats_new_test.lua
-- Modules/WhatsNew.lua: version compare, what to show for this client, and when the popup opens (once,
-- after the loading screen, never in combat, seen written on close).
-- Run from the repo root: luajit Tests/whats_new_test.lua

local pass, fail = 0, 0
local function ok(c, n) if c then pass = pass + 1 else fail = fail + 1; print("FAIL: " .. n) end end

local Nock = { Flavor = { forever = true }, db = { global = {} } }
local modules = {}
function Nock:NewModule(name)
  local m = { name = name, events = {}, timers = {} }
  function m:RegisterEvent(ev) self.events[ev] = true end
  function m:UnregisterEvent(ev) self.events[ev] = nil end
  function m:ScheduleTimer(fn, d) self.timers[#self.timers + 1] = { fn = fn, d = d } end
  modules[name] = m
  return m
end
function Nock:GetModule(n) return modules[n] end
_G.LibStub = function() return { GetAddon = function() return Nock end } end
dofile("Modules/WhatsNew.lua")
local WN = modules.WhatsNew
local C, Pick = Nock.WhatsNewCompare, Nock.WhatsNewPick

-- Compare (Review Focus 1)
ok(C("2.1.10", "2.1.9") == 1 and C("2.1.9", "2.1.10") == -1, "numeric per part: 2.1.10 > 2.1.9")
ok(C("2.2", "2.2.0") == 0 and C("2.2.0", "2.2") == 0, "a missing part is 0")
ok(C("3.0.0", "2.9.9") == 1 and C("2.1.8", "2.1.8") == 0, "major wins; equal is 0")

local data = { versions = {
  { version = "2.2.0", entries = { { client = "forever", title = "F", short = "f", full = "ff" }, { client = "both", title = "B", short = "b", full = "bb" } } },
  { version = "2.1.9", entries = { { client = "tbc", title = "T", short = "t", full = "tt" } } },
  { version = "2.1.8", entries = { { client = "forever", title = "F8", short = "f8", full = "f8f" } } },
  { version = "2.1.7", entries = { { client = "both", title = "B7", short = "b7", full = "b7b" } } },
} }
local l = Pick(data, "forever", "2.1.7", "2.2.0")
ok(#l == 2 and l[1].version == "2.2.0" and l[2].version == "2.1.8", "newer than seen, newest first; a version with nothing for this client is dropped")
ok(#l[1].entries == 2, "forever sees forever + both entries")
local t = Pick(data, "tbc", "2.1.7", "2.2.0")
ok(#t == 2 and t[1].version == "2.2.0" and #t[1].entries == 1 and t[1].entries[1].title == "B" and t[2].version == "2.1.9", "tbc sees tbc + both")
ok(#Pick(data, "forever", "2.1.7", "2.1.8") == 1, "nothing newer than the running version")
local only = Pick(data, "forever", nil, "2.2.0")
ok(#only == 1 and only[1].version == "2.2.0", "no seen version: the running version only")

-- The flow
local running, combat, shown = "2.2.0", false, {}
WN.Reads = { running = function() return running end, inCombat = function() return combat end, data = function() return data end }
Nock.UI = { WhatsNew = { Show = function(_, list, from) shown[#shown + 1] = { list = list, from = from } end } }
local g = Nock.db.global

-- new install: silent (Review Focus 4)
g.onboarding = false; g.whatsNew = false
WN:Check()
ok(#shown == 0 and type(g.whatsNew) == "table" and g.whatsNew.seenVersion == "2.2.0", "new install: nothing opens, seen recorded")
-- existing player, first release with the popup: running version only
g.onboarding = { seenVersion = "2.0.0" }; g.whatsNew = false
WN:Check()
ok(#shown == 1 and #shown[1].list == 1 and shown[1].list[1].version == "2.2.0", "existing player without a record: the running version only")
ok(g.whatsNew.seenVersion == nil, "not seen until closed")
WN:Closed()
ok(g.whatsNew.seenVersion == "2.2.0", "closed: seen written")
shown = {}
WN:Check()
ok(#shown == 0, "after closing: nothing on the next login")

-- missed versions
g.whatsNew = { seenVersion = "2.1.7", enabled = true }
WN:Check()
ok(#shown == 1 and #shown[1].list == 2 and shown[1].from == "2.1.7", "missed versions newest first, with the version you were on")
shown = {}
-- not closed (reload): shows again
WN:Check()
ok(#shown == 1, "not closed yet: shows again on the next login")
WN:Closed(); shown = {}

-- nothing for this client: no popup, seen advances (Review Focus 3)
g.whatsNew = { seenVersion = "2.1.8", enabled = true }; running = "2.1.9"
WN:Check()
ok(#shown == 0 and g.whatsNew.seenVersion == "2.1.9", "a release with nothing for this client: no popup, seen advances")
running = "2.2.0"

-- turned off
g.whatsNew = { seenVersion = "2.1.7", enabled = false }
WN:Check()
ok(#shown == 0 and g.whatsNew.seenVersion == "2.2.0", "turned off: nothing opens, seen advances")

-- combat (Review Focus 5)
g.whatsNew = { seenVersion = "2.1.7", enabled = true }; combat = true
WN:Check()
ok(#shown == 0 and WN.events.PLAYER_REGEN_ENABLED, "in combat: waits for the end of combat")
combat = false
WN:PLAYER_REGEN_ENABLED()
ok(#shown == 1 and not WN.events.PLAYER_REGEN_ENABLED, "combat over: opens once")
WN:Closed(); shown = {}

-- the delay after the loading screen, once a session
WN.timers = {}
WN:PLAYER_ENTERING_WORLD(); WN:PLAYER_ENTERING_WORLD()
ok(#WN.timers == 1 and WN.timers[1].fn == "Check" and WN.timers[1].d == WN.DELAY, "one delayed check per session")

-- /nock news: the latest versions for this client
WN:Command()
ok(#shown == 1 and shown[1].list[1].version == "2.2.0" and shown[1].from == nil and #shown[1].list <= 3, "/nock news: newest versions, no 'you were on'")

-- The central tick follows a scroll-bar drag (no OnUpdate on the window).
local follows = 0
Nock.UI.WhatsNew.scroll = { dragging = true, FollowDrag = function() follows = follows + 1 end }
WN:Refresh({})
ok(follows == 1, "Refresh follows the scroll bar while it is dragged")
Nock.UI.WhatsNew.scroll.dragging = false
WN:Refresh({})
ok(follows == 1, "Refresh does nothing when the bar is not dragged")
Nock.UI.WhatsNew.scroll = nil
WN:Refresh({})
ok(true, "Refresh before the window is built does not error")

print(("%d passed, %d failed"):format(pass, fail))
os.exit(fail == 0 and 0 or 1)
