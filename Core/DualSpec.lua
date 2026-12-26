-- Core/DualSpec.lua
-- Profile per spec: a GUID-keyed book of which profile each talent group uses, and when a respec switches.

-- Kept in db.sv.dualSpecByGuid[guid] = { enabled = bool, [1] = profile, [2] = profile },
-- not under AceDB's character key, for the reason Core/CharIdentity.lua gives.
-- No events here: Core/Core.lua feeds the active group in.

local Nock = LibStub("AceAddon-3.0"):GetAddon("Nock")
local DS = {}
Nock.DualSpec = DS

DS.LABELS = { "Primary spec", "Secondary spec" }
local GROUPS = 2

local function profileExists(db, name)
  if type(name) ~= "string" then return false end
  return name == "Default" or (type(db.sv.profiles) == "table" and db.sv.profiles[name] ~= nil)
end

-- The character's entry, or nil; create = true makes one.
local function entry(db, guid, create)
  if not guid then return nil end
  local sv = db.sv
  local book = sv.dualSpecByGuid
  if type(book) ~= "table" then
    if not create then return nil end
    book = {}
    sv.dualSpecByGuid = book
  end
  local e = book[guid]
  if type(e) ~= "table" then
    if not create then return nil end
    e = {}
    book[guid] = e
  end
  return e
end

function DS.IsEnabled(db, guid)
  local e = entry(db, guid)
  return (e and e.enabled) and true or false
end

-- Turning it on fills every empty slot with the current profile, so it never
-- switches anything by itself. Turning it off keeps the slots.
function DS.SetEnabled(db, guid, on)
  local e = entry(db, guid, true)
  if not e then return end
  e.enabled = on and true or false
  if not on then return end
  for g = 1, GROUPS do
    if not profileExists(db, e[g]) then e[g] = db.keys.profile end
  end
end

-- The slot's profile; a slot naming a deleted profile is cleared.
function DS.SlotProfile(db, guid, group)
  local e = entry(db, guid)
  if not e or type(group) ~= "number" then return nil end
  local name = e[group]
  if name ~= nil and not profileExists(db, name) then
    e[group] = nil
    return nil
  end
  return name
end

-- Picking the active spec's profile switches to it now.
function DS.SetSlot(db, guid, group, name, active)
  local e = entry(db, guid, true)
  if not e or type(group) ~= "number" or not profileExists(db, name) then return end
  e[group] = name
  if e.enabled and group == active and db.keys.profile ~= name then db:SetProfile(name) end
end

-- After a respec or at login: the profile switched to, or nil.
function DS.Apply(db, guid, active)
  if type(active) ~= "number" or not DS.IsEnabled(db, guid) then return nil end
  local name = DS.SlotProfile(db, guid, active)
  if not name or db.keys.profile == name then return nil end
  db:SetProfile(name)
  return name
end

-- Any profile change while on (Profiles page, wizard, import, our own Apply)
-- becomes the active spec's choice.
function DS.NoteProfileChanged(db, guid, active, name)
  if type(active) ~= "number" or not DS.IsEnabled(db, guid) or type(name) ~= "string" then return nil end
  entry(db, guid)[active] = name
end
