-- Forever/PetBuffBar.lua
-- The pet buffs bar's client container: every timed helpful aura on the pet, drawn by the client with its true countdown.

-- Pet auras are secret in combat and Frenzy procs off the pet's own crits,
-- so Nock cannot time them. Blizzard's aura container can: `/nock probe
-- frenzy` (2026-11-28) drew Mend Pet, Spirit Bond and Frenzy on `pet` in
-- combat. The container is built once at a reference size and scaled by the
-- view (UI/Frame_PetBuffs.lua); nothing is ever read back from a button and
-- nothing anchors TO the container (Forever/AuraRow.lua's rules).

local Nock = LibStub("AceAddon-3.0"):GetAddon("Nock")
local PB = {}
Nock.ForeverPetBuffBar = PB

PB.GROUP      = "pet"
PB.FILTER     = "HELPFUL"
PB.MAX_FRAMES = 8
-- Edge length the container is built at; the view scales it to its size.
PB.REF_ICON   = 26

-- Pure: timed buffs only. The buff row's cap: a permanent buff (Spirit Bond,
-- an aura) has no duration and stays out.
function PB.Filters()
  return { maxDuration = Nock.ForeverAuraRow.MAX_DURATION }
end

-- Build the container on `parent` (the bar). nil on a client without the
-- template or one that refuses the configuration: the bar then shows the
-- happiness face alone.
function PB.Create(parent, gap)
  local okc, c = pcall(CreateFrame, "AuraContainer", "NockPetBuffBar", parent, "CustomAuraContainerTemplate")
  if not okc or not c then return nil end
  local AU = _G.AnchorUtil or {}
  local axis, dir = AU.FlowLayoutAxis or {}, AU.FlowDirection or {}
  local sort, sdir = _G.AuraContainerSortMethod or {}, _G.AuraContainerSortDirection or {}
  local size = PB.REF_ICON
  local okb = pcall(function()
    c:SetUnit("pet")
    c:SetFlowLayoutAxis(axis.Horizontal or 0)
    c:SetFlowLayoutGrowthDirection(dir.Right or 1, dir.Down or -1)
    c:SetFlowLayoutAnchorPoint("BOTTOMLEFT")
    c:AddAuraGroup(PB.GROUP, PB.FILTER, {
      maxFrameCount = PB.MAX_FRAMES,
      candidateFilters = PB.Filters(),
      sortMethod = sort.Expiration or 4,
      sortDirection = sdir.Normal or 0,
      initializeFrame = function(b) Nock.ForeverAuraRow.Style(b, size) end,
      layout = { elementWidth = size, elementHeight = size, elementSpacing = gap },
    })
    c:SetEnabled(true)
    c:Show()
  end)
  if not okb then
    pcall(c.Hide, c)
    return nil
  end
  return c
end

-- Every button the container built (a re-inset after a scale change).
function PB.EachButton(c, fn)
  if not c then return end
  pcall(function()
    for i = 1, PB.MAX_FRAMES do
      local b = c:GetAuraGroupFrame(PB.GROUP, i)
      if b then fn(b) end
    end
  end)
end

-- A new pet: the container follows the unit's aura events, not the token
-- moving to another pet, so it re-reads (the sting lesson, 2026-09-30).
function PB.Reread(c)
  if c then pcall(c.UpdateAllAuras, c) end
end
