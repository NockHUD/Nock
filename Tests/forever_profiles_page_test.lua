-- Tests/forever_profiles_page_test.lua
-- Forever: Profiles is one page (no tabs) with Profile / Dual spec / Share cards; TBC keeps its tabs.
-- Run from the repo root: luajit Tests/forever_profiles_page_test.lua

local pass, fail = 0, 0
local function ok(cond, name)
  if cond then pass = pass + 1
  else fail = fail + 1; print("FAIL: " .. name) end
end
local function call(v, ...) if type(v) == "function" then return v(...) end return v end
local function keys(t)
  local out = {}
  for k, v in pairs(t) do if type(v) == "table" and v.type then out[#out + 1] = k end end
  table.sort(out)
  return table.concat(out, ",")
end

local Nock, W, opts = dofile("Tests/lib/options_harness.lua")()
dofile("Core/DualSpec.lua")
dofile("Config/OptionsForever.lua")
local F = Nock.OptionsForever

-- TBC (no Apply): the three tabs stay.
ok(keys(opts.args.profiles.args) == "dualSpec,manage,sharing", "TBC: tabs untouched")

F.Apply(opts)
local p = opts.args.profiles
ok(keys(p.args) == "grpDualSpec,grpProfile,grpShare,grpStarter", "Forever: cards only, got " .. keys(p.args))
for k, g in pairs(p.args) do ok(g.inline == true, k .. " is an inline card") end
ok(keys(p.args.grpProfile.args) == "profileActive,profileCopy,profileDelete,profileNew,profileReset", "Profile card rows")
ok(keys(p.args.grpDualSpec.args) == "dualSpecEnabled,dualSpecPrimary,dualSpecSecondary", "Dual spec card rows")
ok(keys(p.args.grpShare.args) == "shareBack,shareExport,shareImportPaste,shareWithPositions", "Share card rows (no macros switch, no info line)")
ok(p.args.grpProfile.name == "Profile" and p.args.grpDualSpec.name == "Dual spec" and p.args.grpShare.name == "Share", "card names")
local o = p.args.grpProfile.args
ok(o.profileActive.order < o.profileNew.order and o.profileNew.order < o.profileCopy.order
  and o.profileCopy.order < o.profileDelete.order and o.profileDelete.order < o.profileReset.order, "Profile rows in mockup order")
ok(p.args.grpDualSpec.order < p.args.grpProfile.order and p.args.grpProfile.order < p.args.grpShare.order, "card order: Dual spec first")

-- Dual spec card hides on one spec.
local groups = 1
Nock.API.NumSpecGroups = function() return groups end
ok(call(p.args.grpDualSpec.hidden) == true, "one spec: Dual spec card hidden")
groups = 2
ok(call(p.args.grpDualSpec.hidden) == false, "two specs: shown")

-- The back button names its target.
Nock.db.char.lastOwnProfile = "Test"
function Nock.db:GetProfiles() return { "Test", "Default" } end
ok(call(p.args.grpShare.args.shareBack.name) == "Back to 'Test'", "back button names the profile")
ok(call(p.args.grpShare.args.shareBack.hidden) == false, "back button shown while the profile exists")

-- The walker draws one page, no tabs.
W.SetMode("advanced")
local pg = W.Page(p, { "profiles" }, "Nock")
ok(#pg.tabs == 1 and pg.tabs[1].virtual == true, "one virtual tab: no tab bar")

-- Re-Apply (profile switch rebuild) changes nothing.
local before = keys(p.args) .. "|" .. keys(p.args.grpShare.args)
F.Apply(opts)
ok(keys(p.args) .. "|" .. keys(p.args.grpShare.args) == before, "re-Apply is a no-op")

print(("forever_profiles_page_test: %d passed, %d failed"):format(pass, fail))
if fail > 0 then os.exit(1) end
