-- Tests/forever_melee_sounds_test.lua
-- Forever/MeleeSounds.lua: the swing -> hit-report window, swing mode, and the Windfury id check.
-- Run from the repo root: luajit Tests/forever_melee_sounds_test.lua

local pass, fail = 0, 0
local function ok(cond, name)
  if cond then pass = pass + 1
  else fail = fail + 1; print("FAIL: " .. name) end
end

local SECRET = setmetatable({}, { __eq = function() error("compared a secret") end })
_G.issecretvalue = function(v) return v == nil and false or rawequal(v, SECRET) end

local Nock = {}
_G.LibStub = function() return { GetAddon = function() return Nock end } end
dofile("Forever/MeleeSounds.lua")
local MS = Nock.MeleeSounds
ok(MS ~= nil, "pure table published")
if not MS then print(("%d passed, %d failed"):format(pass, fail)) os.exit(1) end

local function prof(t)
  local p = { soundCuesEnabled = true, weaveMeleeHitEnabled = true, weaveMeleeHitWhen = "hit", weaveWfProcEnabled = true }
  for k, v in pairs(t or {}) do p[k] = v end
  return p
end
local function newSt() return { ring = {}, wfAt = -1e9 } end

ok(MS.WINDOW == 0.5 and MS.WF_GAP == 0.3, "constants")
ok(MS.WF_IDS[8516] and MS.WF_IDS[10608] and MS.WF_IDS[10610], "wf ids")

