-- Tests/dual_spec_test.lua
-- Core/DualSpec.lua: the GUID-keyed spec -> profile book and when a respec switches profile.
-- Run from the repo root: luajit Tests/dual_spec_test.lua

local pass, fail = 0, 0
local function ok(cond, name)
  if cond then pass = pass + 1
  else fail = fail + 1; print("FAIL: " .. name) end
end

local Nock = {}
_G.LibStub = function() return { GetAddon = function() return Nock end } end
dofile("Core/DualSpec.lua")
local DS = Nock.DualSpec

local G = "Player-93-0ABC"

local function newDb(current, book)
  local db = {
    sv = { profiles = { Default = {}, Melee = {}, Ranged = {} }, dualSpecByGuid = book },
    keys = { profile = current or "Default" },
  }
  function db:SetProfile(n)
    self.keys.profile = n
    self.switches = (self.switches or 0) + 1
  end
  return db
end

ok(DS.LABELS[1] == "Primary spec" and DS.LABELS[2] == "Secondary spec", "labels")

-- Off: inert.
local db = newDb()
ok(DS.IsEnabled(db, G) == false, "off by default")
ok(DS.Apply(db, G, 2) == nil and db.switches == nil, "off: respec never switches")
DS.NoteProfileChanged(db, G, 1, "Melee")
ok(DS.SlotProfile(db, G, 1) == nil, "off: a manual change writes no slot")

-- Enabling fills both slots with the current profile and switches nothing.
DS.SetEnabled(db, G, true, 1)
ok(DS.IsEnabled(db, G) == true, "enabled")
ok(DS.SlotProfile(db, G, 1) == "Default" and DS.SlotProfile(db, G, 2) == "Default", "enable fills both slots")
ok(db.switches == nil, "enable switches nothing")
ok(type(db.sv.dualSpecByGuid[G]) == "table", "stored under the GUID")

-- Picking the inactive spec's profile stores only; the active one switches.
DS.SetSlot(db, G, 2, "Ranged", 1)
ok(DS.SlotProfile(db, G, 2) == "Ranged" and db.keys.profile == "Default", "inactive slot: store only")
DS.SetSlot(db, G, 1, "Melee", 1)
ok(DS.SlotProfile(db, G, 1) == "Melee" and db.keys.profile == "Melee", "active slot: switch now")

-- Respec.
ok(DS.Apply(db, G, 2) == "Ranged" and db.keys.profile == "Ranged", "respec switches to the slot's profile")
local before = db.switches
ok(DS.Apply(db, G, 2) == nil and db.switches == before, "already there: no switch")
ok(DS.Apply(db, G, nil) == nil and db.switches == before, "unreadable spec group: no switch")

-- A manual change rebinds the active spec.
DS.NoteProfileChanged(db, G, 2, "Melee")
ok(DS.SlotProfile(db, G, 2) == "Melee", "manual change rebinds the active slot")
db.keys.profile = "Melee"
before = db.switches
ok(DS.Apply(db, G, 1) == nil and DS.Apply(db, G, 2) == nil and db.switches == before, "same profile both specs: nothing")
ok(DS.NoteProfileChanged(db, G, nil, "Ranged") == nil and DS.SlotProfile(db, G, 1) == "Melee"
  and DS.SlotProfile(db, G, 2) == "Melee", "unreadable spec group: manual change writes nothing")

-- A deleted profile clears its slot and never switches.
DS.SetSlot(db, G, 2, "Ranged", 1)
db.sv.profiles.Ranged = nil
before = db.switches
ok(DS.Apply(db, G, 2) == nil and db.keys.profile == "Melee" and db.switches == before, "deleted profile: no switch")
ok(DS.SlotProfile(db, G, 2) == nil and db.sv.dualSpecByGuid[G][2] == nil, "deleted profile: slot cleared")
DS.SetSlot(db, G, 2, "Nope", 2)
ok(db.keys.profile == "Melee", "picking a missing profile never switches")

-- Login in the secondary spec.
local db2 = newDb("Melee", { [G] = { enabled = true, "Melee", "Ranged" } })
ok(DS.Apply(db2, G, 2) == "Ranged" and db2.keys.profile == "Ranged", "login in secondary: switches")

-- Another character is untouched; off keeps the slots.
ok(DS.IsEnabled(db2, "Player-1-OTHER") == false, "other GUID: off")
DS.SetEnabled(db2, G, false)
ok(DS.Apply(db2, G, 1) == nil, "turned off: respec inert")
ok(DS.SlotProfile(db2, G, 1) == "Melee" and DS.SlotProfile(db2, G, 2) == "Ranged", "turned off: slots kept")
DS.SetEnabled(db2, G, true, 2)
ok(DS.SlotProfile(db2, G, 1) == "Melee" and DS.SlotProfile(db2, G, 2) == "Ranged", "re-enable keeps slots")

-- No GUID yet: everything is a no-op.
ok(DS.IsEnabled(db2, nil) == false and DS.Apply(db2, nil, 1) == nil, "nil GUID: inert")

print(("dual_spec_test: %d passed, %d failed"):format(pass, fail))
if fail > 0 then os.exit(1) end
