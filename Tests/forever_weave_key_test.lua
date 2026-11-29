-- Tests/forever_weave_key_test.lua
-- Forever/WeaveKey.lua: stock bodies, pad-button detection, the stuck-toggle decision, the report, and the module's out-of-combat apply.
-- Run from the repo root: luajit Tests/forever_weave_key_test.lua

local pass, fail = 0, 0
local function ok(c, n) if c then pass = pass + 1 else fail = fail + 1; print("FAIL: " .. n) end end

local now = 100
_G.GetTime = function() return now end
local Nock = {
  Flavor = { forever = true, Plain = function(v) return v end },
  db = { profile = {} },
  state = { weave = { keyHeld = false, keyHeldSince = 0 }, target = { rangeState = "SWEET" }, melee = { swingStart = 0, swingRemaining = 0 } },
  Spells = { RAPTOR_STRIKE = 2973 },
}
local module
function Nock:NewModule(name) module = { name = name, events = {}, messages = {} }
  function module:RegisterEvent(ev, h) self.events[ev] = h or ev end
  function module:RegisterMessage(m, h) self.messages[m] = h or m end
  return module end
function Nock:GetModule() return nil end
local printed = {}
function Nock:Print(s) printed[#printed + 1] = s end
_G.LibStub = function() return { GetAddon = function() return Nock end } end
dofile("Forever/WeaveKey.lua")
local K = Nock.WeaveKey
ok(K == module and K.refreshInterval == 0.25, "module WeaveKey, watchdog lane 0.25 s")

-- Bodies: nil = stock, "" = empty, anything else verbatim.
local d, u = K.Bodies({})
ok(d == K.STOCK_DOWN and u == K.STOCK_UP, "unset bodies are the stock ones")
ok(K.STOCK_DOWN == "/click MovePadForward", "stock press = the pad line alone")
ok(K.STOCK_UP == "/click MovePadForward\n/stopcasting\n/cast Raptor Strike\n/startattack\n/cast !Auto Shot\n/run NockCamFlip()\n/run NockCamFace()", "stock release = pad, stopcasting, Raptor, startattack, !Auto Shot, flip, face back")
d, u = K.Bodies({ weaveKeyMacroDown = "", weaveKeyMacroUp = "/cast !Auto Shot\n/startattack" })
ok(d == "" and u == "/cast !Auto Shot\n/startattack", "empty and hand-written bodies come back verbatim")
ok(K.IsStock(K.STOCK_UP .. "\r\n", K.STOCK_UP) and K.IsStock("  " .. K.STOCK_DOWN .. "  \n\n", K.STOCK_DOWN), "IsStock ignores CRLF, trailing blanks and trailing lines")
ok(not K.IsStock("/cast !Auto Shot\n/startattack", K.STOCK_UP), "a body with startattack after !Auto Shot is not stock")
ok(K.Enabled({ weaveKeyEnabled = true }) and not K.Enabled({}) and not K.Enabled(nil), "Enabled reads the mode switch, off by default")

-- Two-key style: the style switch, the four stock bodies, the edge rule.
ok(K.Style({}) == "one" and K.Style(nil) == "one" and K.Style({ weaveKeyStyle = "two" }) == "two", "style: one unless set to two")
ok(K.Style({ weaveKeyStyle = "three" }) == "one", "an unknown style value reads as one key")
local s2 = K.Stock2()
ok(s2.indown == "/cast Raptor Strike" and s2.inup == "", "stock in: Raptor on the press, nothing on the release")
ok(s2.outdown == "/cast Strider Kick\n/run NockCamFlip(true)" and s2.outup == "/cast !Auto Shot\n/run NockCamFace()", "stock out: kick + turn, then shot + face back")
for _, slot in ipairs(K.SLOTS2) do ok(not s2[slot]:find("MovePad", 1, true), "stock " .. slot .. " carries no pad line") end
local b2 = K.Bodies2({ weaveKey2InUp = "/cast Immolation Trap", weaveKey2OutDown = "" })
ok(b2.indown == s2.indown and b2.inup == "/cast Immolation Trap" and b2.outdown == "" and b2.outup == s2.outup, "bodies2: nil = stock, text verbatim, empty stays empty")
local PAD = K.PAD_LINE
local function run(seq, bodies)
  local est, out = {}, {}
  for i, e in ipairs(seq) do out[i] = K.Edge2(est, e[1], e[2], bodies or s2, PAD) end
  return out, est
end
local o = run({ { "in", true }, { "in", false }, { "out", true }, { "out", false } })
ok(o[1] == PAD .. "\n" .. s2.indown and o[2] == PAD .. "\n" and o[3] == PAD .. "\n" .. s2.outdown and o[4] == PAD .. "\n" .. s2.outup, "in then out: start, stop, start, stop")
local est
o, est = run({ { "in", true }, { "out", true }, { "in", false }, { "out", false } })
ok(o[1]:find(PAD, 1, true) and o[2] == s2.outdown and o[3] == "" and o[4] == PAD .. "\n" .. s2.outup and est.running == false, "overlapping holds: one start, one stop on the last release")
o = run({ { "out", true }, { "out", false } })
ok(o[1]:find(PAD, 1, true) and o[2]:find(PAD, 1, true), "the out key alone starts and stops")
o = run({ { "LeftButton", true }, { "LeftButton", false } })
ok(o[1] == PAD .. "\n" .. s2.indown and o[2] == PAD .. "\n", "any click name but out is the in key (the game's own binding)")
local empty = { indown = "", inup = "", outdown = "", outup = "" }
o = run({ { "in", true }, { "in", false } }, empty)
ok(o[1] == PAD .. "\n" and o[2] == PAD .. "\n", "four empty bodies: the key still runs and stops")
-- The movement pad switch and the quick fills.
ok(K.Pad2({}) and K.Pad2(nil) and K.Pad2({ weaveKey2Pad = true }) and not K.Pad2({ weaveKey2Pad = false }), "pad2: on unless switched off")
local e0 = {}
ok(K.Edge2(e0, "in", true, s2, "") == s2.indown and K.Edge2(e0, "in", false, s2, "") == "" and e0.running == false, "no pad line: the bodies alone, the run flag still tracked")
local fl = K.Fill2("trap")
ok(fl.inup == "/cast Immolation Trap" and fl.indown == nil and fl.outdown == nil and fl.outup == nil, "fill trap: only the in release is written")
fl = K.Fill2("empty")
ok(fl.indown == "" and fl.inup == "" and fl.outdown == "" and fl.outup == "", "fill empty: four blank bodies")
ok(next(K.Fill2("stock")) == nil and next(K.Fill2("nonsense")) == nil, "fill stock (and anything unknown): all unset")
-- A lost release (in stuck held, still running): a tap of the stuck key heals.
est = { ["in"] = true, running = true }
ok(K.Edge2(est, "in", true, s2, PAD) == s2.indown, "stuck key pressed again: no second start")
ok(K.Edge2(est, "in", false, s2, PAD) == PAD .. "\n" and est.running == false, "its release stops the run")

-- Pad buttons named in a body.
local names = K.PadButtons("/click MovePadForward\n/cast x\n/click MovePadBackward\n/click MovePadForward")
ok(#names == 2 and names[1] == "MovePadForward" and names[2] == "MovePadBackward", "pad buttons in order, deduplicated")
ok(#K.PadButtons("") == 0 and #K.PadButtons("/cast Raptor Strike") == 0, "no pad line: nothing to watch")

-- Stuck: a pad toggle checked with no key held for STUCK_AFTER, told once.
local st = {}
ok(not K.Stuck(st, true, true, 100, 100.5), "checked while held: fine")
ok(not K.Stuck(st, true, false, nil, 101), "just released and still checked: not yet")
ok(not K.Stuck(st, true, false, nil, 101.9), "under a second: not yet")
ok(K.Stuck(st, true, false, nil, 102.1), "a second later: stuck")
ok(not K.Stuck(st, true, false, nil, 103), "told once")
ok(not K.Stuck(st, false, false, nil, 104), "unchecked: clear")
ok(not K.Stuck(st, true, false, nil, 106), "a new incident arms again")
ok(K.Stuck(st, true, false, nil, 107.1), "and tells again a second later")
local st2 = {}
ok(not K.Stuck(st2, true, true, 100, 105), "a hold 5 s old still counts as held")
K.Stuck(st2, true, true, 100, 111)
ok(K.Stuck(st2, true, true, 100, 112.1), "a hold older than HOLD_STALE counts as released: stuck")
ok(not K.Stuck({}, false, false, nil, 200), "nothing checked, nothing held: silent (no pad line case)")

-- Report text.
local text = K.Report({
  enabled = true, key = "SHIFT-F", down = K.STOCK_DOWN, up = K.STOCK_UP, built = true, bound = true, padLoaded = true,
  flipOn = true, pad = { { name = "MovePadForward", checked = false } },
  edges = { { t = 10, down = true, zone = "SWEET", mrem = 0.2, combat = true }, { t = 11.5, down = false, zone = "MELEE", mrem = 0, combat = true } },
  casts = { { t = 11.6, ev = "SUCCEEDED", name = "Raptor Strike" } },
})
ok(text:find("key: SHIFT-F", 1, true) and text:find("mode: on", 1, true), "report header")
ok(text:find("release:\n/click MovePadForward | /stopcasting", 1, true), "bodies shown as lines")
ok(text:find("11.500  release  zone MELEE  meleeIn 0.00  combat true", 1, true), "edge rows")
ok(text:find("11.600  cast SUCCEEDED  Raptor Strike", 1, true), "cast rows merged by time")
ok(text:find("MovePadForward checked false", 1, true), "pad state")

-- Runtime: apply out of combat builds the button, writes the bodies and binds;
-- in combat it defers and touches nothing; the regen event applies once.
local attrs, binds, cleared, frames = {}, {}, 0, {}
local combat = false
_G.InCombatLockdown = function() return combat end
_G.UIParent = {}
_G.CreateFrame = function(kind, name)
  local f = { name = name, scripts = {}, hooks = {} }
  function f:SetAttribute(k, v) attrs[k] = v end
  function f:GetAttribute(k) return attrs[k] end
  function f:RegisterForClicks(...) f.clicks = { ... } end
  function f:HookScript(ev, fn) f.hooks[ev] = fn end
  frames[name] = f
  return f
end
_G.SecureHandlerWrapScript = function(b, ev, h, body) b.wrapped = ev end
_G.ClearOverrideBindings = function() cleared = cleared + 1 end
_G.SetOverrideBindingClick = function(owner, prio, key, button, click) binds[#binds + 1] = key .. ">" .. button .. (click and (":" .. click) or "") end
_G.MovePad_LoadUI = function() _G.MovePadForward = { GetChecked = function() return false end } end
local p = Nock.db.profile
p.weaveKeyEnabled, p.weaveKey = true, "SHIFT-F"
K:OnEnable()
ok(K.messages.NOCK_WEAVEKEY_CHANGED == "Apply" and K.events.PLAYER_REGEN_ENABLED, "listens for changes and the regen edge")
ok(frames.NockWeaveKey and frames.NockWeaveKey.wrapped == "OnClick" and frames.NockWeaveKey.clicks[2] == "AnyUp", "button built, wrapped, both edges")
ok(attrs.type == "macro" and attrs.macrotextDown == K.STOCK_DOWN and attrs.macrotextUp == K.STOCK_UP, "stock bodies on the button")
ok(binds[#binds] == "SHIFT-F>NockWeaveKey", "bound to the key")
-- In combat: nothing moves.
combat = true
p.weaveKey = "SHIFT-G"
local n = #binds
K:Apply()
ok(#binds == n and K._pending == true, "combat: deferred")
combat = false
K:PLAYER_REGEN_ENABLED()
ok(binds[#binds] == "SHIFT-G>NockWeaveKey" and K._pending == nil, "regen: applied once")
-- Mode off: the binding goes, the button stays.
p.weaveKeyEnabled = false
local c = cleared
K:Apply()
ok(cleared == c + 1 and #binds == n + 1, "off: cleared, not rebound")
p.weaveKeyEnabled = true; K:Apply()

-- Edges: recorded, published, no attribute touched even in combat.
combat = true
local before = attrs.macrotextUp
K:OnEdge(true); now = 100.4
ok(Nock.state.weave.keyHeld == true and Nock.state.weave.keyHeldSince == 100, "press publishes keyHeld")
K:OnEdge(false)
ok(Nock.state.weave.keyHeld == false and #K._edges == 2 and K._edges[2].t == 100.4 and K._edges[2].zone == "SWEET", "release recorded with the zone")
ok(attrs.macrotextUp == before, "an edge never writes an attribute")
combat = false

-- Watchdog through Refresh: the pad checked with no key held for a second.
local checked = false
_G.MovePadForward.GetChecked = function() return checked end
now = 110; K:Refresh(Nock.state)
checked = true; now = 110.5; K:Refresh(Nock.state)
ok(#printed == 0, "half a second: quiet")
now = 111.6; K:Refresh(Nock.state)
ok(#printed == 1 and printed[1]:find("stuck", 1, true) and printed[1]:find("/click MovePadForward", 1, true), "a second later: the one-line fix names the command that re-syncs")
now = 112; K:Refresh(Nock.state)
ok(#printed == 1, "told once")
p.weaveKeyEnabled = false; checked = true; now = 120; K:Refresh(Nock.state)
ok(#printed == 1, "mode off: the watchdog is off")

-- Review fixes (2026-09-29): a profile switch reaches the key; the bodies
-- follow the mode, not the key (the game's own Key Bindings entry); a lost
-- release edge (death, loading screen) drops the hold at once.
ok(K.messages.NOCK_WEAVEBIND_CHANGED == "Apply", "the profile-switch message (sent by the core) re-applies the key")
ok(K.events.PLAYER_DEAD == "OnHoldLost" and K.events.PLAYER_ENTERING_WORLD == "OnHoldLost", "death and loading screens drop the hold")
p.weaveKeyEnabled, p.weaveKey = true, nil
local nb = #binds
K:Apply()
ok(attrs.macrotextDown == K.STOCK_DOWN and attrs.macrotextUp == K.STOCK_UP and #binds == nb, "mode on without Nock's key: bodies on the button (for a game binding), no override")
p.weaveKeyEnabled = false
K:Apply()
ok(attrs.macrotextDown == "" and attrs.macrotextUp == "", "mode off: both bodies cleared, a game binding runs nothing")
p.weaveKeyEnabled, p.weaveKey = true, "SHIFT-F"
K:Apply()
K:OnEdge(true)
ok(Nock.state.weave.keyHeld == true, "held")
K:OnHoldLost("PLAYER_DEAD")
ok(Nock.state.weave.keyHeld == false, "death: the hold is dropped so the watchdog can speak within a second")

-- Two-key style at runtime.
ok(K.WRAP_ONCLICK:find('self:GetAttribute("held-in") or self:GetAttribute("held-out")', 1, true)
  and K.WRAP_ONCLICK:find("if want ~= running then", 1, true)
  and K.WRAP_ONCLICK:find('(button == "out") and "out" or "in"', 1, true), "the snippet carries the Edge2 rule")
p.weaveKeyEnabled, p.weaveKeyStyle, p.weaveKey, p.weaveKeyOut = true, "two", "E", "SHIFT-E"
checked = false
K:Apply()
local r2 = K.Stock2()
ok(attrs.style == "two" and attrs.padline == K.PAD_LINE, "two: style and pad line on the button")
ok(attrs["body-indown"] == r2.indown and attrs["body-inup"] == "" and attrs["body-outdown"] == r2.outdown and attrs["body-outup"] == r2.outup, "two: four stock bodies on the button")
ok(binds[#binds - 1] == "E>NockWeaveKey:in" and binds[#binds] == "SHIFT-E>NockWeaveKey:out", "two: both keys bound with their click names")
ok(attrs["held-in"] == false and attrs["held-out"] == false and attrs.running == false, "two: flags zeroed")
checked = true; K:Apply()
ok(attrs.running == true, "apply with the pad already on: the run flag follows the pad")
checked = false; K:Apply()
p.weaveKeyOut = nil
local nb2 = #binds
K:Apply()
ok(#binds == nb2 + 1 and binds[#binds] == "E>NockWeaveKey:in", "two without an out key: the in key alone")
p.weaveKeyOut = "SHIFT-E"; K:Apply()
K:OnEdge(true, "in"); K:OnEdge(true, "out"); K:OnEdge(false, "in")
ok(Nock.state.weave.keyHeld == true, "two: held while either key is down")
K:OnEdge(false, "out")
ok(Nock.state.weave.keyHeld == false and K._edges[#K._edges].key == "OUT", "two: released with the last key; the edge names its key")
now = 150; K:OnEdge(true, "in"); now = 150.6; K:OnEdge(true, "out")
ok(Nock.state.weave.keyHeldSince == 150, "two: an out press inside an in hold keeps the hold's first press")
K:OnEdge(false, "in"); K:OnEdge(false, "out")
now = 151; K:OnEdge(true, "out")
ok(Nock.state.weave.keyHeldSince == 151, "two: a fresh hold after both releases restarts the clock")
K:OnEdge(false, "out")
checked = false
attrs.running, attrs["held-in"] = true, true
combat = true; K:OnHoldLost("PLAYER_ENTERING_WORLD")
ok(attrs.running == true, "hold lost in combat: the secure flags wait for regen")
combat = false; K:OnHoldLost("PLAYER_ENTERING_WORLD")
ok(attrs.running == false and attrs["held-in"] == false, "hold lost out of combat: the secure flags re-sync at once")
local told = #printed
K._stuck = {}
checked = true; now = 200; K:Refresh(Nock.state); now = 201.2; K:Refresh(Nock.state)
ok(#printed == told + 1 and printed[#printed]:find("tap both weave keys", 1, true) and not printed[#printed]:find("/click", 1, true), "two: the stuck line says tap, never /click")
checked = false
attrs.running, attrs["held-in"] = true, true
K:PLAYER_REGEN_ENABLED()
ok(attrs.running == false and attrs["held-in"] == false, "regen with no key held: flags re-synced to the pad")
local t2 = K.Report(K:Data())
ok(t2:find("style: two", 1, true) and t2:find("out key: SHIFT-E", 1, true) and t2:find("out press:\n/cast Strider Kick | /run NockCamFlip(true)", 1, true), "two: report header and bodies")
ok(t2:find("OUT release", 1, true) and t2:find("flags: heldIn false  heldOut false  running false", 1, true), "two: report edges name the key; flags row")
p.weaveKeyEnabled = false; K:Apply()
ok(attrs["body-indown"] == "" and attrs["body-outdown"] == "" and attrs.style == "one", "mode off: the two-key bodies are cleared")
p.weaveKeyEnabled, p.weaveKeyStyle = true, "one"; K:Apply()
ok(attrs.style == "one" and attrs.macrotextUp == K.STOCK_UP and attrs["body-indown"] == "" and binds[#binds] == "E>NockWeaveKey", "back to one key: the old bodies, a plain binding")

-- Two keys with the movement pad switched off: no pad line, no watchdog.
ok(K.WRAP_ONCLICK:find('if pad ~= "" then', 1, true), "the snippet skips an empty pad line")
p.weaveKeyStyle, p.weaveKey2Pad = "two", false
K:Apply()
ok(attrs.style == "two" and attrs.padline == "", "pad off: an empty pad line on the button")
local told3 = #printed
K._stuck = {}
checked = true; now = 300; K:Refresh(Nock.state); now = 301.5; K:Refresh(Nock.state)
ok(#printed == told3, "pad off: the watchdog stays quiet (the pad is not ours)")
checked = false
ok(K.Report(K:Data()):find("movement pad: off", 1, true), "report names the pad switch")
p.weaveKey2Pad = nil; K:Apply()
ok(attrs.padline == K.PAD_LINE, "pad back on: the line returns")
p.weaveKeyStyle = "one"; K:Apply()

-- The turn on the press that runs you out (pure): one key = a press in
-- melee with a hit since the previous press; two keys = the out press in
-- melee. Never on a release, never at range.
ok(K.ShouldTurn("one", nil, true, true, 105, 100) == true, "one key: in melee, a hit since the last press: turn")
ok(K.ShouldTurn("one", nil, true, true, 95, 100) == false, "one key: the last hit came before the last press (the run-in): no turn")
ok(K.ShouldTurn("one", nil, true, false, 105, 100) == false, "one key: at range: no turn")
ok(K.ShouldTurn("one", nil, false, true, 105, 100) == false, "a release never turns")
ok(K.ShouldTurn("one", nil, true, true, 0, 100) == false and K.ShouldTurn("one", nil, true, true, nil, nil) == false, "one key: no hit yet: no turn")
ok(K.ShouldTurn("one", nil, true, true, 105, nil) == true, "one key: no earlier press on record, a hit in melee: turn")
ok(K.ShouldTurn("two", "out", true, true, nil, nil) == true, "two keys: the out press in melee turns, hit or not")
ok(K.ShouldTurn("two", "in", true, true, 105, 100) == false, "two keys: the in key never turns")
ok(K.ShouldTurn("two", "out", true, false, 105, 100) == false, "two keys: an out press at range leaves it to the body")

-- At runtime: the press after the hit calls NockCamFlip(true, "key").
do
  local calls = {}
  _G.NockCamFlip = function(now, src) calls[#calls + 1] = tostring(now) .. ":" .. tostring(src) end
  p.weaveKeyEnabled, p.weaveKeyStyle = true, "one"; K:Apply()
  local s = Nock.state
  s.target.inMelee = false; s.melee.swingStart = 0
  now = 700; K:OnEdge(true); now = 700.8; K:OnEdge(false)
  ok(#calls == 0, "run-in press at range: no turn")
  s.target.inMelee = true; s.melee.swingStart = 701.0
  now = 701.6; K:OnEdge(true)
  ok(#calls == 1 and calls[1] == "true:key", "the press after the arrival hit turns at once")
  K:OnEdge(false)
  p.weaveKeyStyle = "two"; K:Apply()
  now = 710; K:OnEdge(true, "in")
  ok(#calls == 1, "two keys: the in press does not turn")
  K:OnEdge(false, "in"); now = 710.5; K:OnEdge(true, "out")
  ok(#calls == 2 and calls[2] == "true:key", "two keys: the out press in melee turns")
  K:OnEdge(false, "out")
  p.weaveKeyStyle = "one"; K:Apply()
  s.target.inMelee = nil; s.melee.swingStart = 0
  _G.NockCamFlip = nil
end

print(("forever_weave_key: %d passed, %d failed"):format(pass, fail))
os.exit(fail == 0 and 0 or 1)
