-- Tests/react_corner_gates_test.lua
-- Standalone LuaJIT tests for the React corner icons' visibility gates: only in combat, and open world / dungeons / raids per icon.
-- Run from the repo root: luajit Tests/react_corner_gates_test.lua

local pass, fail = 0, 0
local function ok(cond, name)
  if cond then pass = pass + 1
  else fail = fail + 1; print("FAIL: " .. name) end
end

-- Frame stub: records size, points, visibility.
local function newFrame()
  local f = { shown = false, points = {} }
  function f:SetSize(w, h) self.w, self.h = w, h end
  function f:SetWidth(w) self.w = w end
  function f:GetSize() return self.w, self.h end
  function f:ClearAllPoints() self.points = {} end
  function f:SetPoint(point, rel, relPoint, x, y) self.points[#self.points + 1] = { point, rel, relPoint, x, y } end
  function f:Show() self.shown = true end
  function f:Hide() self.shown = false end
  function f:IsShown() return self.shown end
  function f:SetMovable() end
  function f:SetClampedToScreen() end
  function f:RegisterForDrag() end
  function f:EnableMouse() end
  function f:SetScript() end
  function f:SetBackdropBorderColor() end
  f.icon = { SetVertexColor = function() end }
  return f
end

local locked = true
local painted = {}
local Nock = {
  db = { profile = {
    reactShowAspectIcon = true, reactShowMarkIcon = true,
    reactCornerIconSize = 42, reactCornerIconX = 30, reactCornerIconY = 50,
    reactAspectIconPos = false, reactMarkIconPos = false,
    reactAspectRectPos = false, reactMarkRectPos = false,
  } },
  Constants = { COLORS = { BORDER_UNLOCK = { 0, 1, 0, 1 } }, SpellID = { ASPECT_HAWK = 27044 } },
  parentFrame = newFrame(),
  API = { SpellIcon = function(id) return "icon" .. id end, SpellInfo = function() end },
  UI = {
    CreateReactSlot = function() return newFrame() end,
    SetReactSlotSize = function(slot, size) slot:SetSize(size, size) end,
    PaintReactSlot = function(slot, item) painted[slot] = { coords = item.coords, sub = item.sub, desat = item.desat } end,
    RegisterNudgeable = function() end,
  },
}
function Nock:NewModule(name)
  local m = { RegisterMessage = function() end }
  self._mods = self._mods or {}
  self._mods[name] = m
  return m
end
function Nock:GetModule(name) return self._mods and self._mods[name] end
function Nock.HudIsReact() return true end
function Nock.WizardHides() return false end
function Nock.IsLockedFor() return locked end

_G.LibStub = setmetatable({}, { __call = function() return { GetAddon = function() return Nock end } end })
_G.GetTime = function() return 100 end
_G.unpack = _G.unpack or table.unpack

local instanceKind = "none"
_G.IsInInstance = function() return instanceKind ~= "none", instanceKind end

dofile("UI/Frame_ReactCorners.lua")
local RC = Nock:GetModule("ReactCorners")
local p = Nock.db.profile

-- Pure gate.
do
  local G = RC.GateAllows
  ok(G({}, "aspect", false, "none") == true, "gate: unset keys = always shown")
  ok(G({ reactAspectIconCombatOnly = true }, "aspect", false, "none") == false, "gate: combat only hides out of combat")
  ok(G({ reactAspectIconCombatOnly = true }, "aspect", true, "none") == true, "gate: combat only shows in combat")
  ok(G({ reactAspectIconCombatOnly = true }, "mark", false, "none") == true, "gate: the aspect switch leaves the mark alone")
  local q = { reactMarkIconSolo = false, reactMarkIconParty = true, reactMarkIconRaid = false }
  ok(G(q, "mark", true, "none") == false, "gate: open world off")
  ok(G(q, "mark", true, "party") == true, "gate: dungeon on")
  ok(G(q, "mark", true, "raid") == false, "gate: raid off")
  ok(G(q, "mark", true, "pvp") == false, "gate: battlegrounds count as open world")
end

RC:OnInitialize()
local state = { player = { aspect = { icon = "hawk" }, inCombat = false }, target = {} }

p.reactAspectIconCombatOnly = true
p.reactMarkIconCombatOnly = true
RC:Refresh(state)
ok(not RC.aspect:IsShown() and not RC.mark:IsShown(), "refresh: combat only hides both out of combat")
state.player.inCombat = true
RC:Refresh(state)
ok(RC.aspect:IsShown() and RC.mark:IsShown(), "refresh: both show in combat")

p.reactMarkIconRaid = false
instanceKind = "raid"
RC:Refresh(state)
ok(RC.aspect:IsShown() and not RC.mark:IsShown(), "refresh: mark off in raids, aspect still on")
instanceKind = "party"
RC:Refresh(state)
ok(RC.mark:IsShown(), "refresh: mark back in a dungeon")

-- Unlocked: shown regardless, so the icons can be placed.
state.player.inCombat = false
instanceKind = "raid"
locked = false
RC:Refresh(state)
ok(RC.aspect:IsShown() and RC.mark:IsShown(), "refresh: unlocked ignores the gates")
locked = true
RC:Refresh(state)
ok(not RC.aspect:IsShown() and not RC.mark:IsShown(), "refresh: locked again, gates apply")

print(("react_corner_gates_test: %d passed, %d failed"):format(pass, fail))
os.exit(fail == 0 and 0 or 1)
