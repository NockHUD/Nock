-- UI/Frame_PetBuffs.lua
-- The pet buffs bar (Forever): the pet's happiness face, then every timed buff on the pet drawn by the client; movable, on by default.

-- User request 2026-11-29: pet buffs become a feature of their own instead of
-- the buff row's small pet line. The face is Nock's own slot (from
-- state.petFace, Forever/Buffs.lua); the buffs are a client container
-- (Forever/PetBuffBar.lua) centred on the bar's bottom edge -- its width is
-- secret, but the client centres a frame anchored by its bottom centre. The
-- bar is as wide as the buff row and stacks on it by default (user,
-- 2026-11-29), so both rows centre on one line; the face sits at the bar's
-- left edge (nothing may anchor to the container). While the bar is on, the
-- buff row leaves its pet line out (Nock.UI.PetBuffBarOn).

local Nock = LibStub("AceAddon-3.0"):GetAddon("Nock")
local PetBuffs = Nock:NewModule("PetBuffsView", "AceEvent-3.0")
local C = Nock.Constants

PetBuffs.refreshInterval = 0.1

local GAP = 2
local SIZE_DEFAULT, SIZE_MIN, SIZE_MAX = 22, 16, 40
local KEY = "petbuffs"

local function profile() return (Nock.db and Nock.db.profile) or {} end

-- Pure: is the bar on? Forever only.
function PetBuffs.Enabled(p)
  return (Nock.Flavor and Nock.Flavor.forever and p and p.petBuffBar ~= false) and true or false
end

-- Pure: the bar's icon edge, clamped; junk -> the default.
function PetBuffs.IconSize(p)
  local v = tonumber(p and p.petBuffIconSize)
  if not v then return SIZE_DEFAULT end
  if v < SIZE_MIN then return SIZE_MIN end
  if v > SIZE_MAX then return SIZE_MAX end
  return v
end

