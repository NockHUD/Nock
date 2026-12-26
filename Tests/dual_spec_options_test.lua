-- Tests/dual_spec_options_test.lua
-- Profiles -> Dual spec tab: a sibling of the AceDB rows, hidden on one spec, rows driving Core/DualSpec.lua.
-- Run from the repo root: luajit Tests/dual_spec_options_test.lua

local pass, fail = 0, 0
local function ok(cond, name)
  if cond then pass = pass + 1
  else fail = fail + 1; print("FAIL: " .. name) end
end

local Nock, _, root = dofile("Tests/lib/options_harness.lua")({})
dofile("Core/DualSpec.lua")

local G = "Player-93-0ABC"
local active, groups = 1, 2
Nock.API.ActiveSpecGroup = function() return active end
Nock.API.NumSpecGroups = function() return groups end
Nock.CharIdentity = { adopted = true, guid = G }
local db = Nock.db
db.sv = { profiles = { Default = {}, Melee = {}, Ranged = {} } }
db.keys = { profile = "Default" }
function db:GetProfiles() return { "Default", "Melee", "Ranged" } end
function db:SetProfile(n) self.keys.profile = n end

local profiles = root.args.profiles
local tab = profiles and profiles.args.dualSpec
ok(tab and tab.type == "group" and tab.name == "Dual spec", "Profiles has a Dual spec tab")
ok(tab.order > profiles.args.manage.order and tab.order < profiles.args.sharing.order, "between profiles and sharing")

local grp = tab.args.grpDualSpec
local on, prim, sec = grp.args.dualSpecEnabled, grp.args.dualSpecPrimary, grp.args.dualSpecSecondary
ok(on and on.type == "toggle" and on.name == "Profile per spec", "toggle row")
ok(prim and prim.type == "select" and sec and sec.type == "select", "two profile pickers")

local function call(v, ...) if type(v) == "function" then return v(...) end return v end
ok(call(tab.hidden) == false, "shown with two spec groups")
groups = 1
ok(call(tab.hidden) == true, "hidden with one spec group")
groups = 2

ok(call(prim.name) == "Primary spec (active)" and call(sec.name) == "Secondary spec", "labels mark the active spec")
ok(call(prim.disabled) == true, "pickers disabled while off")
local vals = call(prim.values)
ok(vals.Melee == "Melee" and vals.Ranged == "Ranged" and vals.Default == "Default", "values = profiles, key == value")

on.set(nil, true)
ok(on.get() == true and Nock.DualSpec.IsEnabled(db, G), "toggle turns it on")
ok(prim.get() == "Default" and sec.get() == "Default", "both slots start on the current profile")
sec.set(nil, "Ranged")
ok(sec.get() == "Ranged" and db.keys.profile == "Default", "secondary pick stores only")
prim.set(nil, "Melee")
ok(db.keys.profile == "Melee", "primary pick switches now (it's active)")

Nock.CharIdentity.guid = nil
ok(call(on.disabled) == true, "no GUID yet: disabled")

print(("dual_spec_options_test: %d passed, %d failed"):format(pass, fail))
if fail > 0 then os.exit(1) end
