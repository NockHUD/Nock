-- Forever/WeaveKey.lua
-- The Forever weave key: one held key (or an in key and an out key) runs you in and out through the Movement Pad and its edges strike, kick or shoot; an optional mode beside the macro way.

-- Spec: docs/superpowers/specs/2026-09-29-forever-weave-key-design.md.
-- The button is a SecureActionButtonTemplate with both click edges; the
-- wrapped OnClick swaps macrotext per edge (the TBC WeaveBind recipe). Both
-- bodies are the user's text; the stock ones below are what the dummy runs
-- proved (5/5 strikes, the shot 0.5 s after the range release). Addons
-- cannot start or stop movement or cast: every edge is the player's.

local Nock = LibStub("AceAddon-3.0"):GetAddon("Nock")
local WeaveKey = Nock:NewModule("WeaveKey", "AceEvent-3.0")
Nock.WeaveKey = WeaveKey

WeaveKey.BUTTON = "NockWeaveKey"
WeaveKey.PAD_LINE = "/click MovePadForward"
WeaveKey.STOCK_DOWN = "/click MovePadForward"
-- The last two lines: NockCamFlip() arms the turn away for the hit (ignored
-- while already turned), NockCamFace() turns back when a turn is outstanding
-- (a no-op otherwise), so the range release faces the target on its own
-- whatever the "Turn back when in range" switch says.
WeaveKey.STOCK_UP = "/click MovePadForward\n/stopcasting\n/cast Raptor Strike\n/startattack\n/cast !Auto Shot\n/run NockCamFlip()\n/run NockCamFace()"
WeaveKey.STUCK_AFTER = 1.0   -- s a pad toggle may read checked with no key held
WeaveKey.HOLD_STALE = 10     -- s after which a press with no release counts as released
WeaveKey.EDGE_MAX = 20
WeaveKey.refreshInterval = 0.25   -- the watchdog lane

-- Pure: the mode switch (off unless set).
function WeaveKey.Enabled(p)
  return p ~= nil and p.weaveKeyEnabled == true
end

-- Pure: does this key edge turn the character away at once? The press that
-- starts the run out, in melee: with one key, any press after a melee hit
-- that landed since the previous press (the run-in); with two keys, the out
-- press. The macro's NockCamFlip() only arms a turn for the next Raptor or
-- hit, and with Raptor on cooldown the arrival hit has already landed, so
-- the arm waited a whole swing and the run went through the target (user,
-- 2026-11-27: about half the weaves). The turn rides on the key, not on
-- the body text, so no failed cast line can skip it.
function WeaveKey.ShouldTurn(style, key, down, inMelee, hitAt, prevPressAt)
  if down ~= true or inMelee ~= true then return false end
  if style == "two" then return key == "out" end
  if type(hitAt) ~= "number" or hitAt <= 0 then return false end
  return type(prevPressAt) ~= "number" or hitAt > prevPressAt
end

-- Pure: true when the two-key engine drives the Movement Pad (mode on, two
-- keys, pad switch on). Its run flag cannot read the pad, so any other
-- click on the pad (a Key bind body, a hand click) inverts the keys until
-- combat ends; the settings pages warn about such a body.
function WeaveKey.OwnsPad(p)
  return WeaveKey.Enabled(p) and p.weaveKeyStyle == "two" and p.weaveKey2Pad ~= false
end

-- Pure: the two bodies. nil = never set = stock; "" = the user emptied it.
function WeaveKey.Bodies(p)
  local d = p and p.weaveKeyMacroDown
  local u = p and p.weaveKeyMacroUp
  if d == nil then d = WeaveKey.STOCK_DOWN end
  if u == nil then u = WeaveKey.STOCK_UP end
  return d, u
end

-- Two-key style (spec 2026-10-04-forever-weave-two-keys-design.md): an IN key
-- and an OUT key on the same button. The pad line is never part of these
-- bodies; the click snippet adds it when the run state has to change.
WeaveKey.SLOTS2 = { "indown", "inup", "outdown", "outup" }
WeaveKey.PROFILE2 = { indown = "weaveKey2InDown", inup = "weaveKey2InUp", outdown = "weaveKey2OutDown", outup = "weaveKey2OutUp" }

