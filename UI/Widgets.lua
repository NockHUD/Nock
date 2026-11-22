-- UI/Widgets.lua
-- Shared widget builders: backdrop frames, horizontal bars, icon slots.

local Nock = LibStub("AceAddon-3.0"):GetAddon("Nock")
local C = Nock.Constants
Nock.UI = Nock.UI or {}

local SOLID_TEX = "Interface\\Buttons\\WHITE8X8"
local DEFAULT_BAR_TEX = "Interface\\TargetingFrame\\UI-StatusBar"

local LSM = LibStub("LibSharedMedia-3.0", true)

-- Nock's own bar texture, shipped in Media/ and registered here so the default
-- look is identical for EVERY user with no dependency on another addon.
--
-- Why we ship one at all: LibSharedMedia's built-in statusbar list is just
-- Blizzard / Blizzard Character Skills Bar / Blizzard Raid Bar / Solid. Every
-- other name in that dropdown — including the popular "Clean" (registered by
-- WeakAuras) — comes from whatever else the user happens to have installed. And
-- LSM:Fetch silently falls back to the Blizzard texture for an unregistered
-- name rather than erroring, so defaulting to a borrowed name would leave
-- anyone without that addon quietly looking at a different HUD.
--
-- Registered under our own name, NOT "Clean": lib:Register overwrites by key, so
-- claiming "Clean" would clobber WeakAuras' (or be clobbered by it, depending on
-- load order) and make the dropdown mean two different things.
--
-- Registered at file load, which is before any frame is built (UI/Widgets.lua
-- precedes every UI/Frame_* in the .toc), so the first Fetch already resolves.
local NOCK_CLEAN = "Nock Clean"
if LSM then
  LSM:Register("statusbar", NOCK_CLEAN, [[Interface\AddOns\Nock\Media\NockClean]])
  -- The Windfury proc cue's stock sound (Alerts -> Sounds -> Weaving): a
  -- lightsaber ignition, Pixabay Content License (see ATTRIBUTION.md).
  LSM:Register("sound", "Nock Windfury", [[Interface\AddOns\Nock\Media\NockWindfury.mp3]])
  -- The aggro cue's stock clip (Alerts -> Sounds -> Aggro), see ATTRIBUTION.md.
  LSM:Register("sound", "Nock Aggro", [[Interface\AddOns\Nock\Media\NockAggro.mp3]])
  -- LEMON MILK (marsnev, donationware; uppercase only): the Forever HUD's
  -- numbers, labels and warning labels. Registered on both clients so the
  -- font pickers list it; the Forever defaults pick the Bold face.
  LSM:Register("font", "Nock Lemon Milk",        [[Interface\AddOns\Nock\Media\LemonMilk-Regular.otf]])
  LSM:Register("font", "Nock Lemon Milk Medium", [[Interface\AddOns\Nock\Media\LemonMilk-Medium.otf]])
  LSM:Register("font", "Nock Lemon Milk Bold",   [[Interface\AddOns\Nock\Media\LemonMilk-Bold.otf]])
  -- The spoken range cues (Forever/RangeCues.lua; Alerts -> Sounds -> Range).
  LSM:Register("sound", "Nock Dead Zone",    [[Interface\AddOns\Nock\Media\NockDeadZone.mp3]])
  LSM:Register("sound", "Nock Melee",        [[Interface\AddOns\Nock\Media\NockMelee.mp3]])
  LSM:Register("sound", "Nock In Range",     [[Interface\AddOns\Nock\Media\NockInRange.mp3]])
  LSM:Register("sound", "Nock Out of Range", [[Interface\AddOns\Nock\Media\NockOutOfRange.mp3]])
  -- Short UI clips for the weave cues (Alerts -> Sounds -> Weaving): the pop
  -- is the Forever Strike cue's stock sound, the click is a picker option.
  -- Pixabay Content License (see ATTRIBUTION.md).
  LSM:Register("sound", "Nock Pop",   [[Interface\AddOns\Nock\Media\NockPop.mp3]])
  LSM:Register("sound", "Nock Click", [[Interface\AddOns\Nock\Media\NockClick.mp3]])
end

-- Registries of media-consuming widgets for live-refresh via RefreshMedia.
local barFills, fontStrings, iconSlots = {}, {}, {}
-- Header FontStrings that want a SPECIFIC named LSM font (e.g. "Numen") rather
-- than the global profile font. SharedMedia plugin addons (which register the
-- named fonts) may load AFTER Nock — on the cold-load tick `LSM:Fetch(name)`
-- returns nil and the header initially renders with a fallback. We track these
-- FS so we can re-apply once the named font finally registers (see the
-- LibSharedMedia_Registered callback below) — that's the cold-load race the
-- "headers blank until /reload" bug came from.
local headerFontStrings = {}

local function profile(key, fallback)
  local p = Nock.db and Nock.db.profile and Nock.db.profile[key]
  if p ~= nil then return p end
  return fallback
end

function Nock.UI.GetBarTexture()
  local name = profile("barTexture", NOCK_CLEAN)
  if LSM and name then
    local path = LSM:Fetch("statusbar", name)
    if path then return path end
  end
  return DEFAULT_BAR_TEX
end

-- Resolve a per-bar texture override stored under profile[key]. A non-empty LSM
-- statusbar name wins; "" / nil / an unknown name falls back to the global
-- barTexture. Used so individual bars (e.g. the swing bars) can opt out of the
-- single global texture without breaking the live-refresh path in RefreshMedia.
function Nock.UI.GetBarTextureFor(key)
  local name = key and profile(key, nil)
  if name and name ~= "" and LSM then
    local path = LSM:Fetch("statusbar", name)
    if path then return path end
  end
  return Nock.UI.GetBarTexture()
end

function Nock.UI.GetFont()
  local name = profile("fontFace", "Friz Quadrata TT")
  if LSM and name then
    local path = LSM:Fetch("font", name)
    if path then return path end
  end
  return C.FONT.PATH
end

-- React-scoped media (React HUD tab → Skin). "" — the default — means the
-- fixed reference skin, so unlike GetBarTextureFor these do NOT fall back to
-- the global barTexture/fontFace: they return nil and each caller `or`s in
-- its hardcoded reference value (WHITE8X8 fills / C.FONT.PATH text). The one
-- exception is the React CD grid, whose text follows the GLOBAL font when
-- reactFont is unset (it always has — see the react flag in RefreshMedia).
function Nock.UI.GetReactBarTexture()
  local name = profile("reactBarTexture", "")
  if name and name ~= "" and LSM then
    local path = LSM:Fetch("statusbar", name)
    if path then return path end
  end
  return nil
end

function Nock.UI.GetReactFont()
  local name = profile("reactFont", "")
  if name and name ~= "" and LSM then
    local path = LSM:Fetch("font", name)
    if path then return path end
  end
  return nil
end

-- User font-size nudge for React text. reactFontSize (default 9 — the
-- reference FONT_BIG) is exposed to callers as a DELTA against that
-- reference, so every React string keeps its relative proportions: small
-- labels stay 2 under big, slot text keeps tracking the slot edge, grid text
-- shifts off its own overlay size. Callers clamp to >= 6 after adding.
function Nock.UI.GetReactFontDelta()
  local v = tonumber(profile("reactFontSize", 9)) or 9
  return v - 9
end

-- The React text's outline flags ("" = none), its drop shadow and a vertical
-- nudge for the bar labels. Reference look: OUTLINE, no shadow, 0.
local REACT_STYLES = { NONE = "", OUTLINE = "OUTLINE", THICKOUTLINE = "THICKOUTLINE" }
function Nock.UI.GetReactFontStyle()
  local v = profile("reactFontStyle", "OUTLINE")
  return REACT_STYLES[v] or "OUTLINE"
end

function Nock.UI.GetReactTextOffsetY()
  return tonumber(profile("reactTextOffsetY", 0)) or 0
end

function Nock.UI.GetReactTextOffsetX()
  return tonumber(profile("reactTextOffsetX", 0)) or 0
end

-- The cooldown grid's text has its own size (reference 10, the overlay
-- size); it used to shift with the buff-row size, which reads differently
-- on a bigger tile.
function Nock.UI.GetReactCdFontSize()
  return tonumber(profile("reactCdFontSize", C.FONT.SIZE_OVERLAY or 10)) or 10
end

-- The cooldown grid's countdown text. Tenths under 10 s is the reference
-- look; `whole` prints whole seconds there too (rounded up, so a running
-- cooldown never reads 0). Minutes from 90 s. Pure.
function Nock.UI.FormatCooldownText(remaining, whole)
  if not remaining or remaining <= 0 then return "" end
  if remaining < 10 and not whole then return ("%.1f"):format(remaining) end
  if remaining < 90 then return ("%d"):format(math.ceil(remaining)) end
  return ("%dm"):format(math.floor(remaining / 60))
end

-- A 1 px black drop shadow when reactFontShadow is on; cleared when off.
function Nock.UI.ApplyReactTextShadow(fs)
  if not (fs and fs.SetShadowOffset) then return end
  if profile("reactFontShadow", false) == true then
    fs:SetShadowColor(0, 0, 0, 1)
    fs:SetShadowOffset(1, -1)
  else
    fs:SetShadowOffset(0, 0)
  end
end

-- Fluffy-scoped media (FluffyHUD tab → Skin): the React trio's exact shape on
-- the fluffy keys. "" = the fixed reference skin, so these return nil and
-- each caller `or`s in its hardcoded reference value (WHITE8X8 fills /
-- C.FONT.PATH text). See UI/Frame_FluffyCluster.lua.
function Nock.UI.GetFluffyBarTexture()
  local name = profile("fluffyBarTexture", "")
  if name and name ~= "" and LSM then
    local path = LSM:Fetch("statusbar", name)
    if path then return path end
  end
  return nil
end

function Nock.UI.GetFluffyFont()
  local name = profile("fluffyFont", "")
  if name and name ~= "" and LSM then
    local path = LSM:Fetch("font", name)
    if path then return path end
  end
  return nil
end

function Nock.UI.GetFluffyFontDelta()
  local v = tonumber(profile("fluffyFontSize", 10)) or 10
  return v - 10
end

-- Resolve the icon-slot border from the active profile + LSM. "None" (or an
-- unregistered name) maps to a 1px solid line — the original Nock look. LSM
-- borders are typically 16x16 textures that need edgeSize ~8 to render
-- properly; iconBorderSize is exposed as a setting for fine-tuning.
local function getIconBorderInfo()
  local name = profile("iconBorder", "None")
  if name and name ~= "None" and name ~= "" and LSM then
    local edge = LSM:Fetch("border", name, true)
    if edge and edge ~= "" then
      local sz = profile("iconBorderSize", 8)
      return edge, sz, sz + 1
    end
  end
  return SOLID_TEX, 1, 2
end

-- HUD backdrop border, mirroring getIconBorderInfo but driven by the hudBorder /
-- hudBorderSize profile keys. "None" (or unregistered) = the original 1px solid
-- box. LSM borders inset the fill by their edge size so it can't bleed over them.
local function getHudBorderInfo()
  local name = profile("hudBorder", "None")
  if name and name ~= "None" and name ~= "" and LSM then
    local edge = LSM:Fetch("border", name, true)
    if edge and edge ~= "" then
      local sz = profile("hudBorderSize", 12)
      return edge, sz, sz
    end
  end
  return SOLID_TEX, 1, 1
end

-- Rebuilds a frame's backdrop edge from the active hudBorder setting. Colors are
-- applied separately by the caller (HUD:ApplyBackground) since SetBackdrop resets
-- them. Used for the top-level HUD frame only — bars/panels keep the 1px solid.
function Nock.UI.ApplyHudBackdrop(frame)
  local edge, edgeSize, inset = getHudBorderInfo()
  frame:SetBackdrop({
    bgFile   = SOLID_TEX,
    edgeFile = edge,
    edgeSize = edgeSize,
    insets   = { left = inset, right = inset, top = inset, bottom = inset },
  })
end

-- Glued side/edge panels (totem, pet status, repair) are meant to read as one
-- seamless box with the HUD, so their backdrop must MATCH the HUD background
-- styling (fill + border) — otherwise turning the HUD background off leaves
-- these panels as orphaned black boxes. They register here and get repainted
-- whenever HUD:ApplyBackground runs (RefreshPanelBackgrounds).
local panelBackdrops = {}

function Nock.UI.ApplyPanelBackground(frame)
  Nock.UI.ApplyHudBackdrop(frame)  -- same edge texture/size as the HUD
  local p = Nock.db and Nock.db.profile or {}
  if p.backgroundEnabled == false then
    frame:SetBackdropColor(0, 0, 0, 0)
    frame:SetBackdropBorderColor(0, 0, 0, 0)
    return
  end
  local c = p.backgroundColor or { 0, 0, 0 }
  local a = p.backgroundOpacity
  if a == nil then a = 0.85 end
  frame:SetBackdropColor(c[1] or 0, c[2] or 0, c[3] or 0, a)
  local bc = p.hudBorderColor or { 0, 0, 0 }
  local ba = p.hudBorderOpacity
  if ba == nil then ba = 1.0 end
  frame:SetBackdropBorderColor(bc[1] or 0, bc[2] or 0, bc[3] or 0, ba)
end

