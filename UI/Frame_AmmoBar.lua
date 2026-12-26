-- UI/Frame_AmmoBar.lua
-- The ammo pop-out (WoW Forever): the loaded ammo and its count, with the other ammo in the bags flying out as secure /equip buttons, in combat too.

local Nock = LibStub("AceAddon-3.0"):GetAddon("Nock")
local C = Nock.Constants
local View = Nock:NewModule("AmmoBarView", "AceEvent-3.0")
View.refreshInterval = 0.1   -- counts and edges; 10 Hz is plenty

local MAX_SLOTS = 8
local EDGE = 2
local BORDER_IDLE = { 0, 0, 0, 1 }
local BORDER_BOSS = { 1, 0.7, 0.35, 1 }
local BORDER_LOW  = { 1, 0.48, 0.48, 1 }
local BOX_PAD = 4          -- the box's margin around the icons
local BOX_BG = { 0, 0, 0, 1 }
local BOX_EDGE = { 0, 0, 0, 1 }
local DIVIDER = { 0.22, 0.22, 0.22, 1 }   -- the 1 px line where the two boxes meet
local DIVIDER_INSET = 2                    -- black above and below it
local CLOSE_AFTER = 2      -- a pick out of combat closes the fly-out this much later

local function profile(k, d)
  local p = Nock.db and Nock.db.profile
  local v = p and p[k]
  if v == nil then return d end
  return v
end
local function inLockdown() return InCombatLockdown and InCombatLockdown() end

local function countText(n)
  n = tonumber(n) or 0
  if n >= 1000 then return ("%.1fk"):format(n / 1000) end
  return tostring(n)
end

-- Secure snippets. `owner` is the header; the fly-out is its frame ref.
-- Hover mode opens on entering any button and closes once the mouse is off
-- the header and all its children (IsUnderMouse(true)).
-- After a pick the fly-out stays shut (the "suppress" attribute) until the
-- mouse has left the bar, or moving over the slots would reopen it.
local ENTER = [[
  if owner:GetAttribute("mode") == "hover" and not owner:GetAttribute("suppress")
    and not owner:GetAttribute("empty") then
    owner:GetFrameRef("flyout"):Show()
  end
]]
local LEAVE = [[
  if not owner:IsUnderMouse(true) then
    owner:SetAttribute("suppress", nil)
    if owner:GetAttribute("mode") == "hover" then owner:GetFrameRef("flyout"):Hide() end
  end
]]
local MAIN_CLICK = [[
  if owner:GetAttribute("mode") == "click" and not owner:GetAttribute("empty") then
    local f = owner:GetFrameRef("flyout")
    if f:IsShown() then f:Hide() else f:Show() end
  end
]]
-- In combat the pick closes the fly-out at once (the restricted code has no
-- clock); out of combat PostClick closes it CLOSE_AFTER s later.
local SLOT_CLICK = [[
  if PlayerInCombat() then
    owner:GetFrameRef("flyout"):Hide()
    owner:SetAttribute("suppress", true)
  end
]]

