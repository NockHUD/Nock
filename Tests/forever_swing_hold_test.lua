-- Tests/forever_swing_hold_test.lua
-- The held Auto Shot (Nock.AutoShotHoldStep) and its Forever feeds in
-- Forever/SwingTimer.lua: presses, server retries, jumps, Feign Death get-up,
-- parry haste, Quick Shots and weapon swaps.
-- Run from the repo root: luajit Tests/forever_swing_hold_test.lua

local pass, fail = 0, 0
local function ok(cond, name)
  if cond then pass = pass + 1 else fail = fail + 1; print("FAIL: " .. name) end
end
local function near(a, b, eps) return a and b and math.abs(a - b) <= (eps or 1e-6) end

local now = 100
_G.GetTime = function() return now end
_G.GetRangedHaste = function() return 0 end
_G.Enum = { PlayerSwingType = { MainHand = 0, OffHand = 1, Ranged = 2 } }
local falling = true
_G.IsFalling = function() return falling end
local speeds = { [16] = "2.60", [17] = "1.80", [18] = "3.00" }
_G.C_TooltipInfo = { GetInventoryItem = function(_, slot)
  return { lines = { { leftText = "Bow" }, { leftText = "100 - 150 Damage", rightText = "Speed " .. speeds[slot] } } }
end }

local Nock = { Flavor = { forever = true, Plain = function(v) return v end }, Constants = { SpellID = {} } }
local module
function Nock:NewModule(name) module = { name = name, events = {} }
  function module:RegisterEvent(ev, handler) self.events[ev] = handler or ev end
  function module:UnregisterEvent(ev) self.events[ev] = nil end
  return module end
function Nock:GetModule() return module end
_G.LibStub = function() return { GetAddon = function() return Nock end } end

dofile("Core/State.lua")
dofile("Forever/Spells.lua")
dofile("Forever/SwingTimer.lua")

