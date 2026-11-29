-- Tests/forever_pet_buff_bar_test.lua
-- Forever/PetBuffBar.lua: the pet buffs bar's client container -- every timed helpful aura on the pet, drawn by the client.
-- Run from the repo root: luajit Tests/forever_pet_buff_bar_test.lua

local pass, fail = 0, 0
local function ok(c, n) if c then pass = pass + 1 else fail = fail + 1; print("FAIL: " .. n) end end

local styled = {}
local Nock = {
  ForeverAuraRow = {
    MAX_DURATION = 60,
    Style = function(b, size) styled[#styled + 1] = { b, size } end,
  },
}
_G.LibStub = function() return { GetAddon = function() return Nock end } end
_G.AnchorUtil = { FlowLayoutAxis = { Horizontal = 0, Vertical = 1 }, FlowDirection = { Down = -1, Left = -1, Right = 1, Up = 1 } }
_G.AuraContainerSortMethod = { Default = 0, Expiration = 4 }
_G.AuraContainerSortDirection = { Normal = 0, Reverse = 1 }

local Frame = {}
Frame.__index = Frame
function Frame:SetUnit(u) self.unit = u end
function Frame:SetFlowLayoutAxis(a) self.axis = a end
function Frame:SetFlowLayoutGrowthDirection(h, v) self.grow = { h, v } end
function Frame:SetFlowLayoutAnchorPoint(p) self.flowAnchor = p end
function Frame:AddAuraGroup(k, f, o) self.groups = self.groups or {}; self.groups[#self.groups + 1] = { key = k, filter = f, opts = o } end
function Frame:UpdateAllAuras() self.reread = (self.reread or 0) + 1 end
function Frame:SetEnabled(e) self.enabled = e end
function Frame:Show() self.shown = true end
function Frame:Hide() self.shown = false end

local created = {}
local function newFrame(kind, name, parent, template)
  local f = setmetatable({ kind = kind, name = name, parent = parent, template = template }, Frame)
  created[#created + 1] = f
  return f
end
_G.CreateFrame = newFrame

dofile("Forever/PetBuffBar.lua")
local PB = Nock.ForeverPetBuffBar
ok(PB and PB.GROUP == "pet" and PB.FILTER == "HELPFUL" and PB.MAX_FRAMES == 8 and PB.REF_ICON == 26, "module constants")
ok(PB.Filters().maxDuration == 60 and PB.Filters().includeSpellIDs == nil, "filters: the row's duration cap, no id list")

-- Create: one container on the pet, every timed helpful aura, growing right.
local bar = { name = "bar" }
local c = PB.Create(bar, 2)
ok(c and c.kind == "AuraContainer" and c.template == "CustomAuraContainerTemplate" and c.parent == bar and c.name == "NockPetBuffBar",
   "a named container on the bar")
ok(c.unit == "pet" and #c.groups == 1 and c.groups[1].key == "pet" and c.groups[1].filter == "HELPFUL", "the pet's helpful auras, one group")
local o = c.groups[1].opts
ok(o.maxFrameCount == 8 and o.candidateFilters.maxDuration == 60 and o.candidateFilters.includeSpellIDs == nil,
   "up to 8 buttons, 60 s cap (Spirit Bond and other permanent buffs stay out)")
ok(o.sortMethod == 4 and o.sortDirection == 0, "soonest-ending first")
ok(o.layout.elementWidth == 26 and o.layout.elementHeight == 26 and o.layout.elementSpacing == 2, "built at the reference size")
ok(c.axis == 0 and c.grow[1] == 1 and c.flowAnchor == "BOTTOMLEFT", "grows to the right from its bottom-left")
ok(c.enabled == true and c.shown == true, "enabled and shown")
local b = {}
o.initializeFrame(b)
ok(styled[1] and styled[1][1] == b and styled[1][2] == 26, "a button is styled like the buff row's, at the reference size")

-- Every button the container built (for a re-inset after a scale change).
do
  local bs = { {}, {} }
  local fc = { GetAuraGroupFrame = function(_, k, i) return k == "pet" and bs[i] or nil end }
  local seen = {}
  PB.EachButton(fc, function(x) seen[#seen + 1] = x end)
  ok(#seen == 2 and seen[1] == bs[1] and seen[2] == bs[2], "each button of the pet group")
  PB.EachButton({ GetAuraGroupFrame = function() error("refused") end }, function() end)
  PB.EachButton(nil, function() end)
  ok(true, "a refused or missing container does not throw")
end

-- Re-read: guarded.
PB.Reread(c)
ok(c.reread == 1, "re-read asks the container")
c.UpdateAllAuras = function() error("refused") end
PB.Reread(c)
PB.Reread(nil)
ok(true, "a refused or missing container does not throw")

-- A client without the template, or one refusing the configuration.
_G.CreateFrame = function() error("unknown template") end
ok(PB.Create(bar, 2) == nil, "no template -> nil")
local refused
_G.CreateFrame = function(kind, ...)
  local f = newFrame(kind, ...)
  refused = f
  f.AddAuraGroup = function() error("nope") end
  return f
end
ok(PB.Create(bar, 2) == nil and refused.shown == false, "refused configuration -> nil, hidden")

print(("forever_pet_buff_bar: %d passed, %d failed"):format(pass, fail))
os.exit(fail == 0 and 0 or 1)