function Nock.UI.RegisterPanelBackground(frame)
  panelBackdrops[#panelBackdrops + 1] = frame
  Nock.UI.ApplyPanelBackground(frame)
end

function Nock.UI.RefreshPanelBackgrounds()
  for i = 1, #panelBackdrops do
    if panelBackdrops[i] then Nock.UI.ApplyPanelBackground(panelBackdrops[i]) end
  end
end

-- The practice windows carry their own scale: they are teaching surfaces read
-- at arm's length, not HUD chrome, and every size in them is a UI unit at the
-- frame's own scale. One slider (`practiceScale`) drives all five through
-- SetScale on the top-level frame -- children inherit, which is why the docked
-- stage is NOT registered here (it is a child of the panel while docked and
-- would otherwise be scaled twice; UI/Frame_PracticeConveyor.lua sets its own
-- from ApplyDock, 1 docked and the slider's value floating).
-- The default is 1.0 (user, 2026-08-27) and the slider reaches 3.0: a 4K
-- screen with the UI scale off is 2160 units tall, and the old 1.5 ceiling
-- kept the windows at half the size they have on a 1440p screen.
local PRACTICE_SCALE_MIN, PRACTICE_SCALE_MAX, PRACTICE_SCALE_DEFAULT = 0.75, 3.0, 1.0
local practiceScaled = {}

-- Scale a registered window and keep it where it is on screen: a SetPoint
-- offset is in the frame's OWN scale units, so a new scale would otherwise
-- walk the window away from where it was dropped.
local function rescale(f, s)
  local old = f:GetScale() or 1
  local point, rel, relPoint, x, y = f:GetPoint()
  f:SetScale(s)
  if point and old > 0 and old ~= s then
    f:ClearAllPoints()
    f:SetPoint(point, rel, relPoint, (x or 0) * old / s, (y or 0) * old / s)
  end
end

function Nock.UI.PracticeScale()
  local v = Nock.db and Nock.db.profile and Nock.db.profile.practiceScale
  if type(v) ~= "number" then return PRACTICE_SCALE_DEFAULT end
  if v < PRACTICE_SCALE_MIN then return PRACTICE_SCALE_MIN end
  if v > PRACTICE_SCALE_MAX then return PRACTICE_SCALE_MAX end
  return v
end

-- Register a top-level practice window and scale it now. Insecure frames only:
-- SetScale on one is unprotected, so there is no combat guard here.
function Nock.UI.RegisterPracticeScale(frame)
  if not frame then return end
  practiceScaled[#practiceScaled + 1] = frame
  frame:SetScale(Nock.UI.PracticeScale() * (frame._scaleFit or 1))
end

-- A window's own fit factor on top of the slider (the workbench caps itself
-- to the screen, UI/Frame_Workbench.lua): 1 = the slider's value. Re-scales
-- the window in place.
function Nock.UI.SetPracticeScaleFit(frame, fit)
  if not frame then return end
  frame._scaleFit = fit or 1
  rescale(frame, Nock.UI.PracticeScale() * frame._scaleFit)
end

-- Re-scale every registered window, each keeping its place on screen. Called
-- from the Options slider and from HUD:ApplyBackground, so a profile switch
-- reaches all five windows.
function Nock.UI.ApplyPracticeScale()
  local s = Nock.UI.PracticeScale()
  if s <= 0 then return end
  for i = 1, #practiceScaled do
    local f = practiceScaled[i]
    if f then rescale(f, s * (f._scaleFit or 1)) end
  end
end

-- Undo the screen seed (2026-08-27, three revisions in one day, all on the
-- weave-practice branch): it read UIParent's height from HUD:ApplyBackground
-- at login, where the client had not applied the UI scale yet (768 units,
-- whatever the screen), and wrote the slider's floor -- "mine was at 75%
-- from start". A profile the seed touched goes back to the default; the
-- flag goes with it. The screen-fit cap (Workbench.FitScale) reads the
-- screen at relayout, where it is right.
function Nock.UI.RepairPracticeScale()
  local p = Nock.db and Nock.db.profile
  if not p or p.practiceScaleSeeded == nil then return end
  p.practiceScale = nil
  p.practiceScaleSeeded = nil
end

-- Per-panel user styling for the floating panels (MD tracker, buff/debuff
-- grids, shopping list). Reads the per-panel Background block written by
-- Config/Options.lua's panelStyleArgs: <prefix>BgColor / <prefix>BgOpacity
-- (or the explicit opacityKey — the MD tracker predates the block with
-- mdBackgroundOpacity) / <prefix>Border / <prefix>BorderSize /
-- <prefix>BorderColor / <prefix>BorderOpacity. "None" or an unregistered LSM
-- border name = the original 1px solid line. Callers re-run this on
-- NOCK_VISUALS_CHANGED / NOCK_LOCK_CHANGED and apply the BORDER_UNLOCK drag
-- cue AFTER it — the green outline must win over the user's border color
-- while repositioning. Touches only backdrop textures, so it is safe on a
-- protected frame in combat.
function Nock.UI.ApplyUserPanelStyle(frame, prefix, opacityKey)
  local edge, edgeSize, inset = SOLID_TEX, 1, 1
  local name = profile(prefix .. "Border", "None")
  if name and name ~= "None" and name ~= "" and LSM then
    local path = LSM:Fetch("border", name, true)
    if path and path ~= "" then
      edge = path
      edgeSize = profile(prefix .. "BorderSize", 12)
      inset = edgeSize
    end
  end
  frame:SetBackdrop({
    bgFile   = SOLID_TEX,
    edgeFile = edge,
    edgeSize = edgeSize,
    insets   = { left = inset, right = inset, top = inset, bottom = inset },
  })
  local c = profile(prefix .. "BgColor", nil) or C.COLORS.BG
  local a = profile(opacityKey or (prefix .. "BgOpacity"), nil)
  if a == nil then a = C.COLORS.BG[4] end
  frame:SetBackdropColor(c[1] or 0, c[2] or 0, c[3] or 0, a)
  local bc = profile(prefix .. "BorderColor", nil) or C.COLORS.BORDER
  local ba = profile(prefix .. "BorderOpacity", nil)
  if ba == nil then ba = 1.0 end
  frame:SetBackdropBorderColor(bc[1] or 0, bc[2] or 0, bc[3] or 0, ba)
end

-- Per-bar track (background) styling. Every classic bar is a 1px-backdrop frame
-- whose fill texture floats on top; the backdrop is what shows through wherever
-- the fill hasn't reached. It used to be hardcoded to C.COLORS.BG (black @0.85)
-- with a black border, which is the "everything is a black box" look. Each bar
-- now carries its own key prefix and reads four keys written by
-- Config/Options.lua's barStyleArgs: <prefix>BgColor / <prefix>BgOpacity /
-- <prefix>BorderColor / <prefix>BorderOpacity. An unset key falls back to the
-- old constants, so a profile that has never touched the block is pixel-identical.
--
-- Deliberately NOT an LSM border like ApplyUserPanelStyle: these are bars, some
-- only 4px tall (the GCD sweep), and a 12px edge texture would swallow them whole.
-- The 1px solid backdrop from ApplyBackdrop stays; only the colors move.
local barBackdrops = {}

function Nock.UI.ApplyBarStyle(frame, prefix)
  if not (frame and frame.SetBackdropColor and prefix) then return end
  local c = profile(prefix .. "BgColor", nil) or C.COLORS.BG
  local a = profile(prefix .. "BgOpacity", nil)
  if a == nil then a = C.COLORS.BG[4] end
  frame:SetBackdropColor(c[1] or 0, c[2] or 0, c[3] or 0, a)
  local bc = profile(prefix .. "BorderColor", nil) or C.COLORS.BORDER
  local ba = profile(prefix .. "BorderOpacity", nil)
  if ba == nil then ba = C.COLORS.BORDER[4] or 1.0 end
  frame:SetBackdropBorderColor(bc[1] or 0, bc[2] or 0, bc[3] or 0, ba)
end

-- Register a bar frame for live restyle. Applies once immediately so the bar is
-- correct on the very first frame, before any NOCK_VISUALS_CHANGED fires.
function Nock.UI.RegisterBarBackdrop(frame, prefix)
  if not (frame and prefix) then return end
  barBackdrops[#barBackdrops + 1] = { frame = frame, prefix = prefix }
  Nock.UI.ApplyBarStyle(frame, prefix)
end

-- Repaint every registered bar track. Called from RefreshMedia, which the
-- NOCK_VISUALS_CHANGED handler already runs — so an options change lands live.
function Nock.UI.RefreshBarStyles()
  for i = 1, #barBackdrops do
    local e = barBackdrops[i]
    if e and e.frame then Nock.UI.ApplyBarStyle(e.frame, e.prefix) end
  end
end

-- Register a bar fill for live texture refresh. An optional profile key lets the
-- fill carry a per-bar texture override (resolved in RefreshMedia); without one
-- it tracks the global barTexture as before.
function Nock.UI.RegisterBarFill(fill, key)
  barFills[#barFills + 1] = { fill = fill, key = key }
end

-- `reactScoped` marks a FontString that should prefer the React font
-- (reactFont) when one is set, falling back to the global fontFace when it
-- isn't — the React CD grid's behavior. Everything else always follows the
-- global font.
-- The tile's bottom-right count is drawn a little smaller than its timer.
local COUNT_SCALE = 0.8

function Nock.UI.RegisterFontString(fs, sizeKey, style, reactScoped, scale, clientOwned)
  fontStrings[#fontStrings + 1] = {
    fs = fs, sizeKey = sizeKey or "SIZE_OVERLAY", style = style or "OUTLINE",
    react = reactScoped and true or nil,
    scale = scale,   -- a fraction of the size (the tile's count corner)
    clientOwned = clientOwned and true or nil,
  }
end

-- Forever: a string handed to an aura button (SetDurationText) belongs to
-- the client from then on. Once it has shown a target's secret countdown it
-- is a forbidden object to tainted code, and SetFont on it throws (left
-- Eyes of the Beast after a kill: the pet's return re-laid the grid and the
-- media refresh hit a sting tile's countdown, 2026-10-11). Its look is set
-- when the button is built; a later refresh tries and accepts a refusal.
function Nock.UI.RegisterClientFontString(fs, sizeKey, style, reactScoped, scale)
  Nock.UI.RegisterFontString(fs, sizeKey, style, reactScoped, scale, true)
end

-- Force a relayout pass after SetFont. WoW's FontString doesn't always
-- re-rasterize when the underlying font path changes mid-life: GetFont
-- correctly returns the new path, but the visible glyphs are still drawn from
-- the previous font (or blank if that font wasn't loaded yet at the time of
-- the initial SetFont). Re-applying the text kicks the layout — cheap, idempotent.
local function kickRelayout(fs)
  if not (fs and fs.GetText) then return end
  local t = fs:GetText()
  -- Forever: a FontString that has shown a secret reads back a secret string
  -- (the mana text). It may be handed straight back to SetText, but it must
  -- never be compared -- that throws.
  local isSecret = _G.issecretvalue
  if isSecret and t ~= nil and isSecret(t) then fs:SetText(t); return end
  if t and t ~= "" then fs:SetText(t) end
end

-- Resolve a named LSM font + apply it to a FontString, cascading through
-- fallbacks until SetFont actually accepts a path. SetFont returns false when
-- the path is unusable (file missing, font engine couldn't open it); when
-- that happens the FontString stays BLANK until something else succeeds,
-- which is the "title not rendering" symptom. Checking the boolean and
-- cascading is the robust pattern. After a successful SetFont we kick the
-- layout via SetText so the change becomes visible (see kickRelayout).
local function setHeaderFont(entry)
  if not (entry.fs and entry.fs.SetFont) then return end

  -- 1) Requested LSM-named font (e.g. "Numen").
  if LSM and entry.lsmName then
    local path = LSM:Fetch("font", entry.lsmName)
    if path and entry.fs:SetFont(path, entry.size, entry.style) then
      kickRelayout(entry.fs); return
    end
  end

  -- 2) Profile-level fontFace (whatever the global "Font" dropdown points to).
  local path = Nock.UI.GetFont()
  if path and entry.fs:SetFont(path, entry.size, entry.style) then
    kickRelayout(entry.fs); return
  end

  -- 3) Hard fallback to the built-in Blizzard font — always present on disk,
  --    so this *must* succeed. If even this fails the FontString itself is
  --    bad; nothing more to try.
  entry.fs:SetFont(C.FONT.PATH, entry.size, entry.style)
  kickRelayout(entry.fs)
end

-- `onApply` is the caller's chance to re-paint anything SetFont clears. A
-- FontString's SHADOW does not survive a SetFont on this client, and the
-- re-applies below (the LSM cold-load callback, PLAYER_ENTERING_WORLD) land
-- long after the owner last painted -- so a look built on SetShadowColor /
-- SetShadowOffset would silently go out the first time a SharedMedia plugin
-- registers our face. Optional, called with the FontString after every apply,
-- and only the handful of callers that paint past the face need one.
local function applyHeaderFont(entry)
  setHeaderFont(entry)
  local after = entry.onApply
  if after then after(entry.fs) end
end

function Nock.UI.RegisterHeaderFontString(fs, lsmFontName, size, style, onApply)
  local entry = { fs = fs, lsmName = lsmFontName, size = size, style = style or "THICKOUTLINE",
                  onApply = onApply }
  headerFontStrings[#headerFontStrings + 1] = entry
  applyHeaderFont(entry)
end

local function refreshHeaderFontStrings()
  for _, e in ipairs(headerFontStrings) do applyHeaderFont(e) end
end

-- Safe SetFont: tries the given path, then C.FONT.PATH if that fails. Mirrors
-- the cascade in applyHeaderFont so a bad LSM path can never leave a
-- FontString blank. Also kicks a relayout via SetText (see kickRelayout) so a
-- mid-life font change actually re-rasterizes.
-- The first FontString to use a font FILE in a client session stays blank
-- until its font really changes (same-args SetFont is a no-op); the first
-- successful user of each path bounces the size once. The skin's own faces
-- get the same in UI/Skin.lua; this covers every LSM-picked face (the React
-- font, the warning labels). Ruling of 2026-09-23.
local warmPaths = {}
local function setFace(fs, path, size, style)
  if not fs:SetFont(path, size, style) then return false end
  if not warmPaths[path] then
    warmPaths[path] = true
    fs:SetFont(path, size + 1, style)
    fs:SetFont(path, size, style)
  end
  return true
end

local function safeSetFont(fs, path, size, style)
  if not (fs and fs.SetFont) then return end
  if path and setFace(fs, path, size, style) then kickRelayout(fs); return end
  fs:SetFont(C.FONT.PATH, size, style)
  kickRelayout(fs)
end
-- Exported for the React views, which apply their own (reactFont-resolved)
-- font outside the fontStrings registry but want the same bad-path cascade.
Nock.UI.SafeSetFont = safeSetFont

-- The React skin's text look on a React-scoped string (the React cooldown
-- grid): reactFont when set, else the global face; the React size delta;
-- the React style and shadow. Used by the media refresh and by the slot
-- builder, so a slot created after the login refresh (the grid pools lazily)
-- does not sit in the global font until the next settings change.
function Nock.UI.ApplyReactTextLook(fs, scale)
  safeSetFont(fs, Nock.UI.GetReactFont() or Nock.UI.GetFont(),
              math.max(6, math.floor(Nock.UI.GetReactCdFontSize() * (scale or 1) + 0.5)), Nock.UI.GetReactFontStyle())
  Nock.UI.ApplyReactTextShadow(fs)
end

function Nock.UI.RefreshMedia()
  for _, e in ipairs(barFills) do
    if e.fill and e.fill.SetTexture then
      e.fill:SetTexture(Nock.UI.GetBarTextureFor(e.key))
    end
  end
  local fontPath = Nock.UI.GetFont()
  for _, e in ipairs(fontStrings) do
    if e.clientOwned then
      if not (e.fs.IsForbidden and e.fs:IsForbidden()) then
        pcall(Nock.UI.ApplyReactTextLook, e.fs, e.scale)
      end
    elseif e.react then
      Nock.UI.ApplyReactTextLook(e.fs, e.scale)
    else
      safeSetFont(e.fs, fontPath, math.floor((C.FONT[e.sizeKey] or C.FONT.SIZE_OVERLAY) * (e.scale or 1) + 0.5), e.style)
    end
  end
  refreshHeaderFontStrings()
  for _, slot in ipairs(iconSlots) do
    Nock.UI.ApplyIconBorder(slot)
  end
  Nock.UI.RefreshBarStyles()
end

-- When a SharedMedia plugin (e.g. FojjiCore, which registers "Numen") loads
-- AFTER our headers have already been created, re-apply so the header
-- switches from its fallback to the real font without a /reload.
--
-- Belt-and-suspenders: also re-apply on PLAYER_ENTERING_WORLD. By PEW all
-- enabled addons have finished file-loading, so every LSM:Register call has
-- happened — this catches any case where the LSM callback chain misses
-- (version mismatches between embedded copies, etc.). Cheap: it's one extra
-- SetFont per header per login.
if LSM and LSM.RegisterCallback then
  LSM.RegisterCallback(Nock.UI, "LibSharedMedia_Registered", function(_, mediatype)
    if mediatype == "font" then refreshHeaderFontStrings() end
  end)
end

do
  local f = CreateFrame("Frame")
  f:RegisterEvent("PLAYER_ENTERING_WORLD")
  f:RegisterEvent("PLAYER_LOGIN")
  f:SetScript("OnEvent", function() refreshHeaderFontStrings() end)
end

-- Internal: dump the header-font registry so we can verify the cold-load race
-- is resolved. Each entry should show a path with "Numen" in it post-login if
-- FojjiCore is loaded. Surfaced via `/nock fonts` (copy window).
function Nock.UI._DumpHeaderFonts()
  local stamp = (date and date("%H:%M:%S")) or tostring(GetTime())
  local fcLoaded = "?"
  local chk = Nock.API.IsAddOnLoaded
  if chk then fcLoaded = chk("FojjiCore") and "yes" or "no" end
  local lsmNumen = LSM and (LSM:Fetch("font", "Numen", true)) or nil  -- noDefault=true → real nil if missing
  local lines = {
    ("Nock /nock fonts @%s"):format(stamp),
    ("  FojjiCore loaded: %s     LSM has 'Numen' registered: %s")
      :format(fcLoaded, tostring(lsmNumen ~= nil)),
    ("  LSM:Fetch('font','Numen') -> %s"):format(tostring(lsmNumen)),
    "  Headers (per registered FontString):",
  }
  for i, e in ipairs(headerFontStrings) do
    local cur = (e.fs and e.fs.GetFont) and (e.fs:GetFont()) or "<nil>"
    local resolved = LSM and e.lsmName and LSM:Fetch("font", e.lsmName) or "<no-LSM>"
    lines[#lines + 1] = ("    [%d] want=%s size=%s style=%s"):format(
      i, tostring(e.lsmName), tostring(e.size), tostring(e.style))
    lines[#lines + 1] = ("        current  = %s"):format(tostring(cur))
    lines[#lines + 1] = ("        LSM:Fetch= %s"):format(tostring(resolved))
  end
  lines[#lines + 1] = ""
  lines[#lines + 1] = "Interpretation:"
  lines[#lines + 1] = "  - current ends in Numen.ttf      -> font correct"
  lines[#lines + 1] = "  - current ends in FRIZQT__.TTF but LSM:Fetch shows Numen.ttf -> re-apply not running (bug in callback chain)"
  lines[#lines + 1] = "  - both end in FRIZQT__.TTF       -> FojjiCore not loaded (or Numen not registered)"
  return table.concat(lines, "\n")
end

-- Shared copyable text window. Single instance, reused — call with any block
-- of text and it shows, focuses, and selects-all so Ctrl+C works immediately.
-- Same shape as Modules/RangeFinder.lua's local copy window, hoisted here so
-- other diagnostics can share it.
local copyBox
function Nock.UI.ShowCopyBox(text)
  if not copyBox then
    local f = CreateFrame("Frame", "NockCopyBox", UIParent, "BackdropTemplate")
    f:SetSize(620, 380)
    f:SetPoint("CENTER")
    f:SetFrameStrata("DIALOG")
    f:SetMovable(true); f:EnableMouse(true); f:RegisterForDrag("LeftButton")
    f:SetScript("OnDragStart", f.StartMoving)
    f:SetScript("OnDragStop", f.StopMovingOrSizing)
    Nock.UI.ApplyBackdrop(f)

    local sf = CreateFrame("ScrollFrame", "NockCopyBoxScroll", f, "UIPanelScrollFrameTemplate")
    sf:SetPoint("TOPLEFT", 14, -14)
    sf:SetPoint("BOTTOMRIGHT", -34, 44)
    local eb = CreateFrame("EditBox", nil, sf)
    eb:SetMultiLine(true)
    eb:SetAutoFocus(false)
    eb:SetFontObject(_G.ChatFontNormal or _G.GameFontHighlightSmall)
    eb:SetWidth(560)
    eb:SetScript("OnEscapePressed", function() f:Hide() end)
    -- The text is selected for copying, so any key (a movement key, say)
    -- replaces the whole report. Restore it: the box is for reading out,
    -- never for editing.
    eb:SetScript("OnTextChanged", function(e, userInput)
      if userInput and f._text and e:GetText() ~= f._text then
        e:SetText(f._text)
        e:HighlightText()
        e:SetCursorPosition(0)
      end
    end)
    sf:SetScrollChild(eb)
    f.eb = eb

    local close = CreateFrame("Button", nil, f, "UIPanelButtonTemplate")
    close:SetSize(90, 22)
    close:SetPoint("BOTTOMRIGHT", -14, 12)
    close:SetText("Close")
    close:SetScript("OnClick", function() f:Hide() end)

    copyBox = f
  end
  copyBox._text = text or ""
  copyBox.eb:SetText(text or "")
  local _, nl = tostring(text or ""):gsub("\n", "\n")
  copyBox.eb:SetHeight(math.max(320, (nl + 2) * 14))
  copyBox:Show()
  copyBox.eb:SetFocus()
  copyBox.eb:HighlightText()
  copyBox.eb:SetCursorPosition(0)
end

-- Twin of the copybox for text coming IN: an empty box, Import hands the text
-- (and the "Save as" name, "" when left blank) to `onAccept` and closes,
-- Cancel/Escape just close.
local pasteBox
function Nock.UI.ShowPasteBox(title, onAccept)
  if not pasteBox then
    local f = CreateFrame("Frame", "NockPasteBox", UIParent, "BackdropTemplate")
    f:SetSize(620, 380)
    f:SetPoint("CENTER")
    f:SetFrameStrata("DIALOG")
    f:SetMovable(true); f:EnableMouse(true); f:RegisterForDrag("LeftButton")
    f:SetScript("OnDragStart", f.StartMoving)
    f:SetScript("OnDragStop", f.StopMovingOrSizing)
    Nock.UI.ApplyBackdrop(f)
    f.title = f:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    f.title:SetPoint("TOPLEFT", 14, -12)
    -- "Save as": the profile name the import lands in; blank = the name the
    -- string carries (usually the sender's, which stacks as "Default (2)").
    local nameLabel = f:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    nameLabel:SetPoint("TOPLEFT", 14, -36)
    nameLabel:SetText("Save as")
    local nameBox = CreateFrame("EditBox", nil, f, "InputBoxTemplate")
    nameBox:SetSize(260, 20)
    nameBox:SetPoint("LEFT", nameLabel, "RIGHT", 10, 0)
    nameBox:SetAutoFocus(false)
    nameBox:SetMaxLetters(40)
    nameBox:SetScript("OnEscapePressed", function() f:Hide() end)
    f.nameBox = nameBox
    local sf = CreateFrame("ScrollFrame", "NockPasteBoxScroll", f, "UIPanelScrollFrameTemplate")
    sf:SetPoint("TOPLEFT", 14, -62)
    sf:SetPoint("BOTTOMRIGHT", -34, 44)
    local eb = CreateFrame("EditBox", nil, sf)
    eb:SetMultiLine(true)
    eb:SetAutoFocus(false)
    eb:SetFontObject(_G.ChatFontNormal or _G.GameFontHighlightSmall)
    eb:SetWidth(560)
    eb:SetHeight(292)
    eb:SetScript("OnEscapePressed", function() f:Hide() end)
    sf:SetScrollChild(eb)
    f.eb = eb
    local go = CreateFrame("Button", nil, f, "UIPanelButtonTemplate")
    go:SetSize(90, 22); go:SetPoint("BOTTOMRIGHT", -14, 12); go:SetText("Import")
    go:SetScript("OnClick", function()
      local text = f.eb:GetText()
      local name = (f.nameBox:GetText() or ""):gsub("^%s+", ""):gsub("%s+$", "")
      f:Hide()
      if f.onAccept then f.onAccept(text, name) end
    end)
    local cancel = CreateFrame("Button", nil, f, "UIPanelButtonTemplate")
    cancel:SetSize(90, 22); cancel:SetPoint("RIGHT", go, "LEFT", -8, 0); cancel:SetText("Cancel")
    cancel:SetScript("OnClick", function() f:Hide() end)
    pasteBox = f
  end
  pasteBox.title:SetText(title or "Paste")
  pasteBox.onAccept = onAccept
  pasteBox.eb:SetText("")
  pasteBox.nameBox:SetText("")
  pasteBox:Show()
  pasteBox.eb:SetFocus()
end

-- Re-applies the current iconBorder profile setting to an existing slot. Used
-- both at slot creation and from RefreshMedia when settings change. Updates
-- the slot's backdrop AND the icon's anchor (thicker borders eat more inset).
function Nock.UI.ApplyIconBorder(slot)
  -- Fixed-skin slots (React grid) keep their hardcoded 1px border; RefreshMedia
  -- re-applies the profile border to every registered slot, so opt out here.
  if slot._fixedBorder then return end
  local edge, edgeSize, iconInset = getIconBorderInfo()
  slot:SetBackdrop({
    bgFile   = SOLID_TEX,
    edgeFile = edge,
    edgeSize = edgeSize,
    insets   = { left = edgeSize, right = edgeSize, top = edgeSize, bottom = edgeSize },
  })
  slot:SetBackdropColor(unpack(C.COLORS.BG))
  slot:SetBackdropBorderColor(unpack(C.COLORS.BORDER))
  if slot.icon then
    slot.icon:ClearAllPoints()
    slot.icon:SetPoint("TOPLEFT",     slot, "TOPLEFT",     iconInset, -iconInset)
    slot.icon:SetPoint("BOTTOMRIGHT", slot, "BOTTOMRIGHT", -iconInset, iconInset)
  end
end

-- The 1 px backdrop, sized in DEVICE pixels. A 1-unit edge is 1.2 px at UI
-- scale 0.64 on 1440p and rasterises as one or two rows depending on where the
-- frame sits (the Forever "double border", 2026-09-22); an edge of
-- DeviceWidth(1) units is always one row. One table per edge size, shared.
-- Frames that took one are remembered (weak) so a UI-scale change can re-fit
-- them: Nock.UI.RefreshPixelBackdrops.
local pixelBackdrops = {}
local pixelBackdropFrames = setmetatable({}, { __mode = "k" })

function Nock.UI.PixelEdge(frame)
  return Nock.UI.DeviceWidth(1, Nock.UI.PixelScale(frame))
end

function Nock.UI.PixelBackdrop(frame)
  local e = Nock.UI.PixelEdge(frame)
  local key = ("%.4f"):format(e)
  local t = pixelBackdrops[key]
  if not t then
    t = {
      bgFile   = SOLID_TEX,
      edgeFile = SOLID_TEX,
      edgeSize = e,
      insets   = { left = e, right = e, top = e, bottom = e },
    }
    pixelBackdrops[key] = t
  end
  if frame then
    frame._pixelEdge = e
    pixelBackdropFrames[frame] = true
  end
  return t
end

-- Re-fit every remembered backdrop whose device edge changed (UI scale or
-- resolution change). SetBackdrop resets the colours, so the current ones are
-- read back first and restored.
function Nock.UI.RefreshPixelBackdrops()
  for f in pairs(pixelBackdropFrames) do
    local e = Nock.UI.PixelEdge(f)
    if e ~= f._pixelEdge then
      local r, g, b, a = f:GetBackdropColor()
      local br, bg, bb, ba = f:GetBackdropBorderColor()
      f:SetBackdrop(Nock.UI.PixelBackdrop(f))
      if r then f:SetBackdropColor(r, g, b, a) end
      if br then f:SetBackdropBorderColor(br, bg, bb, ba) end
      if f._pixelInset then Nock.UI.PixelInset(f._pixelInset, f) end
    end
  end
end

-- A panel's close control, as a TEXTURE rather than a glyph. Every text drawn
-- in a Nock panel goes through the user's LibSharedMedia font, and most of the
-- popular ones (Numen among them) carry no U+2715 — the review window's close
-- button rendered as an empty box for anyone not on the default face. Blizzard's
-- UIPanelCloseButton has no font in it at all, so it cannot go wrong; the
-- scenarios window has used it since it was built.
--
-- `size` is the box, not the artwork: the template's texture carries its own
-- transparent margin, so a 24 px button reads as a slightly smaller X.
function Nock.UI.CloseButton(parent, size, onClick)
  local b = CreateFrame("Button", nil, parent, "UIPanelCloseButton")
  b:SetSize(size or 24, size or 24)
  if onClick then b:SetScript("OnClick", onClick) end
  return b
end

function Nock.UI.ApplyBackdrop(frame, bgColor, borderColor)
  frame:SetBackdrop(Nock.UI.PixelBackdrop(frame))
  frame:SetBackdropColor(unpack(bgColor or C.COLORS.BG))
  frame:SetBackdropBorderColor(unpack(borderColor or C.COLORS.BORDER))
end

-- textureKey (optional): a profile key holding a per-bar LSM texture override.
-- "" / nil in that profile field → the bar uses the global barTexture.
-- styleKey (optional): a key PREFIX for this bar's track styling block (see
-- ApplyBarStyle). Omit it and the bar keeps the hardcoded black backdrop.
function Nock.UI.CreateBar(parent, name, width, height, fillColor, textureKey, styleKey)
  local f = CreateFrame("Frame", name, parent, "BackdropTemplate")
  f:SetSize(width, height)
  Nock.UI.ApplyBackdrop(f)
  if styleKey then Nock.UI.RegisterBarBackdrop(f, styleKey) end

  local fill = f:CreateTexture(nil, "ARTWORK")
  fill:SetTexture(Nock.UI.GetBarTextureFor(textureKey))
  fill:SetPoint("TOPLEFT", 1, -1)
  fill:SetPoint("BOTTOMLEFT", 1, 1)
  fill:SetVertexColor(unpack(fillColor or C.COLORS.CAST_BAR))
  fill:SetWidth(math.max(1, width - 2))
  f.fill = fill
  f.maxWidth = width - 2
  Nock.UI.RegisterBarFill(fill, textureKey)

  local text = f:CreateFontString(nil, "OVERLAY")
  text:SetFont(Nock.UI.GetFont(), C.FONT.SIZE_OVERLAY, "OUTLINE")
  text:SetPoint("CENTER")
  text:SetTextColor(unpack(C.COLORS.TEXT))
  f.text = text
  Nock.UI.RegisterFontString(text, "SIZE_OVERLAY", "OUTLINE")

  return f
end

function Nock.UI.SetBarFill(bar, progress01)
  local p = math.max(0, math.min(1, progress01 or 0))
  bar.fill:SetWidth(math.max(0.01, p * bar.maxWidth))
end

-- Anchor a bar's fill texture to the LEFT (default) or RIGHT edge. Right-anchored
-- bars grow/drain from the right instead of the left — used by the swing-bar
-- "inverse" direction modes. Width is still driven by SetBarFill; only the side
-- the fill hugs changes. Idempotent; callers cache to avoid per-tick re-anchoring.
function Nock.UI.SetBarFillReverse(bar, reverse)
  bar.fill:ClearAllPoints()
  if reverse then
    bar.fill:SetPoint("TOPRIGHT", -1, -1)
    bar.fill:SetPoint("BOTTOMRIGHT", -1, 1)
  else
    bar.fill:SetPoint("TOPLEFT", 1, -1)
    bar.fill:SetPoint("BOTTOMLEFT", 1, 1)
  end
end

-- `reactScoped` (optional) marks the slot's texts as React-scoped for the
-- font registry — pass true from React views (the CD grid) so reactFont, when
-- set, overrides the global fontFace there. See RegisterFontString.
function Nock.UI.CreateIconSlot(parent, name, size, reactScoped)
  local f = CreateFrame("Frame", name, parent, "BackdropTemplate")
  f:SetSize(size, size)
  -- ApplyIconBorder (called at end) sets the backdrop AND positions the icon
  -- based on the active iconBorder/iconBorderSize profile values.

  local glow = CreateFrame("Frame", nil, f, "BackdropTemplate")
  glow:SetPoint("TOPLEFT", f, "TOPLEFT", -3, 3)
  glow:SetPoint("BOTTOMRIGHT", f, "BOTTOMRIGHT", 3, -3)
  glow:SetBackdrop({
    bgFile   = SOLID_TEX,
    edgeFile = SOLID_TEX,
    edgeSize = 3,
    insets   = { left = 3, right = 3, top = 3, bottom = 3 },
  })
  glow:SetBackdropColor(0, 0, 0, 0)
  glow:SetBackdropBorderColor(0, 0.9, 0.9, 1)
  glow:Hide()
  f.glow = glow

  local icon = f:CreateTexture(nil, "ARTWORK")
  -- Initial 2/-2 inset is a placeholder; ApplyIconBorder (called below) sets
  -- the final position based on the active border thickness.
  icon:SetPoint("TOPLEFT", 2, -2)
  icon:SetPoint("BOTTOMRIGHT", -2, 2)
  icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)
  icon:SetTexture("Interface\\Icons\\INV_Misc_QuestionMark")
  f.icon = icon

  -- Radial cooldown swipe over the icon. Idle until SetCooldown(start, dur) is
  -- called; Clear() to stop. Inherited APIs (SetHideCountdownNumbers, etc.) are
  -- 7.x+ so safe on Anniversary TBC.
  local cd = CreateFrame("Cooldown", nil, f, "CooldownFrameTemplate")
  cd:SetAllPoints(icon)
  if cd.SetHideCountdownNumbers then cd:SetHideCountdownNumbers(true) end
  if cd.SetDrawSwipe           then cd:SetDrawSwipe(true)           end
  if cd.SetDrawEdge            then cd:SetDrawEdge(false)           end
  if cd.SetSwipeColor          then cd:SetSwipeColor(0, 0, 0, 0.75) end
  -- Hide any FontString child the template may have created so Blizzard's
  -- built-in countdown can't bleed through if SetHideCountdownNumbers above
  -- was a no-op on this client. (External addons like OmniCC create their own
  -- FontStrings as siblings, so this doesn't affect them.)
  for _, region in ipairs({ cd:GetRegions() }) do
    if region and region.GetObjectType and region:GetObjectType() == "FontString" then
      region:SetAlpha(0)
      region:Hide()
    end
  end
  -- noCooldownCount is set per-slot by the consumer (Frame_Cooldowns) once
  -- it has decided whether an external CD-text addon is installed.
  f.cooldown = cd

  -- Text-layer child frame, sits one level above the cooldown so the swipe
  -- never paints over the time/count numbers.
  local textLayer = CreateFrame("Frame", nil, f)
  textLayer:SetAllPoints(f)
  textLayer:SetFrameLevel(cd:GetFrameLevel() + 1)

  local cdText = textLayer:CreateFontString(nil, "OVERLAY")
  cdText:SetFont(Nock.UI.GetFont(), C.FONT.SIZE_OVERLAY, "OUTLINE")
  cdText:SetPoint("CENTER")
  cdText:SetTextColor(unpack(C.COLORS.TEXT))
  f.cdText = cdText
  Nock.UI.RegisterFontString(cdText, "SIZE_OVERLAY", "OUTLINE", reactScoped)

  -- Bottom-right stack count (item charge counts etc.). Empty by default.
  local countText = textLayer:CreateFontString(nil, "OVERLAY")
  countText:SetFont(Nock.UI.GetFont(), math.floor(C.FONT.SIZE_OVERLAY * COUNT_SCALE + 0.5), "OUTLINE")
  countText:SetPoint("BOTTOMRIGHT", -2, 2)
  countText:SetTextColor(unpack(C.COLORS.TEXT))
  f.countText = countText
  Nock.UI.RegisterFontString(countText, "SIZE_OVERLAY", "OUTLINE", reactScoped, COUNT_SCALE)

  -- Top-left badge (e.g. Drums "players in range"). Empty by default; only
  -- the Drums cooldown slot populates it.
  local topText = textLayer:CreateFontString(nil, "OVERLAY")
  topText:SetFont(Nock.UI.GetFont(), C.FONT.SIZE_OVERLAY, "OUTLINE")
  topText:SetPoint("TOPLEFT", 2, -2)
  topText:SetTextColor(unpack(C.COLORS.TEXT))
  f.topText = topText
  Nock.UI.RegisterFontString(topText, "SIZE_OVERLAY", "OUTLINE", reactScoped)
  if reactScoped then
    Nock.UI.ApplyReactTextLook(cdText)
    Nock.UI.ApplyReactTextLook(countText, COUNT_SCALE)
    Nock.UI.ApplyReactTextLook(topText)
  end

  -- Register for live border-refresh and apply the current border style.
  iconSlots[#iconSlots + 1] = f
  Nock.UI.ApplyIconBorder(f)

  return f
end

-- Mana-bar center text, shared by the classic mana bar (manaBarText) and the
-- React mana bar (reactManaText). Pure — LuaJIT-tested in
-- Tests/mana_format_test.lua. Callers diff on the integer inputs + mode so
-- the format only runs when the displayed value changes (perf rule).
-- Crop for each half of a glued pair tile (two spells sharing one cooldown,
-- e.g. Multi+Aimed on Forever): the middle of the icon at the half's own
-- aspect, the same 0.42 base crop the single tiles use. Pure; both halves
-- get the same rectangle. LuaJIT-tested in Tests/pair_icon_coords_test.lua.
-- Icon zoom (gridIconZoom, suggested by Shekza, 2026-09-26): the percentage trimmed off each edge of a grid
-- icon. 8 cuts Blizzard's border (the historic crop); less shows more of the
-- icon, which upscaled icon packs want. Clamped 0..15. Pure.
Nock.UI.ICON_ZOOM_DEFAULT = 8
function Nock.UI.IconSpan(zoomPct)
  local z = tonumber(zoomPct) or Nock.UI.ICON_ZOOM_DEFAULT
  if z < 0 then z = 0 elseif z > 15 then z = 15 end
  return 0.5 - z / 100
end

-- A grid tile's crop: the icon's middle at the tile's aspect, trimmed by the
-- zoom. Returns left, right, top, bottom texcoords. Pure.
function Nock.UI.IconCoords(tileW, tileH, zoomPct)
  local s = Nock.UI.IconSpan(zoomPct)
  local w, h = tileW or 0, tileH or 0
  local xSpan, ySpan = s, s
  if w > 0 and h > 0 then
    if w >= h then ySpan = s * (h / w) else xSpan = s * (w / h) end
  end
  return 0.5 - xSpan, 0.5 + xSpan, 0.5 - ySpan, 0.5 + ySpan
end

-- GCD swipe on grid tiles (gridGcdSwipe, suggested by Shekza, 2026-09-26): the way
-- Blizzard's bars show it, from each tile's OWN spell cooldown, which during
-- the GCD is the GCD for a spell on it and nothing for one off it (Kill
-- Command, racials); items never. A second, lighter swipe under the tile's
-- own: cleared while the tile has a cooldown of its own.
Nock.UI.GCD_SWIPE_MAX = 1.6   -- a reading longer than this is the spell's own cooldown

-- TBC: is this (start, duration) reading the GCD? Pure.
function Nock.UI.IsGcdReading(start, duration)
  return type(start) == "number" and type(duration) == "number" and start > 0
    and duration > 0 and duration <= Nock.UI.GCD_SWIPE_MAX
end

function Nock.UI.EnsureGcdSwipe(slot)
  if slot.gcdCd or not slot.cooldown then return slot.gcdCd end
  local g = CreateFrame("Cooldown", nil, slot, "CooldownFrameTemplate")
  g:SetAllPoints(slot.icon)
  g:SetFrameLevel(slot.cooldown:GetFrameLevel())
  if g.SetHideCountdownNumbers then g:SetHideCountdownNumbers(true) end
  if g.SetDrawEdge  then g:SetDrawEdge(false) end
  if g.SetDrawBling then g:SetDrawBling(false) end
  if g.SetSwipeColor then g:SetSwipeColor(0, 0, 0, 0.55) end
  g.noCooldownCount = true   -- OmniCC & co: no numbers on a GCD
  -- made while the hawk bars show: off like the cooldown swipe (SetSlotHawkBars)
  if slot.hawkBars and slot.hawkBars.on then g:SetAlpha(0) end
  slot.gcdCd = g
  return g
end

-- Start (or clear) a tile's GCD swipe. `spellId` nil (an item, unresolved)
-- or `own` (the tile is on its own cooldown) clears it. Forever reads the
-- client's duration object (secret in combat; the widget takes it as is).
function Nock.UI.FeedGcdSwipe(slot, spellId, own)
  local g = slot.gcdCd
  if not g then return end
  if not spellId or own then g:Clear(); return end
  local API = Nock.API
  if Nock.Flavor and Nock.Flavor.forever then
    local obj = API and API.SpellCooldownDuration and API.SpellCooldownDuration(spellId)
    if obj and g.SetCooldownFromDurationObject then
      g:SetCooldownFromDurationObject(obj, true)
    else
      g:Clear()
    end
    return
  end
  local s, d
  if API and API.SpellCooldown then s, d = API.SpellCooldown(spellId) end
  if Nock.UI.IsGcdReading(s, d) then g:SetCooldown(s, d) else g:Clear() end
end

-- Hide / restore Blizzard's player cast bar (hideBlizzardCastBar), shared by
-- the TBC (Modules/CastBar.lua) and Forever (Forever/CastBar.lua) cast bar
-- modules. Hiding is UnregisterAllEvents + Hide, plus an OnShow guard: a
-- modern client (Edit Mode) may show the bar again. Restoring re-runs the
-- bar's own OnLoad (Classic-era global or the mixin method) for its events;
-- no Show, the bar shows itself on the next cast. Only what was hidden this
-- session is ever restored. Returns false when a restore found no OnLoad
-- (the caller tells the user a /reload brings it back), true otherwise.
local blizzCastHidden = false
function Nock.UI.SetBlizzardCastBarHidden(hide)
  local frame = _G.PlayerCastingBarFrame or _G.CastingBarFrame
  if not frame then return true end
  if hide then
    if not blizzCastHidden then
      blizzCastHidden = true
      frame:UnregisterAllEvents()
      frame:Hide()
      if not frame._nockShowGuard and frame.HookScript then
        frame._nockShowGuard = true
        frame:HookScript("OnShow", function(f) if blizzCastHidden then f:Hide() end end)
      end
    end
    return true
  end
  if not blizzCastHidden then return true end
  blizzCastHidden = false
  if type(_G.CastingBarFrame_OnLoad) == "function" then
    -- Classic-era args, matching CastingBarFrame.xml's player bar OnLoad.
    return pcall(_G.CastingBarFrame_OnLoad, frame, "player", true, false)
  elseif type(frame.OnLoad) == "function" then
    return pcall(frame.OnLoad, frame)
  end
  return false
end

-- The game's breath / fatigue / Feign Death bars (MirrorTimerContainer on a
-- modern client, MirrorTimer1..3 on an older one): hidden while Nock's cast bar
-- shows the timers. No events are unregistered, so showing again needs no
-- reload: the next timer the client starts shows as before.
local blizzMirrorHidden = false
function Nock.UI.SetBlizzardMirrorTimersHidden(hide)
  blizzMirrorHidden = hide and true or false
  local frames = {}
  if _G.MirrorTimerContainer then frames[1] = _G.MirrorTimerContainer end
  for i = 1, (_G.MIRRORTIMER_NUMTIMERS or 3) do
    local f = _G["MirrorTimer" .. i]
    if f then frames[#frames + 1] = f end
  end
  for _, f in ipairs(frames) do
    if not f._nockMirrorGuard and f.HookScript then
      f._nockMirrorGuard = true
      f:HookScript("OnShow", function(fr) if blizzMirrorHidden then fr:Hide() end end)
    end
    if blizzMirrorHidden then f:Hide() end
  end
  return true
end

function Nock.UI.PairIconCoords(tileW, tileH, zoomPct)
  local half = (tileW or 0) / 2
  local h = tileH or 0
  local base = Nock.UI.IconSpan(zoomPct)
  local xSpan, ySpan = base, base
  if half > 0 and h > 0 then
    if half >= h then ySpan = base * (h / half) else xSpan = base * (half / h) end
  end
  local c = { 0.5 - xSpan, 0.5 + xSpan, 0.5 - ySpan, 0.5 + ySpan }
  return c, { c[1], c[2], c[3], c[4] }
end

function Nock.UI.FormatManaText(mode, cur, max, pct)
  if mode == "none"  then return "" end
  if mode == "value" then return string.format("%d", cur) end
  if mode == "both"  then return string.format("%d / %d", cur, max) end
  if mode == "percentPlain" then return string.format("%d", pct) end
  return string.format("%d%%", pct)   -- "percent" (default)
end

-- Severity colour for the Auto Shot delay readout, mirroring the React WA's
-- thresholds (seconds): >=0.50 red, >=0.25 orange, >=0.10 yellow, else green.
-- Shared by the classic swing row and the React cluster.
-- The Auto Shot delay readout's tier colours: green under 0.10 s late,
-- yellow from 0.10, orange from 0.25, red from 0.50. Each tier is a profile
-- colour (Bars -> Delay readout on Forever) with the reference look as the
-- fallback; `p` is the profile (Nock.db.profile when omitted).
Nock.UI.DELAY_COLORS = {
  good = { 0.000, 1.000, 0.596, 1 },
  low  = { 1.000, 0.957, 0.408, 1 },
  mid  = { 1.000, 0.702, 0.000, 1 },
  high = { 0.769, 0.118, 0.227, 1 },
}
local DELAY_TIER_KEY = { good = "reactColorDelayGood", low = "reactColorDelayLow", mid = "reactColorDelayMid", high = "reactColorDelayHigh" }

function Nock.UI.DelaySeverityColor(sec, p)
  local tier
  if sec >= 0.50 then tier = "high"
  elseif sec >= 0.25 then tier = "mid"
  elseif sec >= 0.10 then tier = "low"
  else tier = "good" end
  p = p or (Nock.db and Nock.db.profile)
  local c = p and p[DELAY_TIER_KEY[tier]]
  if type(c) ~= "table" or type(c[1]) ~= "number" then c = Nock.UI.DELAY_COLORS[tier] end
  return c[1], c[2], c[3]
end

-- The readout's own look (Forever, Bars -> Delay readout): where it hangs on
-- the Auto Shot bar and in what face. Returns anchor, x, y, fontPath (nil =
-- the React font), size, flags. Pure: `p` is the profile.
local DELAY_ANCHORS = { LEFT = true, CENTER = true, RIGHT = true }
Nock.UI.DELAY_FONT_SIZE = 8

function Nock.UI.DelayTextLayout(p)
  p = p or {}
  local anchor = DELAY_ANCHORS[p.reactDelayAnchor] and p.reactDelayAnchor or "CENTER"
  local x = tonumber(p.reactDelayOffsetX) or 0
  local y = tonumber(p.reactDelayOffsetY) or 0
  local font
  local name = p.reactDelayFont
  if type(name) == "string" and name ~= "" and LSM then
    font = LSM:Fetch("font", name, true) or nil
  end
  local size = tonumber(p.reactDelayFontSize) or Nock.UI.DELAY_FONT_SIZE
  if size < 6 then size = 6 elseif size > 40 then size = 40 end
  local flags = p.reactDelayFontThick == true and "THICKOUTLINE" or "OUTLINE"
  return anchor, x, y, font, size, flags
end

function Nock.UI.SetIconHighlight(slot, color)
  if color then
    slot.glow:SetBackdropBorderColor(unpack(color))
    slot.glow:Show()
  else
    slot.glow:Hide()
  end
end

-- Geometry of the slot's highlight border: `contained` keeps the edge inside
-- the slot's own bounds; otherwise it hangs `size` px outside (the historic
-- look — the border "flows over" the tile).
function Nock.UI.ApplyGlowStyle(slot, size, contained)
  if not slot.glow then return end
  local out = contained and 0 or size
  slot.glow:ClearAllPoints()
  slot.glow:SetPoint("TOPLEFT", slot, "TOPLEFT", -out, out)
  slot.glow:SetPoint("BOTTOMRIGHT", slot, "BOTTOMRIGHT", out, -out)
  slot.glow:SetBackdrop({
    bgFile   = SOLID_TEX,
    edgeFile = SOLID_TEX,
    edgeSize = size,
    insets   = { left = size, right = size, top = size, bottom = size },
  })
  slot.glow:SetBackdropColor(0, 0, 0, 0)
  -- Caller must re-apply border color via SetIconHighlight after this.
end

-- The inset glow: four additive gradients on the slot's text layer (above the
-- swipe, under the numbers), each fading from `color` at the icon's edge to
-- nothing `depth` units in. Built on first use; `color` nil hides it. Diffed
-- on the slot, so the painter may call it on every look change.
local function edgeGradient(t, orient, inner, r, g, b, a)
  local CC = _G.CreateColor
  if t.SetGradient and CC then
    local full, none = CC(r, g, b, a), CC(r, g, b, 0)
    -- HORIZONTAL runs left -> right, VERTICAL bottom -> top
    if inner then t:SetGradient(orient, none, full) else t:SetGradient(orient, full, none) end
  else
    t:SetVertexColor(r, g, b, a * 0.5)
  end
end

function Nock.UI.SetIconInsetGlow(slot, color, depth)
  local key = color and (color[1] .. "," .. color[2] .. "," .. color[3] .. "," .. (color[4] or 1) .. "," .. depth) or nil
  if slot._insetKey == key then return end
  slot._insetKey = key
  local e = slot._inset
  if not color then
    if e then for i = 1, 4 do e[i]:Hide() end end
    return
  end
  local icon = slot.icon
  if not e then
    local host = slot.cdText and slot.cdText:GetParent() or slot
    e = {}
    for i = 1, 4 do
      local t = host:CreateTexture(nil, "ARTWORK")
      t:SetTexture(SOLID_TEX)
      t:SetBlendMode("ADD")
      e[i] = t
    end
    -- left, right, top, bottom
    e[1]:SetPoint("TOPLEFT", icon, "TOPLEFT");      e[1]:SetPoint("BOTTOMLEFT", icon, "BOTTOMLEFT")
    e[2]:SetPoint("TOPRIGHT", icon, "TOPRIGHT");    e[2]:SetPoint("BOTTOMRIGHT", icon, "BOTTOMRIGHT")
    e[3]:SetPoint("TOPLEFT", icon, "TOPLEFT");      e[3]:SetPoint("TOPRIGHT", icon, "TOPRIGHT")
    e[4]:SetPoint("BOTTOMLEFT", icon, "BOTTOMLEFT"); e[4]:SetPoint("BOTTOMRIGHT", icon, "BOTTOMRIGHT")
    slot._inset = e
  end
  local r, g, b, a = color[1], color[2], color[3], color[4] or 1
  e[1]:SetWidth(depth);  edgeGradient(e[1], "HORIZONTAL", false, r, g, b, a)
  e[2]:SetWidth(depth);  edgeGradient(e[2], "HORIZONTAL", true,  r, g, b, a)
  e[3]:SetHeight(depth); edgeGradient(e[3], "VERTICAL",   true,  r, g, b, a)
  e[4]:SetHeight(depth); edgeGradient(e[4], "VERTICAL",   false, r, g, b, a)
  for i = 1, 4 do e[i]:Show() end
end

function Nock.UI.SetGlowBorderSize(slot, size)
  Nock.UI.ApplyGlowStyle(slot, size, false)
end

local LCG = LibStub and LibStub("LibCustomGlow-1.0", true)

-- LibCustomGlow keeps its frame pools in file-local upvalues, so when a *newer*
-- MINOR of the library loads mid-session — BigWigs_Plugins is LoadOnDemand and
-- bundles a higher one than most addons ship — its file re-runs, rebinds
-- PixelGlow_Start/Stop to brand-new pools, and every glow frame we already
-- started still belongs to the retired pool. The library's Stop then hands a
-- foreign frame to the new pool, Blizzard's ObjectPoolMixin:Release rejects it
-- ("Attempted to release object ... that doesn't belong to this pool"), and
-- because the reject path skips the pool's resetter the `_PixelGlow<key>` field
-- is never cleared off our icon — so the central tick replays the same error on
-- every frame, thousands of times, and the orphaned ring keeps animating.
--
-- Detach such orphans ourselves before asking the library to touch them. Field
-- names are exactly what LibCustomGlow's addFrameAndTex stores: glowName .. key.
local GLOW_FIELDS = {
  { field = "_PixelGlowNockNext",      pool = "GlowFramePool"  },
  { field = "_AutoCastGlowNockNextAC", pool = "GlowFramePool"  },
  { field = "_ButtonGlow",             pool = "ButtonGlowPool" },
}

-- Diagnostic counter; inspect in-game with
--   /run print(Nock.UI.glowOrphansDropped)
Nock.UI.glowOrphansDropped = 0

local function poolOwns(pool, frame)
  if pool.IsActive then return pool:IsActive(frame) end
  if pool.activeObjects then return pool.activeObjects[frame] ~= nil end
  return true -- unrecognised pool shape: leave the decision to the library
end

local function dropOrphanedGlows(slot)
  if not LCG then return end
  for i = 1, #GLOW_FIELDS do
    local entry = GLOW_FIELDS[i]
    local f = slot[entry.field]
    if f then
      local pool = LCG[entry.pool]
      if pool and not poolOwns(pool, f) then
        slot[entry.field] = nil
        f:SetScript("OnUpdate", nil)
        f:Hide()
        f:ClearAllPoints()
        Nock.UI.glowOrphansDropped = Nock.UI.glowOrphansDropped + 1
      end
    end
  end
end

function Nock.UI.SetIconAlertGlow(slot, on, color)
  if not LCG then return end
  dropOrphanedGlows(slot)
  if on then
    LCG.ButtonGlow_Start(slot, color, 0.3)
  else
    LCG.ButtonGlow_Stop(slot)
  end
end

-- Profile-driven "next action" highlight. Each call stops *all* previously
-- started effects on the slot before optionally starting the configured one,
-- so changing the rotNextEffect setting cleanly hands off without leaving the
-- old glow running.
local function stopAllNextHighlights(slot)
  Nock.UI.SetIconHighlight(slot, nil)
  if not LCG then return end
  dropOrphanedGlows(slot)
  if LCG.PixelGlow_Stop     then LCG.PixelGlow_Stop(slot, "NockNext")        end
  if LCG.ButtonGlow_Stop    then LCG.ButtonGlow_Stop(slot)                   end
  if LCG.AutoCastGlow_Stop  then LCG.AutoCastGlow_Stop(slot, "NockNextAC")   end
end

-- Compact signature of a color for change-detection. Handles the {r,g,b,a}
-- array form (what everything here uses) and nil.
local function colorSig(c)
  if type(c) ~= "table" then return "-" end
  return string.format("%.3f/%.3f/%.3f/%.3f", c[1] or 0, c[2] or 0, c[3] or 0, c[4] or 1)
end

-- thicknessOverride (optional): pixel-ring line thickness. Defaults to 2;
-- the buff tracker passes 1 for a finer line since its icons are small.
--
-- Idempotent: most callers guard their on=true calls behind their own state
-- diff, but several off-paths don't — e.g. TotemTracker calls this with
-- on=false on three slots EVERY tick whenever the totem panel is hidden (which,
-- for a non-shaman, is always). Each such call used to run the full
-- stopAllNextHighlights → three LibCustomGlow *_Stop* calls, 30×/sec × 3 slots
-- for nothing. That churn is also what turned a single post-BigWigs-load pool
-- mismatch into thousands of "release object that doesn't belong to this pool"
-- errors. We stash the applied signature on the slot and no-op when the request
-- hasn't changed, matching the "frames early-exit when data is unchanged" rule.
--
-- effectOverride (optional): draw with this effect instead of rotNextEffect.
-- The buff/debuff grids pass their own (see SetIconMissingHighlight).
function Nock.UI.SetIconNextHighlight(slot, on, colorOverride, thicknessOverride, effectOverride)
  -- Resolve the target parameters first so the signature reflects exactly what
  -- we'd draw (effect + color + thickness), then compare against last applied.
  local effect, color, thickness
  if on then
    effect = effectOverride or profile("rotNextEffect", "pixelGlow")
    if effect == "none" then on = false end
  end
  if on then
    color = colorOverride or profile("rotNextColor", nil) or C.COLORS.NEXT_HIGHLIGHT
    thickness = thicknessOverride or 2
  end

  local sig = on
    and (tostring(effect) .. "|" .. colorSig(color) .. "|" .. tostring(thickness))
    or "off"
  if slot._nockNextSig == sig then return end
  slot._nockNextSig = sig

  stopAllNextHighlights(slot)
  if not on then return end

  if effect == "static" or not LCG then
    Nock.UI.SetIconHighlight(slot, color)
    return
  end

  if effect == "pixelGlow" and LCG.PixelGlow_Start then
    LCG.PixelGlow_Start(slot, color, 10, 0.25, nil, thickness, nil, nil, true, "NockNext")
  elseif effect == "buttonGlow" and LCG.ButtonGlow_Start then
    LCG.ButtonGlow_Start(slot, color, 0.3)
  elseif effect == "autoCastGlow" and LCG.AutoCastGlow_Start then
    -- Signature is (r, color, N, frequency, scale, xOffset, yOffset, key) — the
    -- key is the 8th arg, NOT the 9th (that's frameLevel, and a string there
    -- blows up on GetFrameLevel()+key). One nil too many here also meant the
    -- glow landed on `_AutoCastGlow` while our Stop looked for the keyed field,
    -- so it could never be switched off.
    LCG.AutoCastGlow_Start(slot, color, nil, nil, nil, nil, nil, "NockNextAC")
  else
    -- Fallback if the chosen LCG entrypoint isn't present on this client.
    Nock.UI.SetIconHighlight(slot, color)
  end
end

-- The buff/debuff grids' "missing" highlight style: the grid's own
-- <prefix>MissingEffect / <prefix>MissingColor, nothing borrowed from the
-- rotation's next-action highlight any more (it used to be, and the only
-- control over a missing-buff border was three tabs away under Rotation).
-- The effect defaults to "none" -- a greyed icon is the baseline, the border
-- is opt-in -- and a missing colour falls back to the next-action green so an
-- old profile never hands AceConfigDialog a nil. Returns effect, color.
-- LuaJIT-tested in Tests/tracker_missing_highlight_test.lua.
function Nock.UI.MissingHighlightStyle(prefix)
  return profile(prefix .. "MissingEffect", "none"),
         profile(prefix .. "MissingColor", nil) or C.COLORS.NEXT_HIGHLIGHT
end

-- SetIconNextHighlight for a grid slot, styled by MissingHighlightStyle.
-- Thickness 1: these icons are small, so the default 2px ring is too bold.
function Nock.UI.SetIconMissingHighlight(slot, on, prefix)
  if not on then return Nock.UI.SetIconNextHighlight(slot, false) end
  local effect, color = Nock.UI.MissingHighlightStyle(prefix)
  return Nock.UI.SetIconNextHighlight(slot, true, color, 1, effect)
end

function Nock.UI.CreateZoneSquare(parent, name, width, height)
  local f = CreateFrame("Frame", name, parent, "BackdropTemplate")
  f:SetSize(width, height)
  Nock.UI.ApplyBackdrop(f, C.COLORS.ZONE_INACTIVE_BG, C.COLORS.ZONE_INACTIVE_BORDER)

  local label = f:CreateFontString(nil, "OVERLAY")
  label:SetFont(Nock.UI.GetFont(), C.FONT.SIZE_OVERLAY, "OUTLINE")
  label:SetPoint("CENTER")
  label:SetTextColor(unpack(C.COLORS.TEXT))
  f.label = label
  Nock.UI.RegisterFontString(label, "SIZE_OVERLAY", "OUTLINE")

  return f
end

function Nock.UI.SetZoneActive(square, active)
  local C2 = Nock.Constants.COLORS
  if active then
    square:SetBackdropColor(unpack(C2.ZONE_ACTIVE_BG))
    square:SetBackdropBorderColor(unpack(C2.ZONE_ACTIVE_BORDER))
  else
    square:SetBackdropColor(unpack(C2.ZONE_INACTIVE_BG))
    square:SetBackdropBorderColor(unpack(C2.ZONE_INACTIVE_BORDER))
  end
end

-- Countdown encoding shared by the React buff row (UI/Frame_ReactBuffs.lua) and
-- the React corner icons (UI/Frame_ReactCorners.lua). Returns a diff key, the
-- rendered string, and whether it sits in the expiring-red band — so callers
-- can skip both the string build and the color call when nothing changed.
--
--   tval  0 = no text (steady aura), negative = whole minutes, positive = seconds
--
-- This lives here rather than in either view because two copies of it drifted
-- once already in this codebase's history for the clip threshold.
local REACT_LOW_SEC = 3

function Nock.UI.ReactCountdown(exp, dur, now)
  exp = exp or 0
  dur = dur or 0
  local rem = exp - now
  if rem < 0 then rem = 0 end

  local tval
  if exp <= 0 or dur <= 0 or rem <= 0 then
    tval = 0
  elseif rem >= 90 then
    tval = -math.ceil(rem / 60)
  else
    tval = math.ceil(rem)
  end

  if tval == 0 then
    return 0, "", false
  elseif tval < 0 then
    return tval, string.format("%dm", -tval), false
  end
  return tval, tostring(tval), tval <= REACT_LOW_SEC
end

-- React icon box: 1px black border, dark fill, cropped icon, a centered
-- countdown and a bottom state label. Never registered with RegisterBarFill /
-- RegisterFontString — React media is its own channel: SetReactSlotSize
-- resolves reactFont directly ("" = the reference C.FONT.PATH) and every
-- caller re-runs it on NOCK_VISUALS_CHANGED.
--
-- Font sizes are derived from the box edge against the reference 26px slot
-- (9px countdown, 7px label) so a resized corner icon stays in proportion and
-- the 26px buff row renders exactly as before.
local REACT_SLOT_BG   = { 0.08, 0.08, 0.08, 0.90 }
local REACT_SLOT_TEXT = { 1.00, 1.00, 1.00, 1.00 }
local REACT_SLOT_LOW  = { 0.77, 0.12, 0.23, 1.00 }
local REACT_SLOT_REF  = 26

local function reactSlotFonts(size)
  local time  = math.max(7, math.floor(size * 9 / REACT_SLOT_REF + 0.5))
  local label = math.max(6, math.floor(size * 7 / REACT_SLOT_REF + 0.5))
  return time, label
end

function Nock.UI.SetReactSlotSize(slot, size)
  slot:SetSize(size, size)
  local timeSize, labelSize = reactSlotFonts(size)
  -- reactFont/reactFontSize overrides ("" / 9 = the reference look). Every
  -- SetReactSlotSize caller re-runs on NOCK_VISUALS_CHANGED, so a change
  -- applies live.
  local font = Nock.UI.GetReactFont() or C.FONT.PATH
  local d = Nock.UI.GetReactFontDelta()
  local style = Nock.UI.GetReactFontStyle()
  safeSetFont(slot.time,  font, math.max(6, timeSize + d),  style)
  safeSetFont(slot.label, font, math.max(6, labelSize + d), style)
  Nock.UI.ApplyReactTextShadow(slot.time)
  Nock.UI.ApplyReactTextShadow(slot.label)
  -- The buff row's countdown nudge (a display face's digits can sit off
  -- the box centre; the bar labels are fine and stay put): the reference
  -- tile's centre anchor moves, a boxed countdown (the Forever client row,
  -- slot._timeBoxed) moves both corners.
  -- Re-anchored only on a change; 0/0 is the reference anchor exactly.
  local ox, oy = Nock.UI.GetReactTextOffsetX(), Nock.UI.GetReactTextOffsetY()
  if slot.time and slot.time.SetPoint and (slot._timeOffX ~= ox or slot._timeOffY ~= oy) then
    slot._timeOffX, slot._timeOffY = ox, oy
    slot.time:ClearAllPoints()
    if slot._timeBoxed then
      slot.time:SetPoint("TOPLEFT", slot, "TOPLEFT", ox, oy)
      slot.time:SetPoint("BOTTOMRIGHT", slot, "BOTTOMRIGHT", ox, oy)
    else
      slot.time:SetPoint("CENTER", slot, "CENTER", ox, oy)
    end
  end
end

function Nock.UI.CreateReactSlot(parent, name, size)
  local slot = CreateFrame("Frame", name, parent, "BackdropTemplate")
  -- One DEVICE pixel edge and icon inset (see SeamPx): the buff row overlaps
  -- neighbours by that pixel, so a 1-unit inset let them cover each other.
  Nock.UI.ApplyBackdrop(slot, REACT_SLOT_BG, { 0, 0, 0, 1 })

  local icon = slot:CreateTexture(nil, "ARTWORK")
  Nock.UI.PixelInset(icon, slot)
  icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)
  slot.icon = icon

  -- Countdown (center) and state label (bottom) are separate FontStrings so
  -- neither ever needs a SetFont call at repaint time.
  local time = slot:CreateFontString(nil, "OVERLAY")
  time:SetPoint("CENTER", slot, "CENTER", 0, 0)
  time:SetTextColor(unpack(REACT_SLOT_TEXT))
  slot.time = time

  local label = slot:CreateFontString(nil, "OVERLAY")
  label:SetPoint("BOTTOM", slot, "BOTTOM", 0, 2)
  slot.label = label

  Nock.UI.SetReactSlotSize(slot, size)
  slot:Hide()
  return slot
end

-- Repaint one slot from `item` = { icon, exp, dur, label, sub, desat }. Every
-- mutation sits behind a diff so the 10 Hz lane costs nothing when idle.
-- A non-nil `item.label` puts the slot in label mode (state text, no
-- countdown); otherwise it renders the ReactCountdown text.
--
-- `sub` is the additive form of the same bottom line: it rides ALONGSIDE the
-- countdown instead of replacing it. Label mode ignores it -- the two would be
-- competing for one FontString, and `label` is the mode that asked for it.
local SLOT_ICON_CROP = { 0.08, 0.92, 0.08, 0.92 }
function Nock.UI.PaintReactSlot(slot, item, now)
  if item.icon ~= slot._icon then
    slot.icon:SetTexture(item.icon)
    slot._icon = item.icon
  end
  -- The spell-icon crop unless the item names an atlas cell (`coords`, a
  -- table kept by the producer so identity diffs it): the pet happiness face.
  local coords = item.coords or SLOT_ICON_CROP
  if coords ~= slot._coords then
    slot.icon:SetTexCoord(coords[1], coords[2], coords[3], coords[4])
    slot._coords = coords
  end
  local desat = item.desat and true or false
  if desat ~= slot._desat then
    slot.icon:SetDesaturated(desat)
    slot._desat = desat
  end

  if item.label then
    if slot._mode ~= "l" then
      slot.time:SetText("")
      slot._tval, slot._low, slot._mode = nil, nil, "l"
      -- _label is dropped too: it may hold a `sub` caption from the other mode,
      -- which would make an identical label diff equal and skip its colouring.
      slot._label = nil
    end
    if item.label ~= slot._label then
      slot.label:SetText(item.label)
      -- MISSING is the actionable nag (nothing down at all) — red; RANGE is
      -- positional info — plain white.
      if item.label == "MISSING" then
        slot.label:SetTextColor(unpack(REACT_SLOT_LOW))
      else
        slot.label:SetTextColor(unpack(REACT_SLOT_TEXT))
      end
      slot._label = item.label
    end
    return
  end

  if slot._mode ~= "t" then
    slot.label:SetText("")
    slot._label, slot._mode = nil, "t"
    slot.label:SetTextColor(unpack(REACT_SLOT_TEXT))
  end

  -- "" rather than nil as the empty value: _label starts nil after a mode flip,
  -- so a nil `sub` still has to clear the string exactly once and then diff
  -- equal forever after.
  local sub = item.sub or ""
  if sub ~= slot._label then
    slot.label:SetText(sub)
    slot._label = sub
  end

  local tval, text, low = Nock.UI.ReactCountdown(item.exp, item.dur, now)
  if tval ~= slot._tval then
    slot.time:SetText(text)
    slot._tval = tval
  end
  if low ~= slot._low then
    slot._low = low
    if low then
      slot.time:SetTextColor(unpack(REACT_SLOT_LOW))
    else
      slot.time:SetTextColor(unpack(REACT_SLOT_TEXT))
    end
  end
end

-- A cluster's built-in top-to-bottom bar order, and the sanitizer for the
-- user override (profile.reactBarOrder / fluffyBarOrder, mutated by Up/Down
-- executes on the HUD tabs). Anything that isn't a table means "built-in"; a
-- table is deduped, stripped of unknown keys, and topped up with whatever it
-- is missing, so every bar always places exactly once no matter what the
-- profile holds. Pure — LuaJIT-tested in Tests/react_order_test.lua. Callers
-- must treat the result as read-only: the fallback IS the shared built-in
-- table.
local function resolveBarOrder(stored, builtin, set)
  if type(stored) ~= "table" then return builtin end
  local out, seen = {}, {}
  for i = 1, #stored do
    local k = stored[i]
    if set[k] and not seen[k] then
      seen[k] = true
      out[#out + 1] = k
    end
  end
  for i = 1, #builtin do
    local k = builtin[i]
    if not seen[k] then out[#out + 1] = k end
  end
  return out
end

local function orderSet(order)
  local set = {}
  for i = 1, #order do set[order[i]] = true end
  return set
end

local REACT_BAR_ORDER   = { "auto", "melee", "range", "mana" }
local REACT_BAR_SET     = orderSet(REACT_BAR_ORDER)
-- Forever: the weave strip (UI/ReactWeaveStrip.lua) is its own row under the
-- melee bar. TBC never sees the key (an old profile's order appends it).
local REACT_BAR_ORDER_F = { "auto", "melee", "weave", "range", "mana" }
local REACT_BAR_SET_F   = orderSet(REACT_BAR_ORDER_F)
function Nock.UI.ResolveReactBarOrder(stored)
  if Nock.Flavor and Nock.Flavor.forever then
    local out = resolveBarOrder(stored, REACT_BAR_ORDER_F, REACT_BAR_SET_F)
    -- A stored order from before the weave row would append it at the
    -- bottom; the row belongs under the melee bar until the user moves it.
    if type(stored) == "table" then
      local hasWeave = false
      for i = 1, #stored do if stored[i] == "weave" then hasWeave = true end end
      if not hasWeave and out ~= REACT_BAR_ORDER_F then
        local wi, mi
        for i = 1, #out do
          if out[i] == "weave" then wi = i elseif out[i] == "melee" then mi = i end
        end
        if wi and mi and wi ~= mi + 1 then
          table.remove(out, wi)
          if wi < mi then mi = mi - 1 end
          table.insert(out, mi + 1, "weave")
        end
      end
    end
    return out
  end
  return resolveBarOrder(stored, REACT_BAR_ORDER, REACT_BAR_SET)
end

local FLUFFY_BAR_ORDER = { "swing", "ranged", "melee", "range", "mana" }
local FLUFFY_BAR_SET   = orderSet(FLUFFY_BAR_ORDER)
function Nock.UI.ResolveFluffyBarOrder(stored)
  return resolveBarOrder(stored, FLUFFY_BAR_ORDER, FLUFFY_BAR_SET)
end

-- ---------------------------------------------------------------------------
-- React auto-bar axis projection. ONE definition of "a fraction of the cycle,
-- as a point on the bar" -- the clip/wind-up marks, the eWS brackets and the
-- GCD divider all place through this. The clip-threshold lesson is
-- that this arithmetic drifts the moment it exists in two places.
--
-- Returns (edge, x, mirrored): anchor the texture's CENTER to `edge` of the bar
-- at offset `x`. When `mirrored` (converge only) the caller places a SECOND
-- texture at "RIGHT" with -x; otherwise the second texture is hidden.
--
-- converge measures each of the mirrored pair across the HALF width; the
-- directional modes measure a single mark across the FULL inner width from the
-- fill's own origin edge. The 1px inset matches the fills, which start 1px in
-- from the border.
-- ---------------------------------------------------------------------------
-- ---------------------------------------------------------------------------
-- Device-pixel helpers. A "pixel" in SetWidth/SetPoint is a LOGICAL unit; the
-- real conversion to screen pixels is effectiveScale x physicalHeight / 768
-- (the client's coordinate space is 768 units tall at scale 1 whatever the
-- monitor -- probe-proven 2026-08-26, see Skin.PixelsPerUnit). Treating the
-- bare effective scale as that conversion was this section's original sin:
-- every "device" width came out physicalHeight/768 too wide (x1.875 at 1440p,
-- x1.4 at 1080p) and the snap grid was that much too coarse, so a "2 px" mark
-- was really 3.75 physical px landing between columns -- rasterised at
-- whatever width the phase bought it, differently per monitor and per mark.
--
-- So mark widths are specified in DEVICE pixels and converted here, and mark
-- positions are snapped so the quad's edges land on device boundaries instead
-- of straddling two columns at half brightness. The snap must happen in
-- ABSOLUTE screen space (pass `originPx`): the bar's own edges sit at
-- arbitrary sub-pixel positions, and its left and right edges carry DIFFERENT
-- fractional phases, so an offset snapped relative to an unsnapped edge still
-- rasterises 1 px on one side and 2 px on the other (mirrored-mark report,
-- 2026-08-31). Credit: Joosy contributed the absolute physical-pixel-grid
-- snapping approach (see ATTRIBUTION.md).
-- ---------------------------------------------------------------------------

-- Physical pixels per LOCAL unit of `frame`, guarded for the pre-layout /
-- headless cases (no GetPhysicalScreenSize -> bare effective scale, which is
-- what the pure tests exercise). Returns nil when there is nothing sensible
-- to scale by, which every consumer below treats as "no conversion".
-- Duplicates Skin.PixelsPerUnit's conversion on purpose: Widgets must not
-- depend on Skin.
function Nock.UI.PixelScale(frame)
  if not (frame and frame.GetEffectiveScale) then return nil end
  local s = frame:GetEffectiveScale()
  if type(s) ~= "number" or s <= 0 then return nil end
  if GetPhysicalScreenSize then
    local _, h = GetPhysicalScreenSize()
    if h and h > 0 then s = s * h / 768 end
  end
  return s
end

-- Logical width that renders as exactly `nDevice` real screen pixels.
function Nock.UI.DeviceWidth(nDevice, scale)
  local n = tonumber(nDevice) or 1
  if n <= 0 then n = 1 end
  local s = tonumber(scale)
  if not s or s <= 0 then return n end
  return n / s
end

-- Snap a CENTER coordinate so an `nDevice`-wide quad centred on it covers whole
-- device pixels. An even width wants its centre on a device boundary; an odd
-- width wants it on a half-pixel -- otherwise a 1px line is split across two
-- columns at half brightness each, which is exactly the "it looks 1px, then it
-- doesn't" flicker. Never moves a mark by as much as a device pixel, so the
-- threshold it marks stays where the maths put it.
--
-- `originPx` (optional) is the anchor edge's position in PHYSICAL pixels
-- (edge units x PixelScale): with it the snap happens in absolute screen
-- space, the only space the pixel grid actually lives in. Without it the snap
-- is relative -- exact only when the anchor edge itself sits on the grid.
function Nock.UI.PixelSnapCenter(x, scale, nDevice, originPx)
  local v = tonumber(x) or 0
  local s = tonumber(scale)
  if not s or s <= 0 then return v end
  local n = tonumber(nDevice) or 1
  local half = (n % 2 == 0) and 0 or 0.5
  local o = tonumber(originPx) or 0
  local d = v * s + o
  d = math.floor(d - half + 0.5) + half
  return (d - o) / s
end

-- A length or offset in units rounded to whole device pixels, the counterpart
-- of DeviceWidth for heights and row offsets: a 10.3-unit row at 1 px per
-- unit is 10 px, so the row below it starts on a pixel row too. Zero stays
-- zero (offsets); clamp heights with DeviceWidth(1, scale) at the call site.
function Nock.UI.DeviceRound(units, scale)
  local v = tonumber(units) or 0
  local s = tonumber(scale)
  if not s or s <= 0 then return v end
  return math.floor(v * s + 0.5) / s
end

-- ---------------------------------------------------------------------------
-- Shared 1 px seams. Tiles and bars that butt together overlap by their
-- border so neighbours share ONE black line. That only works when the overlap
-- is exactly one DEVICE pixel and every icon/fill is inset by exactly one
-- device pixel: sibling frames at one frame level draw layer by layer, so a
-- neighbour's ARTWORK covers every border it overlaps. A 1-UNIT overlap with
-- independently rounded edges came out 0-3 px at UI scales off 1 px/unit:
-- 2 px hid both borders and ate a pixel of the tile ("the bottom row clips
-- the top row"), 0 px drew a double line. So seam layouts are computed in
-- whole device pixels and only converted to units at SetPoint/SetSize time.
-- ---------------------------------------------------------------------------

-- A length in units as whole device pixels (at least 1). No scale = 1 px/unit.
function Nock.UI.SeamPx(units, scale)
  local s = tonumber(scale)
  if not s or s <= 0 then s = 1 end
  local px = math.floor((tonumber(units) or 0) * s + 0.5)
  if px < 1 then px = 1 end
  return px
end

-- SeamPx rounded up to an EVEN count: a width split into two halves (the
-- React converge bars) needs the halves to meet on a whole pixel, and every
-- React row shares the cluster's width so their edges line up.
function Nock.UI.EvenPx(units, scale)
  local px = Nock.UI.SeamPx(units, scale)
  if px % 2 == 1 then px = px + 1 end
  return px
end

-- Tile `i` of `n` splitting `totalPx` with shared 1 px seams: returns its left
-- offset and width, both in pixels. Widths differ by at most one pixel, the
-- outer edges are exactly 0 and totalPx, neighbours overlap by exactly 1.
function Nock.UI.SeamSplit(totalPx, n, i)
  local span = totalPx - 1
  local l = math.floor((i - 1) * span / n)
  local r = math.floor(i * span / n) + 1
  return l, r - l
end

-- A React cast-bar-shaped row (the cast bar, the EotB pulse row stacked on
-- it) laid out in whole device pixels, so rows built by it stack and line up
-- column for column at any UI scale. `r` = { panel, iconF, icon, bar, fill,
-- lag (optional, right-pinned) }. The panel is `h` tall rounded to whole
-- pixels and welded on `below`'s top sharing one device-px border; the square
-- icon box and the bar share one device-px seam; icon, fill and lag sit one
-- device px inside their borders. Returns that edge (units) and the pixel
-- scale, for Nock.UI.IconBarFillWidth.
function Nock.UI.LayoutIconBarRow(r, below, h)
  local dev = Nock.UI.PixelScale(below) or Nock.UI.PixelScale(r.panel)
  local e = Nock.UI.DeviceWidth(1, dev)
  h = math.max(Nock.UI.DeviceRound(h, dev), 3 * e)
  local panel = r.panel
  panel:SetHeight(h)
  panel:ClearAllPoints()
  panel:SetPoint("BOTTOMLEFT",  below, "TOPLEFT",  0, -e)
  panel:SetPoint("BOTTOMRIGHT", below, "TOPRIGHT", 0, -e)
  r.iconF:SetSize(h, h)
  r.iconF:ClearAllPoints()
  r.iconF:SetPoint("TOPLEFT", panel, "TOPLEFT", 0, 0)
  r.icon:ClearAllPoints()
  r.icon:SetPoint("TOPLEFT",     r.iconF, "TOPLEFT",     e, -e)
  r.icon:SetPoint("BOTTOMRIGHT", r.iconF, "BOTTOMRIGHT", -e, e)
  r.bar:ClearAllPoints()
  r.bar:SetPoint("TOPLEFT", r.iconF, "TOPRIGHT", -e, 0)
  r.bar:SetPoint("BOTTOMRIGHT", panel, "BOTTOMRIGHT", 0, 0)
  r.fill:ClearAllPoints()
  r.fill:SetPoint("TOPLEFT",    r.bar, "TOPLEFT",    e, -e)
  r.fill:SetPoint("BOTTOMLEFT", r.bar, "BOTTOMLEFT", e, e)
  if r.lag then
    r.lag:ClearAllPoints()
    r.lag:SetPoint("TOPRIGHT",    r.bar, "TOPRIGHT",    -e, -e)
    r.lag:SetPoint("BOTTOMRIGHT", r.bar, "BOTTOMRIGHT", -e, e)
  end
  return e, dev
end

-- The fill width for `ratio` (0..1) of a LayoutIconBarRow bar `barW` wide:
-- the inner width between the borders, in whole device pixels, so a full
-- fill meets the right border exactly.
function Nock.UI.IconBarFillWidth(barW, ratio, e, dev)
  local inner = (tonumber(barW) or 0) - 2 * (e or 1)
  if ratio < 0 then ratio = 0 elseif ratio > 1 then ratio = 1 end
  return math.max(0.01, Nock.UI.DeviceRound(ratio * inner, dev))
end

-- Summon Hawk's tile bars (gridHawkBars, Forever): the widths of each hawk's
-- remaining part over an icon `innerW` wide, on whole device pixels (`dev` =
-- device pixels per unit). 0 for an absent hawk. Pure.
function Nock.UI.HawkBarWidths(innerW, top, bottom, dev)
  local w = tonumber(innerW) or 0
  local function one(share)
    if not share then return 0 end
    if share < 0 then share = 0 elseif share > 1 then share = 1 end
    return Nock.UI.DeviceRound(share * w, dev)
  end
  return one(top), one(bottom)
end

-- Paint the hawk bars on a grid slot: the top half for the hawk that ends
-- first, the bottom half for the next, each a strong gold over the remaining
-- part and a dark shade over the spent part. They draw on their own layer
-- ABOVE the cooldown and GCD swipes (user 2026-11-22: the swipes ran over
-- the bars), with the tile's text raised above them. `top` nil hides them
-- all. While they show, the cooldown and GCD swipes are faded out (alpha,
-- so their timing keeps running and returns untouched; user 2026-11-22).
-- Made on first use; a frame whose drawn widths did not change touches
-- nothing.
-- Tuned with the user in the browser tuner (2026-11-22): gold #ffcc4d at
-- 0.70, shade 0.55, a 1 px divider between the halves.
local HAWK_REMAIN = { 1, 204 / 255, 77 / 255, 0.70 }
local HAWK_SPENT  = { 0, 0, 0, 0.55 }
local HAWK_DIVIDER = { 0, 0, 0, 1 }
local function hawkSwipes(slot, a)
  if slot.cooldown then slot.cooldown:SetAlpha(a) end
  if slot.gcdCd then slot.gcdCd:SetAlpha(a) end
end
function Nock.UI.SetSlotHawkBars(slot, top, bottom)
  local hb = slot.hawkBars
  if top == nil then
    if hb and hb.on then
      hb.topRem:Hide(); hb.topSpent:Hide(); hb.botRem:Hide(); hb.botSpent:Hide(); hb.div:Hide()
      hb.on = false
      hawkSwipes(slot, 1)
    end
    return
  end
  if not hb then
    local layer = CreateFrame("Frame", nil, slot)
    layer:SetAllPoints(slot.icon)
    local base = slot.cooldown and slot.cooldown:GetFrameLevel() or 0
    layer:SetFrameLevel(base + 1)
    local tl = slot.cdText and slot.cdText:GetParent()
    if tl and tl:GetFrameLevel() <= base + 1 then tl:SetFrameLevel(base + 2) end
    local function mk(sub, col)
      local t = layer:CreateTexture(nil, "ARTWORK", nil, sub)
      t:SetColorTexture(col[1], col[2], col[3], col[4])
      if t.SetSnapToPixelGrid then t:SetSnapToPixelGrid(false) end
      if t.SetTexelSnappingBias then t:SetTexelSnappingBias(0) end
      t:Hide()
      return t
    end
    hb = { topRem = mk(4, HAWK_REMAIN), topSpent = mk(3, HAWK_SPENT),
           botRem = mk(4, HAWK_REMAIN), botSpent = mk(3, HAWK_SPENT), div = mk(5, HAWK_DIVIDER),
           on = false, layer = layer }
    slot.hawkBars = hb
  end
  local icon = slot.icon
  local iw, ih = icon:GetWidth() or 0, icon:GetHeight() or 0
  local dev = (Nock.UI.PixelScale and Nock.UI.PixelScale(slot)) or 1
  local w1, w2 = Nock.UI.HawkBarWidths(iw, top, bottom, dev)
  local h1 = Nock.UI.DeviceRound(ih / 2, dev)
  local w2k = bottom and w2 or -1
  if hb.on and hb.w1 == w1 and hb.w2 == w2k and hb.iw == iw and hb.ih == ih then return end
  if not hb.on then hawkSwipes(slot, 0) end
  hb.on, hb.w1, hb.w2, hb.iw, hb.ih = true, w1, w2k, iw, ih
  local function half(rem, spent, y, h, wRem, shown)
    if not shown then rem:Hide(); spent:Hide(); return end
    rem:ClearAllPoints(); spent:ClearAllPoints()
    rem:SetPoint("TOPLEFT", icon, "TOPLEFT", 0, -y)
    spent:SetPoint("TOPLEFT", icon, "TOPLEFT", wRem, -y)
    rem:SetHeight(h); spent:SetHeight(h)
    if wRem > 0 then rem:SetWidth(wRem); rem:Show() else rem:Hide() end
    if iw - wRem > 0 then spent:SetWidth(iw - wRem); spent:Show() else spent:Hide() end
  end
  half(hb.topRem, hb.topSpent, 0, h1, w1, true)
  half(hb.botRem, hb.botSpent, h1, ih - h1, w2, bottom ~= nil)
  -- the divider: one device pixel, the top half's last row
  local px = 1 / dev
  hb.div:ClearAllPoints()
  hb.div:SetPoint("TOPLEFT", icon, "TOPLEFT", 0, -(h1 - px))
  hb.div:SetHeight(px)
  hb.div:SetWidth(iw)
  hb.div:Show()
end

-- Anchor `region` inside `frame` by exactly one device pixel (the PixelBackdrop
-- edge) and remember it, so RefreshPixelBackdrops re-insets it when the UI
-- scale moves the grid.
function Nock.UI.PixelInset(region, frame)
  local e = Nock.UI.PixelEdge(frame)
  region:ClearAllPoints()
  region:SetPoint("TOPLEFT",     frame, "TOPLEFT",     e, -e)
  region:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", -e, e)
  frame._pixelInset = region
end

-- Offset correction (dx, dy in the frame's OWN units) that moves the edges
-- named by `point` onto whole device pixels, measured in absolute screen space
-- (GetLeft/GetTop x PixelScale, the eWS-mark approach). A CENTER anchor snaps
-- through the LEFT/TOP edge. Zero when the frame has no geometry yet.
function Nock.UI.PixelAlignOffsets(frame, point)
  local ps = Nock.UI.PixelScale(frame)
  if not ps or not frame.GetLeft then return 0, 0 end
  point = tostring(point or "")
  local ex, ey
  if point:find("RIGHT") then ex = frame:GetRight() else ex = frame:GetLeft() end
  if point:find("BOTTOM") then ey = frame:GetBottom() else ey = frame:GetTop() end
  local function delta(e)
    if type(e) ~= "number" then return 0 end
    local d = e * ps
    d = (math.floor(d + 0.5) - d) / ps
    if math.abs(d) < 1e-4 then return 0 end
    return d
  end
  return delta(ex), delta(ey)
end

-- SetPoint whose anchored edges land on whole device pixels: a 1 px backdrop
-- edge on a frame whose top sits at 500.5 rasterises as two half-bright rows
-- (the Forever "double border", 2026-09-22); anchoring at 500 or 501 draws one.
-- Sets the point, measures where it landed, re-sets it once with the
-- correction. For single-anchor frames only (it clears the points).
function Nock.UI.SetPointSnapped(frame, point, rel, relPoint, x, y)
  x = tonumber(x) or 0
  y = tonumber(y) or 0
  frame:SetPoint(point, rel, relPoint, x, y)
  local dx, dy = Nock.UI.PixelAlignOffsets(frame, point)
  if dx ~= 0 or dy ~= 0 then
    frame:ClearAllPoints()
    frame:SetPoint(point, rel, relPoint, x + dx, y + dy)
  end
end

-- Swing-bar fill progress (0..1) with a VISIBLE, EASED close and a jump-free
-- restart. Two facts from the Forever cycle log (2026-09-22): the tick lands
-- up to one interval short of the predicted release, and the server fires
-- within +-70 ms of it, so on an on-time or early shot the full bar is drawn
-- for one frame or not at all -- the eye reads "never reaches the centre";
-- snapping it shut read as a jump, and holding it shut then showing the new
-- cycle's true position read as "starts at 10%". `h` is the bar's own state
-- table (kept by the caller). Rules:
--   * while the cycle runs, the fill is the plain progress;
--   * when a new cycle starts (swingStart moved) with the bar not yet closed,
--     the fill glides from where it was to closed over `ease` seconds
--     (ease-out) and stays closed `hold` seconds; a bar that had already
--     closed keeps its `hold` from the moment it closed;
--   * the new cycle then starts from EMPTY and catches up to its true
--     position over `catch` seconds (smoothstep: continuous speed at both
--     ends), so there is no jump at the restart either.
-- The first cycle ever gets no glide and no catch-up.
-- The timings every swing bar uses (React, Classic, Fluffy): one definition.
Nock.UI.SWING_CLOSE = { ease = 0.06, hold = 0.04, catch = 0.30 }

-- A held Auto Shot (state.ranged.held, Forever: the shot cannot start its
-- wind-up) dims the ranged fill to this alpha; the fill itself sits at the
-- wind-up line. `cache` is the view's own table. One definition for the three
-- swing bars.
Nock.UI.SWING_HELD_ALPHA = 0.45
function Nock.UI.PaintHeld(cache, held, a, b)
  local alpha = held and Nock.UI.SWING_HELD_ALPHA or 1
  if cache.heldAlpha == alpha then return end
  cache.heldAlpha = alpha
  if a then a:SetAlpha(alpha) end
  if b then b:SetAlpha(alpha) end
end

-- A blank bar (no swing to show): the next live cycle is a fresh start, not
-- a shot to close.
function Nock.UI.SwingFillBlank(h)
  h.start, h.release, h.fullAt, h.holdUntil, h.glideAt, h.glideFrom, h.catchAt, h.lag =
    nil, nil, nil, nil, nil, nil, nil, nil
end

local function easeOut(x)
  if x <= 0 then return 0 elseif x >= 1 then return 1 end
  local y = 1 - x
  return 1 - y * y * y
end
local function smooth(x)
  if x <= 0 then return 0 elseif x >= 1 then return 1 end
  return x * x * (3 - 2 * x)
end

function Nock.UI.SwingFillProgress(h, swingStart, remaining, duration, now, hold, ease, catch)
  local p01 = 0
  if duration and duration > 0 then
    p01 = 1 - (remaining or 0) / duration
    if p01 < 0 then p01 = 0 elseif p01 > 1 then p01 = 1 end
  end
  hold, ease, catch = hold or 0, ease or 0, catch or 0
  local release = (swingStart or 0) + (duration or 0)
  -- A moved start with the release (nearly) where it was is the SAME shot
  -- re-anchored, not a new one: TBC shifts swingStart on every ranged haste
  -- edge to keep the release (Nock.ReanchorSwingStart), and practice derives
  -- it as nextShotAt - cycle. A real shot moves the release by about a whole
  -- duration. Adopt the new start without replaying the close.
  if swingStart ~= h.start and h.start and h.start > 0 and h.release and swingStart > 0
     and duration and duration > 0 and math.abs(release - h.release) < 0.5 * duration then
    h.start = swingStart
  end
  h.release = release
  if swingStart ~= h.start then
    if h.start and h.start > 0 then
      if h.fullAt then
        h.glideFrom, h.glideAt = nil, nil
        h.holdUntil = h.fullAt + hold
      else
        h.glideFrom, h.glideAt = h.lastP or 0, now
        h.holdUntil = now + ease + hold
      end
      h.catchAt, h.lag = nil, nil
    end
    h.start = swingStart
    h.fullAt = nil
  end
  if h.holdUntil then
    if now < h.holdUntil then
      local out = 1
      if h.glideAt and ease > 0 then
        out = h.glideFrom + (1 - h.glideFrom) * easeOut((now - h.glideAt) / ease)
      end
      h.lastP = out
      return out
    end
    h.holdUntil, h.glideFrom, h.glideAt = nil, nil, nil
    -- the restart: remember how far the true position already is, and work
    -- that lag off over `catch`
    if catch > 0 and p01 > 0 then h.catchAt, h.lag = now, p01 end
  end
  if h.catchAt then
    local t = (now - h.catchAt) / catch
    if t < 1 then
      p01 = p01 - h.lag * (1 - smooth(t))
      if p01 < 0 then p01 = 0 end
    else
      h.catchAt, h.lag = nil, nil
    end
  end
  if p01 >= 1 and not h.fullAt then h.fullAt = now end
  h.lastP = p01
  return p01
end

-- `scale` and `nDevice` are optional: pass both to have the result snapped to
-- the device-pixel grid (see Nock.UI.PixelSnapCenter). Omitted, the projection
-- is returned raw, which is what the pure-geometry tests assert. `leftPx` /
-- `rightPx` are the bar's edges in PHYSICAL pixels (GetLeft/GetRight x
-- PixelScale): with them the snap is absolute, so the quad lands on real
-- screen columns wherever the bar happens to sit. The 4th return is the
-- RIGHT-half offset of a mirrored (converge) pair -- the two edges carry
-- different sub-pixel phases, so the halves can no longer share one number;
-- apply it as SetPoint("CENTER", bar, "RIGHT", -xR, 0).
-- `inset` (optional, default 1) is the bar's edge in units -- one device pixel
-- (Nock.UI.PixelEdge), so the marks start where the fill starts.
function Nock.UI.ReactAxisPoint(frac, dir, halfW, innerW, scale, nDevice, leftPx, rightPx, inset)
  frac = tonumber(frac) or 0
  inset = tonumber(inset) or 1
  if frac < 0 then frac = 0 elseif frac > 1 then frac = 1 end
  local snap = Nock.UI.PixelSnapCenter
  -- A distance measured leftward from the RIGHT edge: its centre sits at
  -- (rightPx - d*scale) in device space, so snap THAT point and convert back.
  -- Without a right edge, keep the old relative form -- snap the distance,
  -- then let the sign be applied outside (snapping the negative directly
  -- would round the wrong way for odd widths).
  local function snapR(d)
    if rightPx then return -snap(-d, scale, nDevice, rightPx) end
    return snap(d, scale, nDevice)
  end
  if dir == "ltr" then
    return "LEFT", snap(inset + frac * (innerW or 0), scale, nDevice, leftPx), false
  elseif dir == "rtl" then
    return "RIGHT", -snapR(inset + frac * (innerW or 0)), false
  end
  -- converge (the reference look), inverse (the same mirrored axis; its
  -- callers pick the fraction through Nock.UI.AutoAxisFrac) and any
  -- unrecognised value.
  local d = inset + frac * (halfW or 0)
  return "LEFT", snap(d, scale, nDevice, leftPx), true, snapR(d)
end

-- ---------------------------------------------------------------------------
-- The "inverse" auto bar: a CENTRED fill that starts full at the shot, drains
-- to the middle over the cooldown, then regrows in the wind-up colour and is
-- full again at the release. Both phases end where the next one starts, so
-- this mode needs none of SwingFillProgress's close/catch-up.
-- ---------------------------------------------------------------------------

-- (frac, isWindup): the fill's extent as a fraction of the HALF width, and
-- which phase it is in. `windup` nil/0 leaves one phase: a plain drain.
function Nock.UI.InverseAutoPhase(remaining, duration, windup)
  local sd = tonumber(duration) or 0
  if sd <= 0 then return 0, false end
  local rem = tonumber(remaining) or 0
  local w = tonumber(windup) or 0
  if w < 0 then w = 0 elseif w > sd then w = sd end
  if w > 0 and rem <= w then
    if rem <= 0 then return 1, true end
    return 1 - rem / w, true
  end
  if rem >= sd then return 1, false end
  if rem <= w then return 0, false end
  return (rem - w) / (sd - w), false
end

-- The fraction to hand ReactAxisPoint for a threshold `T` seconds before the
-- release on a cycle of `sd` seconds. Every mark on the auto bar goes through
-- here so the marks and the fill cannot disagree about the axis. Inverse puts
-- the mark where the draining edge is at remaining == T; a threshold inside
-- the wind-up has no place on that axis, and nil says so.
function Nock.UI.AutoAxisFrac(dir, sd, T, windup)
  sd, T = tonumber(sd) or 0, tonumber(T) or 0
  if sd <= 0 then return nil end
  if dir == "inverse" then
    local w = tonumber(windup) or 0
    if w < 0 then w = 0 end
    if T <= w or w >= sd then return nil end
    return (sd - T) / (sd - w)
  end
  return (sd - T) / sd
end

-- Paint the two centred halves. `cache` is the bar's own table (wipe .w and
-- .windup to force a repaint); widths are whole device pixels and both setters
-- run only when the pixel width or the phase actually changed.
function Nock.UI.PaintInverseAuto(fillL, fillR, cache, frac, isWindup, halfW, scale, coolColor, windupColor)
  local fw = Nock.UI.DeviceRound((frac or 0) * (halfW or 0), scale)
  if fw ~= cache.w then
    cache.w = fw
    local w = math.max(0.01, fw)
    fillL:SetWidth(w)
    fillR:SetWidth(w)
  end
  if isWindup ~= cache.windup then
    cache.windup = isWindup
    local c = isWindup and windupColor or coolColor
    fillL:SetVertexColor(c[1], c[2], c[3], c[4] or 1)
    fillR:SetVertexColor(c[1], c[2], c[3], c[4] or 1)
  end
end

-- GCD progress for the divider, on the same 0-at-the-start / 1-at-the-end
-- convention the gold fill uses -- so the divider leaves the outer edge on the
-- press and closes on the centre as the GCD burns down.
--
-- nil means "draw nothing", and every non-running case must reach it: Core
-- zeroes state.gcd whenever the Steady probe isn't a GCD reading, and a zero
-- duration would otherwise divide to inf and park a line on the bar forever.
-- `remaining` is GetTime() against a server timestamp, so it is clamped both
-- ways rather than trusted.
function Nock.UI.ReactGcdFrac(gcd)
  if type(gcd) ~= "table" or not gcd.active then return nil end
  local dur = tonumber(gcd.duration)
  if not dur or dur <= 0 then return nil end
  local f = 1 - (tonumber(gcd.remaining) or 0) / dur
  if f < 0 then return 0 elseif f > 1 then return 1 end
  return f
end

-- ---------------------------------------------------------------------------
-- Free-placement wiring for the glued side panels (totem / pet status / repair).
-- One implementation so the three panels can't drift (the clip-threshold
-- lesson). The panel is almost fully covered by content (clickable slots on the
-- totem tracker), so dragging is handled by an overlay shown only while editing
-- that sits ABOVE the content and catches the drag — content clicks stay usable
-- when not editing. Saves to elementPositions[key] like the HUD rows.
-- ---------------------------------------------------------------------------

-- One-time wiring: overlay drag frame + nudge-pad registration. `applyGlue`
-- owns re-anchoring the panel to its welded spot (ClearAllPoints included).
function Nock.UI.EnsureFreePanel(panel, key, label, applyGlue)
  if panel._editBG then return end
  panel:SetMovable(true)
  panel:SetClampedToScreen(true)
  local bg = CreateFrame("Frame", nil, panel, "BackdropTemplate")
  bg:SetAllPoints(panel)
  bg:SetFrameLevel(panel:GetFrameLevel() + 10)  -- above the content so it catches drags
  Nock.UI.ApplyBackdrop(bg)
  bg:SetBackdropColor(0, 0, 0, 0.25)
  bg:SetBackdropBorderColor(unpack(C.COLORS.BORDER_UNLOCK))
  bg:EnableMouse(true)
  bg:RegisterForDrag("LeftButton")
  bg:SetScript("OnDragStart", function() panel:StartMoving(); panel._nockDragging = true end)
  bg:SetScript("OnDragStop", function()
    panel:StopMovingOrSizing()
    panel._nockDragging = false
    local pt, _, relPt, x, y = panel:GetPoint()
    local p = Nock.db.profile
    p.elementPositions = p.elementPositions or {}
    p.elementPositions[key] = { point = pt, relPoint = relPt, x = x, y = y }
  end)
  bg:Hide()
  panel._editBG = bg

  Nock.UI.RegisterNudgeable(panel, {
    key     = key:lower(),   -- "petstatus" / "totemtracker": the guided wizard's name for it
    label   = label,
    -- Drags are caught by the bg overlay above the content, so the selection
    -- click never reaches the panel itself.
    clickTarget = bg,
    active  = function() return Nock.FreeLayoutActive() end,
    get     = function()
      local p = Nock.db.profile.elementPositions
      return p and p[key]
    end,
    set     = function(pos)
      local p = Nock.db.profile
      p.elementPositions = p.elementPositions or {}
      p.elementPositions[key] = pos
      panel:ClearAllPoints()
      panel:SetPoint(pos.point, UIParent, pos.relPoint, pos.x, pos.y)
    end,
    -- Clearing the entry IS the reset: the next ApplyFreePanelPosition tick
    -- re-glues and re-captures, which is the only default the panel has.
    default = function()
      local p = Nock.db.profile
      if p.elementPositions then p.elementPositions[key] = nil end
      return nil
    end,
  })
end

-- Per-tick position pass (call from the panel's Refresh, before visibility
-- gates so leaving free mode re-glues even a hidden panel). Free: saved spot,
-- with a first-run capture of the glued spot so the panel doesn't jump; the
-- re-apply every tick is skipped mid-drag so the panel isn't yanked back.
-- Grid: re-glue when the scale changed or free mode just ended.
function Nock.UI.ApplyFreePanelPosition(panel, key, applyGlue, scale)
  local free = Nock.FreeLayoutActive()
  local s = scale or 1.0
  if free then
    if s ~= panel._nockScale then panel:SetScale(s); panel._nockScale = s end
    panel._editBG:SetShown(not Nock.IsLockedFor(key:lower()))
    if not panel._nockDragging then
      local p = Nock.db.profile
      p.elementPositions = p.elementPositions or {}
      local pos = p.elementPositions[key]
      if pos then
        panel:ClearAllPoints()
        panel:SetPoint(pos.point, UIParent, pos.relPoint, pos.x, pos.y)
      else
        applyGlue(panel, s)
        if panel:GetLeft() then
          p.elementPositions[key] =
            { point = "BOTTOMLEFT", relPoint = "BOTTOMLEFT",
              x = panel:GetLeft(), y = panel:GetBottom() }
        end
      end
    end
  else
    panel._editBG:Hide()
    if s ~= panel._nockScale or panel._nockWasFree then
      panel:SetScale(s)
      applyGlue(panel, s)
      panel._nockScale = s
    end
  end
  panel._nockWasFree = free
  return free
end

----------------------------------------------------------------------------
-- React cooldown grid: the look of one slot as a pure decision, and the
-- Kill Command proc overlay. UI/Frame_ReactCooldowns.lua paints from these.
----------------------------------------------------------------------------

-- Look(cd, out, opts, res) fills `res` (a caller-owned scratch table) and
-- returns it. Everything the reference WA's icon conditions do, as levers:
--   cd    state.cooldowns[key] (procActive, ready, remaining, usable, noMana)
--   out   state.target.spellOut[key]: true out of range / false / nil unknown
--   opts  procGlow   the overlay glow on THIS slot (reactKcProcGlow, KC only)
--         activeStyle grid-wide look for a lit tile: "border" (default) |
--                    "glow" (overlay) | "none"; procGlow outranks it on KC
--         tint       reactRangeTint "off" | "red" | "grey"        (WA cond. 5)
--         dim        reactTileDim: unavailable -> grey at 0.6     (WA cond. 1)
--         manaTint   reactManaTint: no mana -> blue + grey        (WA cond. 4)
--         whenActive a consumable row (grey while recharging)
--         stingGrey  a sting slot under its live aura container (grey)
--         preview    force the active look (the settings' preview toggle)
-- res.vis "proc"|"ready"|"cd"; glow "overlay"|"border"|nil; desat; tint
-- "red"|"blue"|nil; alpha 1|0.6. (The WA's under-3-s cue was built and
-- dropped the same day -- noise, user 2026-08-30.)
function Nock.UI.ReactSlotLook(cd, out, opts, res)
  res = res or {}
  opts = opts or {}
  local vis
  if cd.procActive or opts.preview then vis = "proc"
  elseif cd.ready then vis = "ready"
  else vis = "cd" end
  res.vis = vis
  if vis == "proc" then
    if opts.procGlow then res.glow = "overlay"
    else
      local st = opts.activeStyle
      if st == "glow" then res.glow = "overlay"
      elseif st == "inset" then res.glow = "inset"
      elseif st == "none" then res.glow = nil
      else res.glow = "border" end
    end
  else
    res.glow = nil
  end
  -- React move-in cue: the Raptor slot lights with the overlay glow while the
  -- weave coach says GO (Frame_ReactCooldowns sets goGlow for that slot only).
  -- Independent of the slot's own state -- the coach already folded Raptor's
  -- cooldown, the swing and the range in (Modules/WeaveCoach.lua).
  if opts.goGlow then res.glow = "overlay" end
  -- A reactive spell lit by its trigger (Mongoose Bite after a dodge,
  -- Counterattack after a parry) always takes the action-button glow,
  -- whatever the active style (user, 2026-09-27).
  if cd.reactive and vis == "ready" and cd.usable == true then res.glow = "overlay" end
  local desat = (opts.whenActive and vis == "cd") or false
  local tint, alpha = nil, 1
  if opts.dim and vis ~= "proc" and (vis == "cd" or cd.usable == false) then
    desat, alpha = true, 0.6
  elseif cd.reactive and vis == "ready" and cd.usable == false then
    -- a reactive spell (Mongoose Bite) waiting for its dodge is not
    -- "available": greyed whatever reactTileDim says
    desat, alpha = true, 0.6
  end
  if opts.manaTint and cd.noMana then
    desat, tint = true, "blue"
  end
  if out == true then
    if opts.tint == "red" then tint = "red"
    elseif opts.tint == "grey" then desat = true end
  end
  -- Sting tiles grey (Forever): the slot under a sting's aura container is
  -- greyed, so the client's full-colour button covering it reads as the
  -- sting landing (UI/Frame_ReactCooldowns.lua StingGrey).
  if opts.stingGrey then desat = true end
  -- A class or talent spell the character does not know yet keeps its place,
  -- greyed, and never glows (cooldown grid picker, 2026-09-27).
  if opts.unlearned then
    desat, tint, alpha = true, nil, 0.35
    res.glow = nil
  end
  res.desat, res.tint, res.alpha = desat, tint, alpha
  return res
end

-- One string per distinct look, for the painter's change guard.
----------------------------------------------------------------------------
-- React melee bar weave-stage cue (UI/Frame_ReactCluster.lua). Pure helpers:
-- the stage -> takeover look, the marching chevrons' slide and the RELEASE
-- flash. Stage semantics live in Modules/WeaveCoach.lua.
----------------------------------------------------------------------------

-- One shared look per stage (never allocated per call -- the tick reads it).
--   text   the takeover word
--   fill   the bar's fill colour while the stage is up (also the legacy
--          9px text colour when the takeover is switched off)
--   march  1 = chevrons run toward the centre (step in), -1 = outward
--          (back out), 0 = still
--   flash  one bright flash on entry
local REACT_STAGE_LOOK = {
  GO      = { text = "GO IN",    fill = { 0.20, 0.90, 0.30, 1.00 }, march =  1 },
  HOLD    = { text = "HOLD",     fill = { 1.00, 0.70, 0.00, 1.00 }, march =  0 },
  STRUCK  = { text = "BACK OUT", fill = { 0.40, 0.70, 1.00, 1.00 }, march = -1 },
  RELEASE = { text = "RELEASE",  fill = { 0.20, 0.90, 0.30, 1.00 }, march =  0, flash = true },
  -- Forever weave helper (Forever/WeaveEngine.lua): WAIT = the white swing
  -- will not be ready on arrival, hold at range; STRIKE = in melee, Raptor
  -- queued. IN and OUT are the running legs and wear GO's and STRUCK's looks.
  WAIT    = { text = "WAIT",     fill = { 1.00, 0.72, 0.10, 1.00 }, march =  0 },
  STRIKE  = { text = "STRIKE",   fill = { 1.00, 0.35, 0.29, 1.00 }, march =  0 },
}
REACT_STAGE_LOOK.IN  = REACT_STAGE_LOOK.GO
REACT_STAGE_LOOK.OUT = REACT_STAGE_LOOK.STRUCK

-- React position strip (experimental, UI/Frame_ReactCluster.lua): the two
-- segments under the range bar read the probes the finder still knows while
-- its yardage estimate is in RESYNC. `t` is state.target. Returns
-- { melee = "melee"|"dead"|"off", ranged = "ranged"|"off" }: melee lit in
-- true melee, ranged lit when Auto Shot is usable (SWEET / TOO_FAR), the
-- melee segment dead-red in the gap (near, no melee, no shot); both off with
-- no live hostile target or out of range.
function Nock.UI.ReactRangeStripLook(t)
  local out = { melee = "off", ranged = "off" }
  if not t or not t.exists or not t.alive or t.friendly or not t.rangeState then return out end
  if Nock.Flavor and Nock.Flavor.forever then
    -- Forever's four stepped zones (Forever/RangeFinder.lua): MELEE lights
    -- the melee block, SWEET the ranged block, the dead zone (CLOSE) turns
    -- both dark red, too far (LONG) leaves both off.
    local zone = t.rangeState
    if zone == "MELEE" then out.melee = "melee"
    elseif zone == "SWEET" then out.ranged = "ranged"
    elseif zone == "CLOSE" then out.melee, out.ranged = "dead", "dead" end
    return out
  end
  local zone = t.rangeZone
  if t.inMelee then out.melee = "melee"
  elseif zone == "TOO_CLOSE" then out.melee = "dead" end
  if zone == "SWEET" or zone == "TOO_FAR" then out.ranged = "ranged" end
  return out
end

function Nock.UI.ReactStageLook(stage)
  return stage and REACT_STAGE_LOOK[stage] or nil
end

-- The melee bar's right text during a Forever weave stage: WAIT counts down
-- to GO, a running leg shows its seconds left, GO shows the learned leg in.
-- Pure; one decimal; "" when there is nothing to say (TBC stages included).
local function stageLegValue(state)
  local w = state and state.weave
  if not w then return nil end
  local s, v = w.stage, nil
  if s == "WAIT" then v = w.waitFor
  elseif s == "IN" or s == "OUT" then v = w.legRemaining
  elseif s == "GO" then v = w.legIn end
  if type(v) ~= "number" or v <= 0.05 then return nil end
  return v
end

function Nock.UI.StageLegText(state)
  local v = stageLegValue(state)
  if not v then return "" end
  return string.format("%.1fs", v)
end

-- The same number in whole tenths (nil = nothing to say): the melee bar
-- diffs on this and formats only when the digit changes (no string work on
-- the tick while the value holds).
function Nock.UI.StageLegTenths(state)
  local v = stageLegValue(state)
  if not v then return nil end
  return math.floor(v * 10 + 0.5)
end

-- LEFT-anchor x offset of a glyph run that repeats every `pitch` units and
-- slides one pitch per `period` seconds. dir 1 slides right (-pitch -> 0),
-- dir -1 slides left (0 -> -pitch); the wrap is seamless because the run is
-- periodic, and the offset never leaves [-pitch, 0], so a run built two
-- pitches longer than its clip frame always covers it.
function Nock.UI.MarchOffset(now, pitch, dir, period)
  period = period or 0.7
  pitch = tonumber(pitch) or 0
  if pitch <= 0 or period <= 0 or not dir or dir == 0 then return 0 end
  local phase = (now / period) % 1
  if dir < 0 then return -phase * pitch end
  return (phase - 1) * pitch
end

-- Settings preview (SESSION-ONLY, Nock.UI.stagePreview, never a profile key):
-- cycles the four stages so the takeover and the Raptor glow can be styled
-- without a fight. One stage per `period` seconds, in coach order.
local PREVIEW_STAGES   = { "GO", "HOLD", "STRUCK", "RELEASE" }
-- Forever: the weave helper's stages (Forever/WeaveEngine.lua), in loop order.
local PREVIEW_STAGES_F = { "GO", "WAIT", "IN", "STRIKE", "OUT", "RELEASE" }
function Nock.UI.PreviewStage(now, period)
  local list = (Nock.Flavor and Nock.Flavor.forever) and PREVIEW_STAGES_F or PREVIEW_STAGES
  period = period or 1.5
  if period <= 0 then return list[1] end
  local i = math.floor(now / period) % #list
  return list[i + 1]
end

-- THE stage every React consumer reads (melee takeover, Raptor glow): the
-- coach's committed stage, or the preview cycle while it is ticked and the
-- player is out of combat (the preview never overrides a live fight).
function Nock.UI.StagePreviewOn()
  return (Nock.UI.stagePreview and not (InCombatLockdown and InCombatLockdown())) and true or false
end
function Nock.UI.CoachStage(state, now)
  if Nock.UI.StagePreviewOn() then
    return Nock.UI.PreviewStage(now or GetTime())
  end
  return state and state.weave and state.weave.stage or nil
end

-- 1 on entry, decaying linearly to 0 at `duration`; clamped both ways.
function Nock.UI.FlashMix(elapsed, duration)
  if not duration or duration <= 0 then return 0 end
  local m = 1 - (elapsed / duration)
  if m < 0 then return 0 elseif m > 1 then return 1 end
  return m
end

function Nock.UI.ReactLookKey(r)
  return r.vis .. "|" .. tostring(r.glow) .. "|" .. (r.desat and "d" or "-") .. tostring(r.tint)
         .. "|" .. tostring(r.alpha)
end

-- The Blizzard-style action-button overlay on a slot (LibCustomGlow's
-- ButtonGlow — what the reference WA's "Action Button Glow" is). Diffed on the
-- slot so the tick can call it freely; falls back to the static border when
-- the library is missing. React slots never carry the rotation's next
-- highlight, so the library's single ButtonGlow per frame is ours here.
function Nock.UI.SetIconProcGlow(slot, on, color)
  on = on and true or false
  if slot._nockProcGlow == on then return end
  slot._nockProcGlow = on
  if LCG and LCG.ButtonGlow_Start and LCG.ButtonGlow_Stop then
    if on then LCG.ButtonGlow_Start(slot, color, 0.3)
    else LCG.ButtonGlow_Stop(slot) end
  else
    Nock.UI.SetIconHighlight(slot, on and (color or C.COLORS.PROC_GLOW) or nil)
  end
end

----------------------------------------------------------------------------
-- Practice lane icons. Shared by the practice timeline window and the live
-- conveyor strip: both draw the same lane symbols, and two private caches of
-- the same textures is one cache too many.
----------------------------------------------------------------------------

local PRACTICE_ICON = {}
local PRACTICE_SYM_SPELL = {
  a = C.SpellID.AUTO_SHOT, s = C.SpellID.STEADY_SHOT, m = C.SpellID.MULTI_SHOT,
  A = C.SpellID.ARCANE_SHOT, r = C.SpellID.RAPTOR_STRIKE, w = C.SpellID.ATTACK,
  KC = C.SpellID.KILL_COMMAND, RF = C.SpellID.RAPID_FIRE, QS = C.SpellID.QUICK_SHOTS,
  Lust = C.SpellID.BLOODLUST, Drums = C.SpellID.DRUMS_OF_BATTLE,
  -- DST and Pot are ITEMS (PRACTICE_SYM_ITEM): the trinket's and the potion's own icons.
}
local PRACTICE_SYM_ITEM = { DST = C.PRACTICE.DST_ITEM, Pot = C.PRACTICE.HASTE_POT_ITEM }

-- The localised spell name behind a practice symbol, for the sentences the
-- coach line writes ("Missed the Steady Shot..."). Cached like the icons, and
-- only when the client actually had a name to give: a spell the client has not
-- cached yet must be asked again, not written off for the session.
local PRACTICE_NAME = {}

function Nock.UI.PracticeNameFor(sym)
  if not sym then return nil end
  local n = PRACTICE_NAME[sym]
  if n then return n end
  local id = PRACTICE_SYM_SPELL[sym]
  if not id then return nil end
  n = Nock.API.SpellName(id)
  if n and n ~= "" then
    PRACTICE_NAME[sym] = n
    return n
  end
  return nil
end

local function practiceSpellIcon(id)
  return Nock.API.SpellIcon(id)
end

local function practiceItemIcon(id)
  if not id then return nil end
  do
    local i = Nock.API.ItemIcon(id)
    if i then return i end
  end
  if C_Item and C_Item.GetItemIconByID then
    local i = C_Item.GetItemIconByID(id)
    if i then return i end
  end
  return nil
end

-- Only a real texture is cached: an item whose name/icon the client had not
-- cached yet must be asked again on the next build, not written off for the
-- session.
function Nock.UI.PracticeIconFor(sym)
  if not sym then return nil end
  local t = PRACTICE_ICON[sym]
  if t then return t end
  if PRACTICE_SYM_ITEM[sym] then
    t = practiceItemIcon(PRACTICE_SYM_ITEM[sym])
  else
    local id = PRACTICE_SYM_SPELL[sym]
    t = id and practiceSpellIcon(id) or nil
  end
  if t then PRACTICE_ICON[sym] = t end
  return t
end
