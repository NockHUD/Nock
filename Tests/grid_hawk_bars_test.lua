-- Tests/grid_hawk_bars_test.lua
-- Summon Hawk's tile bars (gridHawkBars, Forever): the whole-device-pixel
-- widths of each hawk's remaining part (Nock.UI.HawkBarWidths) and the slot
-- painter (Nock.UI.SetSlotHawkBars): top half only for one hawk, nothing for
-- none, no repaint when the drawn widths are unchanged.
-- Run from the repo root: luajit Tests/grid_hawk_bars_test.lua

local pass, fail = 0, 0
local function ok(c, n) if c then pass = pass + 1 else fail = fail + 1; print("FAIL: " .. n) end end

local Nock = {
  db = { profile = {} },
  Constants = setmetatable({}, {
    __index = function(t, k) local v = {}; rawset(t, k, v); return v end,
  }),
}
local libs = { ["AceAddon-3.0"] = { GetAddon = function() return Nock end } }
_G.LibStub = setmetatable({}, {
  __call = function(_, name, silent)
    local lib = libs[name]
    if not lib and not silent then error("harness: missing lib " .. name) end
    return lib
  end,
})
local function frame(level)
  local f = { level = level or 0 }
  function f:RegisterEvent() end
  function f:SetScript() end
  function f:SetAllPoints() end
  function f:SetFrameLevel(l) self.level = l end
  function f:GetFrameLevel() return self.level end
  function f:Show() end
  function f:SetAlpha(a) self.alpha = a end
  function f:GetAlpha() return self.alpha or 1 end
  return f
end
local texFactory   -- set below, once the fake texture exists
_G.CreateFrame = function()
  local f = frame()
  function f:CreateTexture(...) return texFactory(...) end
  return f
end
dofile("UI/Widgets.lua")
local UI = Nock.UI

-- Widths of the remaining part (scale 1: one unit = one device pixel).
local W = UI.HawkBarWidths
local a, b = W(40, 0.5, nil, 1)
ok(a == 20 and b == 0, "one hawk half spent: top 20 of 40, bottom none")
a, b = W(40, 1, 0.25, 1)
ok(a == 40 and b == 10, "two hawks: full top, quarter bottom")
a, b = W(41, 0.5, 0.5, 1)
ok(a == math.floor(a) and b == math.floor(b), "whole device pixels")
a, b = W(60, 0.5, nil, 1)
ok(a == 30, "a resized tile recomputes the width")
a, b = W(40, nil, nil, 1)
ok(a == 0 and b == 0, "no hawk: nothing")

-- The slot painter on a fake slot.
local widthCalls = 0
local function tex()
  local t = { shown = false }
  function t:Show() self.shown = true end
  function t:Hide() self.shown = false end
  function t:SetWidth(w) self.w = w; widthCalls = widthCalls + 1 end
  function t:SetHeight(h) self.h = h end
  function t:SetPoint() end
  function t:ClearAllPoints() end
  function t:SetColorTexture(...) self.color = { ... } end
  function t:SetSnapToPixelGrid() end
  function t:SetTexelSnappingBias() end
  return t
end
texFactory = tex
local icon = { GetWidth = function() return 40 end, GetHeight = function() return 40 end }
local textLayer = frame(6)
local slot = { icon = icon, cooldown = frame(5), cdText = { GetParent = function() return textLayer end } }
function slot:CreateTexture() return tex() end
UI.PixelScale = function() return 1 end

UI.SetSlotHawkBars(slot, 0.5, nil)
local hb = slot.hawkBars
ok(hb and hb.topRem.shown and hb.topSpent.shown and not hb.botRem.shown and not hb.botSpent.shown,
   "one hawk: the top half only")
ok(hb.topRem.w == 20, "...its remaining part is half the width")
ok(hb.layer and hb.layer.level == 6, "the bars draw on a layer above the cooldown and GCD swipes (level 5)")
ok(textLayer.level == 7, "the tile's text stays above the bars")
local c = hb.topRem.color
ok(math.abs(c[1] - 1) < 1e-3 and math.abs(c[2] - 0.8) < 1e-3 and math.abs(c[3] - 77 / 255) < 1e-3 and c[4] == 0.70,
   "gold #ffcc4d at 0.70 (the tuner's pick)")
ok(hb.topSpent.color[4] == 0.55, "shade at 0.55")
ok(hb.div and hb.div.shown and hb.div.h == 1, "a 1 px divider between the halves while a hawk is out")
ok(slot.cooldown:GetAlpha() == 0, "bars up: the cooldown swipe is off")
local g = UI.EnsureGcdSwipe(slot)
ok(g and g:GetAlpha() == 0, "a GCD swipe made while the bars show starts off")
local n = widthCalls
UI.SetSlotHawkBars(slot, 0.5, nil)
ok(widthCalls == n, "the same widths again: nothing resized")
UI.SetSlotHawkBars(slot, 1, 0.25)
ok(hb.botRem.shown and hb.botSpent.shown and hb.botRem.w == 10, "two hawks: both halves")
UI.SetSlotHawkBars(slot, nil)
ok(not (hb.topRem.shown or hb.topSpent.shown or hb.botRem.shown or hb.botSpent.shown or hb.div.shown), "none: all hidden, divider too")
ok(slot.cooldown:GetAlpha() == 1 and slot.gcdCd:GetAlpha() == 1, "no hawk: both swipes back")
UI.SetSlotHawkBars(slot, 0.5, nil)
ok(hb.topRem.shown and hb.topRem.w == 20, "shown again after a hide")
ok(slot.cooldown:GetAlpha() == 0 and slot.gcdCd:GetAlpha() == 0, "bars again: both swipes off again")

print(("grid_hawk_bars: %d passed, %d failed"):format(pass, fail))
if fail > 0 then os.exit(1) end
