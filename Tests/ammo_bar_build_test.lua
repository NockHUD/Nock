-- Tests/ammo_bar_build_test.lua
-- UI/Frame_AmmoBar.lua builds its secure buttons against a stand-in for the client's secure-handler API.
-- The client rejects a WrapScript with a nil pre-body ("Invalid pre-handler body"); so does this stand-in.
-- Run from the repo root: luajit Tests/ammo_bar_build_test.lua

local pass, fail = 0, 0
local function ok(cond, name)
  if cond then pass = pass + 1 else fail = fail + 1; print("FAIL: " .. name) end
end

-- Any frame: every method is a no-op, attributes are stored.
local function newFrame()
  local f = { attrs = {}, hooks = {}, shown = true }
  return setmetatable(f, { __index = function(t, k)
    if k == "SetAttribute" then return function(self, a, v) self.attrs[a] = v end end
    if k == "GetAttribute" then return function(self, a) return self.attrs[a] end end
    if k == "HookScript" then return function(self, ev, fn) self.hooks[ev] = fn end end
    if k == "SetSize" then return function(self, w, h) self.w, self.h = w, h end end
    if k == "Show" then return function(self) self.shown = true end end
    if k == "Hide" then return function(self) self.shown = false end end
    if k == "IsShown" then return function(self) return self.shown end end
    if k == "IsMouseOver" then return function() return false end end
    if k == "SetHighlightTexture" then return function(self, t) self.highlight = t end end
    if k == "SetColorTexture" then return function(self, r, g, b, a) self.color = { r, g, b, a } end end
    if k == "SetPoint" then return function(self, pt, _, _, x, y)
      self.anchorX = x
      rawset(self, "pts", rawget(self, "pts") or {}); self.pts[pt] = { x, y }
    end end
    if k == "CreateTexture" or k == "CreateFontString" then return function() return newFrame() end end
    return function() end
  end })
end
_G.CreateFrame = function() return newFrame() end
_G.UIParent = newFrame()
local wraps = 0
_G.SecureHandlerWrapScript = function(frame, script, header, pre, post)
  if type(pre) ~= "string" then error("Invalid pre-handler body") end
  wraps = wraps + 1
end
_G.SecureHandlerSetFrameRef = function() end

local Nock = { Constants = { FONT = { PATH = "x" } }, UI = { RegisterNudgeable = function() end, ApplyBackdrop = function() end, GetFont = function() return "x" end },
  db = { profile = { ammoBarIconSize = 30 } }, state = {} }
local timers = {}
_G.C_Timer = { After = function(d, fn) timers[#timers + 1] = { d = d, fn = fn } end }
local combat = false
_G.InCombatLockdown = function() return combat end
local view = {}
function Nock:NewModule() return view end
_G.LibStub = function() return { GetAddon = function() return Nock end } end
dofile("UI/Frame_AmmoBar.lua")
view:OnInitialize()
ok(view.built == true, "the bar builds: " .. tostring(view.buildError))
ok(view.slots and #view.slots == 8, "eight fly-out slots")
-- Hover highlight: the button's own highlight layer (drawn by the client,
-- in combat too), on every slot and the main button.
local lit = 0
for _, b in ipairs(view.slots) do if rawget(b, "highlight") then lit = lit + 1 end end
ok(lit == 8 and rawget(view.main, "highlight"), "every button has a hover highlight")
ok(wraps == 3 + 8 * 3, "every button's enter/leave/click wrapped, got " .. wraps)

-- The boxes.
ok(view.box and view.flyBox, "a box around the main button and one around the fly-out")
ok(view.divider and view.divider.color and view.divider.color[1] > 0.1 and view.divider.color[1] <= 0.25
  and view.divider.color[1] == view.divider.color[2], "a dark grey divider on the fly-out's seam")
local dp = view.divider.pts or {}
ok(dp.TOPLEFT and dp.TOPLEFT[2] == -2 and dp.BOTTOMLEFT and dp.BOTTOMLEFT[2] == 2, "divider stops 2 px short of the top and bottom (black there)")

-- The fly-out box fits the ammo it shows.
Nock.state.ammoSwitch = { slots = { { id = 1 }, { id = 2 } } }
view:ApplyVisuals()
local two = view.flyout.w
Nock.state.ammoSwitch = { slots = { { id = 1 } } }
view:Rebuild()
local one = view.flyout.w
ok(view.flyout.h == 30 + 2 * 4, "fly-out box as tall as the main button's box (icon 30 + 2x4 pad), got " .. tostring(view.flyout.h))
ok(view.flyout.anchorX == 0, "fly-out flush with the main button (no gap to fall through)")
-- Same padding as the main button's box: 4 px from the divider, 4 between
-- icons, 4 at the end (the fly-out frame starts 4 px before its box).
ok(one == 4 + 4 + 30 + 4, "one slot: 4 + pad 4 + icon 30 + pad 4, got " .. tostring(one))
ok(two == 4 + 4 + 30 + 4 + 30 + 4, "two slots: 4 px between icons, got " .. tostring(two))
local sp = view.slots[1].pts and view.slots[1].pts.LEFT
ok(sp and sp[1] == 8, "first slot 4 px inside the box, got " .. tostring(sp and sp[1]))
ok(two and one and two > one and one > 30, "fly-out width follows the slot count: " .. tostring(one) .. " < " .. tostring(two))

-- No other ammo to offer: the fly-out never opens (the header's "empty"
-- attribute, read by the secure open snippets) and an open one closes.
view.flyout.shown = true
Nock.state.ammoSwitch = { slots = {} }
view:Rebuild()
ok(view.header.attrs.empty == true and view.flyout.shown == false, "no other ammo: marked empty and closed")
Nock.state.ammoSwitch = { slots = { { id = 1 } } }
view:Rebuild()
ok(view.header.attrs.empty == nil, "ammo to offer again: not empty")
local src = io.open("UI/Frame_AmmoBar.lua"):read("*a")
local enter = src:match("local ENTER = %[%[(.-)%]%]")
local click = src:match("local MAIN_CLICK = %[%[(.-)%]%]")
ok(enter and enter:find('GetAttribute%("empty"%)') and click and click:find('GetAttribute%("empty"%)'), "both open snippets check empty")

-- A pick out of combat closes the fly-out 2 s later; in combat the secure
-- snippet already closed it, so no timer.
local slot = view.slots[1]
ok(type(slot.hooks.PostClick) == "function", "slots hook PostClick")
view.flyout.shown = true
slot.hooks.PostClick(slot)
ok(#timers == 1 and timers[1].d == 2, "out of combat: a 2 s close is scheduled")
view.header.IsMouseOver = function() return true end
timers[1].fn()
ok(view.flyout.shown == false and view.header.attrs.suppress == true, "mouse still on the bar: closed and held shut until it leaves")
view.header.IsMouseOver = function() return false end
view.flyout.shown = true
slot.hooks.PostClick(slot)
timers[2].fn()
ok(view.flyout.shown == false and view.header.attrs.suppress == nil, "mouse already gone: closed, nothing held (no leave would clear it)")
timers = {}
combat = true
slot.hooks.PostClick(slot)
ok(#timers == 0, "in combat: no timer (the snippet closed it)")
combat = false
view.flyout.shown = true
slot.hooks.PostClick(slot)
combat = true
timers[1].fn()
ok(view.flyout.shown == true, "a timer that fires in combat leaves the protected fly-out alone")

print(("ammo_bar_build_test: %d passed, %d failed"):format(pass, fail))
if fail > 0 then os.exit(1) end