-- Pure: the style, "one" unless the profile says "two".
function WeaveKey.Style(p)
  return (p ~= nil and p.weaveKeyStyle == "two") and "two" or "one"
end

local function spellName(id, fallback)
  local API = Nock.API
  local n = id and API and API.SpellName and Nock.Flavor.Plain(API.SpellName(id))
  return (type(n) == "string" and n ~= "") and n or fallback
end

-- The four stock bodies. The kick stands alone on the out press: a failed
-- cast ahead of it swallowed it on the dummy (2026-10-04), and a trap or
-- Mongoose Bite would take the one global cooldown a weave has.
function WeaveKey.Stock2()
  local S = Nock.Spells or {}
  return {
    indown  = "/cast " .. spellName(S.RAPTOR_STRIKE, "Raptor Strike"),
    inup    = "",
    outdown = "/cast " .. spellName(S.STRIDER_KICK, "Strider Kick") .. "\n/run NockCamFlip(true)",
    outup   = "/cast !Auto Shot\n/run NockCamFace()",
  }
end

-- Pure: the four bodies in use. nil = never set = stock; "" = emptied.
function WeaveKey.Bodies2(p)
  local out = WeaveKey.Stock2()
  for _, slot in ipairs(WeaveKey.SLOTS2) do
    local v = p and p[WeaveKey.PROFILE2[slot]]
    if v ~= nil then out[slot] = v end
  end
  return out
end

-- Pure: the two-key style's movement pad switch, on unless switched off.
-- Off, the keys only cast and turn and the player runs on W.
function WeaveKey.Pad2(p)
  return p == nil or p.weaveKey2Pad ~= false
end

-- Pure: a quick fill as the four profile values by slot (a missing slot =
-- unset = stock). "trap" is stock plus a trap on the in release, where it
-- takes the weave's one global cooldown ahead of the kick; "empty" blanks
-- all four; anything else is stock.
function WeaveKey.Fill2(kind)
  if kind == "trap" then
    local S = Nock.Spells or {}
    return { inup = "/cast " .. spellName(S.IMMOLATION_TRAP, "Immolation Trap") }
  elseif kind == "empty" then
    return { indown = "", inup = "", outdown = "", outup = "" }
  end
  return {}
end

-- Pure twin of the two-key click snippet (WRAP_ONCLICK below; keep the two
-- in step). Run = either key held; the pad line leads the body only on the
-- edge where that changes (an empty pad line = the pad switch off = no
-- line). Every click name but "out" is the in key.
function WeaveKey.Edge2(st, key, down, bodies, padline)
  key = (key == "out") and "out" or "in"
  st[key] = down and true or false
  local want = (st["in"] or st.out) and true or false
  local body = bodies[key .. (down and "down" or "up")] or ""
  if want ~= (st.running and true or false) then
    if padline ~= "" then body = padline .. "\n" .. body end
    st.running = want
  end
  return body
end

