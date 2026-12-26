-- UI/ReactWeaveStrip.lua
-- The Forever weave strip: Auto Shot icon with the ranged-swing swipe, a glide bar fed by the weave helper, Raptor icon with its cooldown swipe.

local Nock = LibStub("AceAddon-3.0"):GetAddon("Nock")
Nock.UI = Nock.UI or {}
local WS = {}
Nock.UI.WeaveStrip = WS

local WHITE8X8 = "Interface\\Buttons\\WHITE8X8"
WS.COLORS = {
  text      = { 1, 1, 1, 1 },             -- the bar's plain label (REACT.TEXT)
  dead    = { 0.48, 0.13, 0.15, 1 },   -- the fill while a leg crosses the dead zone
  melee   = { 0.68, 0.18, 0.20, 1 },   -- in melee (the ladder's melee red)
  ranged  = { 0.11, 0.70, 0.67, 1 },   -- in range (the ladder's teal)
  sweetSpot = { 0.00, 1.00, 0.10, 1 }, -- in the rest band (able to shoot, inside item 9606): the whole bar
  off     = { 0.16, 0.16, 0.16, 1 },   -- no target
  stale   = { 1.00, 0.58, 0.10, 1 },   -- the leg ran past its estimate (the TBC RESYNC orange)
  overshot = { 1.00, 0.72, 0.20, 1 },  -- backed out past the rest band (item 9606)
  go      = { 0.20, 0.90, 0.30, 1 },
  wait    = { 1.00, 0.72, 0.10, 1 },
  strike  = { 1.00, 0.35, 0.29, 1 },
  out     = { 0.40, 0.70, 1.00, 1 },
  release = { 0.55, 1.00, 0.61, 1 },
  border  = { 0.00, 0.00, 0.00, 1 },
  glow    = { 0.20, 0.90, 0.30, 1 },   -- the icon that wants pressing
}
WS.LABELS = { MELEE = "MELEE", CLOSE = "DEAD ZONE", SWEET = "RANGED", LONG = "", REST = "SWEET SPOT", OUT = "OUT OF RANGE" }
WS.FLASH_SEC = 0.4
-- Range colours on the bar's background (weaveStripRangeTint = "bg"): the
-- bracket's colour at the bar's own opacity (REACT.BAR_BG is 0.90).
WS.BG_TINT_ALPHA = 0.90
local BG_SCRATCH = { 0, 0, 0, 1 }
local STAGE_BORDER = { GO = "go", IN = "go", WAIT = "wait", STRIKE = "strike", OUT = "out", RELEASE = "release" }

-- Pure: what the strip draws for this state. `out` is reused.
--   shown      a live hostile target with a zone
--   fill       0..1, the glide (0 = the ranged end, 1 = the melee end)
--   fillKey    WS.COLORS key of the fill
--   borderKey  WS.COLORS key of the bar's border (the stage, stale first)
--   label      the zone's word inside the bar
--   asGlow / rsGlow   the icon that wants pressing
--   flash      0..1 RELEASE brightness
-- `fine` (the ladder layout's bracket table) turns on range text: the bar
-- stands in for the hidden Range Finder until a weave takes over -- OUT OF
-- RANGE where Auto Shot cannot reach, the bracket while shooting with no
-- stage, the weave words from the first stage, the rest band or the dead
-- zone in. `tint` (weaveStripRangeTint) adds the bracket's palette key
-- (Forever/RangeLadder.lua colorKey): "text" (or true) as `labelColorKey`,
-- "bg" as `bgColorKey`; nil = the plain text / the bar's own backdrop. The
-- weave words stay plain either way.
function WS.Look(state, now, out, fine, tint)
  out = out or {}
  out.labelColorKey, out.bgColorKey = nil, nil
  local mode = (tint == true and "text") or tint
  local t, w = state and state.target, state and state.weave
  local live = t and t.exists == true and t.alive == true and t.friendly ~= true and t.rangeState ~= nil
  if not live then
    out.shown, out.fill, out.fillKey, out.borderKey, out.label = false, 0, "off", "border", ""
    out.asGlow, out.rsGlow, out.flash = false, false, 0
    return out
  end
  local zone, stage = t.rangeState, w and w.stage or nil
  out.shown = true
  out.fill = (w and w.glide) or 0
  -- The rest band is the range finder's reading: the unsettled one lights
  -- the bar the moment the shot reaches (running out), the settled one holds
  -- it until the zone itself says dead zone (running in).
  local rest = t.ladderRestRaw == true or t.ladderRest == true
  -- Not on the way in: the band is where to stop, and a run-in is not
  -- stopping (radial * face > 0 = key intent toward the target).
  if rest and w and (w.radial or 0) * (w.face or 1) > 0 then rest = false end
  if rest then out.fillKey = "sweetSpot"
  elseif zone == "MELEE" then out.fillKey = "melee"
  elseif zone == "SWEET" then out.fillKey = "ranged"
  else out.fillKey = "dead" end
  out.label = rest and WS.LABELS.REST or (WS.LABELS[zone] or "")
  if fine and not rest then
    local ck
    if zone == "LONG" then
      -- Past Auto Shot, Sniper Shot may still reach (the ladder's SNIPER step).
      local sn = t.ladderKey == "SNIPER" and fine.SNIPER
      if sn and sn.label then
        out.label, ck = sn.label, sn.colorKey
      else
        out.label = WS.LABELS.OUT
        ck = (fine.OOR and fine.OOR.colorKey) or "red"
      end
    elseif zone == "SWEET" and not (w and w.stage) then
      local seg = t.ladderKey and fine[t.ladderKey]
      if seg and seg.label then
        out.label = seg.label
        ck = seg.colorKey
      end
    end
    if mode == "text" then out.labelColorKey = ck
    elseif mode == "bg" then out.bgColorKey = ck end
  end
  if w and w.legStale then out.borderKey = "stale"
  elseif w and w.overshot then out.borderKey = "overshot"
  else out.borderKey = STAGE_BORDER[stage] or "border" end
  out.asGlow = stage == "RELEASE"
  out.rsGlow = stage == "STRIKE"
  if stage == "RELEASE" and w.releaseAt then
    out.flash = Nock.UI.FlashMix((now or 0) - w.releaseAt, WS.FLASH_SEC)
  else
    out.flash = 0
  end
  return out
end

local function makeSlot(parent, opts)
  local s = CreateFrame("Frame", nil, parent, "BackdropTemplate")
  Nock.UI.ApplyBackdrop(s, opts.bg, opts.border)
  local icon = s:CreateTexture(nil, "ARTWORK")
  icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)
  s.icon = icon
  local cd = CreateFrame("Cooldown", nil, s, "CooldownFrameTemplate")
  cd:SetAllPoints(icon)
  if cd.SetHideCountdownNumbers then cd:SetHideCountdownNumbers(true) end
  if cd.SetDrawEdge then cd:SetDrawEdge(false) end
  if cd.SetDrawBling then cd:SetDrawBling(false) end
  if cd.SetSwipeColor then cd:SetSwipeColor(0, 0, 0, 0.72) end
  cd.noCooldownCount = true   -- OmniCC & co: no numbers on the swing swipe
  s.cd = cd
  return s
end

-- The frame is the row; the two slots and the bar are its children.
function WS.Create(parent, opts)
  local f = CreateFrame("Frame", "NockReactWeaveStrip", parent)
  f.as = makeSlot(f, opts)
  f.rs = makeSlot(f, opts)
  local bar = CreateFrame("Frame", nil, f, "BackdropTemplate")
  Nock.UI.ApplyBackdrop(bar, opts.bg, opts.border)
  bar.normalBg = opts.bg
  bar.fill = bar:CreateTexture(nil, "ARTWORK")
  bar.fill:SetTexture(WHITE8X8)
  bar.fill:SetWidth(0.01)
  bar.label = opts.makeText(bar, opts.fontSize, "CENTER")
  f.bar = bar
  f._look = { fill = -1 }
  return f
end

-- Layout time: icons square at the row height on both ends, the bar between
-- them, the three sharing 1 device px seams (e = the edge in units).
function WS.Layout(f, w, h, dev, e)
  e = e or 1
  local as, rs, bar = f.as, f.rs, f.bar
  as:ClearAllPoints(); as:SetPoint("TOPLEFT", f, "TOPLEFT", 0, 0); as:SetSize(h, h)
  rs:ClearAllPoints(); rs:SetPoint("TOPRIGHT", f, "TOPRIGHT", 0, 0); rs:SetSize(h, h)
  bar:ClearAllPoints()
  bar:SetPoint("TOPLEFT", as, "TOPRIGHT", -e, 0)
  bar:SetPoint("BOTTOMRIGHT", rs, "BOTTOMLEFT", e, 0)
  -- The bar overlaps each icon by one edge (+2e) and its fill is inset by
  -- one edge on each side (-2e): the fill's span is w - 2h.
  f.innerW = w - 2 * h
  f.e = e
  for _, s in ipairs({ as, rs }) do
    s.icon:ClearAllPoints()
    s.icon:SetPoint("TOPLEFT", s, "TOPLEFT", e, -e)
    s.icon:SetPoint("BOTTOMRIGHT", s, "BOTTOMRIGHT", -e, e)
  end
  bar.fill:ClearAllPoints()
  bar.fill:SetPoint("TOPLEFT", bar, "TOPLEFT", e, -e)
  bar.fill:SetPoint("BOTTOMLEFT", bar, "BOTTOMLEFT", e, e)
  f._look.fill = -1
  f._look.fillKey, f._look.borderKey, f._look.label, f._look.asGlow, f._look.rsGlow = nil, nil, nil, nil, nil
  f._look.labelColorKey = false   -- not nil: the next Paint re-applies the text colour (a picker may have changed)
  f._look.bgKey = false           -- same for the backdrop
  f._asStart, f._rsStart = nil, nil
end

local function color(key) return WS.COLORS[key] or WS.COLORS.border end

local function paintGlow(slot, on, last)
  if on == last then return end
  local c = on and WS.COLORS.glow or WS.COLORS.border
  if slot.SetBackdropBorderColor then slot:SetBackdropBorderColor(c[1], c[2], c[3], c[4]) end
end

-- Every tick, diffed on the look; the swipes on their start edges. `colorOf`
-- resolves a look's labelColorKey to a colour (the cluster hands in the
-- ladder's palette with the profile's pickers); absent, the text stays plain.
function WS.Paint(f, look, state, colorOf)
  local L, bar = f._look, f.bar
  -- The backdrop: the rest band's green first, then a bracket's colour
  -- (bg mode), else the bar's own.
  local bgKey = (look.fillKey == "sweetSpot" and "sweetSpot") or look.bgColorKey or nil
  if bgKey ~= L.bgKey then
    local bg = bar.normalBg
    if bgKey == "sweetSpot" then bg = WS.COLORS.sweetSpot
    elseif bgKey then
      local c = colorOf and colorOf(bgKey)
      if c then
        BG_SCRATCH[1], BG_SCRATCH[2], BG_SCRATCH[3], BG_SCRATCH[4] = c[1], c[2], c[3], WS.BG_TINT_ALPHA
        bg = BG_SCRATCH
      end
    end
    if bg and bar.SetBackdropColor then bar:SetBackdropColor(bg[1], bg[2], bg[3], bg[4]) end
    L.bgKey = bgKey
  end
  if look.fillKey ~= L.fillKey or look.flash > 0 or L.flashing then
    local c = color(look.fillKey)
    local m = look.flash or 0
    bar.fill:SetVertexColor(c[1] + (1 - c[1]) * m, c[2] + (1 - c[2]) * m, c[3] + (1 - c[3]) * m, c[4])
    L.fillKey, L.flashing = look.fillKey, m > 0
  end
  if math.abs(look.fill - L.fill) > 0.003 then
    bar.fill:SetWidth(math.max(0.01, look.fill * (f.innerW or 0)))
    L.fill = look.fill
  end
  if look.borderKey ~= L.borderKey then
    local c = color(look.borderKey)
    if bar.SetBackdropBorderColor then bar:SetBackdropBorderColor(c[1], c[2], c[3], c[4]) end
    L.borderKey = look.borderKey
  end
  if look.label ~= L.label then
    bar.label:SetText(look.label)
    L.label = look.label
  end
  if look.labelColorKey ~= L.labelColorKey then
    local c = (look.labelColorKey and colorOf and colorOf(look.labelColorKey)) or WS.COLORS.text
    bar.label:SetTextColor(c[1], c[2], c[3], c[4] or 1)
    L.labelColorKey = look.labelColorKey
  end
  paintGlow(f.as, look.asGlow, L.asGlow); L.asGlow = look.asGlow
  paintGlow(f.rs, look.rsGlow, L.rsGlow); L.rsGlow = look.rsGlow

  -- Icons once (the spell data may load late: keep trying until it answers).
  local Sp = Nock.Spells
  if not f.as.icon._set and Sp then
    local tex = Nock.API.SpellIcon(Sp.AUTO_SHOT)
    if tex then f.as.icon:SetTexture(tex); f.as.icon._set = true end
  end
  local cd = state.cooldowns and state.cooldowns.Raptor
  if not f.rs.icon._set and Sp then
    local tex = (cd and cd.icon) or Nock.API.SpellIcon(Sp.RAPTOR_STRIKE)
    if tex then f.rs.icon:SetTexture(tex); f.rs.icon._set = true end
  end

  -- Auto Shot: the ranged swing as a swipe (plain numbers from PLAYER_SWING).
  local r = state.ranged
  local start, dur = r and r.swingStart or 0, r and r.swingDuration or 0
  if start ~= f._asStart then
    if start > 0 and dur > 0 then f.as.cd:SetCooldown(start, dur) else f.as.cd:Clear() end
    f._asStart = start
  end
  -- Raptor: its cooldown, from the client's duration object where it exists
  -- (secret in combat, the widget takes it), else the ledger's numbers.
  local rsStart = (cd and not cd.ready and cd.startTime and cd.startTime > 0) and cd.startTime or 0
  if rsStart ~= f._rsStart then
    if rsStart > 0 then
      local obj = (Nock.Flavor and Nock.Flavor.forever and cd.spellId) and Nock.API.SpellCooldownDuration(cd.spellId) or nil
      if obj and f.rs.cd.SetCooldownFromDurationObject then f.rs.cd:SetCooldownFromDurationObject(obj)
      else f.rs.cd:SetCooldown(cd.startTime, cd.duration or 0) end
    else
      f.rs.cd:Clear()
    end
    f._rsStart = rsStart
  end
end
