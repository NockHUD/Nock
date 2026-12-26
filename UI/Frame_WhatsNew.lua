-- UI/Frame_WhatsNew.lua
-- The "What's new" window (Modules/WhatsNew.lua decides when): each version's entries, title + first sentence, full notes per version.

local Nock = LibStub("AceAddon-3.0"):GetAddon("Nock")
Nock.UI = Nock.UI or {}
local View = {}
Nock.UI.WhatsNew = View

-- Header to LIST_TOP, the list, the footer: HEIGHT is their sum.
local WIDTH = 560
local PAD_X = 28
local LIST_TOP, LIST_H, FOOT_H = 119, 470, 72
local HEIGHT = LIST_TOP + LIST_H + FOOT_H + 1
View.LIST_TOP, View.LIST_H, View.FOOT_H, View.HEIGHT = LIST_TOP, LIST_H, FOOT_H, HEIGHT
local TEXT_W = WIDTH - PAD_X * 2 - 14   -- the scroll bar's lane

-- Pure. The list's rows in order: per version its heading (the first is the
-- latest), its entries (full text when that version is open, else the
-- first sentence) and its Full notes / Short notes toggle.
function Nock.WhatsNewRows(list, open)
  local rows = {}
  open = open or {}
  for i, v in ipairs(list or {}) do
    local isOpen = open[v.version] == true
    rows[#rows + 1] = { kind = "version", version = v.version, latest = i == 1 }
    for _, e in ipairs(v.entries or {}) do
      rows[#rows + 1] = { kind = "entry", title = e.title, text = isOpen and (e.full or e.short) or (e.short or e.full) }
    end
    rows[#rows + 1] = { kind = "toggle", version = v.version, label = isOpen and "Short notes" or "Full notes" }
  end
  return rows
end

local function fs(parent, role, size, color)
  local Skin = Nock.Skin
  local t = parent:CreateFontString(nil, "OVERLAY")
  Skin.Font(t, role, size)
  Skin.Text(t, color)
  t:SetJustifyH("LEFT")
  return t
end

local function clientTag()
  return (Nock.Flavor and Nock.Flavor.forever) and "WOW FOREVER" or "TBC ANNIVERSARY"
end

function View:Build()
  if self.frame then return self.frame end
  local Skin = Nock.Skin
  local f = CreateFrame("Frame", "NockWhatsNew", UIParent)
  f:SetSize(WIDTH, HEIGHT)
  f:SetPoint("CENTER", UIParent, "CENTER", 0, 20)
  f:SetFrameStrata("DIALOG")
  f:SetClampedToScreen(true)
  f:SetMovable(true)
  f:EnableMouse(true)
  f:RegisterForDrag("LeftButton")
  f:SetScript("OnDragStart", f.StartMoving)
  f:SetScript("OnDragStop", f.StopMovingOrSizing)
  Skin.Surface(f, "surface", "line")
  f:Hide()
  -- Escape closes it (and counts as closed).
  tinsert(UISpecialFrames, "NockWhatsNew")
  f:SetScript("OnHide", function()
    local M = Nock.GetModule and Nock:GetModule("WhatsNew", true)
    if M and M.Closed then M:Closed() end
  end)

  local eyebrow = fs(f, "monoMedium", 11, "accent")
  eyebrow:SetPoint("TOPLEFT", f, "TOPLEFT", PAD_X, -22)
  eyebrow:SetText("NOCK")
  local title = fs(f, "display", 40, "ink")
  title:SetPoint("TOPLEFT", eyebrow, "BOTTOMLEFT", 0, -4)
  title:SetText("WHAT'S NEW")
  local sub = fs(f, "ui", 13, "ink2")
  sub:SetPoint("TOPLEFT", title, "BOTTOMLEFT", 0, -4)
  self.sub = sub

  local close = CreateFrame("Button", nil, f)
  close:SetSize(44, 44)
  close:SetPoint("TOPRIGHT", f, "TOPRIGHT", -8, -8)
  local x = fs(close, "uiMedium", 18, "ink2")
  x:SetPoint("CENTER", close, "CENTER", 0, 0)
  x:SetJustifyH("CENTER")
  x:SetText("X")
  close:SetScript("OnEnter", function() Skin.Text(x, "ink") end)
  close:SetScript("OnLeave", function() Skin.Text(x, "ink2") end)
  close:SetScript("OnClick", function() f:Hide() end)

  local rule = Skin.Rule(f, "lineSoft")
  rule:SetPoint("TOPLEFT", f, "TOPLEFT", 1, -(LIST_TOP - 1))
  rule:SetPoint("TOPRIGHT", f, "TOPRIGHT", -1, -(LIST_TOP - 1))
  rule:SetHeight(1)

  local SC = Nock.UI.ScrollColumn.New(f, 40)
  SC.frame:SetPoint("TOPLEFT", f, "TOPLEFT", PAD_X, -LIST_TOP)
  SC.frame:SetPoint("TOPRIGHT", f, "TOPRIGHT", -PAD_X + 14, -LIST_TOP)
  SC.frame:SetHeight(LIST_H)
  self.scroll = SC

  -- Footer: the setting, the hint, Got it.
  local foot = CreateFrame("Frame", nil, f)
  foot:SetPoint("BOTTOMLEFT", f, "BOTTOMLEFT", 1, 1)
  foot:SetPoint("BOTTOMRIGHT", f, "BOTTOMRIGHT", -1, 1)
  foot:SetHeight(FOOT_H)
  Skin.Surface(foot, "surface2")
  local footRule = Skin.Rule(foot, "line")
  footRule:SetPoint("TOPLEFT", foot, "TOPLEFT", 0, 0)
  footRule:SetPoint("TOPRIGHT", foot, "TOPRIGHT", 0, 0)
  footRule:SetHeight(1)

  local check = CreateFrame("CheckButton", nil, foot, "UICheckButtonTemplate")
  check:SetSize(24, 24)
  check:SetPoint("TOPLEFT", foot, "TOPLEFT", PAD_X - 4, -12)
  local checkLabel = fs(foot, "ui", 13, "ink")
  checkLabel:SetPoint("LEFT", check, "RIGHT", 4, 0)
  checkLabel:SetText("Show this after updates")
  check:SetScript("OnClick", function(b)
    local M = Nock:GetModule("WhatsNew", true)
    if M and M.SetEnabled then M:SetEnabled(b:GetChecked() and true or false) end
  end)
  self.check = check
  local hint = fs(foot, "ui", 12, "ink2")
  hint:SetPoint("TOPLEFT", check, "BOTTOMLEFT", 4, -2)
  hint:SetText("Reopen any time with /nock news")

  local got = Skin.Button(foot, "Got it", "primary", 96, 44)
  got:SetPoint("RIGHT", foot, "RIGHT", -16, 0)
  got:SetScript("OnClick", function() f:Hide() end)

  self.pool = { version = {}, entry = {}, toggle = {} }
  self.open = {}
  self.frame = f
  return f
end

-- A pooled row of `kind`, its index within that kind this layout.
local function take(self, kind, i)
  local pool = self.pool[kind]
  local r = pool[i]
  if r then return r end
  local Skin = Nock.Skin
  local parent = self.scroll.content
  if kind == "version" then
    r = { num = fs(parent, "displayMedium", 26, "ink"), chip = Skin.Chip(parent), tag = fs(parent, "monoMedium", 11, "ink2"),
          rule = Skin.Rule(parent, "lineSoft") }
  elseif kind == "entry" then
    r = { title = fs(parent, "uiBold", 14, "ink"), text = fs(parent, "ui", 13, "ink2") }
    r.title:SetWidth(TEXT_W); r.text:SetWidth(TEXT_W)
    r.title:SetWordWrap(true); r.text:SetWordWrap(true)
    r.text:SetSpacing(3)
  else
    local b = CreateFrame("Button", nil, parent)
    b:SetHeight(28)
    local t = fs(b, "uiBold", 13, "accent")
    t:SetPoint("LEFT", b, "LEFT", 0, 0)
    b.text = t
    b:SetScript("OnEnter", function() Skin.Text(t, "ink") end)
    b:SetScript("OnLeave", function() Skin.Text(t, "accent") end)
    r = { button = b }
  end
  pool[i] = r
  return r
end

local function hideAll(self)
  for _, pool in pairs(self.pool) do
    for _, r in ipairs(pool) do
      for _, region in pairs(r) do region:Hide() end
    end
  end
end

function View:Layout()
  local content = self.scroll.content
  hideAll(self)
  local used = { version = 0, entry = 0, toggle = 0 }
  local y = -8
  for _, row in ipairs(Nock.WhatsNewRows(self.list, self.open)) do
    used[row.kind] = used[row.kind] + 1
    local r = take(self, row.kind, used[row.kind])
    if row.kind == "version" then
      y = y - 18
      r.num:ClearAllPoints(); r.num:SetPoint("TOPLEFT", content, "TOPLEFT", 0, y)
      r.num:SetText(row.version); r.num:Show()
      local after = r.num
      if row.latest then
        Nock.Skin.SetChip(r.chip, "LATEST", "ground", "accent")
        r.chip:ClearAllPoints(); r.chip:SetPoint("LEFT", r.num, "RIGHT", 10, -2); r.chip:Show()
        after = r.chip
      end
      r.tag:ClearAllPoints(); r.tag:SetPoint("LEFT", after, "RIGHT", 10, 0)
      r.tag:SetText(clientTag()); r.tag:Show()
      y = y - 26 - 14
    elseif row.kind == "entry" then
      local top = y
      if row.title then
        r.title:ClearAllPoints(); r.title:SetPoint("TOPLEFT", content, "TOPLEFT", 0, y)
        r.title:SetText(row.title); r.title:Show()
        y = y - (r.title:GetStringHeight() or 16) - 3
      end
      if row.text and row.text ~= "" then
        r.text:ClearAllPoints(); r.text:SetPoint("TOPLEFT", content, "TOPLEFT", 0, y)
        r.text:SetText(row.text); r.text:Show()
        y = y - (r.text:GetStringHeight() or 16)
      end
      if y == top then y = y - 2 end
      y = y - 14
    else
      local b = r.button
      b.text:SetText(row.label)
      b:SetWidth((b.text:GetStringWidth() or 60) + 4)
      b:ClearAllPoints(); b:SetPoint("TOPLEFT", content, "TOPLEFT", 0, y + 6)
      local version = row.version
      b:SetScript("OnClick", function()
        self.open[version] = not self.open[version]
        self:Layout()
      end)
      b:Show()
      y = y - 28
      -- the hairline under each version
      local vr = self.pool.version[used.version]
      if vr then
        vr.rule:ClearAllPoints()
        vr.rule:SetPoint("TOPLEFT", content, "TOPLEFT", 0, y - 4)
        vr.rule:SetPoint("TOPRIGHT", content, "TOPRIGHT", -14, y - 4)
        vr.rule:SetHeight(1); vr.rule:Show()
      end
      y = y - 6
    end
  end
  self.scroll:SetContentHeight(-y + 8)
end

-- list: { { version, entries } } newest first; from: the version you were on (nil when reopened).
function View:Show(list, from, running)
  local f = self:Build()
  self.list = list
  self.open = {}
  if from then
    self.sub:SetText(("Updated to %s · you were on %s"):format(tostring(running or list[1].version), from))
  else
    self.sub:SetText("Nock " .. tostring(running or (list[1] and list[1].version) or ""))
  end
  local M = Nock:GetModule("WhatsNew", true)
  self.check:SetChecked(not (M and M.Enabled) or M:Enabled())
  f:Show()
  self:Layout()
  if self.scroll.ScrollTo then self.scroll:ScrollTo(0) end
end

function View:Hide()
  if self.frame then self.frame:Hide() end
end