-- Lines, normalised: CR dropped, blanks trimmed, trailing empty lines
-- dropped (the same reading Core/WeaveMacro.lua gives a body).
local function norm(text)
  local out = {}
  for line in ((text or "") .. "\n"):gmatch("(.-)\n") do
    line = line:gsub("\r", ""):gsub("^%s+", ""):gsub("%s+$", "")
    out[#out + 1] = line
  end
  while #out > 0 and out[#out] == "" do out[#out] = nil end
  return table.concat(out, "\n")
end

-- Pure: is `text` the stock body, give or take whitespace?
function WeaveKey.IsStock(text, stock)
  return norm(text) == norm(stock)
end

-- Pure: every pad button a body clicks, in order, once each.
function WeaveKey.PadButtons(text)
  local out, seen = {}, {}
  for line in ((text or "") .. "\n"):gmatch("(.-)\n") do
    local name = line:match("^%s*/click%s+(MovePad%w+)")
    if name and not seen[name] then seen[name] = true; out[#out + 1] = name end
  end
  return out
end

-- Pure: the stuck-toggle decision. A pad button checked while no key is held
-- (a release edge lost to death, alt-tab, a loading screen) keeps the
-- character running; addon code cannot heal it, so the caller tells the fix
-- once per incident. `st` remembers since when and whether it was told.
function WeaveKey.Stuck(st, checkedAny, held, heldSince, now)
  if held and now - (heldSince or now) < WeaveKey.HOLD_STALE then
    st.since = nil
    return false
  end
  if not checkedAny then
    st.since, st.told = nil, false
    return false
  end
  st.since = st.since or now
  if st.told or now - st.since < WeaveKey.STUCK_AFTER then return false end
  st.told = true
  return true
end

-- Pure: the copybox text (/nock weavekey). d = { enabled, key, down, up,
-- built, bound, padLoaded, flipOn, pad = {{name, checked}}, edges = {{t, down,
-- zone, mrem, combat, key}}, casts = {{t, ev, name}}, style, keyOut, bodies2,
-- pad2, flags = {heldIn, heldOut, running} }.
function WeaveKey.Report(d)
  local L = {}
  local function row(s) L[#L + 1] = s end
  local function lines(s) return (tostring(s or ""):gsub("\n", " | ")) end
  row(("Weave key  mode: %s  key: %s  built: %s  bound: %s  pad loaded: %s  camera flip: %s  style: %s%s"):format(
    d.enabled and "on" or "off", tostring(d.key), tostring(d.built), tostring(d.bound), tostring(d.padLoaded), d.flipOn and "on" or "off",
    d.style or "one", d.style == "two" and ("  out key: " .. tostring(d.keyOut) .. "  movement pad: " .. (d.pad2 == false and "off" or "on")) or ""))
  if d.style == "two" then
    local names = { indown = "in press", inup = "in release", outdown = "out press", outup = "out release" }
    for _, slot in ipairs(WeaveKey.SLOTS2) do row(names[slot] .. ":\n" .. lines((d.bodies2 or {})[slot])) end
    local f = d.flags or {}
    row(("flags: heldIn %s  heldOut %s  running %s"):format(tostring(f.heldIn), tostring(f.heldOut), tostring(f.running)))
  else
    row("press:\n" .. lines(d.down))
    row("release:\n" .. lines(d.up))
  end
  local pad = {}
  for _, b in ipairs(d.pad or {}) do pad[#pad + 1] = b.name .. " checked " .. tostring(b.checked) end
  row("pad: " .. (#pad > 0 and table.concat(pad, "  ") or "none named"))
  row("")
  local all = {}
  for _, e in ipairs(d.edges or {}) do
    all[#all + 1] = { t = e.t, s = ("%s%s  zone %s  meleeIn %.2f  combat %s"):format(e.key and (e.key .. " ") or "", e.down and "press" or "release",
      tostring(e.zone), e.mrem or 0, tostring(e.combat)) }
  end
  for _, c in ipairs(d.casts or {}) do
    all[#all + 1] = { t = c.t, s = ("cast %s  %s"):format(tostring(c.ev), tostring(c.name)) }
  end
  table.sort(all, function(a, b) return a.t < b.t end)
  row("timeline (t  event  detail):")
  for _, e in ipairs(all) do row(("  %.3f  %s"):format(e.t, e.s)) end
  return table.concat(L, "\n")
end

--------------------------------------------------------------------------------
-- Runtime
--------------------------------------------------------------------------------

-- The click snippet. Two-key style: WeaveKey.Edge2 in restricted Lua (keep
-- the two in step). One-key style: the per-edge body swap, unchanged.
local WRAP_ONCLICK = [[
  if self:GetAttribute("style") == "two" then
    local key = (button == "out") and "out" or "in"
    self:SetAttribute("held-" .. key, down and true or false)
    local want = (self:GetAttribute("held-in") or self:GetAttribute("held-out")) and true or false
    local running = self:GetAttribute("running") and true or false
    local body = self:GetAttribute("body-" .. key .. (down and "down" or "up")) or ""
    if want ~= running then
      local pad = self:GetAttribute("padline") or ""
      if pad ~= "" then body = pad .. "\n" .. body end
      self:SetAttribute("running", want)
    end
    self:SetAttribute("useOnKeyDown", down and true or false)
    self:SetAttribute("macrotext", body)
  elseif down then
    self:SetAttribute("useOnKeyDown", true)
    self:SetAttribute("macrotext", self:GetAttribute("macrotextDown") or "")
  else
    self:SetAttribute("useOnKeyDown", false)
    self:SetAttribute("macrotext", self:GetAttribute("macrotextUp") or "")
  end
]]
WeaveKey.WRAP_ONCLICK = WRAP_ONCLICK

local function profile() return Nock.db and Nock.db.profile end
local function inCombat() return Nock.Flavor.Plain(_G.InCombatLockdown and _G.InCombatLockdown()) == true end

function WeaveKey:Say(msg)
  Nock:Print("Weave key: " .. msg)
end

function WeaveKey:OnEnable()
  self._edges, self._stuck = {}, {}
  self:RegisterEvent("PLAYER_REGEN_ENABLED")
  -- A lost release edge (death, a loading screen) would leave keyHeld true
  -- and the watchdog quiet for HOLD_STALE: drop the hold at once.
  self:RegisterEvent("PLAYER_DEAD", "OnHoldLost")
  self:RegisterEvent("PLAYER_ENTERING_WORLD", "OnHoldLost")
  self:RegisterMessage("NOCK_WEAVEKEY_CHANGED", "Apply")
  -- The core sends this on every profile switch, copy, reset and import
  -- (Core/Core.lua OnProfileSwitched): the key follows the new profile.
  self:RegisterMessage("NOCK_WEAVEBIND_CHANGED", "Apply")
  self:Apply()
end

function WeaveKey:OnHoldLost()
  local w = Nock.state and Nock.state.weave
  if w and w.keyHeld then w.keyHeld = false end
  self._held = {}
  -- The secure flags too: out of combat no regen event follows a loading
  -- screen, so a hold lost there would leave held-in/running set and the
  -- next press would stop the pad instead of starting it. In combat
  -- Resync refuses and PLAYER_REGEN_ENABLED does it later.
  self:Resync()
end

-- Blizzard_MovePad is load-on-demand; both loaders are tried. True when the
-- forward button exists afterwards.
function WeaveKey:LoadPad()
  if _G.MovePadForward then return true end
  if _G.MovePad_LoadUI then pcall(_G.MovePad_LoadUI) end
  if not _G.MovePadForward and _G.C_AddOns and _G.C_AddOns.LoadAddOn then pcall(_G.C_AddOns.LoadAddOn, "Blizzard_MovePad") end
  return _G.MovePadForward ~= nil
end

-- The secure button, once, out of combat.
function WeaveKey:Build()
  if self.button then return true end
  if inCombat() then return false end
  local b = CreateFrame("Button", WeaveKey.BUTTON, UIParent, "SecureActionButtonTemplate")
  b:SetAttribute("type", "macro")
  b:RegisterForClicks("AnyDown", "AnyUp")
  SecureHandlerWrapScript(b, "OnClick", b, WRAP_ONCLICK)
  b:HookScript("PostClick", function(_, button, down) WeaveKey:OnEdge(down, button) end)
  self.button = b
  return true
end

-- Two-key bookkeeping back to a known state, out of combat only: no key
-- held, and the run flag equal to what the pad really shows (a settings
-- change mid-run, a pad clicked by hand). The snippet then stays in step
-- with the pad because nothing else clicks it.
function WeaveKey:Resync()
  local b = self.button
  if not b or inCombat() then return end
  local pad = _G.MovePadForward
  b:SetAttribute("held-in", false)
  b:SetAttribute("held-out", false)
  b:SetAttribute("running", (pad and pad.GetChecked and pad:GetChecked() == true) or false)
  self._held = {}
end

-- Bodies and binding from the profile. The bodies follow the MODE (the
-- game's own Key Bindings entry can click the button without Nock's key);
-- Nock's override binding follows the key. Mode off empties both bodies so
-- a game binding runs nothing. Secure attributes and binding calls are
-- protected in combat: a change made there lands when combat ends.
function WeaveKey:Apply()
  if inCombat() then self._pending = true; return end
  self._pending = nil
  local p = profile()
  local key = p and p.weaveKey
  local on = WeaveKey.Enabled(p)
  -- The pad is needed by the one-key style and by two keys with the switch on.
  local needPad = not (WeaveKey.Style(p) == "two" and not WeaveKey.Pad2(p))
  if on and needPad and not self:LoadPad() then
    if not self._padWarned then
      self._padWarned = true
      self:Say("the Movement Pad is not available on this client, so the key cannot run you.")
    end
    on = false
  end
  if not self.button and not on then return end
  if not self:Build() then return end
  local b = self.button
  ClearOverrideBindings(b)
  local style = on and WeaveKey.Style(p) or "one"
  local two = style == "two"
  local b2 = WeaveKey.Bodies2(p)
  b:SetAttribute("style", style)
  b:SetAttribute("padline", WeaveKey.Pad2(p) and WeaveKey.PAD_LINE or "")
  for _, slot in ipairs(WeaveKey.SLOTS2) do b:SetAttribute("body-" .. slot, two and b2[slot] or "") end
  self:Resync()
  if not on then
    b:SetAttribute("macrotextDown", "")
    b:SetAttribute("macrotextUp", "")
    return
  end
  local d, u = WeaveKey.Bodies(p)
  b:SetAttribute("macrotextDown", two and "" or d)
  b:SetAttribute("macrotextUp", two and "" or u)
  local function usable(k) return type(k) == "string" and k ~= "" end
  if two then
    if usable(key) then SetOverrideBindingClick(b, true, key, WeaveKey.BUTTON, "in") end
    if usable(p.weaveKeyOut) then SetOverrideBindingClick(b, true, p.weaveKeyOut, WeaveKey.BUTTON, "out") end
  elseif usable(key) then
    SetOverrideBindingClick(b, true, key, WeaveKey.BUTTON)
  end
  local CF = Nock.CameraFlip
  if CF and CF.Enabled and not CF.Enabled(p) and not self._flipWarned then
    self._flipWarned = true
    self:Say(two and "the camera flip is off: the out key runs you toward the target. Utilities > Camera flip turns it on."
      or "the camera flip is off: the second hold runs you toward the target. Utilities > Camera flip turns it on.")
  end
end

function WeaveKey:PLAYER_REGEN_ENABLED()
  if self._pending then self:Apply(); return end
  local w = Nock.state and Nock.state.weave
  if WeaveKey.Style(profile()) == "two" and not (w and w.keyHeld) then self:Resync() end
end

-- The insecure side of a click: bookkeeping only, never an attribute.
-- `button` is the click name; in the two-key style it says which key.
function WeaveKey:OnEdge(down, button)
  local now = GetTime()
  local st = Nock.state
  local w = st and st.weave
  local prevPressAt = w and w.keyHeldSince
  local key, wasHeld
  if WeaveKey.Style(profile()) == "two" then
    key = (button == "out") and "out" or "in"
    self._held = self._held or {}
    wasHeld = (self._held["in"] or self._held.out) and true or false
    self._held[key] = down == true
  end
  if w then
    if key then
      w.keyHeld = (self._held["in"] or self._held.out) and true or false
    else
      w.keyHeld = down == true
    end
    -- keyHeldSince is the FIRST press of a hold (the WeaveBind contract):
    -- an out press while the in key is still down continues that hold.
    if down and not wasHeld then w.keyHeldSince = now end
  end
  local m = st and st.melee
  local E = self._edges
  E[#E + 1] = { t = now, down = down == true, key = key and key:upper() or nil, zone = st and st.target and st.target.rangeState,
    mrem = (m and m.swingStart and m.swingStart > 0) and (m.swingRemaining or 0) or 0, combat = inCombat() }
  if #E > WeaveKey.EDGE_MAX then table.remove(E, 1) end
  -- The turn away on the press that runs you out (CameraFlip keeps its own
  -- gates: the switch, the group gate, a target, already turned).
  local t = st and st.target
  if _G.NockCamFlip and WeaveKey.ShouldTurn(WeaveKey.Style(profile()), key, down == true, t and t.inMelee,
      m and m.swingStart, prevPressAt) then
    _G.NockCamFlip(true, "key")
  end
end

-- The watchdog lane (refreshInterval): a pad toggle left on by a lost
-- release edge keeps the character running; say the fix once.
function WeaveKey:Refresh(state)
  local p = profile()
  if not WeaveKey.Enabled(p) then return end
  local two = WeaveKey.Style(p) == "two"
  local checkedName
  if two then
    -- The engine's own pad line, whatever the bodies say; with the pad
    -- switch off the pad is not ours to watch.
    local b = WeaveKey.Pad2(p) and _G.MovePadForward
    if b and b.GetChecked and b:GetChecked() == true then checkedName = "MovePadForward" end
  else
    local d, u = WeaveKey.Bodies(p)
    for _, text in ipairs({ d, u }) do
      for _, name in ipairs(WeaveKey.PadButtons(text)) do
        local b = _G[name]
        if b and b.GetChecked and b:GetChecked() == true then checkedName = checkedName or name end
      end
    end
  end
  local w = state and state.weave
  if WeaveKey.Stuck(self._stuck, checkedName ~= nil, w and w.keyHeld, w and w.keyHeldSince, GetTime()) then
    if two then
      -- A tap of the stuck key re-syncs by itself (its release finds no key
      -- held and clicks the pad off); a manual /click would put the run
      -- flag out of step with the pad, so it is never suggested here.
      self:Say("a Movement Pad toggle is stuck on (a release edge was lost), so you keep running: tap both weave keys once to stop.")
    else
      -- The weave key itself is a click PAIR and never re-syncs a toggle; one
      -- extra click does (Modules/WeaveBind.lua's watchdog, the same lesson).
      self:Say(("a Movement Pad toggle is stuck on (a release edge was lost), so you keep running. Type /click %s once to stop and re-sync."):format(checkedName))
    end
  end
end

function WeaveKey:Data()
  local p = profile() or {}
  local d, u = WeaveKey.Bodies(p)
  local two = WeaveKey.Style(p) == "two"
  local pad = {}
  if two then
    local b = _G.MovePadForward
    pad[1] = { name = "MovePadForward", checked = b and b.GetChecked and (b:GetChecked() == true) or false }
  else
    for _, text in ipairs({ d, u }) do
      for _, name in ipairs(WeaveKey.PadButtons(text)) do
        local b = _G[name]
        pad[#pad + 1] = { name = name, checked = b and b.GetChecked and (b:GetChecked() == true) or false }
      end
    end
  end
  local casts, P, API = {}, Nock.ForeverProbe, Nock.API
  for _, c in ipairs((P and P.Casts) and P:Casts() or {}) do
    local n = c.spellID and API and API.SpellName and Nock.Flavor.Plain(API.SpellName(c.spellID))
    casts[#casts + 1] = { t = c.t, ev = (c.ev or ""):gsub("UNIT_SPELLCAST_", ""), name = type(n) == "string" and n or tostring(c.spellID) }
  end
  local CF = Nock.CameraFlip
  local btn = self.button
  return {
    enabled = WeaveKey.Enabled(p), key = p.weaveKey, down = d, up = u, built = btn ~= nil,
    bound = WeaveKey.Enabled(p) and type(p.weaveKey) == "string" and p.weaveKey ~= "" and btn ~= nil and not self._pending,
    padLoaded = _G.MovePadForward ~= nil, flipOn = CF and CF.Enabled and CF.Enabled(p) or false,
    pad = pad, edges = self._edges or {}, casts = casts,
    style = WeaveKey.Style(p), keyOut = p.weaveKeyOut, bodies2 = WeaveKey.Bodies2(p), pad2 = WeaveKey.Pad2(p),
    flags = { heldIn = btn and btn:GetAttribute("held-in"), heldOut = btn and btn:GetAttribute("held-out"), running = btn and btn:GetAttribute("running") },
  }
end

-- /nock weavekey: the report in a copybox.
function WeaveKey:Command(rest)
  local text = WeaveKey.Report(self:Data())
  if Nock.UI and Nock.UI.ShowCopyBox then Nock.UI.ShowCopyBox(text) else Nock:Print(text) end
end