local function newButton(self, name, parent)
  local b = CreateFrame("Button", name, parent, "SecureActionButtonTemplate")
  -- Release only: a press-and-release registration runs the click snippets
  -- twice (click mode would open and close the fly-out in one click, and a
  -- slot's close on the press would hide it before the release loads).
  b:RegisterForClicks("AnyUp")
  b:SetAttribute("useOnKeyDown", false)
  local edge = b:CreateTexture(nil, "BACKGROUND")
  edge:SetPoint("TOPLEFT", b, "TOPLEFT", -EDGE, EDGE)
  edge:SetPoint("BOTTOMRIGHT", b, "BOTTOMRIGHT", EDGE, -EDGE)
  edge:SetColorTexture(unpack(BORDER_IDLE))
  b.edge = edge
  local icon = b:CreateTexture(nil, "ARTWORK")
  icon:SetAllPoints(b)
  icon:SetTexCoord(0.07, 0.93, 0.07, 0.93)
  b.icon = icon
  -- Hover: a soft white wash over the icon, the button's own highlight layer
  -- (the client draws it on mouse-over, in combat too; no script).
  local hl = b:CreateTexture(nil, "HIGHLIGHT")
  hl:SetAllPoints(b)
  hl:SetColorTexture(1, 1, 1, 0.25)
  hl:SetBlendMode("ADD")
  b:SetHighlightTexture(hl)
  local count = b:CreateFontString(nil, "OVERLAY")
  count:SetPoint("BOTTOMRIGHT", b, "BOTTOMRIGHT", -1, 1)
  count:SetJustifyH("RIGHT")
  b.countText = count
  b:SetScript("OnEnter", function(btn)
    if not (GameTooltip and btn.itemId) then return end
    GameTooltip:SetOwner(btn, "ANCHOR_TOP")
    pcall(GameTooltip.SetHyperlink, GameTooltip, "item:" .. btn.itemId)
    GameTooltip:Show()
  end)
  b:SetScript("OnLeave", function() if GameTooltip then GameTooltip:Hide() end end)
  SecureHandlerWrapScript(b, "OnEnter", self.header, ENTER)
  SecureHandlerWrapScript(b, "OnLeave", self.header, LEAVE)
  return b
end

local function newBox(parent)
  local box = CreateFrame("Frame", nil, parent, "BackdropTemplate")
  box:SetFrameLevel(math.max(0, (parent:GetFrameLevel() or 1) - 1))
  Nock.UI.ApplyBackdrop(box)
  box:SetBackdropColor(unpack(BOX_BG))
  box:SetBackdropBorderColor(unpack(BOX_EDGE))
  box:EnableMouse(false)
  return box
end

function View:Build()
  -- Its own UIParent layer (the Aspect ring precedent): the secure buttons
  -- stay out of the HUD tree, and a hidden HUD doesn't take them along.
  local h = CreateFrame("Frame", "NockAmmoBar", UIParent, "SecureHandlerBaseTemplate")
  h:SetMovable(true)
  h:SetClampedToScreen(true)
  h:EnableMouse(false)
  h:RegisterForDrag("LeftButton")
  h:SetScript("OnDragStart", h.StartMoving)
  h:SetScript("OnDragStop", function(fr)
    fr:StopMovingOrSizing()
    local point, _, relPoint, x, y = fr:GetPoint()
    Nock.db.profile.ammoBarPosition = { point = point, relPoint = relPoint, x = x, y = y }
  end)
  h:Hide()
  self.header = h

  local fly = CreateFrame("Frame", "NockAmmoBarFlyout", h)
  fly:Hide()
  self.flyout = fly
  SecureHandlerSetFrameRef(h, "flyout", fly)

  self.box = newBox(h)
  self.box:SetPoint("TOPLEFT", h, "TOPLEFT", -BOX_PAD, BOX_PAD)
  self.box:SetPoint("BOTTOMRIGHT", h, "BOTTOMRIGHT", BOX_PAD, -BOX_PAD)
  -- The fly-out's box is its child: it shows and hides with it, in combat too.
  self.flyBox = newBox(fly)
  self.flyBox:SetPoint("TOPLEFT", fly, "TOPLEFT", BOX_PAD, 0)
  self.flyBox:SetPoint("BOTTOMRIGHT", fly, "BOTTOMRIGHT", 0, 0)
  -- One device pixel wide, on the fly-out's box so it shows only when open.
  local div = self.flyBox:CreateTexture(nil, "OVERLAY")
  div:SetColorTexture(unpack(DIVIDER))
  div:SetPoint("TOPLEFT", self.flyBox, "TOPLEFT", 0, -DIVIDER_INSET)
  div:SetPoint("BOTTOMLEFT", self.flyBox, "BOTTOMLEFT", 0, DIVIDER_INSET)
  if PixelUtil and PixelUtil.SetWidth then PixelUtil.SetWidth(div, 1) else div:SetWidth(1) end
  if div.SetSnapToPixelGrid then div:SetSnapToPixelGrid(true); div:SetTexelSnappingBias(0) end
  self.divider = div

  self.main = newButton(self, "NockAmmoBarMain", h)
  self.main:SetAllPoints(h)
  SecureHandlerWrapScript(self.main, "OnClick", h, MAIN_CLICK)
  self.slots = {}
  for i = 1, MAX_SLOTS do
    local b = newButton(self, "NockAmmoBarSlot" .. i, fly)
    b:SetAttribute("type", "macro")
    SecureHandlerWrapScript(b, "OnClick", h, SLOT_CLICK)
    b:HookScript("PostClick", function() View:ScheduleClose() end)
    b:Hide()
    self.slots[i] = b
  end

  Nock.UI.RegisterNudgeable(h, {
    key     = "ammoBar",
    label   = "Ammo bar",
    get     = function() return Nock.db.profile.ammoBarPosition end,
    set     = function(pos)
      Nock.db.profile.ammoBarPosition = pos
      View:ApplyPosition()
    end,
    default = function() return false end,
  })
end

-- A build error is kept for /nock ammo (an error in here would otherwise
-- leave a bar that half works, with nothing to say why).
function View:OnInitialize()
  local ok, err = pcall(self.Build, self)
  if not ok then self.buildError = tostring(err) end
  self.built = ok
end

function View:OnEnable()
  if not (Nock.isHunter and self.built) then return end
  self:RegisterMessage("NOCK_AMMO_CHANGED", "Rebuild")
  self:RegisterMessage("NOCK_LOCK_CHANGED", "ApplyLock")
  self:RegisterMessage("NOCK_POSITION_RESET", "ApplyPosition")
  self:RegisterMessage("NOCK_VISUALS_CHANGED", "ApplyVisuals")
  self:RegisterEvent("PLAYER_REGEN_ENABLED", "ApplyDeferred")
  self:ApplyVisuals()
  self:ApplyPosition()
  self:ApplyLock()
end

function View:ApplyDeferred()
  if inLockdown() then return end
  if self._dirty then self:ApplyVisuals() end
  if self._posDirty then self:ApplyPosition() end
  if self._lockDirty then self:ApplyLock() end
  if self._visDirty ~= nil then
    local want = self._visDirty
    self._visDirty = nil
    if want then self.header:Show() else self.header:Hide() end
  end
end

function View:ApplyPosition()
  if inLockdown() then self._posDirty = true; return end
  self._posDirty = false
  local pos = profile("ammoBarPosition", false)
  local h = self.header
  h:ClearAllPoints()
  if type(pos) == "table" and pos.point then
    h:SetPoint(pos.point, UIParent, pos.relPoint or pos.point, pos.x or 0, pos.y or 0)
  else
    h:SetPoint("CENTER", UIParent, "CENTER", -260, -120)
  end
end

-- Unlocked: the header drags, the buttons take no mouse.
function View:ApplyLock()
  if inLockdown() then self._lockDirty = true; return end
  self._lockDirty = false
  local editable = not Nock.IsLockedFor("ammoBar")
  self.header:EnableMouse(editable)
  self.main:EnableMouse(not editable)
  for _, b in ipairs(self.slots) do b:EnableMouse(not editable) end
  if editable then self.flyout:Hide() end
end

-- Size, open mode and the slot macros: all secure-frame changes, so only
-- out of combat. A change asked in combat waits for PLAYER_REGEN_ENABLED.
function View:ApplyVisuals()
  if inLockdown() then self._dirty = true; return end
  self._dirty = false
  local size = tonumber(profile("ammoBarIconSize", 32)) or 32
  size = math.max(20, math.min(48, size))
  self._size = size
  local h = self.header
  h:SetSize(size, size)
  h:SetAttribute("mode", profile("ammoBarOpen", "hover") == "click" and "click" or "hover")
  self.flyout:ClearAllPoints()
  -- The fly-out starts flush with the main button and the gap sits inside
  -- it, so the mouse crossing over never leaves the header's tree (the
  -- LEAVE snippet would close it halfway).
  -- Its box starts BOX_PAD in, where the main button's box ends.
  self.flyout:SetPoint("LEFT", h, "RIGHT", 0, 0)
  local lead = 2 * BOX_PAD
  local font = Nock.UI.GetFont() or C.FONT.PATH
  local fs = math.max(8, math.floor(size * 0.3))
  self.main.countText:SetFont(font, fs, "OUTLINE")
  for i, b in ipairs(self.slots) do
    b:SetSize(size, size)
    b:ClearAllPoints()
    b:SetPoint("LEFT", self.flyout, "LEFT", lead + (i - 1) * (size + BOX_PAD), 0)
    b.countText:SetFont(font, fs, "OUTLINE")
  end
  self._lead = lead
  self:Rebuild()
