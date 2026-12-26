-- Tests/profiles_page_test.lua
-- Profiles page: Nock's own rows instead of AceDBOptions' stock ones, and starter profiles filtered per client.
-- Run from the repo root: luajit Tests/profiles_page_test.lua

local pass, fail = 0, 0
local function ok(cond, name)
  if cond then pass = pass + 1
  else fail = fail + 1; print("FAIL: " .. name) end
end
local function call(v, ...) if type(v) == "function" then return v(...) end return v end

local Nock, W, root = dofile("Tests/lib/options_harness.lua")({})
local db = Nock.db
local names = { "Default", "Melee", "Ranged" }
local log = {}
db.keys = { profile = "Melee" }
function db:GetCurrentProfile() return self.keys.profile end
function db:GetProfiles() return names end
function db:SetProfile(n) self.keys.profile = n; log[#log + 1] = "set " .. n end
function db:CopyProfile(n) log[#log + 1] = "copy " .. n end
function db:DeleteProfile(n) log[#log + 1] = "delete " .. n end
function db:ResetProfile() log[#log + 1] = "reset" end
local function last() return log[#log] end

local page = root.args.profiles.args
ok(page.stock == nil, "the stock AceDB rows are gone")
ok(page.manage and page.manage.name == "Profiles", "our own Profiles tab")
local cur, house = page.manage.args.grpCurrent.args, page.manage.args.grpManage.args

ok(cur.profileActive.get() == "Melee", "active profile shown")
local v = call(cur.profileActive.values)
local n = 0; for k, x in pairs(v) do n = n + 1; ok(k == x, "key == value: " .. k) end
ok(n == 3, "only profiles that exist: no realm or class suggestions")
cur.profileActive.set(nil, "Ranged")
ok(last() == "set Ranged", "picking switches")

cur.profileNew.set(nil, "  Raid  ")
ok(last() == "set Raid", "new profile: trimmed and switched to")
local before = #log
cur.profileNew.set(nil, "   ")
ok(#log == before, "a blank name does nothing")

db.keys.profile = "Melee"
for _, key in ipairs({ "profileCopy", "profileDelete" }) do
  local vals = call(house[key].values)
  ok(vals.Melee == nil and vals.Default and vals.Ranged, key .. ": the current profile is not offered")
  ok(call(house[key].disabled) == false, key .. ": usable with another profile")
end
house.profileCopy.set(nil, "Ranged");   ok(last() == "copy Ranged", "copy")
house.profileDelete.set(nil, "Ranged"); ok(last() == "delete Ranged", "delete")
house.profileReset.func();              ok(last() == "reset", "reset")
for _, key in ipairs({ "profileCopy", "profileDelete", "profileReset" }) do
  ok(type(call(house[key].confirm)) == "string", key .. " asks first")
end
ok(call(house.profileReset.confirm):find("Melee", 1, true), "the reset prompt names the profile")
names = { "Melee" }
ok(call(house.profileCopy.disabled) and call(house.profileDelete.disabled), "nothing else to copy or delete: greyed")

-- The window draws two cards with no loose description rows.
W.SetMode("simple")
local pg = W.Page(root.args.profiles, { "profiles" }, "Nock")
local cards = W.Cards(pg.tabs[1], "Nock")
ok(pg.tabs[1].key == "manage" and #cards == 2, "Simple shows the tab with both cards")

-- Starter profiles per client.
dofile("Core/ProfileShare.lua")
local PS = Nock.ProfileShare
local list = { { key = "a" }, { key = "b", flavor = "tbc" }, { key = "c", flavor = "forever" } }
local t, f = PS.BundledFor(list, false), PS.BundledFor(list, true)
ok(#t == 2 and t[1].key == "a" and t[2].key == "b", "TBC: untagged and tbc bundles")
ok(#f == 1 and f[1].key == "c", "Forever: forever bundles only")
ok(#PS.BundledFor(nil, true) == 0, "no list: none")

Nock.BundledProfiles = { { key = "yaxal", name = "Yaxal", author = "Yaxal", flavor = "tbc", data = "" } }
local function starter(forever)
  Nock.Flavor.forever = forever
  Nock:RegisterOptions()
  return Nock.optionsTable.args.profiles.args.sharing.args.grpStarter
end
ok(starter(false).args.bundle_yaxal_apply and not call(starter(false).hidden), "TBC keeps the Yaxal starter")
local fs = starter(true)
ok(fs.args.bundle_yaxal_apply == nil and call(fs.hidden) == true, "Forever: no TBC starter, no empty card")
Nock.Flavor.forever = false

print(("profiles_page_test: %d passed, %d failed"):format(pass, fail))
if fail > 0 then os.exit(1) end