-- hit mode
local st, p = newSt(), prof()
ok(MS.OnSwing(st, 10, true, p) == nil, "hit mode: swing itself is silent")
ok(MS.OnReport(st, 10.3, "target", "WOUND", 1, p) == "play", "hit within window plays")
ok(MS.OnReport(st, 10.4, "target", "WOUND", 1, p) == nil, "second report of the same swing is silent")
ok(#st.ring == 1 and st.ring[1].report == "WOUND" and math.abs(st.ring[1].gap - 0.3) < 1e-9, "ring records report and gap")

st = newSt()
MS.OnSwing(st, 20, true, p)
ok(MS.OnReport(st, 20.2, "target", "MISS", 1, p) == nil, "miss is silent")
ok(MS.OnReport(st, 20.3, "target", "WOUND", 1, p) == nil, "a miss closes the window")
ok(st.ring[1].report == "MISS", "miss recorded")

st = newSt()
MS.OnSwing(st, 30, true, p)
ok(MS.OnReport(st, 30.55, "target", "WOUND", 1, p) == nil, "report after the window is silent")
ok(st.ring[1].report == nil, "expired swing recorded as no report")

st = newSt()
ok(MS.OnReport(st, 40, "target", "WOUND", 1, p) == nil, "report with no own swing is silent")

st = newSt()
MS.OnSwing(st, 50, false, p)
ok(MS.OnReport(st, 50.2, "target", "WOUND", 1, p) == nil, "ranged swing opens no window")

st = newSt()
MS.OnSwing(st, 60, true, p)
ok(MS.OnReport(st, 60.1, "target", "WOUND", 4, p) == nil, "non-physical hit does not count")
ok(MS.OnReport(st, 60.2, "player", "WOUND", 1, p) == nil, "report on another unit does not count")
ok(MS.OnReport(st, 60.3, "target", "WOUND", 1, p) == "play", "window still open after unrelated reports")

st = newSt()
MS.OnSwing(st, 70, true, p)
MS.OnSwing(st, 70.2, true, p)
ok(MS.OnReport(st, 70.4, "target", "WOUND", 1, p) == "play", "second swing restarts the window")
ok(MS.OnReport(st, 70.5, "target", "WOUND", 1, p) == nil, "one sound per report")
ok(#st.ring == 2 and st.ring[1].report == nil, "the superseded swing is recorded without a report")

-- secret report fields are skipped, never compared
st, p = newSt(), prof()
MS.OnSwing(st, 75, true, p)
ok(MS.OnReport(st, 75.1, "target", SECRET, 1, p) == nil, "secret event: silent, never compared")
ok(MS.OnReport(st, 75.2, "target", "WOUND", SECRET, p) == nil, "secret school: silent, never compared")
ok(MS.OnReport(st, 75.3, "target", "WOUND", 1, p) == "play", "window survives secret reports")

-- swing mode
st, p = newSt(), prof({ weaveMeleeHitWhen = "swing" })
ok(MS.OnSwing(st, 80, true, p) == "play", "swing mode plays on the swing")
ok(MS.OnReport(st, 80.2, "target", "WOUND", 1, p) == nil, "swing mode ignores reports")
ok(MS.OnSwing(st, 81, false, p) == nil, "swing mode: ranged swing silent")

-- off switches
st = newSt()
ok(MS.OnSwing(st, 90, true, prof({ weaveMeleeHitEnabled = false, weaveMeleeHitWhen = "swing" })) == nil, "disabled: silent")
st = newSt()
MS.OnSwing(st, 91, true, prof({ soundCuesEnabled = false }))
ok(MS.OnReport(st, 91.1, "target", "WOUND", 1, prof({ soundCuesEnabled = false })) == nil, "master off: silent")
ok(MS.OnSwing(newSt(), 92, true, nil) == nil and MS.OnReport(newSt(), 92, "target", "WOUND", 1, nil) == nil, "no profile: silent")

-- the target under another token (white hits arrive as softinteract, ~0.45 s late)
st, p = newSt(), prof()
MS.OnSwing(st, 400, true, p)
ok(MS.OnReport(st, 400.46, "softinteract", "WOUND", 1, p, "", true) == "play", "white hit on the target's soft token plays")
st = newSt()
MS.OnSwing(st, 410, true, p)
ok(MS.OnReport(st, 410.4, "player", "WOUND", 1, p, "", false) == nil, "a hit on you never counts")
ok(MS.OnReport(st, 410.45, "nameplate2", "WOUND", 1, p, "", false) == nil, "another mob's token does not count")
ok(MS.OnReport(st, 410.5, "nameplate1", "WOUND", 1, p, "", true) == "play", "window kept for the real one")
st = newSt()
MS.OnSwing(st, 420, true, p)
ok(MS.OnReport(st, 420.1, "target", "WOUND", 1, p) == "play", "no predicate: the target token itself counts")

-- in-game 2026-12-26: UnitIsUnit("softinteract","target") reads false, yet
-- white hits arrive there 0.46 s late; Raptor lands on target in the swing's
-- frame; the pet's hits land on target at their own time.
st, p = newSt(), prof()
MS.OnSwing(st, 500, true, p)
ok(MS.OnReport(st, 500.458, "softinteract", "WOUND", 1, p, "", false) == "play", "soft token plays even when UnitIsUnit says no")
ok(st.softSeen == true, "soft token remembered")
MS.OnSwing(st, 504, true, p)
ok(MS.OnReport(st, 504.3, "target", "WOUND", 1, p, "", true) == nil, "after a soft report: a late target report (the pet) is silent")
ok(MS.OnReport(st, 504.46, "softinteract", "WOUND", 1, p, "", false) == "play", "...and the window waits for the soft one")
MS.OnSwing(st, 508, true, p)
ok(MS.OnReport(st, 508, "target", "WOUND", 1, p, "", true) == "play", "same-frame target report (Raptor) still plays")
ok(MS.OnReport(st, 509, "softinteract", "WOUND", 1, p, "", false) == nil, "soft report with no open window is silent")
st = newSt()
MS.OnSwing(st, 520, true, p)
ok(MS.OnReport(st, 520.4, "target", "WOUND", 1, p, "", true) == "play", "no soft token seen yet: a late target report plays")
st = newSt()
MS.OnSwing(st, 530, true, p)
MS.OnReport(st, 530.4, "softinteract", "DODGE", 1, p, "", false)
ok(st.openAt == nil, "a soft dodge closes the window silently")

-- dump 4 (2026-12-26): the pet's hits also arrive under softenemy
st, p = newSt(), prof()
MS.OnSwing(st, 600, true, p)
ok(MS.OnReport(st, 600.2, "softenemy", "WOUND", 1, p, "", true) == nil, "softenemy (the pet's hits) never counts late")
ok(MS.OnReport(st, 600.461, "softinteract", "WOUND", 1, p, "", false) == "play", "slowest measured white hit (0.461 s) still plays")

local U = MS.TargetToken
ok(type(U) == "function", "TargetToken published")
if U then
  local same = function(map) return function(a, b) return map[a .. ">" .. b] end end
  ok(U("target", same({})) == true, "target is the target")
  ok(U("player", same({})) == false and U("pet", same({})) == false, "you and your pet never")
  ok(U("softinteract", same({ ["softinteract>target"] = true })) == true, "plain identity: same unit")
  ok(U("nameplate2", same({ ["nameplate2>target"] = false })) == false, "plain identity: other unit")
  ok(U("softinteract", same({ ["softinteract>target"] = SECRET, ["softinteract>player"] = false })) == true, "secret identity: a hostile token counts")
  ok(U("targettarget", same({ ["targettarget>target"] = SECRET, ["targettarget>player"] = true })) == false, "secret identity: a token that is you does not")
  ok(U("party1", same({ ["party1>target"] = SECRET })) == false and U("raid5", same({ ["raid5>target"] = SECRET })) == false, "secret identity: group members do not")
  ok(U(SECRET, same({})) == false, "secret token: no")
end

-- every target report is logged for the dump, window or not
st, p = newSt(), prof()
st.reports = {}
MS.OnReport(st, 300, "target", "WOUND", 1, p, "CRITICAL")
MS.OnSwing(st, 300.0, true, p, 1)
MS.OnReport(st, 300.0, "target", "WOUND", 1, p)
ok(#st.reports == 2 and st.reports[1].open == false and st.reports[2].open == true, "reports logged with window state")
ok(st.reports[1].event == "WOUND" and st.reports[1].school == 1 and st.reports[1].flag == "CRITICAL", "report fields kept")
ok(st.ring[#st.ring].kind == 1, "swing kind kept")
ok(st.reports[1].seq < st.ring[#st.ring].seq and st.ring[#st.ring].seq < st.reports[2].seq, "arrival order kept")
ok(MS.OnReport(st, 301, "nameplate3", "WOUND", 1, p) == nil, "other units never match")
ok(#st.reports == 3 and st.reports[3].unit == "nameplate3" and st.reports[1].unit == "target", "every unit logged with its token")
ok(st.reports[3].onTarget == false, "report log keeps the target check")

-- ring cap
st, p = newSt(), prof()
for i = 1, 60 do MS.OnSwing(st, 100 + i * 2, true, p); MS.OnReport(st, 100 + i * 2 + 0.1, "target", "WOUND", 1, p) end
ok(#st.ring == 50, "ring capped at 50")

-- Windfury
st, p = newSt(), prof()
ok(MS.IsWf(10610, 200, st, p) == true, "wf id plays")
ok(MS.IsWf(10608, 200.1, st, p) == false, "within throttle: silent")
ok(MS.IsWf(8516, 200.4, st, p) == true, "after throttle: plays")
ok(MS.IsWf(12345, 201, st, p) == false, "other id: silent")
ok(MS.IsWf(SECRET, 202, st, p) == false, "secret id: silent, never compared")
ok(MS.IsWf(nil, 203, st, p) == false, "nil id: silent")
ok(MS.IsWf(10610, 204, newSt(), prof({ weaveWfProcEnabled = false })) == false, "wf disabled: silent")
ok(MS.IsWf(10610, 205, newSt(), prof({ soundCuesEnabled = false })) == false, "wf master off: silent")

print(("%d passed, %d failed"):format(pass, fail))
if fail > 0 then os.exit(1) end
