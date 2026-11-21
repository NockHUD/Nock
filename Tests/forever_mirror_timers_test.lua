-- Tests/forever_mirror_timers_test.lua
-- Forever/MirrorTimers.lua: the breath / fatigue / Feign Death timers
-- (MIRROR_TIMER_*) published as a cast-bar record, and the cast bar's source
-- pick (a real cast wins, the timer only behind the toggle).
-- Run from the repo root: luajit Tests/forever_mirror_timers_test.lua
local pass, fail = 0, 0
local function ok(c, n) if c then pass = pass + 1 else fail = fail + 1; print("FAIL: " .. n) end end

local now = 100
_G.GetTime = function() return now end
local progress = {}                  -- [timer] = value in ms
local info = {}                      -- [index] = { timer, value, max, scale, paused, label }
_G.GetMirrorTimerProgress = function(t) return progress[t] or 0 end
_G.GetMirrorTimerInfo = function(i) local r = info[i]; if not r then return "UNKNOWN", 0, 0, 0, 0, "" end; return unpack(r) end
_G.MIRRORTIMER_NUMTIMERS = 3

local Nock = { Flavor = { forever = true, Plain = function(v) return v end }, db = { profile = {} },
               state = { player = {} }, UI = {} }
local hidden
function Nock.UI.SetBlizzardMirrorTimersHidden(h) hidden = h; return true end
local module
function Nock:NewModule(name)
  module = { name = name, events = {}, msgs = {} }
  function module:RegisterEvent(ev, h) self.events[ev] = h or ev end
  function module:RegisterMessage(m, h) self.msgs[m] = h or m end
  return module
end
_G.LibStub = function() return { GetAddon = function() return Nock end } end
dofile("Forever/MirrorTimers.lua")
local MT = Nock.MirrorTimers
ok(MT and module.name == "MirrorTimers", "module MirrorTimers registered as Nock.MirrorTimers")
local function fire(ev, ...) local h = module.events[ev]; module[type(h) == "string" and h or ev](module, ev, ...) end

-- Record: the fill is value / max; the time is what is left at the rate.
do
  local r = {}
  MT.Record(r, "BREATH", 30000, 60000, -1, 100)
  ok(r.isChannel == true and r.endTime == 130 and r.startTime == 70, "draining breath: 30 s left of 60")
  ok(r.mirror == "BREATH" and type(r.color) == "table" and r.name == "Breath", "breath: its kind, colour and name")
  MT.Record(r, "EXHAUSTION", 10000, 60000, -1, 100)
  ok(r.name == "Fatigue", "exhaustion reads as Fatigue")
  MT.Record(r, "BREATH", 30000, 60000, 0, 100)
  ok(r.endTime == 130 and r.startTime == 70, "paused (scale 0): frozen at the same fill")
  MT.Record(r, "BREATH", 30000, 60000, 10, 100)
  ok(math.abs(r.endTime - 103) < 1e-9 and math.abs((r.endTime - r.startTime) - 6) < 1e-9, "refilling breath: the fill follows value / max at its rate")
  ok(r.isChannel == false, "refilling breath fills UP (a cast), not a drain")
  ok(math.abs((100 - r.startTime) / (r.endTime - r.startTime) - 0.5) < 1e-9, "refill: the fill is value / max now")
  ok(not MT.Drifted(r, 31000, 10, 100.1), "refill on schedule: no re-anchor")
  ok(MT.Drifted(r, 31000, -1, 100.1), "refill turning back into a drain re-anchors")
end

-- Source: a real cast always wins; the timer only with the toggle on.
do
  local cast, mirror = { name = "Steady Shot" }, { name = "Breath" }
  ok(MT.Source({}, cast, mirror) == cast, "a cast wins")
  ok(MT.Source({}, nil, mirror) == nil, "toggle off: no timer on the bar")
  ok(MT.Source({ reactCastMirrorTimers = true }, nil, mirror) == mirror, "toggle on, no cast: the timer")
  ok(MT.Source({ reactCastMirrorTimers = true }, cast, mirror) == cast, "toggle on, casting: the cast")
end