-- ---------------------------------------------------------------------------
-- 1. The pure step. S = 10, D = 2, W = 0.5: the line at 11.5 (p 0.75).
-- ---------------------------------------------------------------------------
do
  local H = Nock.AutoShotHoldStep
  local h = {}
  local rem, held, eta = H(h, 10, 2, 0.5, 11.0, true, nil, 0.05)
  ok(near(rem, 1.0) and not held and near(eta, 12), "before the line: plain remaining, shot at the due mark")
  rem, held, eta = H(h, 10, 2, 0.5, 11.8, true, nil, 0.05)
  ok(near(rem, 0.2) and not held and near(eta, 12), "ready at the line: the wind-up runs to the due mark")

  h = {}
  H(h, 10, 2, 0.5, 11.0, false)
  rem, held, eta = H(h, 10, 2, 0.5, 11.6, false)
  ok(near(rem, 0.5) and held and eta == nil, "not ready at the line: held at the line, no shot expected")
  rem, held = H(h, 10, 2, 0.5, 12.4, false)
  ok(near(rem, 0.5) and held, "past the due mark, still not ready: still at the line")
  rem, held, eta = H(h, 10, 2, 0.5, 12.5, true)
  ok(near(rem, 0.5) and not held and near(eta, 13.0), "ready: released, the shot one wind-up later")
  rem = H(h, 10, 2, 0.5, 12.75, true)
  ok(near(rem, 0.25), "the released fill runs over one wind-up")
  -- A move inside that wind-up: frozen where it is, never a step back.
  rem, held = H(h, 10, 2, 0.5, 12.8, false)
  ok(near(rem, 0.25) and held, "a move in the wind-up freezes the fill where it stands")
  rem, held, eta = H(h, 10, 2, 0.5, 13.0, true)
  ok(near(rem, 0.25) and not held and near(eta, 13.5), "ready again: a full wind-up from there")
  rem = H(h, 10, 2, 0.5, 13.5, true)
  ok(near(rem, 0), "...ending full")
  -- The shot: a new swing resets the step.
  rem, held = H(h, 13.6, 2, 0.5, 13.6, false)
  ok(near(rem, 2) and not held, "a new swing starts from scratch")

  -- A press that goes through releases a hold at once (TickHold counts it as
  -- ready for one wind-up, ahead of a range edge the client has not sent).
  h = {}
  H(h, 10, 2, 0.5, 11.6, false)
  rem, held, eta = H(h, 10, 2, 0.5, 12.2, true, 12.15, 0.05)
  ok(not held and near(eta, 12.7), "a press that went through releases the hold")
  -- A press before the line changes nothing.
  h = {}
  rem, held, eta = H(h, 10, 2, 0.5, 11.2, true, 11.1, 0.05)
  ok(near(rem, 0.8) and near(eta, 12), "a press before the line is ignored")
  -- Presses inside a running wind-up (spam as the shot goes out) never slow
  -- the fill: it keeps its pace to the due mark.
  h = {}
  H(h, 10, 2, 0.5, 11.6, true)
  rem, held, eta = H(h, 10, 2, 0.5, 11.7, true, 11.52, 0.05)
  ok(near(eta, 12) and near(rem, 0.3), "a press early in the wind-up: no change")
  rem, held, eta = H(h, 10, 2, 0.5, 11.8, true, 11.75, 0.05)
  ok(near(eta, 12) and near(rem, 0.2), "a later press: still no change")
  rem, held, eta = H(h, 10, 2, 0.5, 11.9, true, 11.85, 0.05)
  ok(near(eta, 12) and near(rem, 0.1), "spam: the fill keeps its pace to the due mark")
  -- Nothing to hold without a swing.
  rem, held, eta = H({}, 0, 2, 0.5, 11, true)
  ok(rem == 0 and not held and eta == nil, "no swing: nothing")

  -- Nock.ZoneGlide (AppelSwingsForever's): from g at v0 to full in T.
  local ZG = Nock.ZoneGlide
  ok(ZG(0.5, 0.5, 0.4, 0) == 0.5 and ZG(0.5, 0.5, 0.4, 0.4) == 1, "glide: starts at g, full at T")
  local last, mono = 0.5, true
  for i = 1, 40 do local x = ZG(0.5, 0.5, 0.4, i * 0.01); if x < last then mono = false end; last = x end
  ok(mono, "glide: never steps back")

  -- A press brought the shot sooner. In the wind-up: glides faster, capped
  -- at 1.25x the zone's pace, so it lands a little after the press's shot.
  h = {}
  H(h, 10, 2, 0.5, 11.5, true)
  H(h, 10, 2, 0.5, 11.6, true)                    -- p 0.8, pace 0.5/s
  local plain = 1 - H({}, 10, 2, 0.5, 11.75, true) / 2
  rem = H(h, 10, 2, 0.5, 11.6, true, nil, 0.05, 11.85)
  rem = H(h, 10, 2, 0.5, 11.75, true, nil, 0.05, 11.85)
  ok(1 - rem / 2 > plain, "press shot sooner: the fill runs ahead of its own pace")
  rem = H(h, 10, 2, 0.5, 11.93, true, nil, 0.05, 11.85)
  ok(near(rem, 0), "...full by the capped glide's end (0.2 / 0.625 s after the press shot was known)")
  -- Before the line: no cap, it lands on the shot.
  h = {}
  H(h, 10, 2, 0.5, 10.9, true)
  H(h, 10, 2, 0.5, 11.0, true, nil, 0.05, 11.8)
  rem = H(h, 10, 2, 0.5, 11.8, true, nil, 0.05, 11.8)
  ok(near(rem, 0), "press before the line: full exactly at its shot")
  -- A shot the current pace reaches anyway: no change.
  h = {}
  H(h, 10, 2, 0.5, 11.5, true)
  H(h, 10, 2, 0.5, 11.6, true, nil, 0.05, 12.2)
  rem = H(h, 10, 2, 0.5, 11.8, true, nil, 0.05, 12.2)
  ok(near(rem, 0.2), "a later press shot never slows the fill")
end

-- ---------------------------------------------------------------------------
-- 2. The module's feeds.
-- ---------------------------------------------------------------------------
module:OnEnable()
local st = Nock.state
local r, c, m = st.ranged, st.context, st.melee
local function fire(ev, ...)
  local h = module.events[ev]
  if type(h) == "string" then module[h](module, ev, ...) else module[ev](module, ev, ...) end
end
local function tick(t)
  now = t
  if r.swingStart > 0 then r.swingRemaining = math.max(0, r.swingStart + r.swingDuration - now) end
  r.windup = r.windupRatio * r.swingDuration
  module:TickHold(now)
end
ok(module.events.UNIT_SPELLCAST_SENT and module.events.UNIT_SPELLCAST_FAILED_QUIET, "press and retry events registered")
ok(module._heldSpeed[18] == 3.0 and module._heldSpeed[16] == 2.6, "printed weapon speeds read from the tooltip")

st.player.inCombat = true
fire("START_AUTOREPEAT_SPELL")
fire("PLAYER_SWING", 2.0, 2)
ok(r.swingStart == 100 and near(r.swingDuration, 2.0), "a shot anchors the reload")

-- Held while moving, released by the stop.
fire("PLAYER_STARTED_MOVING")
tick(101.9)
ok(r.held == true and near(r.displayRemaining, r.windup), "moving at the line: held, the fill at the line")
now = 102.3
fire("PLAYER_STOPPED_MOVING")
tick(102.3)
ok(r.held == false and near(r.shotEta, 102.3 + r.windup), "the stop releases it: shot one wind-up later")

-- A jump in place: airborne until IsFalling says landed, then a stop.
fire("PLAYER_SWING", 2.0, 2)       -- t 102.3
module:OnJump()
ok(c.airborne == true and c.moving == false, "a jump marks the player airborne, not moving")
falling = true
tick(102.35)
ok(c.airborne == true, "inside the grace IsFalling is not trusted")
tick(103.9)
ok(r.held == true, "in the air at the line: held")
falling = false
tick(104.0)
ok(c.airborne == false and c.stoppedAt == 104.0, "landing clears the flag and counts as a stop")
ok(r.held == false and near(r.shotEta, 104.0 + r.windup), "...and releases the hold")

-- Presses: one that fails (same cast GUID) and one that goes through.
now = 104.6
fire("PLAYER_SWING", 2.0, 2)       -- t 104.6, due 106.6
fire("PLAYER_STARTED_MOVING")
tick(106.5)
ok(r.held == true, "held again (moving)")
fire("PLAYER_STOPPED_MOVING")      -- keep moving off for the press test via the flag
c.moving = true                    -- the client has not reported the stop yet
now = 106.7
fire("UNIT_SPELLCAST_SENT", "player", "target", "guid-a", 75)
fire("UNIT_SPELLCAST_FAILED_QUIET", "player", "guid-a", 75)
tick(106.85)
ok(r.pressThroughAt == nil and r.retryAt == nil, "a press that failed is neither a press-through nor a retry")
c.moving = false
module._moving = false
now = 106.9
fire("UNIT_SPELLCAST_SENT", "player", "target", "guid-b", 75)
tick(106.92)
ok(r.pressThroughAt == nil, "a fresh press is pending for PressOk (rtt + 0.015, at least 0.04)")
tick(106.95)
ok(near(r.pressThroughAt, 106.9), "no failure within PRESS_OK: the press went through")

-- Server retries: counted once, not at a press, undone by the switch-off.
now = 107.5
fire("PLAYER_SWING", 2.0, 2)       -- due 109.5
c.moving = true
tick(109.6)
now = 109.7
fire("UNIT_SPELLCAST_FAILED_QUIET", "player", "srv-1", 75)
fire("UNIT_SPELLCAST_FAILED_QUIET", "player", "srv-1", 75)
ok(near(r.retryAt, 109.7) and near(r.retryShotAt, 109.7 + 0.5 + r.windup), "a server retry predicts try + 0.5 + wind-up")
local n = 0
for _, w in ipairs(module:WindupSamples()) do if w.ev == "RETRY" then n = n + 1 end end
ok(n == 1, "the doubled failure is read once")
now = 110.9
c.moving = false
local predicted = r.retryShotAt
fire("PLAYER_SWING", 2.0, 2)
local last
for _, w in ipairs(module:WindupSamples()) do if w.ev == "RETRY_CHECK" then last = w end end
ok(last and near(last.err, 110.9 - predicted) and r.retryShotAt == nil, "the shot checks the retry model and clears it")
now = 111.0
fire("UNIT_SPELLCAST_FAILED_QUIET", "player", "srv-2", 75)
ok(r.retryAt == nil, "a retry that lands before the reload's end changes nothing")
now = 113.5
fire("UNIT_SPELLCAST_FAILED_QUIET", "player", "srv-3", 75)
ok(near(r.retryAt, 113.5), "a late retry counts")
fire("STOP_AUTOREPEAT_SPELL")
ok(r.retryAt == nil and r.retryShotAt == nil, "a switch-off in the same frame undoes it")
fire("START_AUTOREPEAT_SPELL")

-- Feign Death get-up restarts the reload; a cast in between does not.
now = 114
fire("PLAYER_SWING", 2.0, 2)
now = 114.5
module:OnAutoShotEdge("UNIT_SPELLCAST_SUCCEEDED", "player", "g", 5384)
now = 115.2
fire("PLAYER_STARTED_MOVING")
ok(r.swingStart == 115.2, "moving after a feign restarts the reload")
fire("PLAYER_STOPPED_MOVING")
now = 115.5
module:OnAutoShotEdge("UNIT_SPELLCAST_SUCCEEDED", "player", "g", 5384)
module:OnAutoShotEdge("UNIT_SPELLCAST_SUCCEEDED", "player", "g", 3044)   -- Arcane Shot
now = 115.8
module:OnJump()
ok(r.swingStart == 115.2, "a cast after the feign: getting up restarts nothing")
c.airborne = false
now = 116.0
module:OnAutoShotEdge("UNIT_SPELLCAST_SUCCEEDED", "player", "g", 5384)
module:OnJump()
ok(r.swingStart == 116.0, "a jump after a feign restarts the reload too")
c.airborne = false

-- Parry haste on the main hand.
now = 120
fire("PLAYER_SWING", 2.5, 0)
now = 120.2                        -- rem 2.3 > 60 %: 40 % off
module:OnPlayerCombat("player", "PARRY")
ok(near(m.swingStart, 119.0), "parry with > 60 % left: 40 % of the swing off")
now = 120.5                        -- rem 1.0 of 2.5 = 40 %: down to 20 %
module:OnPlayerCombat("player", "PARRY")
ok(near(m.swingStart + 2.5 - now, 0.5), "parry with 20-60 % left: 20 % left")
local before = m.swingStart
module:OnPlayerCombat("player", "PARRY")
ok(m.swingStart == before, "parry with <= 20 % left: nothing")
module:OnPlayerCombat("player", "DODGE")
ok(m.swingStart == before, "other results do nothing")

-- Quick Shots on a shot's frame: this reload's wind-up shortens.
now = 130
fire("PLAYER_SWING", 2.0, 2)
local plain = r.swingDuration
now = 132
module:OnPlayerAura()
fire("PLAYER_SWING", 2.0, 2)       -- aura first, then the shot
local share = module._shareServer
ok(near(r.swingDuration, 2.0 + share * 2.0 / 1.3 - share * 2.0), "a proc on the shot moves the bar's end by the wind-up's share")
ok(r.swingDuration < plain, "...sooner")
now = 134
fire("PLAYER_SWING", 1.6, 2)       -- the next reload carries the haste itself
module:OnPlayerAura()              -- a refresh while up
ok(near(r.swingDuration, 1.6), "a refresh while the buff is up shifts nothing")
-- Expiry before the wind-up of a later reload: lengthened.
now = 144.5                        -- the buff ends at 146
fire("PLAYER_SWING", 1.6, 2)
ok(near(r.swingDuration, 1.6), "expiry after this reload's wind-up began: no shift")
now = 145.0
fire("PLAYER_SWING", 1.6, 2)       -- ends at 146 < 145 + 1.6 - wind-up
ok(r.swingDuration > 1.6, "an expiry before the wind-up begins lengthens it")

-- Weapon swap: restart at the new speed times the old haste.
now = 150
fire("PLAYER_SWING", 2.4, 2)       -- 3.0 bow at 1.25x
speeds[18] = "2.70"
now = 150.5
fire("PLAYER_EQUIPMENT_CHANGED", 18, true)
ok(r.swingStart == 150.5 and near(r.swingDuration, 2.7 * 2.4 / 3.0), "ranged swap: restarted at new speed x old haste")
_G.C_TooltipInfo = nil
now = 151
fire("PLAYER_EQUIPMENT_CHANGED", 18, true)
ok(r.swingStart == 0, "no estimate: the bar goes idle")

-- Casts Auto Shot fires through (Aimed Shot, Multi-Shot): no hold; any other
-- cast still holds. A switch-off at one is its flicker until AUTO_FLICKER.
do
  local ST = module
  ok(ST.CastLetsShotThrough(19434) and ST.CastLetsShotThrough(2643), "Aimed Shot and Multi-Shot let the shot through")
  ok(not ST.CastLetsShotThrough(982) and not ST.CastLetsShotThrough(nil), "Revive Pet (or nothing) does not")
  ok(ST.CastLetsShotThrough(1310687), "Sniper Shot lets the shot through")
  now = 200
  c.moving, c.airborne, r.targetInRange = false, false, nil
  fire("START_AUTOREPEAT_SPELL")
  r.repeating = true
  st.player.casting = { spellId = 19434, name = "Aimed Shot" }
  ok(ST:HoldReady() == true, "casting Aimed Shot: the wind-up still runs")
  st.player.casting = { spellId = 1310687, name = "Sniper Shot" }
  ok(ST:HoldReady() == true, "casting Sniper Shot (3.5 s): the wind-up still runs")
  st.player.casting = { spellId = 982, name = "Revive Pet" }
  ok(ST:HoldReady() == false, "casting anything else: the shot holds")
  st.player.casting = nil
  -- the flicker: off and straight back on at an Aimed Shot press
  fire("UNIT_SPELLCAST_SENT", "player", "target", "aim-1", 19434)
  local autoStart = ST._autoStartAt
  now = 200.05
  fire("STOP_AUTOREPEAT_SPELL")
  ok(r.repeating == true, "a switch-off at an Aimed Shot press is held back")
  now = 200.1
  fire("UNIT_SPELLCAST_FAILED_QUIET", "player", "srv-f", 75)
  now = 200.2
  fire("START_AUTOREPEAT_SPELL")
  tick(200.9)
  ok(r.repeating == true and ST._autoStartAt == autoStart and ST._flickerOffAt == nil, "back on: it never went off")
  -- a switch-off at a cast that is not undone is real, from when it came
  now = 210
  fire("UNIT_SPELLCAST_SENT", "player", "target", "aim-2", 19434)
  fire("STOP_AUTOREPEAT_SPELL")
  tick(210.3)
  ok(r.repeating == true, "inside AUTO_FLICKER: still held back")
  tick(210.6)
  ok(r.repeating == false and ST._autoOffAt == 210, "not undone: the switch-off stands, at its own time")
  -- far from any cast: at once
  fire("START_AUTOREPEAT_SPELL")
  now = 220
  fire("STOP_AUTOREPEAT_SPELL")
  ok(r.repeating == false, "a switch-off with no cast near is immediate")
  -- rooted by Aimed Shot with a move key held: start/stop every frame
  fire("START_AUTOREPEAT_SPELL")
  now = 230
  fire("PLAYER_SWING", 2.0, 2)
  st.player.casting = { spellId = 19434, name = "Aimed Shot" }
  local stoppedBefore = c.stoppedAt
  for i = 1, 6 do
    now = 230.5 + i * 0.016
    fire("PLAYER_STARTED_MOVING")
    tick(now)
    ok(c.moving == false and ST:HoldReady() == true, "flip " .. i .. " start: not moving, the wind-up runs")
    now = now + 0.008
    fire("PLAYER_STOPPED_MOVING")
  end
  ok(c.stoppedAt == stoppedBefore, "the flips leave no stop behind")
  -- a real move during the cast: counts after MOVE_SETTLE, from its start
  now = 231
  fire("PLAYER_STARTED_MOVING")
  tick(231.02)
  ok(c.moving == false, "settling")
  tick(231.05)
  ok(c.moving == true and c.movingSince == 231, "settled: moving since the start")
  fire("PLAYER_STOPPED_MOVING")
  -- no such cast: a start counts at once
  st.player.casting = nil
  now = 232
  fire("PLAYER_STARTED_MOVING")
  ok(c.moving == true, "no shot-through cast: a start counts at once")
  fire("PLAYER_STOPPED_MOVING")
  -- Aimed Shot roots you (AppelSwingsForever's aim tracking): no move start
  -- counts during its cast, however long; a failed re-press does not end it.
  now = 240
  fire("UNIT_SPELLCAST_START", "player", "aim-c", 19434)
  ok(ST.Aiming(now), "Aimed Shot START: aiming")
  now = 240.5
  fire("PLAYER_STARTED_MOVING")
  tick(240.7)
  ok(c.moving == false and ST._startPendingAt == nil, "a move start while aiming (even 200 ms) is ignored")
  fire("UNIT_SPELLCAST_FAILED", "player", "aim-again", 19434)
  ok(ST.Aiming(now), "a re-press failing mid-cast does not end the cast")
  now = 241.5
  fire("UNIT_SPELLCAST_SUCCEEDED", "player", "aim-c", 19434)
  ok(not ST.Aiming(now), "its own SUCCEEDED ends it")
  fire("PLAYER_STARTED_MOVING")
  ok(c.moving == true, "after the cast a start counts")
  fire("PLAYER_STOPPED_MOVING")
  -- a lost end event: given up after AIM_MAX
  now = 250
  fire("UNIT_SPELLCAST_START", "player", "aim-d", 19434)
  ok(not ST.Aiming(254.5), "a cast with no end event counts as over after 4 s")
  st.player.casting = nil

  -- Loss of control counts as moving.
  c.controlLost = true
  ok(ST:HoldReady() == false, "lost control: the shot can't wind up")
  c.controlLost = false

  -- Press due + learned press lag.
  now = 260
  fire("PLAYER_SWING", 2.0, 2)            -- due 262
  tick(261.0)
  local pure = r.windup                    -- rtt 0 here
  fire("UNIT_SPELLCAST_SENT", "player", "target", "p-1", 75)
  tick(261.05)
  ok(near(ST._pressDue, 261 + pure + 0.02) and ST._pressDueS == r.swingStart, "a press whose shot is sooner sets the press due")
  now = 261 + pure + 0.02 + 0.05           -- the shot lands 50 ms later than estimated
  fire("PLAYER_SWING", 2.0, 2)
  ok(near(ST._pressLag.v, 0.05) and ST._pressLag.n == 1 and ST._pressDue == nil, "the shot teaches the press lag (first: plain)")
  tick(now + 1.9)
  fire("UNIT_SPELLCAST_SENT", "player", "target", "p-2", 75)
  tick(now + 0.05)
  ok(ST._pressDue == nil, "a press whose shot is later than the bar's sets nothing")
  ST._pressLag.v, ST._pressLag.n = 0, 0

  -- The weave macro's off-and-on in one frame, then a doubted switch-off.
  st.player.inCombat = true
  now = 270
  fire("PLAYER_SWING", 2.0, 2)             -- due 272
  r.repeating = true
  tick(270.5)
  fire("STOP_AUTOREPEAT_SPELL")
  fire("START_AUTOREPEAT_SPELL")
  ok(r.repeating == true and ST._flipAt == 270.5, "off and on in one frame: the server never stopped")
  now = 270.6
  fire("STOP_AUTOREPEAT_SPELL")
  ok(r.repeating == true and ST._doubtOffAt == 270.6, "a switch-off right after the flip is doubted")
  tick(272.4)
  ok(r.repeating == true, "...until the shot is due + 0.6")
  now = 272.1
  fire("PLAYER_SWING", 2.0, 2)
  tick(272.2)
  ok(r.repeating == true and ST._doubtOffAt == nil, "a shot proves Auto Shot still on")
  now = 272.5
  fire("STOP_AUTOREPEAT_SPELL")
  fire("START_AUTOREPEAT_SPELL")
  now = 272.6
  fire("STOP_AUTOREPEAT_SPELL")
  tick(274.0)
  ok(r.repeating == true, "doubted again, waiting")
  tick(274.8)
  ok(r.repeating == false and ST._doubtOffAt == nil, "no shot in time: the switch-off was real")
  st.player.inCombat = false
  now = 280
  r.repeating = true
  fire("STOP_AUTOREPEAT_SPELL")
  ok(r.repeating == false, "a plain switch-off (no flip) is immediate")

  -- Rapid Fire: a wind-up not begun yet runs hasted, and slow again at the end.
  fire("START_AUTOREPEAT_SPELL")
  now = 290
  fire("PLAYER_SWING", 2.0, 2)
  tick(290.1)
  local D0, wu = r.swingDuration, r.windup
  fire("UNIT_SPELLCAST_SUCCEEDED", "player", "rf", 3045)
  ok(near(r.swingDuration, D0 + wu / 1.4 - wu, 1e-3) and r.swingStart == 290, "RF cast early in the reload: its wind-up shortened")
  ST._rfEndAt = 290.3
  tick(290.4)
  ok(near(r.swingDuration, D0, 1e-6), "RF over before the wind-up of the reload it hasted: back to the unhasted reload")
  now = 292.5
  fire("PLAYER_SWING", 2.0, 2)
  ok(ST._wuShift == 0, "the next shot starts with no shift")
end

print(("forever_swing_hold: %d passed, %d failed"):format(pass, fail))
if fail > 0 then os.exit(1) end
