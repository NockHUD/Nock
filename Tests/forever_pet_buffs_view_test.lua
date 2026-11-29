-- Tests/forever_pet_buffs_view_test.lua
-- UI/Frame_PetBuffs.lua: the standalone pet buffs bar (Forever) -- shows with the pet, previews while unlocked, scales out of combat, re-reads on a new pet.
-- Run from the repo root: luajit Tests/forever_pet_buffs_view_test.lua

local pass, fail = 0, 0
local function ok(c, n) if c then pass = pass + 1 else fail = fail + 1; print("FAIL: " .. n) end end

local inCombat, locked, petOut = false, true, true
_G.InCombatLockdown = function() return inCombat end
_G.UnitExists = function(u) return u == "pet" and petOut end
_G.GetTime = function() return 100 end
_G.UIParent = { name = "UIParent" }
_G.unpack = _G.unpack or table.unpack

-- Fake frames: record what they are told.
local Frame = {}
Frame.__index = Frame
local function newFrame(kind, name, parent)
  local f = setmetatable({ kind = kind, name = name, parent = parent, points = {}, shown = true, scripts = {} }, Frame)
  if name then _G[name] = f end
  return f
end
function Frame:SetSize(w, h) self.w, self.h = w, h end
function Frame:SetPoint(...) self.points[#self.points + 1] = { ... } end
function Frame:ClearAllPoints() self.points = {} end
function Frame:SetAllPoints() end
function Frame:Show() self.shown = true end
function Frame:Hide() self.shown = false end
function Frame:IsShown() return self.shown end
function Frame:SetShown(on) self.shown = on and true or false end
function Frame:SetMovable() end
function Frame:SetClampedToScreen() end
function Frame:RegisterForDrag() end
function Frame:SetScript(k, fn) self.scripts[k] = fn end
function Frame:EnableMouse(on) self.mouse = on end
function Frame:SetFrameLevel(l) self.level = l end
function Frame:GetFrameLevel() return self.level or 1 end
function Frame:SetFrameStrata() end
function Frame:SetBackdropColor() end
function Frame:SetBackdropBorderColor() end
function Frame:GetPoint() return "BOTTOMLEFT", UIParent, "BOTTOMLEFT", 10, 20 end
function Frame:GetLeft() return 300 end
function Frame:GetBottom() return 180 end
function Frame:StartMoving() end
function Frame:StopMovingOrSizing() end
_G.CreateFrame = function(kind, name, parent) return newFrame(kind, name, parent) end

-- The container the bar is handed (Forever/PetBuffBar.lua is tested on its own).
local container, rereads, createdWith = nil, 0, nil
local function fakeContainer()
  local c = newFrame("AuraContainer", nil, nil)
  function c:SetScale(s) self.scale = s end
  return c
end

local painted, nudge = {}, nil
local insetCalls = {}
local insetFn = function() end
local reactBuffs = newFrame("Frame", "NockReactBuffs", nil)
function reactBuffs:GetWidth() return self.rw or 300 end
function reactBuffs:GetEffectiveScale() return self.es or 1 end
function Frame:GetEffectiveScale() return 1 end
local Nock = {
  Flavor = { forever = true, Plain = function(v) return v end },
  Constants = { COLORS = { BORDER_UNLOCK = { 1, 1, 1, 1 } }, REACT_BUFFS = { MEND_PET = 27046, FEED_PET = 1539, FRENZY = 19615 } },
  API = { SpellIcon = function(id) return "icon" .. id end },
  db = { profile = {} },
  parentFrame = newFrame("Frame", "NockHUD", nil),
  ForeverPetBuffBar = {
    REF_ICON = 26, MAX_FRAMES = 8,
    Create = function(parent, gap) createdWith = { parent, gap }; container = fakeContainer(); return container end,
    Reread = function(c) if c then rereads = rereads + 1 end end,
    EachButton = function(c, fn) insetCalls[#insetCalls + 1] = fn end,
  },
  ForeverAuraRow = { Inset = insetFn },
  UI = {
    CreateReactSlot = function(parent, name, size) local s = newFrame("Frame", name, parent); s.size = size; s.shown = false; return s end,
    SetReactSlotSize = function(s, size) s.size = size end,
    PaintReactSlot = function(s, item) painted[#painted + 1] = { s, item } end,
    ApplyBackdrop = function() end,
    RegisterNudgeable = function(f, spec) nudge = { f, spec } end,
  },
}
function Nock.IsLockedFor() return locked end
function Nock.EditPreview() return not locked end
function Nock.WizardHides() return false end
local view
local events, messages = {}, {}
function Nock:NewModule(name)
  view = { name = name }
  function view:RegisterEvent(e, h) events[e] = h end
  function view:RegisterMessage(m, h) messages[m] = h end
  return view
end
_G.LibStub = function() return { GetAddon = function() return Nock end } end
dofile("UI/Frame_PetBuffs.lua")
local PV = view

-- Pure helpers.
ok(PV.Enabled({}) == true and PV.Enabled({ petBuffBar = false }) == false, "on by default, off by the switch")
Nock.Flavor.forever = false
ok(PV.Enabled({}) == false, "never on TBC")
Nock.Flavor.forever = true
ok(PV.IconSize({}) == 22 and PV.IconSize({ petBuffIconSize = 30 }) == 30, "icon size: default 22, the profile's value")
ok(PV.IconSize({ petBuffIconSize = 99 }) == 40 and PV.IconSize({ petBuffIconSize = 3 }) == 16 and PV.IconSize({ petBuffIconSize = "x" }) == 22, "icon size clamped, junk -> default")
ok(Nock.UI.PetBuffBarOn({}) == true and Nock.UI.PetBuffBarOn({ petBuffBar = false }) == false, "the buff row's question, answered")

-- Built: a frame under the HUD, the container beside the face, scaled.
PV:OnInitialize()
local f = PV.frame
ok(f and f.parent == Nock.parentFrame and f.name == "NockPetBuffs", "the bar hangs off the HUD frame")
ok(createdWith and createdWith[1] == f and createdWith[2] == 2, "the container is built on the bar, gap 2")
local cp = container.points[#container.points]
ok(cp[1] == "BOTTOM" and cp[2] == f and cp[3] == "BOTTOM" and (cp[4] or 0) == 0,
   "the container is centred on the bar's bottom edge (the client centres it, like the buff row)")
ok(math.abs(container.scale - 22 / 26) < 1e-6, "scaled from the reference size")
ok(f.h == 22 and f.w == 300, "the bar is as wide as the buff row")
ok(nudge and nudge[1] == f and nudge[2].key == "petbuffs" and nudge[2].default() == false, "registered with the nudge pad")
ok(events.UNIT_PET and events.PLAYER_ENTERING_WORLD and events.PLAYER_REGEN_ENABLED, "listens for pet changes and combat end")
-- The nudge pad seeds from a UIParent point, never from the default anchor
-- (it is relative to the buff row: re-applied against UIParent it flung the
-- bar to the screen corner, review 2026-11-29).
local cap = nudge[2].capture and nudge[2].capture()
ok(cap and cap.point == "BOTTOMLEFT" and cap.relPoint == "BOTTOMLEFT" and cap.x == 300 and cap.y == 180,
   "nudge seed: the bar's bottom-left as a UIParent point")
-- Default position: over the buff row's left end.
local fp = f.points[#f.points]
ok(fp[1] == "BOTTOM" and fp[2] == reactBuffs and fp[3] == "TOP" and (fp[4] or 0) == 0 and fp[5] == 2, "default: stacked on the buff row, centred")

-- Locked, pet out: shown; face drawn while the ledger publishes one.
local state = { petFace = false, petFaceTex = "faces" }
PV:Refresh(state)
ok(f.shown == true and PV.face.shown == false, "pet out, happy: bar shown, no face")
local cell = { 0.1875, 0.375, 0, 0.359375 }
state.petFace = cell
PV:Refresh(state)
local last = painted[#painted]
ok(PV.face.shown == true and last[1] == PV.face and last[2].coords == cell and last[2].icon == "faces", "content pet: the face is painted")
-- No pet: hidden.
petOut = false
PV:Refresh(state)
ok(f.shown == false, "no pet: the bar hides")
petOut = true
-- Shown again (a re-summon): the container re-reads now that it is visible;
-- the UNIT_PET re-read ran while it was hidden.
rereads = 0
PV:Refresh(state)
ok(f.shown == true and rereads == 1, "shown again: the container re-reads")
PV:Refresh(state)
ok(rereads == 1, "and only on the hidden -> shown edge")

-- Unlocked with no pet: the edit preview, grabbable (Review Focus 5).
petOut = false
locked = false
PV:ApplyLock()
PV:Refresh(state)
local previews = 0
for _, s in ipairs(PV.preview) do if s.shown then previews = previews + 1 end end
ok(f.shown == true and previews == 3 and f.mouse == true, "unlocked, no pet: three placeholders, the bar takes the mouse")
-- centred: 3 x 22 + 2 x 2 = 70 wide in a 300 bar -> first at 115
local p1 = PV.preview[1].points[#PV.preview[1].points]
local p3 = PV.preview[3].points[#PV.preview[3].points]
ok(p1[1] == "BOTTOMLEFT" and p1[4] == 115 and p3[4] == 115 + 2 * 24, "the placeholders are centred like the buffs")
ok(container.shown == false, "the client's buttons step aside for the preview (out of combat)")
locked = true
petOut = true
PV:ApplyLock()
PV:Refresh(state)
previews = 0
for _, s in ipairs(PV.preview) do if s.shown then previews = previews + 1 end end
ok(previews == 0 and container.shown == true and f.mouse == false, "locked again: placeholders gone, the client's buttons back")

-- A new pet re-reads the container; another unit's event does not (Review Focus 1).
rereads = 0
PV[events.UNIT_PET](PV, "UNIT_PET", "player")
ok(rereads == 1, "a new pet re-reads")
PV[events.UNIT_PET](PV, "UNIT_PET", "party1")
ok(rereads == 1, "another unit's pet change is ignored")
PV[events.PLAYER_ENTERING_WORLD](PV, "PLAYER_ENTERING_WORLD")
ok(rereads == 2, "entering the world re-reads")

-- A size change in combat waits for the end of combat (Review Focus 2).
inCombat = true
Nock.db.profile.petBuffIconSize = 30
PV[messages.NOCK_VISUALS_CHANGED](PV)
ok(math.abs(container.scale - 22 / 26) < 1e-6 and PV.face.size == 30, "in combat: the face resizes, the container waits")
inCombat = false
PV[events.PLAYER_REGEN_ENABLED](PV)
ok(math.abs(container.scale - 30 / 26) < 1e-6, "after combat: the container is scaled")
ok(insetCalls[#insetCalls] == insetFn, "and its buttons re-measure their one-pixel edge")

-- The buff row changes width (React width slider): the bar follows.
reactBuffs.rw = 360
PV:Refresh(state)
ok(f.w == 360, "the bar follows the buff row's width")
reactBuffs.es = 2
PV:Refresh(state)
ok(f.w == 720, "in the bar's own units (the buff row may be scaled)")
reactBuffs.rw, reactBuffs.es = nil, nil
PV:Refresh(state)

-- Off: hidden.
Nock.db.profile.petBuffBar = false
PV:Refresh(state)
ok(f.shown == false, "switched off: hidden")
Nock.db.profile.petBuffBar = nil

-- A client without the container: the bar still shows the face.
Nock.ForeverPetBuffBar.Create = function() return nil end
PV.frame, PV.container = nil, nil
PV:OnInitialize()
state.petFace = cell
PV:Refresh(state)
ok(PV.frame.shown == true and PV.face.shown == true and PV.container == nil, "no container: the face alone")
PV[events.UNIT_PET](PV, "UNIT_PET", "player")
PV[events.PLAYER_REGEN_ENABLED](PV)
ok(true, "events without a container do not throw")

print(("forever_pet_buffs_view: %d passed, %d failed"):format(pass, fail))
os.exit(fail == 0 and 0 or 1)