-- Events: START publishes, the tick follows the client's progress, STOP clears.
do
  local p = Nock.db.profile
  module:OnEnable()
  ok(Nock.state.player.mirrorTimer == nil and hidden == false, "nothing running; Blizzard's bars kept (toggle off)")
  progress.BREATH = 60000
  fire("MIRROR_TIMER_START", "BREATH", 60000, 60000, -1, 0, "Breath")
  local r = Nock.state.player.mirrorTimer
  ok(r and r.mirror == "BREATH" and r.endTime == 160, "START publishes the timer (producer: toggle off too)")
  now = 110; progress.BREATH = 50000
  module:Refresh(Nock.state)
  ok(r.endTime == 160 and Nock.state.player.mirrorTimer == r, "the tick follows the client's value")
  -- jitter: a value a few ms off the prediction keeps the anchor (no stutter)
  now = 110.1; progress.BREATH = 49870
  module:Refresh(Nock.state)
  ok(r.endTime == 160, "a value 30 ms off the prediction keeps the anchor")
  now = 110.2; progress.BREATH = 49840
  module:Refresh(Nock.state)
  ok(r.endTime == 160, "jitter the other way keeps it too")
  -- a refill (surfacing) strays far: re-anchored at once
  now = 111; progress.BREATH = 55000
  module:Refresh(Nock.state)
  ok(math.abs(r.endTime - 166) < 1e-9, "a big jump re-anchors to the client's value")
  -- surfacing: the client restarts the timer counting up; the bar fills smoothly
  fire("MIRROR_TIMER_START", "BREATH", 55000, 60000, 10, 0, "Breath")
  r = Nock.state.player.mirrorTimer
  ok(r.isChannel == false, "surfacing START: the bar fills up")
  local anchor = r.startTime
  now = 111.1; progress.BREATH = 55990
  module:Refresh(Nock.state)
  ok(r.startTime == anchor, "refill on schedule keeps the anchor (no sawtooth)")
  -- under again: draining from where the refill left it
  fire("MIRROR_TIMER_START", "BREATH", 55000, 60000, -1, 0, "Breath")
  now = 111; r = Nock.state.player.mirrorTimer
  r.endTime, r.startTime = 166, 106
  -- PAUSE re-anchors on the next read even inside the tolerance
  fire("MIRROR_TIMER_PAUSE", "BREATH", 1)
  now = 111.1; progress.BREATH = 55000
  module:Refresh(Nock.state)
  ok(math.abs(r.endTime - 166.1) < 1e-9, "paused: the anchor follows now (frozen fill)")
  fire("MIRROR_TIMER_PAUSE", "BREATH", 0)
  now = 111.2; progress.BREATH = 54900
  module:Refresh(Nock.state)
  ok(math.abs(r.endTime - 166.1) < 1e-9, "unpaused: re-anchored once, draining again")
  -- a second timer: the one running out first is shown
  progress.EXHAUSTION = 20000
  fire("MIRROR_TIMER_START", "EXHAUSTION", 20000, 60000, -1, 0, "Fatigue")
  module:Refresh(Nock.state)
  ok(Nock.state.player.mirrorTimer.mirror == "EXHAUSTION", "two timers: the one closer to empty")
  fire("MIRROR_TIMER_STOP", "EXHAUSTION")
  module:Refresh(Nock.state)
  ok(Nock.state.player.mirrorTimer.mirror == "BREATH", "its STOP falls back to breath")
  fire("MIRROR_TIMER_STOP", "BREATH")
  module:Refresh(Nock.state)
  ok(Nock.state.player.mirrorTimer == nil, "all stopped: nothing published")
  -- the toggle hides Blizzard's bars
  p.reactCastMirrorTimers = true
  module:ApplyBlizzard()
  ok(hidden == true, "toggle on: Blizzard's timer bars hidden")
  p.reactShowCastBar = false
  module:ApplyBlizzard()
  ok(hidden == false, "Nock's cast bar off: Blizzard's bars stay")
  p.reactShowCastBar, p.reactCastMirrorTimers = nil, nil
  -- a timer already running at login (a /reload under water)
  info[1] = { "BREATH", 40000, 60000, -1, 0, "Breath" }
  progress.BREATH = 40000
  module:OnEnable()
  ok(Nock.state.player.mirrorTimer and Nock.state.player.mirrorTimer.mirror == "BREATH", "a timer already running is picked up at enable")
end

print(("forever_mirror_timers: %d passed, %d failed"):format(pass, fail))
if fail > 0 then os.exit(1) end
