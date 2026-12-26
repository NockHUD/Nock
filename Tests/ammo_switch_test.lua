-- Tests/ammo_switch_test.lua
-- Forever/AmmoSwitch.lua: what fits, what counts as a boss pull, when to load boss ammo and when to go back.
-- Run from the repo root: luajit Tests/ammo_switch_test.lua

local pass, fail = 0, 0
local function ok(cond, name)
  if cond then pass = pass + 1
  else fail = fail + 1; print("FAIL: " .. name) end
end

local Nock = {}
_G.LibStub = function() return { GetAddon = function() return Nock end } end
dofile("Forever/AmmoSwitch.lua")
local AS = Nock.AmmoSwitch

-- Fits
ok(AS.Fits(2, 2) and AS.Fits(2, 18) and AS.Fits(3, 3), "arrows fit bow/crossbow, bullets fit gun")
ok(not AS.Fits(2, 3) and not AS.Fits(3, 2) and not AS.Fits(nil, 2) and not AS.Fits(2, nil), "no mismatches")

-- IsBossTarget
local function tgt(t)
  local r = { exists = true, dead = false, canAttack = true, isBossMob = false, level = 70, instanceType = "raid" }
  for k, v in pairs(t or {}) do r[k] = v end
  return r
end
local o0 = { ammoBossDungeon = false }
ok(AS.IsBossTarget(tgt{ isBossMob = true }, o0), "raid: boss mob")
ok(AS.IsBossTarget(tgt{ level = -1 }, o0), "raid: level -1")
ok(not AS.IsBossTarget(tgt{ isBossMob = true, dead = true }, o0), "dead boss: no")
ok(not AS.IsBossTarget(tgt{ isBossMob = true, canAttack = false }, o0), "friendly boss: no")
ok(not AS.IsBossTarget(tgt{ isBossMob = true, exists = false }, o0), "no target: no")
ok(not AS.IsBossTarget(tgt{}, o0), "raid trash: no")
ok(not AS.IsBossTarget(tgt{ isBossMob = true, instanceType = "party" }, o0), "dungeon boss, dungeon off: no")
ok(AS.IsBossTarget(tgt{ isBossMob = true, instanceType = "party" }, { ammoBossDungeon = true }), "dungeon boss, dungeon on: yes")
ok(not AS.IsBossTarget(tgt{ level = -1, instanceType = "party" }, { ammoBossDungeon = true }), "dungeon: level -1 alone is not enough")
ok(not AS.IsBossTarget(tgt{ isBossMob = true, instanceType = "none" }, { ammoBossDungeon = true }), "open world: no")

-- WantBoss
local now = 100
local function want(t, o)
  local r = tgt(t); r.now = now; r.inCombat = r.inCombat or false
  return AS.WantBoss(r, o)
end
local oc = { ammoBossCountdown = true, ammoBossDungeon = false }
ok(not want({ isBossMob = true, inCombat = true }, oc), "in combat: never")
ok(want({ countdownEndsAt = now + 5 }, oc), "countdown running")
ok(not want({ countdownEndsAt = now + 5 }, { ammoBossCountdown = false }), "countdown off")
ok(want({ countdownEndsAt = now - 9 }, oc), "countdown ended 9 s ago")
ok(not want({ countdownEndsAt = now - 11 }, oc), "countdown ended 11 s ago")
ok(want({ isBossMob = true }, oc), "raid boss target")
ok(not want({}, oc), "trash, no countdown")

-- PlanSwap
local function sw(t, o)
  local r = tgt{ isBossMob = true }
  r.now, r.inCombat = now, false
  r.loadedId, r.weaponSubclass = 10, 2
  r.bagCount = { [10] = 2000, [20] = 800 }
  r.subclassOf = { [10] = 2, [20] = 2, [30] = 3 }
  for k, v in pairs(t or {}) do r[k] = v end
  local opts = { ammoBoss = true, ammoBossCountdown = true, bossId = 20, everydayId = 10 }
  for k, v in pairs(o or {}) do opts[k] = v end
  return AS.PlanSwap(r, opts)
end
ok(sw() == 20, "boss pull: load boss ammo")
ok(sw({ bagCount = { [10] = 2000, [20] = 0 } }) == nil, "boss ammo ran out: nothing")
ok(sw({ loadedId = 20 }) == nil, "boss ammo already loaded")
ok(sw({ weaponSubclass = 3 }) == nil, "arrows with a gun: no")
ok(sw(nil, { ammoBoss = false }) == nil, "feature off")
ok(sw(nil, { bossId = false }) == nil, "no boss ammo picked")
ok(sw({ isBossMob = false }) == nil, "not a boss pull")

