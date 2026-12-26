-- Tests/forever_ammo_page_test.lua
-- Config/OptionsForever.lua: the Forever-only Ammo page (F.AmmoPage), its three cards and rows, char-scoped ammo picks.
-- Run from the repo root: luajit Tests/forever_ammo_page_test.lua

local pass, fail = 0, 0
local function ok(cond, name)
  if cond then pass = pass + 1 else fail = fail + 1; print("FAIL: " .. name) end
end

local h = dofile("Tests/lib/options_harness.lua")
local Nock, W, opts = h()
ok(opts.args.ammo == nil, "TBC tree: no Ammo page")
dofile("Config/OptionsForever.lua")
dofile("Forever/Spells.lua")
function Nock:NewModule() return { RegisterEvent = function() end, RegisterMessage = function() end } end
dofile("Forever/AspectRing.lua")
dofile("Forever/TrackingWheel.lua")
local F = Nock.OptionsForever
Nock.db.char = Nock.db.char or {}
Nock.db.char.ammoSeen = { [2512] = 2, [28053] = 2, [2516] = 3 }
_G.C_Item = { GetItemNameByID = function(id) return ({ [2512] = "Rough Arrow", [28053] = "Wicked Arrow", [2516] = "Light Shot" })[id] end }

F.Apply(opts)
local a = opts.args.ammo
ok(a and a.type == "group" and a.name == "Ammo", "Ammo page exists")
ok(a and a.order > 3 and a.order < 5, "between Alerts and Utilities")

local function keys(t)
  local o = {}
  for k, v in pairs(t) do if type(v) == "table" then o[#o + 1] = k end end
  table.sort(o); return table.concat(o, ",")
end
ok(keys(a.args) == "grpBar,grpBoss,grpCount", "cards, got " .. keys(a.args))
ok(a.args.grpBar.name == "Ammo bar" and a.args.grpBoss.name == "Boss ammo" and a.args.grpCount.name == "Ammo count", "card names")
ok(a.args.grpBar.inline and a.args.grpBoss.inline and a.args.grpCount.inline, "cards are inline")
ok(a.args.grpBar.order < a.args.grpBoss.order and a.args.grpBoss.order < a.args.grpCount.order, "card order")

local B, S, N = a.args.grpBar.args, a.args.grpBoss.args, a.args.grpCount.args
ok(keys(B) == "ammoBar,ammoBarIconSize,ammoBarOpen", "bar rows, got " .. keys(B))
ok(keys(S) == "ammoBackAfter,ammoBoss,ammoBossCountdown,ammoBossDungeon,ammoBossId,ammoEverydayId", "boss rows, got " .. keys(S))
ok(keys(N) == "ammoLowBoss,ammoLowCount,ammoLowWarn", "count rows, got " .. keys(N))

local names = {
  { B.ammoBar, "toggle", "Ammo bar" }, { B.ammoBarOpen, "select", "Opens" }, { B.ammoBarIconSize, "range", "Icon size" },
  { S.ammoBoss, "toggle", "Load boss ammo on a pull" }, { S.ammoBossId, "select", "Boss ammo" },
  { S.ammoEverydayId, "select", "Everyday ammo" }, { S.ammoBossCountdown, "toggle", "Pull countdown counts" },
  { S.ammoBossDungeon, "toggle", "Dungeon bosses too" }, { S.ammoBackAfter, "toggle", "Back to everyday after" },
  { N.ammoLowWarn, "toggle", "Low ammo warning" }, { N.ammoLowCount, "range", "Warn below" },
  { N.ammoLowBoss, "toggle", "Warn for boss ammo too" },
}
for _, e in ipairs(names) do
  ok(e[1] and e[1].type == e[2] and e[1].name == e[3], "row " .. e[3])
  if e[1] and e[2] == "toggle" then
    ok(not e[3]:match("^Show") and not e[3]:match("^Enable") and not e[3]:match("^Toggle") and #e[3] <= 40, "UX name " .. e[3])
  end
end
ok(B.ammoBarOpen.values.hover and B.ammoBarOpen.values.click, "open modes")
ok(B.ammoBarIconSize.min == 20 and B.ammoBarIconSize.max == 48 and B.ammoBarIconSize.step == 1, "icon size range")
ok(N.ammoLowCount.min == 50 and N.ammoLowCount.max == 2000 and N.ammoLowCount.step == 50, "warn below range")

-- Profile rows read and write the profile.
local p = Nock.db.profile
p.ammoBar = false
B.ammoBar.set(nil, true)
ok(p.ammoBar == true and B.ammoBar.get() == true, "ammoBar writes the profile")
p.ammoLowCount = 500
ok(N.ammoLowCount.get() == 500, "warn below reads the profile")

-- The ammo picks: per character, keyed by item id, from what was seen.
local v = S.ammoBossId.values()
ok(v["2512"] == "Rough Arrow" and v["28053"] == "Wicked Arrow" and v["2516"] == "Light Shot" and v[""] == "None", "picker lists seen ammo + None")
S.ammoBossId.set(nil, "28053")
ok(Nock.db.char.ammoBossId == 28053 and p.ammoBossId == nil, "boss pick is per character")
ok(S.ammoBossId.get() == "28053", "boss pick reads back")
S.ammoBossId.set(nil, "")
ok(Nock.db.char.ammoBossId == false and S.ammoBossId.get() == "", "None clears it")
S.ammoEverydayId.set(nil, "2512")
ok(Nock.db.char.ammoEverydayId == 2512, "everyday pick is per character")

-- Card names within the UX limit.
for _, g in pairs(a.args) do ok(#g.name <= 32, "card name length " .. g.name) end

-- A second Apply changes nothing.
local before = keys(opts.args.ammo.args)
F.Apply(opts)
ok(opts.args.ammo and keys(opts.args.ammo.args) == before, "re-Apply is stable")

print(("forever_ammo_page_test: %d passed, %d failed"):format(pass, fail))
if fail > 0 then os.exit(1) end
