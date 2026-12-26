-- Forever/AppelEnv.lua
-- The few AppelSwingsForever helpers its copied tracking code (Forever/TrackDetect.lua, Forever/TrackNames.lua) calls, done the Nock way.

local Nock = LibStub("AceAddon-3.0"):GetAddon("Nock")

local function Hidden(v) return issecretvalue ~= nil and issecretvalue(v) end

local env = { core = {}, swing = {} }
Nock.AppelEnv = env

-- Handlers per event; each runs on its own, an error is reported and the rest still run.
local handlers, unitHandlers = {}, {}
local frame, unitFrame
local function Run(list, ...)
  if not list then return end
  for i = 1, #list do
    local ok, err = pcall(list[i], ...)
    if not ok then
      local h = geterrorhandler and geterrorhandler()
      if h then h(err) end
    end
  end
end
local function Frames()
  if frame or not CreateFrame then return end
  frame = CreateFrame("Frame")
  frame:SetScript("OnEvent", function(_, event, ...) Run(handlers[event], ...) end)
  unitFrame = CreateFrame("Frame")
  unitFrame:SetScript("OnEvent", function(_, event, ...) Run(unitHandlers[event], ...) end)
end

function env.core.RegisterEvent(event, fn)
  Frames()
  local list = handlers[event]
  if not list then
    list = {}
    handlers[event] = list
    if frame then pcall(frame.RegisterEvent, frame, event) end
  end
  list[#list + 1] = fn
end

-- Player-only unit events: the handler gets the event's own arguments (the unit first).
function env.core.RegisterPlayerEvent(event, fn)
  Frames()
  local list = unitHandlers[event]
  if not list then
    list = {}
    unitHandlers[event] = list
    if unitFrame then pcall(unitFrame.RegisterUnitEvent, unitFrame, event, "player") end
  end
  list[#list + 1] = fn
end

-- The tests fire events through this.
function env.Fire(event, ...)
  Run(handlers[event], ...)
  Run(unitHandlers[event], ...)
end

function env.core.SpellText(id, en)
  local ids = type(id) == "table" and id or { id }
  for i = 1, #ids do
    if C_Spell and C_Spell.GetSpellName then
      local ok, n = pcall(C_Spell.GetSpellName, ids[i])
      if ok and not Hidden(n) and type(n) == "string" then return n end
    end
  end
  return en
end

function env.core.Off()
  local x, y = UIParent and UIParent:GetLeft(), UIParent and UIParent:GetBottom()
  local function Plain(v) return type(v) == "number" and not Hidden(v) and v or 0 end
  return Plain(x), Plain(y)
end

-- Your target's nameplate token (nil if none or hidden).
function env.swing.TargetPlate()
  if not (UnitExists and UnitIsUnit) then return nil end
  for i = 1, 40 do
    local u = "nameplate" .. i
    local okE, e = pcall(UnitExists, u)
    if okE and not Hidden(e) and e == true then
      local ok, same = pcall(UnitIsUnit, u, "target")
      if ok and not Hidden(same) and same == true then return u end
    end
  end
end

-- Still feigned, by the aura: only a plain answer counts.
local FEIGN_DEATH = 5384
function env.swing.Feigning()
  local A = C_UnitAuras and C_UnitAuras.GetPlayerAuraBySpellID
  if not A then return false end
  local ok, a = pcall(A, FEIGN_DEATH)
  if not ok or Hidden(a) then return false end
  return type(a) == "table"
end

-- The copied code's notes, newest last, for /nock trackdiag.
env.notes = {}
local NOTES_MAX = 40
function env.swing.NoteKey(_, text)
  local n = env.notes
  n[#n + 1] = string.format("%.2f %s", GetTime and GetTime() or 0, tostring(text))
  while #n > NOTES_MAX do table.remove(n, 1) end
end

-- Learned words, models and the name join: per character, out of profiles.
function env.DB()
  local db = Nock.db and Nock.db.char
  if not db then return nil end
  if type(db.trackDetect) ~= "table" then db.trackDetect = {} end
  return db.trackDetect
end