-- PlanBack
local function back(t, o)
  local r = { loadedId = 20, weaponSubclass = 2, autoLoaded = true,
              bagCount = { [10] = 2000, [20] = 700 }, subclassOf = { [10] = 2, [20] = 2 } }
  for k, v in pairs(t or {}) do r[k] = v end
  local opts = { ammoBackAfter = true, bossId = 20, everydayId = 10 }
  for k, v in pairs(o or {}) do opts[k] = v end
  return AS.PlanBack(r, opts)
end
ok(back() == 10, "after the fight: everyday ammo")
ok(back({ autoLoaded = false }) == nil, "hand pick is not undone")
ok(back({ bagCount = { [10] = 0, [20] = 700 } }) == nil, "everyday ran out: stay")
ok(back(nil, { ammoBackAfter = false }) == nil, "switch-back off")
ok(back({ loadedId = 10 }) == nil, "already everyday")

-- Slots
local s = AS.Slots({ loadedId = 10, weaponSubclass = 2,
  bagCount = { [10] = 1, [12] = 5, [11] = 3, [30] = 9 }, subclassOf = { [10] = 2, [11] = 2, [12] = 2, [30] = 3 } }, 8)
ok(#s == 2 and s[1] == 11 and s[2] == 12, "slots: fitting, loaded excluded, sorted")
local bc, sc = {}, {}
for i = 1, 10 do bc[100 + i] = 1; sc[100 + i] = 2 end
ok(#AS.Slots({ loadedId = 1, weaponSubclass = 2, bagCount = bc, subclassOf = sc }, 8) == 8, "slots capped at 8")
ok(#AS.Slots({ loadedId = 10, weaponSubclass = 2, bagCount = { [11] = 0 }, subclassOf = { [11] = 2 } }, 8) == 0, "empty stacks skipped")

-- IsLow
local ol = { ammoLowWarn = true, ammoLowCount = 500, ammoLowBoss = true }
ok(AS.IsLow(400, ol, false), "under the count")
ok(not AS.IsLow(600, ol, false), "over the count")
ok(not AS.IsLow(400, { ammoLowWarn = true, ammoLowCount = 500, ammoLowBoss = false }, true), "boss ammo not warned when off")
ok(AS.IsLow(400, ol, true), "boss ammo warned when on")
ok(not AS.IsLow(400, { ammoLowWarn = false, ammoLowCount = 500 }, false), "warning off")

ok(AS.COUNTDOWN_GRACE == 10 and AS.SLOT_CAP == 8, "constants")

-- The module publishes its own slot and leaves the info row's state.ammo
-- (total / quiver) alone: sharing that table crashed Publish on rev = nil.
do
  local N = { state = { ammo = { total = 1200, quiver = 900 } }, db = { profile = {}, char = { ammoSeen = {} } } }
  local mod = { SendMessage = function() end, RegisterEvent = function() end, RegisterMessage = function() end }
  function N:NewModule() return mod end
  N.Flavor = { Plain = function(v) return v end }
  _G.LibStub = function() return { GetAddon = function() return N end } end
  dofile("Forever/AmmoSwitch.lua")
  local r = { loadedId = 10, loadedCount = 300, weaponSubclass = 2, inCombat = false,
              bagCount = { [10] = 300, [11] = 50 }, subclassOf = { [10] = 2, [11] = 2 }, iconOf = {} }
  local okP, err = pcall(mod.Publish, mod, r, { bossId = 11, ammoLowWarn = true, ammoLowCount = 500 })
  ok(okP, "Publish runs with the info row's state.ammo present: " .. tostring(err))
  ok(N.state.ammo.total == 1200 and N.state.ammo.quiver == 900 and N.state.ammo.rev == nil, "info row's state.ammo untouched")
  local st = N.state.ammoSwitch
  ok(st and st.loadedId == 10 and st.count == 300 and st.low == true and st.rev == 1 and #st.slots == 1 and st.slots[1].id == 11, "own state.ammoSwitch published")
end

print(("ammo_switch_test: %d passed, %d failed"):format(pass, fail))
if fail > 0 then os.exit(1) end