-- The buff row asks this (modules never call each other's internals).
Nock.UI = Nock.UI or {}
function Nock.UI.PetBuffBarOn(p) return PetBuffs.Enabled(p) end

local function inCombat() return (InCombatLockdown and InCombatLockdown()) and true or false end

-- The buff row's width in the bar's own units (either may be scaled); nil
-- before the row exists or is sized.
local function rowWidth(f)
  local rb = _G.NockReactBuffs
  local w = rb and rb:GetWidth()
  if not (w and w > 0) then return nil end
  local es, own = rb:GetEffectiveScale(), f:GetEffectiveScale()
  if not (es and own and own > 0) then return w end
  return w * es / own
end

function PetBuffs:OnInitialize()
  if not (Nock.Flavor and Nock.Flavor.forever) then return end
  local size = PetBuffs.IconSize(profile())
  local f = CreateFrame("Frame", "NockPetBuffs", Nock.parentFrame)
  f:SetMovable(true)
  f:SetClampedToScreen(true)
  f:RegisterForDrag("LeftButton")
  f:SetScript("OnDragStart", function(fr) if not Nock.IsLockedFor(KEY) then fr:StartMoving() end end)
  f:SetScript("OnDragStop", function(fr)
    fr:StopMovingOrSizing()
    local point, _, relPoint, x, y = fr:GetPoint()
    Nock.db.profile.petBuffPosition = { point = point, relPoint = relPoint, x = x, y = y }
    PetBuffs:ApplyPosition()
  end)
  f:Hide()
  self.frame = f

  -- Unlock footprint, as on the buff row.
  local editBG = CreateFrame("Frame", nil, f, "BackdropTemplate")
  editBG:SetAllPoints(f)
  editBG:SetFrameLevel(math.max(0, f:GetFrameLevel() - 1))
  Nock.UI.ApplyBackdrop(editBG)
  editBG:SetBackdropColor(0, 0, 0, 0.25)
  editBG:SetBackdropBorderColor(unpack(C.COLORS.BORDER_UNLOCK))
  editBG:Hide()
  self.editBG = editBG

  self.face = Nock.UI.CreateReactSlot(f, "NockPetBuffFace", size)
  self._faceItem = { exp = 0, dur = 0 }
  -- Placeholders while unlocked: the buffs this bar is for.
  local RB = C.REACT_BUFFS
  local ids = { RB.MEND_PET, RB.FEED_PET, RB.FRENZY }
  self.preview, self._previewItems = {}, {}
  for i = 1, #ids do
    self.preview[i] = Nock.UI.CreateReactSlot(f, "NockPetBuffPreview" .. i, size)
    self._previewItems[i] = { icon = Nock.API.SpellIcon(ids[i]) or 134400, exp = 0, dur = 0 }
  end

  self.container = Nock.ForeverPetBuffBar.Create(f, GAP)

  Nock.UI.RegisterNudgeable(f, {
    key     = KEY,
    label   = "Pet buffs bar",
    get     = function() return Nock.db.profile.petBuffPosition end,
    set     = function(pos)
      Nock.db.profile.petBuffPosition = pos
      PetBuffs:ApplyPosition()
    end,
    default = function() return false end,
    -- The default anchor is relative to the buff row: seeded through
    -- GetPoint() and re-applied against UIParent it flung the bar into the
    -- screen corner. Seed from where the bar actually is instead.
    capture = function()
      local l, b = f:GetLeft(), f:GetBottom()
      if not (l and b) then return nil end
      return { point = "BOTTOMLEFT", relPoint = "BOTTOMLEFT", x = l, y = b }
    end,
  })

  self:ApplyLayout()
  self:ApplyPosition()
  self:ApplyLock()
  self:RegisterEvent("UNIT_PET", "OnPetChanged")
  self:RegisterEvent("PLAYER_ENTERING_WORLD", "OnPetChanged")
  self:RegisterEvent("PLAYER_REGEN_ENABLED", "OnRegenEnabled")
  self:RegisterMessage("NOCK_VISUALS_CHANGED", "ApplyLayout")
  self:RegisterMessage("NOCK_LOCK_CHANGED", "ApplyLock")
  self:RegisterMessage("NOCK_POSITION_RESET", "ApplyPosition")
end

-- Sizes and places the face, the placeholders and the container. The
-- container is scaled, never relaid (it has no relayout call), and only out
-- of combat; a change made in combat lands at PLAYER_REGEN_ENABLED.
function PetBuffs:ApplyLayout()
  local f = self.frame
  if not f then return end
  local size = PetBuffs.IconSize(profile())
  self._size = size
  local w = rowWidth(f) or (1 + Nock.ForeverPetBuffBar.MAX_FRAMES) * (size + GAP)
  self._w = w
  f:SetSize(w, size)
  Nock.UI.SetReactSlotSize(self.face, size)
  self.face:ClearAllPoints()
  self.face:SetPoint("BOTTOMLEFT", f, "BOTTOMLEFT", 0, 0)
  -- placeholders centred, the way the client centres its buttons
  local n = #self.preview
  local x0 = (w - (n * size + (n - 1) * GAP)) / 2
  for i, s in ipairs(self.preview) do
    Nock.UI.SetReactSlotSize(s, size)
    s:ClearAllPoints()
    s:SetPoint("BOTTOMLEFT", f, "BOTTOMLEFT", x0 + (i - 1) * (size + GAP), 0)
  end
  self:ApplyContainerScale()
end

function PetBuffs:ApplyContainerScale()
  local c = self.container
  if not c then return end
  if inCombat() then
    self._scalePending = true
    return
  end
  self._scalePending = false
  local size = self._size or SIZE_DEFAULT
  local scale = size / Nock.ForeverPetBuffBar.REF_ICON
  pcall(function()
    c:SetScale(scale)
    c:ClearAllPoints()
    c:SetPoint("BOTTOM", self.frame, "BOTTOM", 0, 0)
  end)
  -- the buttons' one-pixel edge is measured at their scale
  local AR = Nock.ForeverAuraRow
  if AR and AR.Inset then Nock.ForeverPetBuffBar.EachButton(c, AR.Inset) end
end

function PetBuffs:ApplyPosition()
  local f = self.frame
  if not f then return end
  local pos = profile().petBuffPosition
  f:ClearAllPoints()
  if type(pos) == "table" and pos.point then
    f:SetPoint(pos.point, UIParent, pos.relPoint or pos.point, pos.x or 0, pos.y or 0)
  elseif _G.NockReactBuffs then
    f:SetPoint("BOTTOM", _G.NockReactBuffs, "TOP", 0, GAP)
  else
    f:SetPoint("CENTER", UIParent, "CENTER", 0, -100)
  end
end

function PetBuffs:ApplyLock()
  if not self.frame then return end
  self.frame:EnableMouse(not Nock.IsLockedFor(KEY))
end

function PetBuffs:OnPetChanged(event, unit)
  if event == "UNIT_PET" and unit ~= "player" then return end
  Nock.ForeverPetBuffBar.Reread(self.container)
end

function PetBuffs:OnRegenEnabled()
  if self._scalePending then self:ApplyContainerScale() end
end

function PetBuffs:Refresh(state)
  local f = self.frame
  if not f then return end
  local p = profile()
  if not PetBuffs.Enabled(p) or Nock.WizardHides(KEY) then
    if f:IsShown() then f:Hide() end
    return
  end
  local preview = Nock.EditPreview(KEY)
  local petOut = Nock.Flavor.Plain(UnitExists and UnitExists("pet")) == true
  if not (preview or petOut) then
    if f:IsShown() then f:Hide() end
    return
  end
  -- Keep the buff row's width (React width slider, mode switch, a cold
  -- login before the row is sized). Two reads and a compare per tick.
  local w = rowWidth(f)
  if w and w ~= self._w then self:ApplyLayout() end
  if not f:IsShown() then
    f:Show()
    -- The UNIT_PET re-read of a re-summon ran while the bar was hidden.
    Nock.ForeverPetBuffBar.Reread(self.container)
  end

  -- Edit preview: placeholders after the face; the client's buttons step
  -- aside (out of combat only -- in combat the container is left alone).
  if preview ~= self._preview then
    self._preview = preview
    self.editBG:SetShown(preview)
    for i, s in ipairs(self.preview) do
      if preview then Nock.UI.PaintReactSlot(s, self._previewItems[i], GetTime()) end
      s:SetShown(preview)
    end
    self._containerShown = nil
  end
  local c = self.container
  if c and self._containerShown ~= (not preview) and not inCombat() then
    self._containerShown = not preview
    pcall(c.SetShown, c, not preview)
  end

  -- The happiness face (in combat, pet out, not Happy: Forever/Buffs.lua).
  local face = state.petFace
  if face then
    local it = self._faceItem
    it.icon, it.coords = state.petFaceTex, face
    Nock.UI.PaintReactSlot(self.face, it, GetTime())
    if not self.face:IsShown() then self.face:Show() end
  elseif self.face:IsShown() then
    self.face:Hide()
  end
end