end

-- Out of combat, a pick closes the fly-out CLOSE_AFTER s later and keeps it
-- shut until the mouse leaves the bar. A timer that lands in combat leaves
-- the (protected) fly-out alone; the secure snippet handles combat picks.
function View:ScheduleClose()
  if inLockdown() then return end
  C_Timer.After(CLOSE_AFTER, function()
    if inLockdown() then return end
    self.flyout:Hide()
    self.header:SetAttribute("suppress", true)
    if not self.header:IsMouseOver() then self.header:SetAttribute("suppress", nil) end
  end)
end

-- /nock ammo: the view's side of the dump.
function View:DumpLines(out)
  out[#out + 1] = "view built: " .. tostring(self.built) .. (self.buildError and ("  ERROR: " .. self.buildError) or "")
  local h = self.header
  if not h then return end
  out[#out + 1] = ("header: shown=%s mouse=%s size=%dx%d mode=%s locked=%s"):format(tostring(h:IsShown()),
    tostring(h:IsMouseEnabled()), h:GetWidth(), h:GetHeight(), tostring(h:GetAttribute("mode")),
    tostring(Nock.IsLockedFor("ammoBar")))
  out[#out + 1] = ("flyout: shown=%s  main mouse=%s"):format(tostring(self.flyout:IsShown()), tostring(self.main:IsMouseEnabled()))
  for i, b in ipairs(self.slots or {}) do
    if b.itemId then
      out[#out + 1] = ("slot %d: item %s shown=%s macro=%s"):format(i, tostring(b.itemId), tostring(b:IsShown()),
        tostring(b:GetAttribute("macrotext")))
    end
  end
  out[#out + 1] = "pending: dirty=" .. tostring(self._dirty) .. " vis=" .. tostring(self._visDirty)
    .. " lock=" .. tostring(self._lockDirty)
end

function View:Rebuild()
  if inLockdown() then self._dirty = true; return end
  local st = Nock.state.ammoSwitch
  local slots = st and st.slots or {}
  -- The fly-out (and its box) spans the slots in use, from the main box's
  -- edge: no gap the mouse could fall through on the way over.
  local size, lead = self._size or 32, self._lead or (2 * BOX_PAD)
  local n = math.min(#slots, MAX_SLOTS)
  -- Nothing else to offer: the open snippets read "empty" and stay shut.
  self.header:SetAttribute("empty", n == 0 or nil)
  if n == 0 then self.flyout:Hide() end
  self.flyout:SetSize(lead + n * size + math.max(0, n - 1) * BOX_PAD + BOX_PAD, size + 2 * BOX_PAD)
  for i, b in ipairs(self.slots) do
    local s = slots[i]
    if s then
      b.itemId = s.id
      b:SetAttribute("macrotext", "/equip item:" .. s.id)
      b.icon:SetTexture(s.icon or 134400)
      b:Show()
    else
      b.itemId = nil
      b:SetAttribute("macrotext", nil)
      b:Hide()
    end
  end
  self._rendered = nil
end

function View:Refresh(state)
  if not self.built then return end
  local st = state.ammoSwitch
  local want = Nock.isHunter and profile("ammoBar", false) == true and st ~= nil and st.loadedId ~= nil
  if want ~= self.header:IsShown() then
    if inLockdown() then
      self._visDirty = want
    else
      if want then self.header:Show() else self.header:Hide() end
    end
  end
  if not want then return end
  local r = self._r
  if not r then r = {}; self._r = r end
  if self._rendered and r.id == st.loadedId and r.count == st.count and r.isBoss == st.isBoss
    and r.low == st.low and r.rev == st.rev then return end
  self._rendered = true
  r.id, r.count, r.isBoss, r.low, r.rev = st.loadedId, st.count, st.isBoss, st.low, st.rev
  local m = self.main
  m.itemId = st.loadedId
  m.icon:SetTexture(st.icon or 134400)
  m.countText:SetText(countText(st.count))
  m.edge:SetColorTexture(unpack(st.low and BORDER_LOW or st.isBoss and BORDER_BOSS or BORDER_IDLE))
  local counts = st.countOf or {}
  for _, b in ipairs(self.slots) do
    if b.itemId then
      b.countText:SetText(countText(counts[b.itemId]))
      local s
      for _, x in ipairs(st.slots or {}) do if x.id == b.itemId then s = x end end
      b.edge:SetColorTexture(unpack(s and s.isBoss and BORDER_BOSS or BORDER_IDLE))
    end
  end
end
