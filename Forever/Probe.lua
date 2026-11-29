-- Forever/Probe.lua
-- /nock probe: the evidence copybox for the Forever port (restriction states,
-- secret predicates, API presence, PLAYER_SWING and own-cast samples).

local Nock = LibStub("AceAddon-3.0"):GetAddon("Nock")
local Probe = Nock:NewModule("ForeverProbe", "AceEvent-3.0")
Nock.ForeverProbe = Probe

local CAST_MAX = 300   -- one dummy session (the one-session wind-up probe, 2026-10-18)

-- Pure: data table -> copybox text. Kept API-free so it is unit-testable.
function Probe.Format(d)
  local L = {}
  L[#L + 1] = ("Nock probe  build %s  toc %s  forever %s"):format(tostring(d.build), tostring(d.toc), tostring(d.forever))
  local parts = {}
  for _, r in ipairs(d.restrictions or {}) do parts[#parts + 1] = r[1] .. "=" .. tostring(r[2]) end
  L[#L + 1] = "restrictions: " .. table.concat(parts, "  ")
  parts = {}
  for _, s in ipairs(d.secrets or {}) do parts[#parts + 1] = s[1] .. "=" .. tostring(s[2]) end
  L[#L + 1] = "secrets: " .. table.concat(parts, "  ")
  L[#L + 1] = "combat log restricted: " .. tostring(d.combatLogRestricted)
  L[#L + 1] = "missing APIs: " .. ((d.missingApis and #d.missingApis > 0) and table.concat(d.missingApis, ", ") or "none")
  parts = {}
  for _, r in ipairs(d.reads or {}) do parts[#parts + 1] = r[1] .. "=" .. tostring(r[2]) end
  L[#L + 1] = "reads: " .. table.concat(parts, "  ")
  L[#L + 1] = "UnitCastingInfo: " .. tostring(d.castingInfo)
  L[#L + 1] = ""
  L[#L + 1] = "PLAYER_SWING (gap since previous, type, duration, still for / MOVING at the release):"
  local prev
  local TYPE = { [0] = "MainHand", [1] = "OffHand", [2] = "Ranged" }
  for _, s in ipairs(d.swings or {}) do
    local gap = prev and (s.t - prev) or 0
    local move = s.moving and "MOVING" or (s.stillFor and ("still %.3f"):format(s.stillFor) or "still")
    L[#L + 1] = ("  %+6.3f  %s  %.3f  %s"):format(gap, TYPE[s.swingType] or tostring(s.swingType), tonumber(s.duration) or -1, move)
    prev = s.t
  end
  L[#L + 1] = ""
  L[#L + 1] = "auto bar cycles (bar px, fill px each half, peak fill, seconds held at final width):"
  for _, c in ipairs(d.cycles or {}) do
    local full = c.halves and (2 * c.fillPx + 2 == c.barPx) or (c.fillPx + 2 == c.barPx)
    L[#L + 1] = ("  bar=%d  fill=%d  peak=%.3f  held=%.3f  %s"):format(c.barPx, c.fillPx, c.peakP, c.held,
      full and "met" or "SHORT")
  end
  L[#L + 1] = ""
  L[#L + 1] = "own casts (t, event, spellID, castBarID):"
  for _, c in ipairs(d.casts or {}) do
    L[#L + 1] = ("  %8.3f  %s  %s  %s"):format(c.t, c.ev, tostring(c.spellID), tostring(c.castBarID or ""))
  end
  return table.concat(L, "\n")
end

function Probe:OnEnable()
  self._casts = {}
  self:RegisterEvent("UNIT_SPELLCAST_START", "OnCast")
  self:RegisterEvent("UNIT_SPELLCAST_SUCCEEDED", "OnCast")
  self:RegisterEvent("UNIT_SPELLCAST_STOP", "OnCast")
  -- Press-side edges: Multi-Shot fires no START here, only SUCCEEDED, so
  -- these say when the press lands and whether SUCCEEDED is the release.
  self:RegisterEvent("UNIT_SPELLCAST_SENT", "OnCastSent")
  self:RegisterEvent("UNIT_SPELLCAST_FAILED", "OnCast")
  self:RegisterEvent("UNIT_SPELLCAST_FAILED_QUIET", "OnCast")
  self:RegisterEvent("UNIT_SPELLCAST_INTERRUPTED", "OnCast")
  self:RegisterEvent("CURRENT_SPELL_CAST_CHANGED", "OnAttackToggle")
  -- The melee auto-attack toggle pair (the "not attacking" warning's feed):
  -- logged with the casts so one report shows whether they fire here.
  self:RegisterEvent("PLAYER_ENTER_COMBAT", "OnAttackToggle")
  self:RegisterEvent("PLAYER_LEAVE_COMBAT", "OnAttackToggle")
  -- The pet's own pair, the fallback feed for the pet-idle warning should
  -- UnitExists("pettarget") turn out secret.
  self:RegisterEvent("PET_ATTACK_START", "OnAttackToggle")
  self:RegisterEvent("PET_ATTACK_STOP", "OnAttackToggle")
end

function Probe:OnAttackToggle(event)
  local C = self._casts
  C[#C + 1] = { t = GetTime(), ev = event }
  if #C > CAST_MAX then table.remove(C, 1) end
end

function Probe:OnCast(event, unit, castGUID, spellID, castBarID)
  if unit ~= "player" then return end
  local C = self._casts
  -- The cast id pairs a FAILED_QUIET(75) with the SENT of the player's own
  -- press; a failure with no SENT is one of the server's retries.
  local s = { t = GetTime(), ev = event, spellID = spellID, castBarID = castBarID, guid = castGUID }
  -- What the client's own cast record says at a START (the wind-up question,
  -- 2026-10-16: a wind-up cast under another spell id would show here).
  if (event == "UNIT_SPELLCAST_START" or event == "UNIT_SPELLCAST_DELAYED") and _G.UnitCastingInfo then
    local okc, name, _, _, startMs, endMs, _, _, _, id = pcall(UnitCastingInfo, "player")
    if okc and name then s.ci = { name = name, id = id, startMs = startMs, endMs = endMs } end
  end
  C[#C + 1] = s
  if #C > CAST_MAX then table.remove(C, 1) end
  if event == "UNIT_SPELLCAST_SUCCEEDED" and self._sting then self:OnStingCast(spellID) end
end

function Probe:OnCastSent(event, unit, target, castGUID, spellID)
  self:OnCast(event, unit, castGUID, spellID)
end

function Probe:Casts()
  local out = {}
  for i = 1, #self._casts do out[i] = self._casts[i] end
  return out
end

-- "secret" / "nil" / the value as text, without ever comparing it.
local function describe(v)
  local isSecret = _G.issecretvalue
  if v == nil then return "nil" end
  if isSecret and isSecret(v) then return "secret" end
  return tostring(v)
end

local function restrictionRows()
  local rows = {}
  local RA, E = _G.C_RestrictedActions, _G.Enum and _G.Enum.AddOnRestrictionType
  if not (RA and E and RA.GetAddOnRestrictionState) then return rows end
  local STATE = { [0] = "Inactive", [1] = "Activating", [2] = "Active" }
  for _, name in ipairs({ "Combat", "Encounter", "ChallengeMode", "PvPMatch", "Map", "Chat" }) do
    local t = E[name]
    if t ~= nil then
      local okc, st = pcall(RA.GetAddOnRestrictionState, t)
      rows[#rows + 1] = { name, okc and (STATE[st] or tostring(st)) or "err" }
    end
  end
  return rows
end
Probe.RestrictionRows = restrictionRows

local function secretRows()
  local rows = {}
  local S = _G.C_Secrets
  if not S then return rows end
  for _, fn in ipairs({ "HasSecretRestrictions", "ShouldAurasBeSecret", "ShouldCooldownsBeSecret" }) do
    if S[fn] then local okc, v = pcall(S[fn]); rows[#rows + 1] = { fn, okc and tostring(v) or "err" } end
  end
  if S.ShouldUnitSpellCastingBeSecret then
    local okc, v = pcall(S.ShouldUnitSpellCastingBeSecret, "player"); rows[#rows + 1] = { "ShouldUnitSpellCastingBeSecret(player)", okc and tostring(v) or "err" }
    okc, v = pcall(S.ShouldUnitSpellCastingBeSecret, "target"); rows[#rows + 1] = { "ShouldUnitSpellCastingBeSecret(target)", okc and tostring(v) or "err" }
  end
  if S.ShouldSpellCooldownBeSecret and Nock.Spells then
    local okc, v = pcall(S.ShouldSpellCooldownBeSecret, Nock.Spells.GCD_PROBE); rows[#rows + 1] = { "ShouldSpellCooldownBeSecret(GCD)", okc and tostring(v) or "err" }
  end
  return rows
end

local function readRows()
  local rows = {}
  local function try(label, fn, ...)
    local okc, v = pcall(fn, ...)
    rows[#rows + 1] = { label, okc and describe(v) or ("err:" .. tostring(v)) }
  end
  if _G.UnitRangedDamage then try("UnitRangedDamage", UnitRangedDamage, "player") end
  if _G.UnitAttackSpeed then try("UnitAttackSpeed", UnitAttackSpeed, "player") end
  if _G.GetRangedHaste then try("GetRangedHaste", GetRangedHaste) end
  if _G.UnitPower then try("UnitPower", UnitPower, "player", 0) end
  if _G.UnitHealth then try("UnitHealth", UnitHealth, "player") end
  if _G.UnitThreatSituation then try("UnitThreatSituation", UnitThreatSituation, "player") end
  if _G.GetUnitSpeed then try("GetUnitSpeed", GetUnitSpeed, "player") end
  if Nock.Spells then
    try("SpellCooldown(GCD).start", function() return (Nock.API.SpellCooldown(Nock.Spells.GCD_PROBE)) end)
    try("SpellCooldown(AutoShot).duration", function() return select(2, Nock.API.SpellCooldown(Nock.Spells.AUTO_SHOT)) end)
  end
  if _G.C_SwingTimer and C_SwingTimer.IsTargetWithinSwingRange and _G.Enum and Enum.PlayerSwingType then
    try("IsTargetWithinSwingRange(Ranged)", C_SwingTimer.IsTargetWithinSwingRange, Enum.PlayerSwingType.Ranged)
  end
  -- Range probes: which of these stay plain in combat decides whether CLOSE
  -- can split into dead zone and far (M3b).
  if _G.C_Spell and C_Spell.IsSpellInRange and Nock.Spells then
    try("IsSpellInRange(Raptor)", C_Spell.IsSpellInRange, Nock.Spells.RAPTOR_STRIKE, "target")
    try("IsSpellInRange(AutoShot)", C_Spell.IsSpellInRange, Nock.Spells.AUTO_SHOT, "target")
  end
  if _G.CheckInteractDistance then try("CheckInteractDistance(3)", CheckInteractDistance, "target", 3) end
  if _G.C_Item and C_Item.IsItemInRange then try("IsItemInRange(8149)", C_Item.IsItemInRange, 8149, "target") end
  -- The auto-attack toggles: the events' state and the polled fallback.
  if _G.IsCurrentSpell and Nock.Spells then
    try("IsCurrentSpell(Attack)", IsCurrentSpell, Nock.Spells.ATTACK)
    try("IsCurrentSpell(AutoShot)", IsCurrentSpell, Nock.Spells.AUTO_SHOT)
  end
  if _G.UnitExists then try("UnitExists(pettarget)", UnitExists, "pettarget") end
  try("state.ranged.repeating", function() return Nock.state.ranged.repeating end)
  try("state.melee.attacking", function() return Nock.state.melee.attacking end)
  try("state.target.exists/alive/friendly", function() local t = Nock.state.target; return ("%s/%s/%s"):format(tostring(t.exists), tostring(t.alive), tostring(t.friendly)) end)
  -- What the swing timer and the range finder currently believe.
  try("state.targetInRange", function() return Nock.state.ranged.targetInRange end)
  try("state.rangeState", function() return Nock.state.target.rangeState end)
  return rows
end

function Probe:Report()
  local version, build, _, toc = GetBuildInfo()
  local st = Nock:GetModule("SwingTimer", true)
  local castingInfo = "n/a"
  if _G.UnitCastingInfo then
    local okc, name, _, _, startMs, endMs, _, _, _, spellID = pcall(UnitCastingInfo, "player")
    castingInfo = okc and (name and ("%s id=%s %s..%s"):format(describe(name), describe(spellID), describe(startMs), describe(endMs)) or "nil") or "err"
  end
  local clr = _G.C_CombatLog and C_CombatLog.IsCombatLogRestricted
  return Probe.Format({
    build = ("%s (%s)"):format(tostring(version), tostring(build)),
    toc = toc, forever = Nock.Flavor.forever,
    restrictions = restrictionRows(),
    secrets = secretRows(),
    combatLogRestricted = clr and tostring(select(2, pcall(clr))) or "n/a",
    missingApis = Nock.API.Missing(),
    reads = readRows(),
    castingInfo = castingInfo,
    swings = (st and st.Samples) and st:Samples() or {},
    cycles = (function()
      local rc = Nock:GetModule("ReactCluster", true)
      return (rc and rc._cycleLog) or {}
    end)(),
    casts = self:Casts(),
  })
end

-- `/nock probe windup`: what the client changed for the Auto Shot wind-up
-- (2026-10, no devkit yet). Pure: d = { build, state = { windupRatio, windup,
-- windupMeasured, queueWindow, swingDuration }, api = { names }, enum = {
-- {name, value} }, globals = { names }, castingInfo, windups (SwingTimer:
-- WindupSamples()), swings (SwingTimer:Samples()) }. The timeline merges the
-- spell-75 edges with the ranged PLAYER_SWINGs; the summary says where in the
-- cycle the wind-up begins, which decides whether PLAYER_SWING still marks
-- the release (TBC model, bar anchored on it) or now fires at the wind-up
-- start (re-anchor needed).
function Probe.WindupReport(d)
  local L = {}
  local st = d.state or {}
  L[#L + 1] = ("Auto Shot wind-up probe  build %s  forever %s"):format(tostring(d.build), tostring(d.forever))
  L[#L + 1] = ("state: windupRatio %.4f  windup %.3f s  measured %s  queueWindow %.2f s  swingDuration %.3f s  rtt %.3f s"):format(
    st.windupRatio or 0, st.windup or 0, tostring(st.windupMeasured), st.queueWindow or 0, st.swingDuration or 0, st.latency or 0)
  L[#L + 1] = "C_SwingTimer: " .. ((d.api and #d.api > 0) and table.concat(d.api, ", ") or "nil")
  local parts = {}
  for _, e in ipairs(d.enum or {}) do parts[#parts + 1] = e[1] .. "=" .. tostring(e[2]) end
  L[#L + 1] = "Enum.PlayerSwingType: " .. (#parts > 0 and table.concat(parts, "  ") or "nil")
  L[#L + 1] = "globals matching Swing/Windup/AutoShot: " .. ((d.globals and #d.globals > 0) and table.concat(d.globals, ", ") or "none")
  L[#L + 1] = "UnitCastingInfo now: " .. tostring(d.castingInfo)
  L[#L + 1] = "Auto Attack/Auto Shot option (autoRangedCombat): " .. tostring(d.autoSwitchCvar)
  L[#L + 1] = ""
  -- Merge the two rings on time.
  local rows = {}
  for _, w in ipairs(d.windups or {}) do rows[#rows + 1] = { t = w.t, w = w } end
  -- Ranged and main-hand swings: a melee hit is in the timeline for the
  -- reset question (does the client send a ranged event for the restart?).
  local RANGED, MAINHAND = 2, 0
  local ranged = {}
  for _, s in ipairs(d.swings or {}) do
    if s.swingType == RANGED or s.swingType == MAINHAND then rows[#rows + 1] = { t = s.t, s = s } end
    if s.swingType == RANGED then ranged[#ranged + 1] = s end
  end
  -- The first ranged swing after t (inside `within` seconds when given).
  local function nextRanged(t, within)
    for _, s in ipairs(ranged) do
      if s.t > t and (not within or s.t - t <= within) then return s end
    end
    return nil
  end
  -- The player's own !Auto Shot presses, by cast id (UNIT_SPELLCAST_SENT).
  local pressGuid = {}
  for _, c in ipairs(d.casts or {}) do
    if c.ev == "UNIT_SPELLCAST_SENT" and tonumber(c.spellID) == 75 and c.guid ~= nil then pressGuid[c.guid] = c.t end
  end
  -- Every player cast edge the probe saw (any spell id), so a wind-up cast
  -- under another id than 75 shows. Runs of the same FAILED are folded.
  local casts = d.casts or {}
  local i = 1
  while i <= #casts do
    local c = casts[i]
    local n = 1
    while casts[i + n] and casts[i + n].ev == c.ev and c.ev:find("FAILED") and tostring(casts[i + n].spellID) == tostring(c.spellID)
          and (casts[i + n].guid == nil or c.guid == nil or casts[i + n].guid == c.guid)
          and casts[i + n].t - casts[i + n - 1].t < 0.2 do n = n + 1 end
    rows[#rows + 1] = { t = c.t, c = c, n = n }
    i = i + n
  end
  table.sort(rows, function(a, b) return a.t < b.t end)
  L[#L + 1] = "timeline (t since first row, gap since previous row):"
  local t0, prev = rows[1] and rows[1].t or 0, nil
  local starts, windows, winSum, reads, readSum, sampledCast, sampledRel = 0, 0, 0, 0, 0, 0, 0
  local stops, stopSum, stopRaw, sampledStop, stopMin, stopMax = 0, 0, 0, 0, nil, nil
  local movingShots, movingOnTime, movingLate = 0, {}, {}
  local restarts, restartSum, moves, intMax, freeMin, sampledInt = 0, 0, 0, nil, nil, 0
  local phaseSum, phaseN, lastSwing = 0, 0, nil
  -- One-session probe (2026-10-18): melee reset, haste buckets, switch-on, retries.
  local mhHits, mhEvent, mhSilent, mhRanOn = 0, 0, 0, 0
  local buckets, bucketKeys = {}, {}
  local onN, onSum, onRtt = 0, 0, 0
  local onBuckets = {}            -- reload -> { n, sum }: the switch-on read per reload (the haste question, second witness)
  local tries = {}
  -- Auto-repeat as the timeline runs: a move with it OFF has no wind-up to
  -- interrupt and is no probe of the edge (first run, 2026-10-18: two
  -- "free" moves after an AUTO_OFF made the edge read as overlapping).
  local autoOn = true
  -- The move tail: a move begun inside the last rtt + 0.10 s cannot reach
  -- the server before the shot, so it is free whatever the wind-up does.
  local tail = (st.latency or 0.1) + 0.10
  local tailMoves = 0
  for _, r in ipairs(rows) do
    local gap = prev and (r.t - prev) or 0
    local what
    if r.c then
      local c = r.c
      local ci = ""
      if c.ci then
        ci = ("  UnitCastingInfo: %s id=%s %s..%s ms"):format(tostring(c.ci.name), tostring(c.ci.id), tostring(c.ci.startMs), tostring(c.ci.endMs))
      end
      -- A FAILED_QUIET(75): the player's press (its SENT shares the cast
      -- id, within 5 s) or one of the server's retries, 0.5 s apart.
      local who = ""
      if c.ev == "UNIT_SPELLCAST_FAILED_QUIET" and tonumber(c.spellID) == 75 then
        local pt = c.guid and pressGuid[c.guid]
        if pt and c.t - pt <= 5 then
          who = "  (your press)"
        else
          who = "  (server try)"
          tries[#tries + 1] = c.t
        end
      end
      what = ("cast %s  spell %s%s%s%s%s"):format((c.ev or "?"):gsub("^UNIT_SPELLCAST_", ""), tostring(c.spellID),
        c.castBarID and ("  castBar " .. tostring(c.castBarID)) or "", ci, who, r.n > 1 and (("  x%d"):format(r.n)) or "")
    elseif r.s and r.s.swingType == MAINHAND then
      -- The melee-reset question. A ranged PLAYER_SWING inside 0.1 s of the
      -- hit is the client restarting the reload; with none, the next shot's
      -- timing says whether the reload restarted silently (a full reload
      -- after the hit) or ran on (at the old due).
      local s = r.s
      local tail
      local ev = nextRanged(s.t, 0.1)
      if ev then
        mhEvent = mhEvent + 1
        tail = ("ranged event %+.3f after: the client restarted the reload"):format(ev.t - s.t)
      else
        local nx = nextRanged(s.t)
        if nx and lastSwing and tonumber(lastSwing.duration) and lastSwing.duration > 0 then
          local gapHit = nx.t - s.t
          local vsDue = nx.t - (lastSwing.t + lastSwing.duration)
          local v
          if math.abs(vsDue) < 0.15 then v = "the reload ran on"; mhRanOn = mhRanOn + 1
          elseif math.abs(gapHit - lastSwing.duration) < 0.15 then v = "the reload restarted silently"; mhSilent = mhSilent + 1
          else v = "unclear" end
          tail = ("no ranged event; next shot %+.3f after the hit (reload %.3f), %+.3f vs the old due: %s"):format(
            gapHit, lastSwing.duration, vsDue, v)
        else
          tail = "no ranged event; no shot after it yet"
        end
      end
      mhHits = mhHits + 1
      what = ("PLAYER_SWING MainHand  dur %.3f  %s"):format(tonumber(s.duration) or -1, tail)
    elseif r.s then
      local s = r.s
      local extra = ""
      if s.extra then
        local e = {}
        for i = 1, #s.extra do e[#e + 1] = tostring(s.extra[i]) end
        extra = "  extra=[" .. table.concat(e, ", ") .. "]"
      end
      local still = s.moving and (s.movingFor and ("  MOVING for %.3f"):format(s.movingFor) or "  MOVING")
                    or (s.stillFor and ("  still %.3f"):format(s.stillFor) or "")
      local lateTxt = ""
      if lastSwing and tonumber(lastSwing.duration) and lastSwing.duration > 0 then
        local late = (s.t - lastSwing.t) - lastSwing.duration
        lateTxt = ("  %+.3f vs cycle"):format(late)
        if s.moving then
          movingShots = movingShots + 1
          local row = { movingFor = s.movingFor or 0, late = late }
          if late > 0.1 then movingLate[#movingLate + 1] = row else movingOnTime[#movingOnTime + 1] = row end
        end
      end
      what = ("PLAYER_SWING Ranged  dur %.3f%s%s%s"):format(tonumber(s.duration) or -1, still, lateTxt, extra)
      lastSwing = s
    else
      local w = r.w
      if w.ev == "UNIT_SPELLCAST_START" then
        starts = starts + 1
        if w.castStart and w.castEnd then
          windows = windows + 1; winSum = winSum + (w.castEnd - w.castStart)
          what = ("START(75)  client cast %.3f -> %.3f (%.3f s)  bar rem %.3f%s"):format(
            w.castStart - t0, w.castEnd - t0, w.castEnd - w.castStart, w.swingRemaining or 0,
            w.sampled and ("  SAMPLED " .. w.sampled) or "")
        else
          what = ("START(75)  no client window  bar rem %.3f"):format(w.swingRemaining or 0)
        end
        if lastSwing and tonumber(lastSwing.duration) and lastSwing.duration > 0 then
          phaseSum = phaseSum + (w.t - lastSwing.t) / lastSwing.duration; phaseN = phaseN + 1
        end
      elseif w.ev == "STOP->SHOT" and w.restart then
        restarts = restarts + 1; restartSum = restartSum + (w.raw or 0)
        what = ("RESTART->SHOT  (wind-up interrupted this cycle)  shot %.3f late  %.3f after the stop  (penalty, not sampled)"):format(
          w.late or 0, w.raw or 0)
      elseif w.ev == "STOP->SHOT" then
        -- Sampled reads feed the summary, plus an immediate shot after the
        -- stop (dropped as too short to be a wind-up, but it IS evidence of
        -- none); a stop made long before the due mark says nothing.
        if w.sampled or (w.raw or 0) < 0.05 then
          stops = stops + 1; stopSum = stopSum + (w.measured or 0); stopRaw = stopRaw + (w.raw or 0)
          local m = w.measured or 0
          if not stopMin or m < stopMin then stopMin = m end
          if not stopMax or m > stopMax then stopMax = m end
        end
        what = ("STOP->SHOT  stopped %+.3f vs due  shot %.3f late  %.3f after the stop (less rtt %.3f = %.3f)%s"):format(
          (w.stoppedAt or 0) - (w.due or 0), w.late or 0, w.raw or 0, w.latency or 0, w.lessRtt or (m - (w.latency or 0)),
          w.sampled and ("  SAMPLED " .. w.sampled) or "  (dropped)")
      elseif w.ev == "MOVE" then
        -- Paired with an INTERRUPTED(75) inside 0.4 s (it lands ~0.21 s after
        -- the move: a round trip and the server's turn): the wind-up was running.
        local hit, lag = false, 0
        for _, o in ipairs(d.windups or {}) do
          if o.ev == "UNIT_SPELLCAST_INTERRUPTED" and o.t >= w.t and o.t - w.t <= 0.4 then hit, lag = true, o.t - w.t break end
        end
        local rem = w.swingRemaining or 0
        local counts = true
        if not autoOn and not hit then
          counts = false
          what = ("MOVE  %.3f before the shot was due: auto-repeat off, nothing to interrupt (not a read)"):format(rem)
        elseif not hit and rem <= tail then
          counts = false
          tailMoves = tailMoves + 1
          what = ("MOVE  %.3f before the shot was due: free, inside the move tail (rtt + 0.10 = %.3f s)"):format(rem, tail)
        elseif hit then
          if not intMax or rem > intMax then intMax = rem end
          what = ("MOVE  %.3f before the shot was due: INTERRUPTED the wind-up (+%.3f s)"):format(rem, lag)
        else
          if not freeMin or rem < freeMin then freeMin = rem end
          what = ("MOVE  %.3f before the shot was due: free (no interrupt)"):format(rem)
        end
        if counts then moves = moves + 1 end
        -- Grouped by the reload the move was made in (the haste question).
        local dk = tonumber(w.swingDuration) or 0
        dk = math.floor(dk * 100 + 0.5) / 100
        if dk > 0 and counts then
          local b = buckets[dk]
          if not b then b = { dur = dk, n = 0 }; buckets[dk] = b; bucketKeys[#bucketKeys + 1] = dk end
          b.n = b.n + 1
          if hit then
            if not b.intMax or rem > b.intMax then b.intMax = rem end
          elseif not b.freeMin or rem < b.freeMin then
            b.freeMin = rem
          end
          what = what .. ("  [reload %.3f]"):format(dk)
        end
      elseif w.ev == "ON->SHOT" then
        -- The band's feed: press on an idle bar -> first shot.
        local why
        if w.sampled == "switch-on" then why = ("share %.3f  SAMPLED switch-on"):format(w.share or 0)
        elseif not w.idle then why = "(bar was running: not a read)"
        elseif w.moving or w.moved then why = "(moved: not a read)"
        elseif w.cast then why = "(cast in between: not a read)"
        elseif w.inRange == false then why = "(target out of range at the press: not a read)"
        else why = "(outside the plausible window: not a read)" end
        what = ("ON->SHOT  %.3f s after the press  %s"):format(w.read or 0, why)
      elseif w.ev == "AUTO_OFF" then
        autoOn = false
        what = "AUTO_OFF  (auto-repeat off)"
      elseif w.ev == "AUTO_ON" then
        autoOn = true
        -- The switch-on question: from a press on an idle bar to the shot.
        local rem = w.swingRemaining or 0
        if rem > 0 then
          what = ("AUTO_ON  bar running (rem %.3f)"):format(rem)
        else
          local nx = nextRanged(w.t, 5)
          if nx then
            local g = nx.t - w.t
            onN, onSum, onRtt = onN + 1, onSum + g, onRtt + (w.latency or 0)
            local dk = tonumber(nx.duration) or 0
            dk = math.floor(dk * 100 + 0.5) / 100
            if dk > 0 then
              local b = onBuckets[dk] or { n = 0, sum = 0 }
              b.n, b.sum = b.n + 1, b.sum + g
              onBuckets[dk] = b
            end
            what = ("AUTO_ON  bar idle  first shot %+.3f s (rtt %.3f)"):format(g, w.latency or 0)
          else
            what = "AUTO_ON  bar idle  no shot yet"
          end
        end
      elseif w.ev == "RELEASE" then
        reads = reads + 1; readSum = readSum + (w.measured or 0)
        what = ("RELEASE  start->swing %.3f s  dur %.3f  delay %.3f%s%s"):format(
          w.measured or 0, w.duration or 0, w.autoDelay or 0,
          w.fromCast and "  (cast-sampled shot)" or "", w.sampled and ("  SAMPLED " .. w.sampled) or "")
      -- The held shot's feeds (Forever/SwingTimer, THE HELD SHOT).
      elseif w.ev == "PRESS_THROUGH" then
        what = ("PRESS_THROUGH  !Auto Shot went through (no failure in 0.1 s)  bar rem %.3f"):format(w.swingRemaining or 0)
      elseif w.ev == "PRESS_FAILED" then
        what = ("PRESS_FAILED  your !Auto Shot press failed  bar rem %.3f"):format(w.swingRemaining or 0)
      elseif w.ev == "RETRY" then
        what = ("RETRY  server retry of a held shot  model shot in %.3f s"):format((w.predicted or w.t) - w.t)
      elseif w.ev == "RETRY_CHECK" then
        what = ("RETRY_CHECK  shot vs the retry model %+.3f s"):format(w.err or 0)
      elseif w.ev == "JUMP" then
        what = ("JUMP  bar rem %.3f"):format(w.swingRemaining or 0)
      elseif w.ev == "FD_GETUP" then
        what = ("FD_GETUP  feign ended by a move/jump: reload restarted at %.3f s"):format(w.swingDuration or 0)
      elseif w.ev == "FD_CHECK" then
        what = ("FD_CHECK  next shot %.3f s after the get-up (restart length %.3f)"):format(w.gap or 0, w.swingDuration or 0)
      elseif w.ev == "QS_PROC" then
        what = "QS_PROC  Quick Shots on this shot: this reload's wind-up shortened"
      elseif w.ev == "PARRY" then
        what = ("PARRY  main hand rem %.3f of %.3f, cut %.3f s"):format(w.swingRemaining or 0, w.swingDuration or 0, w.cut or 0)
      elseif w.ev == "MELEE_ON" then
        what = ("MELEE_ON  (auto attack on)  auto bar rem %.3f"):format(w.swingRemaining or 0)
      elseif w.ev == "MELEE_OFF" then
        what = ("MELEE_OFF  (auto attack off)  auto bar rem %.3f"):format(w.swingRemaining or 0)
      elseif w.ev == "RANGE" then
        what = ("RANGE  swing type %s  in range %s  checked %s  auto bar rem %.3f"):format(tostring(w.kind), tostring(w.inRange), tostring(w.checks), w.swingRemaining or 0)
      elseif w.ev == "SWAP" then
        what = w.idle and "SWAP  ranged weapon swapped: no speed estimate, bar idle"
          or ("SWAP  ranged weapon swapped: reload restarted at %.3f s"):format(w.swingDuration or 0)
      else
        what = ("feed %s(75)  bar rem %.3f%s"):format((w.ev or "?"):gsub("^UNIT_SPELLCAST_", ""), w.swingRemaining or 0,
          w.sampled == "interrupt" and ("  SAMPLED interrupt (move at rem %.3f)"):format(w.pairedMoveRem or 0)
          or w.freshPress and ("  move at rem %.3f, fresh press since the last shot: not the bar's wind-up, not sampled"):format(w.pairedMoveRem or 0)
          or w.pairedMoveRem and ("  move at rem %.3f: outside the band ceiling, not sampled"):format(w.pairedMoveRem) or "")
      end
      if w.sampled == "cast" then sampledCast = sampledCast + 1 elseif w.sampled == "release" then sampledRel = sampledRel + 1
      elseif w.sampled == "stop" then sampledStop = sampledStop + 1 elseif w.sampled == "interrupt" then sampledInt = sampledInt + 1 end
    end
    L[#L + 1] = ("  %8.3f  %+6.3f  %s"):format(r.t - t0, gap, what)
    prev = r.t
  end
  if #rows == 0 then L[#L + 1] = "  (nothing yet: shoot a dummy for a few cycles, then run this again)" end
  L[#L + 1] = ""
  L[#L + 1] = ("summary: %d START(75), %d client windows (mean %.3f s), %d release reads (mean %.3f s), sampled cast=%d release=%d stop=%d interrupt=%d"):format(
    starts, windows, windows > 0 and winSum / windows or 0, reads, reads > 0 and readSum / reads or 0, sampledCast, sampledRel, sampledStop, sampledInt)
  L[#L + 1] = ("band in use: %.3f s (share %.4f) from %s; stop-by edge %s"):format(st.windup or 0, st.windupRatio or 0,
    tostring(st.windupSource or "the seed"), st.stopBy and ("%.3f s"):format(st.stopBy) or "none yet")
  if d.share then
    local parts = {}
    for i = 1, #(d.share.reads or {}) do parts[#parts + 1] = ("%.3f"):format(d.share.reads[i]) end
    L[#L + 1] = ("switch-on reads (server share, weapon %s): %s; published %s"):format(tostring(d.share.key or "any"),
      #parts > 0 and table.concat(parts, ", ") or "none", d.share.published and ("%.3f"):format(d.share.published) or "seed")
  end
  if stops > 0 then
    local m = stopSum / stops
    local verdict
    if m >= 0.15 then verdict = ("a wind-up gates the shot after a stop; in bar time stop ~%.3f s before the shot is due (model in use: %.3f s)"):format(m, st.windup or 0)
    elseif m < 0.08 then verdict = "the shot follows the stop at once: no wind-up on this server"
    else verdict = "unclear: more stops needed" end
    L[#L + 1] = ("stop-gated shots: %d, raw (bar time) min %.3f mean %.3f max %.3f s: %s"):format(
      stops, stopMin or 0, m, stopMax or 0, verdict)
  elseif restarts == 0 then
    L[#L + 1] = "stop-gated shots: none yet (run with the bar full, stop, let the shot come: each such stop is a read)"
  else
    L[#L + 1] = "stop-gated shots: only restarts after an interrupt so far (below); a stop made before the wind-up began would be a clean read"
  end
  if restarts > 0 then
    L[#L + 1] = ("restarts after an interrupted wind-up: %d, shot %.3f s after the stop on average (the penalty; kept out of the band)"):format(restarts, restartSum / restarts)
  end
  if moves > 0 then
    local verdict
    if intMax and freeMin and freeMin > intMax then
      verdict = ("the wind-up begins between %.3f and %.3f s before the shot"):format(intMax, freeMin)
    elseif intMax and not freeMin then
      verdict = ("every move interrupted: the wind-up begins more than %.3f s before the shot; move earlier to find the edge"):format(intMax)
    elseif freeMin and not intMax then
      verdict = ("no move interrupted down to %.3f s: the wind-up begins later than that; move later to find the edge"):format(freeMin)
    else
      verdict = ("overlap (interrupted at %.3f, free at %.3f): the edge jitters or a move was not what ended it"):format(intMax, freeMin)
    end
    L[#L + 1] = ("moves inside a running swing: %d: %s"):format(moves, verdict)
    -- Per reload, then the haste verdict: the same edge in SECONDS across
    -- reloads means a fixed wind-up; the same SHARE means it scales.
    table.sort(bucketKeys)
    local secLo, secHi, shLo, shHi, dLo, dHi, nInt
    for _, k in ipairs(bucketKeys) do
      local b = buckets[k]
      local intTxt = b.intMax and ("interrupted up to %.3f s (share %.3f)"):format(b.intMax, b.intMax / b.dur) or "interrupted: none"
      local freeTxt = b.freeMin and ("free from %.3f s"):format(b.freeMin) or "free: none"
      L[#L + 1] = ("  reload %.3f s: %d moves, %s, %s"):format(b.dur, b.n, intTxt, freeTxt)
      if b.intMax then
        local sh = b.intMax / b.dur
        nInt = (nInt or 0) + 1
        if not secLo or b.intMax < secLo then secLo = b.intMax end
        if not secHi or b.intMax > secHi then secHi = b.intMax end
        if not shLo or sh < shLo then shLo = sh end
        if not shHi or sh > shHi then shHi = sh end
        if not dLo or b.dur < dLo then dLo = b.dur end
        if not dHi or b.dur > dHi then dHi = b.dur end
      end
    end
    if (nInt or 0) >= 2 then
      if secHi - secLo <= 0.08 and shHi - shLo > 0.03 then
        L[#L + 1] = ("haste: the edge stays at %.2f-%.2f s across reloads %.3f-%.3f: the wind-up is FIXED SECONDS (not scaled)"):format(secLo, secHi, dLo, dHi)
      elseif shHi - shLo <= 0.03 and secHi - secLo > 0.08 then
        L[#L + 1] = ("haste: the edge keeps its share %.3f-%.3f across reloads %.3f-%.3f: the wind-up SCALES with haste"):format(shLo, shHi, dLo, dHi)
      else
        L[#L + 1] = ("haste: unclear (edges %.2f-%.2f s, shares %.3f-%.3f across reloads %.3f-%.3f): more moves at both speeds"):format(secLo, secHi, shLo, shHi, dLo, dHi)
      end
    elseif nInt == 1 then
      L[#L + 1] = ("haste: interrupts seen at one reload only (%.3f s); repeat the moves with Rapid Fire up"):format(dLo)
    elseif #bucketKeys > 0 then
      L[#L + 1] = "haste: no interrupted move yet; move later in the reload to find the edge"
    end
  end
  if mhHits > 0 then
    L[#L + 1] = ("melee hits: %d; ranged event within 0.1 s: %d; silent restarts: %d; ran on: %d"):format(mhHits, mhEvent, mhSilent, mhRanOn)
  end
  if tailMoves > 0 then
    L[#L + 1] = ("moves inside the move tail (last %.3f s): %d, all free"):format(tail, tailMoves)
  end
  if onN > 0 then
    local mean, rtt = onSum / onN, onRtt / onN
    L[#L + 1] = ("switch-on from idle -> first shot: %d read%s, %.3f s (0.5 + rtt + %.3f)"):format(onN, onN == 1 and "" or "s", mean, mean - 0.5 - rtt)
    -- Per reload: a second witness for the haste question (the switch-on
    -- wait is the wind-up itself, read from a standing start).
    local keys = {}
    for k in pairs(onBuckets) do keys[#keys + 1] = k end
    table.sort(keys)
    for _, k in ipairs(keys) do
      local b = onBuckets[k]
      L[#L + 1] = ("  reload %.3f s: %d switch-on%s, %.3f s (share %.3f)"):format(k, b.n, b.n == 1 and "" or "s", b.sum / b.n, b.sum / b.n / k)
    end
  end
  if #tries > 0 then
    local gapSum, gapN = 0, 0
    for i = 2, #tries do
      local g = tries[i] - tries[i - 1]
      if g < 2 then gapSum, gapN = gapSum + g, gapN + 1 end
    end
    local nx = nextRanged(tries[#tries], 5)
    local after = nx and ("shot %.3f s after the last try"):format(nx.t - tries[#tries]) or "no shot after the last try yet"
    if gapN > 0 then
      L[#L + 1] = ("server tries: %d, %.3f s apart; %s"):format(#tries, gapSum / gapN, after)
    else
      L[#L + 1] = ("server tries: %d; %s"):format(#tries, after)
    end
  end
  -- Shots made on the move: if those on time all began their move inside the
  -- last W, the wind-up needs stillness only at its START (move freely once
  -- it runs); if some began earlier and were still on time, moving does not
  -- gate the shot at all and the stop reads mean something else.
  if movingShots > 0 then
    local function span(list)
      local lo, hi
      for _, e in ipairs(list) do
        if not lo or e.movingFor < lo then lo = e.movingFor end
        if not hi or e.movingFor > hi then hi = e.movingFor end
      end
      return lo and ("moved for %.2f-%.2f s"):format(lo, hi) or "-"
    end
    L[#L + 1] = ("shots on the move: %d, on time %d (%s), late %d (%s): a move begun inside the running wind-up is free if the on-time ones all moved for less than W"):format(
      movingShots, #movingOnTime, span(movingOnTime), #movingLate, span(movingLate))
  end
  if phaseN > 0 then
    local ph = phaseSum / phaseN
    local verdict
    if ph < 0.1 then verdict = "PLAYER_SWING fires at the wind-up START: the bar must be re-anchored by the wind-up"
    elseif ph > 0.6 then verdict = "the wind-up sits at the end of the cycle and PLAYER_SWING is the release (TBC model, no re-anchor)"
    else verdict = "unclear: check the rows" end
    L[#L + 1] = ("wind-up starts %.1f%% into the cycle after the previous ranged swing (%d reads): %s"):format(ph * 100, phaseN, verdict)
  else
    L[#L + 1] = "wind-up phase: no START after a ranged swing yet"
  end
  return table.concat(L, "\n")
end

-- Blizzard's own swing timer (Blizzard_SwingTimer: SwingTimerManagerFrame,
-- SwingTimerRangedFrame). The first `/nock probe windup` run (2026-10-16,
-- build 70425) showed the client reports NO cast for Auto Shot: no
-- UNIT_SPELLCAST_START(75), UnitCastingInfo nil, SUCCEEDED(75) in the same
-- frame as PLAYER_SWING. So the 0.5 s timer the player sees is drawn by that
-- frame from something else, and this half of the probe reads the frame
-- itself: its methods, fields, regions, which events it registered, console
-- commands matching swing/windup, and (once hooked) every method call and
-- event it receives, with arguments. Pure report below, data gatherer after.
local BZ_RING = 80

function Probe.BlizzSwingReport(d)
  local L = {}
  L[#L + 1] = "Blizzard swing timer (Blizzard_SwingTimer):"
  L[#L + 1] = "  SwingTimerMixin methods: " .. ((d.mixinMethods and #d.mixinMethods > 0) and table.concat(d.mixinMethods, ", ") or "nil")
  L[#L + 1] = "  SwingTimerManagerMixin methods: " .. ((d.managerMethods and #d.managerMethods > 0) and table.concat(d.managerMethods, ", ") or "nil")
  L[#L + 1] = "  SwingTimerRangedFrame own methods: " .. ((d.frameMethods and #d.frameMethods > 0) and table.concat(d.frameMethods, ", ") or "nil")
  L[#L + 1] = "  SwingTimerRangedFrame fields: " .. ((d.fields and #d.fields > 0) and table.concat(d.fields, "  ") or "none")
  L[#L + 1] = "  SwingTimerRangedFrame regions/children: " .. ((d.regions and #d.regions > 0) and table.concat(d.regions, ", ") or "none")
  L[#L + 1] = "  registered events (of the candidates asked): " .. ((d.registered and #d.registered > 0) and table.concat(d.registered, ", ") or "none")
  L[#L + 1] = "  console commands matching swing/windup/autoshot: " .. ((d.console and #d.console > 0) and table.concat(d.console, ", ") or "none")
  L[#L + 1] = "  shown: " .. tostring(d.shown) .. "  hooked: " .. tostring(d.hooked)
  L[#L + 1] = ""
  L[#L + 1] = "Blizzard player cast bar (PlayerCastingBarFrame / CastingBarFrame):"
  L[#L + 1] = "  own methods: " .. ((d.castBarMethods and #d.castBarMethods > 0) and table.concat(d.castBarMethods, ", ") or "nil")
  L[#L + 1] = "  fields: " .. ((d.castBarFields and #d.castBarFields > 0) and table.concat(d.castBarFields, "  ") or "none")
  L[#L + 1] = "  regions/children: " .. ((d.castBarRegions and #d.castBarRegions > 0) and table.concat(d.castBarRegions, ", ") or "none")
  L[#L + 1] = ""
  L[#L + 1] = "  hook log (t, what; the ranged frame's method calls and events, with arguments):"
  local log = d.log or {}
  if #log == 0 then
    L[#L + 1] = d.hooked and "    (nothing yet: shoot a few cycles with Blizzard's swing timer shown, then run this again)"
                          or "    (hooks not installed: SwingTimerRangedFrame missing, or hooksecurefunc unavailable)"
  end
  local t0 = log[1] and log[1].t or 0
  for _, e in ipairs(log) do
    L[#L + 1] = ("    %8.3f  %s%s"):format(e.t - t0, e.what, (e.n and e.n > 1) and ("  x" .. e.n) or "")
  end
  return table.concat(L, "\n")
end

local function bzFields(t)
  local out = {}
  for k, v in pairs(t) do
    if type(k) == "string" then
      local tv = type(v)
      if tv == "table" then
        out[#out + 1] = k .. "={table}"
      elseif tv ~= "function" and tv ~= "userdata" then
        out[#out + 1] = k .. "=" .. describe(v)
      end
    end
  end
  table.sort(out)
  return out
end

local function bzMethods(t)
  local out = {}
  if type(t) == "table" then
    for k, v in pairs(t) do if type(k) == "string" and type(v) == "function" then out[#out + 1] = k end end
  end
  table.sort(out)
  return out
end

local function bzKeyOf(parent, child)
  for k, v in pairs(parent) do if v == child and type(k) == "string" then return k end end
  return nil
end

local function bzRegions(f, prefix, depth, out)
  if not (f and f.GetRegions) then return out end
  local function add(child, kind)
    local key = bzKeyOf(f, child) or (child.GetName and child:GetName()) or "?"
    local shown = child.IsShown and (child:IsShown() and "" or " hidden") or ""
    out[#out + 1] = ("%s%s:%s%s"):format(prefix, key, kind or (child.GetObjectType and child:GetObjectType()) or "?", shown)
    if depth > 0 and child.GetRegions then bzRegions(child, prefix .. key .. ".", depth - 1, out) end
  end
  for _, r in ipairs({ f:GetRegions() }) do add(r) end
  if f.GetChildren then for _, c in ipairs({ f:GetChildren() }) do add(c) end end
  return out
end

local BZ_EVENTS = {
  "PLAYER_SWING", "PLAYER_SWING_RANGE_UPDATE", "START_AUTOREPEAT_SPELL", "STOP_AUTOREPEAT_SPELL",
  "PLAYER_ENTER_COMBAT", "PLAYER_LEAVE_COMBAT", "PLAYER_REGEN_DISABLED", "PLAYER_REGEN_ENABLED",
  "UNIT_SPELLCAST_START", "UNIT_SPELLCAST_STOP", "UNIT_SPELLCAST_SUCCEEDED", "UNIT_SPELLCAST_SENT",
  "UNIT_SPELLCAST_FAILED", "UNIT_SPELLCAST_INTERRUPTED", "UNIT_SPELLCAST_DELAYED",
  "UNIT_ATTACK_SPEED", "UNIT_RANGEDDAMAGE", "UNIT_RANGED_ATTACK_POWER", "PLAYER_EQUIPMENT_CHANGED",
  "PLAYER_ENTERING_WORLD", "PLAYER_TARGET_CHANGED", "CVAR_UPDATE", "UNIT_INVENTORY_CHANGED",
  "PLAYER_STARTED_MOVING", "PLAYER_STOPPED_MOVING", "CURRENT_SPELL_CAST_CHANGED", "SPELL_UPDATE_COOLDOWN",
}

local function bzArgs(...)
  local n = select("#", ...)
  local out = {}
  for i = 1, n do out[i] = describe((select(i, ...))) end
  return table.concat(out, ", ")
end

function Probe:BlizzLog(what)
  local R = self._bz
  local last = R[#R]
  if last and last.what == what then last.n = (last.n or 1) + 1; return end
  R[#R + 1] = { t = GetTime(), what = what }
  if #R > BZ_RING then table.remove(R, 1) end
end

-- Post-hooks on the ranged frame's own methods (the mixin's functions are
-- COPIED onto the frame, so the frame table is what must be hooked), on the
-- manager's, and HookScript on OnEvent. Read-only; installed once.
function Probe:BlizzHook()
  if self._bzHooked then return true end
  local F, M = _G.SwingTimerRangedFrame, _G.SwingTimerManagerFrame
  if not _G.hooksecurefunc then return false end
  if not F then
    -- No swing-timer frame: still hook the cast bar below.
    F = { }
  end
  self._bz = self._bz or {}
  self._bzHooked = true
  local probe = self
  -- Getters and predicates run every frame from the frames' own OnUpdate
  -- (the first log was 80 rows of GetStatusBar in 0.16 s): only the methods
  -- that DO something are hooked.
  local function noisy(name)
    return name == "OnUpdate" or name:find("^On%u%l+Update$") or name:find("^Get") or name:find("^Has")
      or name:find("^Is") or name:find("^Should") or name:find("^Can") or name:find("^Does") or name:find("^Any")
  end
  local function hookAll(frame, tag)
    for _, name in ipairs(bzMethods(frame)) do
      if not noisy(name) then
        hooksecurefunc(frame, name, function(_, ...)
          probe:BlizzLog(("%s:%s(%s)"):format(tag, name, bzArgs(...)))
        end)
      end
    end
    if frame.HookScript then
      frame:HookScript("OnEvent", function(_, event, ...)
        probe:BlizzLog(("%s <- %s(%s)"):format(tag, tostring(event), bzArgs(...)))
      end)
    end
  end
  hookAll(F, "Ranged")
  if M then hookAll(M, "Manager") end
  -- Blizzard's player cast bar: the user sees the 0.5 s timer THERE (2026-10-16).
  local CB = _G.PlayerCastingBarFrame or _G.CastingBarFrame
  if CB then
    hookAll(CB, "CastBar")
    if CB.HookScript then
      local lastCb = 0
      CB:HookScript("OnUpdate", function(f)
        local now = GetTime()
        if now - lastCb < 0.5 then return end
        lastCb = now
        local lo, hi, v = "-", "-", "-"
        if f.GetMinMaxValues then lo, hi = f:GetMinMaxValues(); v = f:GetValue() end
        probe:BlizzLog(("CastBar running: min %s max %s value %s  casting=%s channeling=%s spellID=%s spellName=%s"):format(
          describe(lo), describe(hi), describe(v), describe(f.casting), describe(f.channeling), describe(f.spellID), describe(f.spellName)))
      end)
    end
  end
  -- The frame's OnUpdate (if any) is the likely place for a hardcoded wind-up:
  -- sample its fields once a second while it runs, so a changing number shows.
  if F.HookScript then
    local last = 0
    F:HookScript("OnUpdate", function(f)
      local now = GetTime()
      if now - last < 1 then return end
      last = now
      probe:BlizzLog("Ranged fields: " .. table.concat(bzFields(f), "  "))
      local sb = f.StatusBar
      if sb and sb.GetMinMaxValues then
        local lo, hi = sb:GetMinMaxValues()
        probe:BlizzLog(("Ranged StatusBar min %s max %s value %s"):format(describe(lo), describe(hi), describe(sb:GetValue())))
      end
    end)
  end
  return true
end

function Probe:BlizzSwingData()
  local F, M = _G.SwingTimerRangedFrame, _G.SwingTimerManagerFrame
  local registered = {}
  if F and F.IsEventRegistered then
    for _, ev in ipairs(BZ_EVENTS) do
      local okr, r = pcall(F.IsEventRegistered, F, ev)
      if okr and r then registered[#registered + 1] = ev end
      if M and M.IsEventRegistered then
        local okm, rm = pcall(M.IsEventRegistered, M, ev)
        if okm and rm then registered[#registered + 1] = "Manager:" .. ev end
      end
    end
  end
  local console = {}
  if _G.C_Console and _G.C_Console.GetAllCommands then
    local okc, list = pcall(_G.C_Console.GetAllCommands)
    if okc and type(list) == "table" then
      for _, c in ipairs(list) do
        local name = type(c) == "table" and c.command or nil
        if type(name) == "string" and (name:lower():find("swing") or name:lower():find("windup") or name:lower():find("autoshot")) then
          console[#console + 1] = name
        end
      end
      table.sort(console)
    end
  end
  local CB = _G.PlayerCastingBarFrame or _G.CastingBarFrame
  return {
    castBarMethods = CB and bzMethods(CB) or {}, castBarFields = CB and bzFields(CB) or {},
    castBarRegions = CB and bzRegions(CB, "", 1, {}) or {},
    mixinMethods = bzMethods(_G.SwingTimerMixin), managerMethods = bzMethods(_G.SwingTimerManagerMixin),
    frameMethods = F and bzMethods(F) or {}, fields = F and bzFields(F) or {},
    regions = F and bzRegions(F, "", 1, {}) or {}, registered = registered, console = console,
    shown = F and F.IsShown and F:IsShown() or nil, hooked = self._bzHooked == true,
    log = self._bz or {},
  }
end

-- `/nock probe windup script`: the one-session dummy run that feeds every
-- question in WindupReport (Rapid Fire's cooldown is long, so one session).
function Probe.WindupScript()
  return table.concat({
    "Auto Shot wind-up: one-session probe. Target dummy, Auto Shot on, stand at range. Do not /reload before copying the report.",
    "",
    "1. EDGE, unhasted (~2 min): shoot standing still. On separate shots, start moving (a step back) at about 0.3, 0.45, 0.6, 0.75 and 0.9 s before the shot; keep moving ~1 s, stop, let the shot come. Do the set twice.",
    "2. EDGE under Rapid Fire (15 s): pop Rapid Fire, repeat the same moves, one per shot, as many as fit in the buff.",
    "3. MELEE (~1 min): with the bar running, run in, let ONE melee swing land, run back out, shoot. Four times, with the hit at different points of the reload.",
    "4. SWITCH-ON (~1 min): press !Auto Shot to turn it off, stand still until the bar is empty, press once, stand still until the shot. Four times.",
    "5. RETRIES (~1 min): with the bar near full, walk and keep walking ~1.5 s past the shot time, stop, stand still until the shot. Four times.",
    "",
    "Then /nock probe windup and paste everything from the box.",
    "The report groups moves by reload (step 1 vs 2), reads each melee hit (3), each AUTO_ON from idle (4) and the server tries (5).",
  }, "\n")
end

-- The live data for WindupReport (API-touching half).
function Probe:WindupData()
  local version, build = GetBuildInfo()
  local ST = Nock:GetModule("SwingTimer", true)
  local r = Nock.state.ranged
  local api = {}
  if _G.C_SwingTimer then
    for k in pairs(_G.C_SwingTimer) do api[#api + 1] = tostring(k) end
    table.sort(api)
  end
  local enum = {}
  local E = _G.Enum and _G.Enum.PlayerSwingType
  if E then
    for k, v in pairs(E) do enum[#enum + 1] = { tostring(k), v } end
    table.sort(enum, function(a, b) return tostring(a[2]) < tostring(b[2]) end)
  end
  local globals = {}
  for k in pairs(_G) do
    if type(k) == "string" and (k:find("Swing") or k:find("Windup") or k:find("WindUp") or k:find("AutoShot")) and not k:find("^Nock") then
      globals[#globals + 1] = k
    end
  end
  table.sort(globals)
  local castingInfo = "n/a"
  if _G.UnitCastingInfo then
    local okc, name, _, _, startMs, endMs, _, _, _, spellID = pcall(UnitCastingInfo, "player")
    castingInfo = okc and (name and ("%s id=%s %s..%s"):format(describe(name), describe(spellID), describe(startMs), describe(endMs)) or "nil") or "err"
  end
  return {
    build = ("%s (%s)"):format(tostring(version), tostring(build)), forever = Nock.Flavor.forever,
    state = { windupRatio = r.windupRatio, windup = r.windup, windupMeasured = r.windupMeasured,
              windupSource = r.windupSource, stopBy = r.stopByRatio and (r.stopByRatio * r.swingDuration) or nil,
              queueWindow = r.queueWindow, swingDuration = r.swingDuration,
              latency = ((Nock.state.network and Nock.state.network.latencyMs) or 0) / 1000 },
    api = api, enum = enum, globals = globals, castingInfo = castingInfo,
    autoSwitchCvar = _G.C_CVar and _G.C_CVar.GetCVar and describe(_G.C_CVar.GetCVar("autoRangedCombat")) or "unknown",
    windups = (ST and ST.WindupSamples) and ST:WindupSamples() or {},
    swings = (ST and ST.Samples) and ST:Samples() or {},
    casts = self:Casts(),
    share = (function()
      if not (ST and ST.WindupShare) then return nil end
      local pub, reads, key = ST:WindupShare()
      return { published = pub, reads = reads, key = key }
    end)(),
  }
end

-- Spellbook dump: every player spell with ID, name and rank text, so
-- Forever/Spells.lua is grown from the client, not from a wiki.
function Probe:SpellbookReport()
  local SB, E = _G.C_SpellBook, _G.Enum
  if not (SB and SB.GetNumSpellBookSkillLines and E and E.SpellBookSpellBank) then
    return "C_SpellBook not available on this client"
  end
  local L = { "spellbook (slot, spellID, name, rank):" }
  local bank = E.SpellBookSpellBank.Player
  for line = 1, SB.GetNumSpellBookSkillLines() do
    local info = SB.GetSpellBookSkillLineInfo(line)
    if info then
      L[#L + 1] = ("-- %s"):format(tostring(info.name))
      for slot = info.itemIndexOffset + 1, info.itemIndexOffset + info.numSpellBookItems do
        local item = SB.GetSpellBookItemInfo(slot, bank)
        if item and item.spellID then
          L[#L + 1] = ("  %3d  %6d  %s  %s"):format(slot, item.spellID, tostring(item.name), Nock.API.SpellRank(item.spellID))
        end
      end
    end
  end
  return table.concat(L, "\n")
end

-- Frame stack around the React cluster: every child and the glued panels
-- with shown state, height and top edge, for layering/seam questions.
function Probe:FramesReport()
  local L = {}
  local function num(v) return type(v) == "number" and ("%.3f"):format(v) or tostring(v) end
  local pw, ph
  if _G.GetPhysicalScreenSize then pw, ph = _G.GetPhysicalScreenSize() end
  local uip = _G.UIParent
  L[#L + 1] = ("screen: physical=%sx%s  UIParent scale=%s eff=%s  UIParent h=%s"):format(
    tostring(pw), tostring(ph), uip and num(uip:GetScale()) or "?",
    uip and num(uip:GetEffectiveScale()) or "?", uip and num(uip:GetHeight()) or "?")
  L[#L + 1] = "frames (name, shown, height, top | px per unit, top in px, bottom in px, anchor):"
  local function row(f, label)
    if not f then L[#L + 1] = ("  %s: missing"):format(label); return end
    local okh, h = pcall(f.GetHeight, f)
    local okt, top = pcall(f.GetTop, f)
    local okb, bot = pcall(f.GetBottom, f)
    local ps = Nock.UI and Nock.UI.PixelScale and Nock.UI.PixelScale(f)
    local okp, point, _, relPoint, x, y = pcall(f.GetPoint, f, 1)
    local anchor = okp and point and ("%s/%s %s,%s"):format(tostring(point), tostring(relPoint), num(x), num(y)) or "?"
    L[#L + 1] = ("  %-22s shown=%s h=%s top=%s | ps=%s topPx=%s botPx=%s  %s"):format(label,
      tostring(f:IsShown()), okh and num(h) or "?", okt and num(top) or "?",
      num(ps), (okt and top and ps) and num(top * ps) or "?",
      (okb and bot and ps) and num(bot * ps) or "?", anchor)
  end
  row(_G.NockHUD, "NockHUD")
  local cluster = _G.NockReactCluster
  row(cluster, "NockReactCluster")
  if cluster then
    for i, c in ipairs({ cluster:GetChildren() }) do
      row(c, c:GetName() or ("child" .. i))
    end
  end
  local strip = _G.NockReactRangeStrip
  if strip then
    for i, c in ipairs({ strip:GetChildren() }) do
      row(c, c:GetName() or ("strip" .. i))
    end
  end
  row(_G.NockReactCastBar, "NockReactCastBar")
  row(_G.NockReactBuffs, "NockReactBuffs")
  row(_G.NockReactCDSlot1, "NockReactCDSlot1")
  return table.concat(L, "\n")
end

-- How the aura cache stored one player aura, against the id the catalog
-- expects: the value's type and secrecy, whether it equals the id, whether
-- the id lookup finds it and whether the buff row carries it.
function Probe.AuraReport(a, id, hit, inRow)
  local L = {}
  local sid = a.spellId
  L[#L + 1] = ("aura %s"):format(tostring(a.name))
  L[#L + 1] = ("  spellId: %s %s"):format(type(sid), tostring(sid))
  L[#L + 1] = ("  secret: %s"):format(tostring(_G.issecretvalue and issecretvalue(sid) or false))
  L[#L + 1] = ("  == %s: %s"):format(tostring(id), tostring(sid == id))
  L[#L + 1] = ("  BySpell(%s): %s"):format(tostring(id), hit and "hit" or "miss")
  L[#L + 1] = ("  duration: %s  expirationTime: %s  instance: %s  icon: %s"):format(
    tostring(a.duration), tostring(a.expirationTime), tostring(a.auraInstanceID), tostring(a.icon))
  L[#L + 1] = ("  ledger row: %s"):format(inRow and "yes" or "no")
  return table.concat(L, "\n")
end

-- The buff row's state at the same moment: why a ledger entry may not draw.
function Probe.RowState()
  local L = {}
  local R = Nock.GetModule and Nock:GetModule("ReactBuffs", true)
  if not R then L[#L + 1] = "row: no ReactBuffs module"; return table.concat(L, "\n") end
  local f = R.frame
  local function b(v) return tostring(v) end
  local okE, en = pcall(function() return R:IsEnabled() end)
  L[#L + 1] = ("row enabled: %s"):format(okE and b(en) or "err")
  if f then
    local parent = f.GetParent and f:GetParent()
    L[#L + 1] = ("  shown: %s  visible: %s  alpha: %s  size: %sx%s  parent shown: %s"):format(
      b(f:IsShown()), b(f:IsVisible()), b(f:GetAlpha()), b(f:GetWidth()), b(f:GetHeight()),
      parent and b(parent:IsShown()) or "nil")
  else
    L[#L + 1] = "  no frame"
  end
  L[#L + 1] = ("  items: %s  lastN: %s"):format(b(R._items and R._items.n), b(R._lastN))
  local s = R._slots and R._slots[1]
  if s then
    L[#L + 1] = ("  slot1 shown: %s  texture: %s"):format(b(s:IsShown()), b(s.icon and s.icon.GetTexture and s.icon:GetTexture()))
  end
  local p = Nock.db and Nock.db.profile or {}
  local pl = Nock.state and Nock.state.player or {}
  L[#L + 1] = ("  inCombat: %s  hideOoc: %s  opacityOoc: %s  reactBuffRows: %s  wizardHides: %s"):format(
    b(pl.inCombat), b(p.hideOoc), b(p.opacityOoc), b(p.reactBuffRows), b(Nock.WizardHides and Nock.WizardHides("react.buffs")))
  local hud = Nock.parentFrame
  if hud then L[#L + 1] = ("  hud shown: %s  alpha: %s"):format(b(hud:IsShown()), b(hud:GetAlpha())) end
  return table.concat(L, "\n")
end

-- Poll the cache for a named player aura for two minutes (a 12 s proc can't
-- be caught by hand) and open the report the moment it shows.
function Probe:WatchAura(name, id)
  local T = _G.C_Timer
  if not (T and T.NewTicker) then Nock:Print("No ticker on this client."); return end
  T.NewTicker(0.5, function(t)
    local AC = Nock.AuraCache
    local a = AC and AC.ByName and AC.ByName("player", name)
    if not a then return end
    t:Cancel()
    local hit = (AC.BySpell and AC.BySpell("player", id)) and true or false
    local inRow = false
    local lb = Nock.state and Nock.state.ledgerBuffs
    for i = 1, (lb and lb.n or 0) do if lb[i].icon == a.icon then inRow = true end end
    local text = Probe.AuraReport(a, id, hit, inRow) .. "\n" .. Probe.RowState()
    if Nock.UI and Nock.UI.ShowCopyBox then Nock.UI.ShowCopyBox(text) else Nock:Print(text) end
  end, 240)
  Nock:Print(("Watching for %s for two minutes."):format(name))
end

-- The aura-container spike (spec: Blizzard `CustomAuraContainerTemplate`
-- as the row for "everything else"). The client renders the auras itself,
-- so procs and outside buffs can show in combat without the addon reading
-- a secret. This builds one row of the player's own helpful auras under the
-- HUD and reports which steps the client accepted; what it draws is the
-- in-game answer. Throwaway until proven.
local CONTAINER_TILE = 28

-- A CustomAuraButtonTemplate button draws NOTHING until the addon hands it
-- regions: the icon texture and the cooldown swipe here (the client fills
-- them; the addon never reads them). Done once per button.
local function styleAuraButton(b)
  if b._nockStyled then return end
  b._nockStyled = true
  b:SetSize(CONTAINER_TILE, CONTAINER_TILE)
  -- a green square behind every button: shows where the client puts a
  -- button even when it fills no icon
  local bg = b:CreateTexture(nil, "BACKGROUND")
  bg:SetAllPoints(b)
  bg:SetColorTexture(0.2, 0.6, 0.2, 0.5)
  local tex = b:CreateTexture(nil, "ARTWORK")
  tex:SetAllPoints(b)
  tex:SetTexCoord(0.08, 0.92, 0.08, 0.92)
  b:SetIcon(tex)
  local cd = CreateFrame("Cooldown", nil, b, "CooldownFrameTemplate")
  cd:SetAllPoints(b)
  b:SetDurationCooldown(cd)
end

function Probe:ContainerSpike()
  local L = {}
  local function step(name, fn)
    local okc, err = pcall(fn)
    L[#L + 1] = ("  %s: %s"):format(name, okc and "ok" or ("err " .. tostring(err)))
    return okc
  end
  local c = self._container
  if not c then
    L[#L + 1] = "aura container (new):"
    if not step("CreateFrame", function()
      c = CreateFrame("AuraContainer", "NockProbeAuraContainer", UIParent, "CustomAuraContainerTemplate")
    end) then return table.concat(L, "\n") end
    self._container = c
    step("SetPoint", function()
      c:SetPoint("TOP", UIParent, "CENTER", 0, -160)
      c:SetSize(8 * (CONTAINER_TILE + 2), CONTAINER_TILE)
      c:SetFrameStrata("HIGH")
      -- a dark strip so the container's spot is visible even when empty
      local bg = c:CreateTexture(nil, "BACKGROUND")
      bg:SetAllPoints(c)
      bg:SetColorTexture(0, 0, 0, 0.6)
      -- and a plain marker frame at the same spot that no layout can
      -- resize: if THIS is not on screen, the spot is wrong, not the container
      local m = CreateFrame("Frame", nil, UIParent)
      m.marker = true
      m:SetPoint("TOP", UIParent, "CENTER", 0, -160)
      m:SetSize(8 * (CONTAINER_TILE + 2), 4)
      m:SetFrameStrata("HIGH")
      local mt = m:CreateTexture(nil, "OVERLAY")
      mt:SetAllPoints(m)
      mt:SetColorTexture(1, 0.2, 0.2, 0.9)
      m:Show()
    end)
    -- the template's flow layout; the enums live in AnchorUtil (dumped below)
    local AU = _G.AnchorUtil or {}
    step("SetFlowLayoutAxis", function()
      c:SetFlowLayoutAxis(AU.FlowLayoutAxis and AU.FlowLayoutAxis.Horizontal or 1)
    end)
    step("SetFlowLayoutGrowthDirection", function()
      local D = AU.FlowDirection or {}
      c:SetFlowLayoutGrowthDirection(D.Right or 2, D.Down or 4)
    end)
    step("SetFlowLayoutAnchorPoint", function() c:SetFlowLayoutAnchorPoint("TOPLEFT") end)
    step("SetUnit", function() c:SetUnit("player") end)
    step("AddAuraGroup", function()
      c:AddAuraGroup("own", "HELPFUL|PLAYER", { maxFrameCount = 8, initializeFrame = styleAuraButton })
    end)
    step("SetAuraGroupLayout", function()
      c:SetAuraGroupLayout("own", { elementWidth = CONTAINER_TILE, elementHeight = CONTAINER_TILE, elementSpacing = 2 })
    end)
    step("SetEnabled", function() c:SetEnabled(true) end)
    step("Show", function() c:Show() end)
  else
    L[#L + 1] = "aura container (existing):"
  end
  step("UpdateAllAuras", function() c:UpdateAllAuras() end)
  local n = 0
  step("GetAuraGroupFrame", function()
    -- The frames exist for the addon; their shown state is a secret boolean
    -- (measured 2026-09-23), so count frames, never read them.
    for i = 1, 8 do
      local f = c:GetAuraGroupFrame("own", i)
      if f then n = n + 1; styleAuraButton(f) end
    end
  end)
  L[#L + 1] = ("  group frames: %d"):format(n)
  -- What the container and its first button say about themselves (every
  -- read guarded: some of it is secret).
  local function geo(label, f)
    local okg, line = pcall(function()
      return ("%s: shown %s  visible %s  alpha %s  size %sx%s  left %s  top %s  strata %s  level %s  scale %s"):format(
        label, tostring(f:IsShown()), tostring(f:IsVisible()), tostring(f:GetAlpha()),
        tostring(f:GetWidth()), tostring(f:GetHeight()), tostring(f:GetLeft()), tostring(f:GetTop()),
        tostring(f:GetFrameStrata()), tostring(f:GetFrameLevel()), tostring(f:GetEffectiveScale()))
    end)
    L[#L + 1] = "  " .. (okg and line or (label .. ": err " .. tostring(line)))
  end
  geo("container", c)
  local b1 = n > 0 and c:GetAuraGroupFrame("own", 1) or nil
  if b1 then geo("button1", b1) end
  -- The layout enums, as the client has them, so the next round guesses less.
  local AU = _G.AnchorUtil
  if type(AU) == "table" then
    for k, v in pairs(AU) do
      if type(v) == "table" and (k:find("Flow") or k:find("Direction") or k:find("Axis")) then
        local parts = {}
        for mk, mv in pairs(v) do parts[#parts + 1] = tostring(mk) .. "=" .. tostring(mv) end
        table.sort(parts)
        L[#L + 1] = ("  AnchorUtil.%s: %s"):format(k, table.concat(parts, " "))
      end
    end
  else
    L[#L + 1] = "  AnchorUtil: missing"
  end
  L[#L + 1] = "  look under the screen centre: a dark strip; green squares where the client places a button; icons if it fills them."
  return table.concat(L, "\n")
end

-- The sting spike (feature request 2026-09-30: sting timers in the cooldown
-- grid, for the current target). Target auras are secret in combat, so the
-- question is whether the client will draw them for us: a one-button aura
-- container on `target`, own harmful auras only, filtered to the sting
-- ranks, sitting on top of a Nock-owned tile the way it would sit on a grid
-- slot. An unfiltered row under it is the control (does the client show ANY
-- own debuff of the target). The report also says what the aura API itself
-- answers for the target. Throwaway until proven.
-- Vanilla rank ids per sting (no Wyvern Sting on Forever); each is kept only
-- while the client gives it the family's name.
local STING_FAMILIES = {
  { key = "Serpent", ids = { 1978, 13549, 13550, 13551, 13552, 13553, 13554, 13555, 25295 } },
  { key = "Scorpid", ids = { 3043, 14275, 14276, 14277 } },
  { key = "Viper",   ids = { 3034, 14279, 14280 } },
}
local STING_W, STING_H, STING_CONTROL = 44, 32, 28

-- Pure: per family, the ids the client names like the family's first rank,
-- plus the spellbook's own id for that name (`book`: name -> id).
function Probe.StingIds(nameOf, book)
  local out = {}
  for _, fam in ipairs(STING_FAMILIES) do
    local name = nameOf(fam.ids[1])
    local row = { key = fam.key, name = name, ids = {}, dropped = 0 }
    local seen = {}
    for _, id in ipairs(fam.ids) do
      if name and nameOf(id) == name then
        row.ids[#row.ids + 1] = id
        seen[id] = true
      else
        row.dropped = row.dropped + 1
      end
    end
    local bookId = name and book and book[name]
    if type(bookId) == "number" then
      row.book = bookId
      if not seen[bookId] then row.ids[#row.ids + 1] = bookId end
    end
    out[#out + 1] = row
  end
  return out
end

-- One button in a grid tile's shape: black edge, dark ground, cropped icon,
-- the client's swipe and its countdown on a layer above the swipe. Each
-- hand-over is logged: the hook runs when the client first needs the button.
local function styleStingButton(b, w, h, log)
  if b._nockStyled then return end
  b._nockStyled = true
  local function step(name, fn)
    local okc, err = pcall(fn)
    log[#log + 1] = ("  button %s: %s"):format(name, okc and "ok" or ("err " .. tostring(err)))
    return okc
  end
  b:SetSize(w, h)
  local edge = b:CreateTexture(nil, "BACKGROUND", nil, -1)
  edge:SetAllPoints(b)
  edge:SetColorTexture(0, 0, 0, 1)
  local ground = b:CreateTexture(nil, "BACKGROUND")
  ground:SetPoint("TOPLEFT", b, "TOPLEFT", 1, -1)
  ground:SetPoint("BOTTOMRIGHT", b, "BOTTOMRIGHT", -1, 1)
  ground:SetColorTexture(0.08, 0.08, 0.08, 1)
  local icon = b:CreateTexture(nil, "ARTWORK")
  icon:SetPoint("TOPLEFT", b, "TOPLEFT", 1, -1)
  icon:SetPoint("BOTTOMRIGHT", b, "BOTTOMRIGHT", -1, 1)
  if not (Nock.UI and Nock.UI.IconCoords and pcall(function() icon:SetTexCoord(Nock.UI.IconCoords(w, h)) end)) then
    icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)
  end
  step("SetIcon", function() b:SetIcon(icon) end)
  local cd = CreateFrame("Cooldown", nil, b, "CooldownFrameTemplate")
  cd:SetAllPoints(b)
  cd.noCooldownCount = true
  if cd.SetHideCountdownNumbers then cd:SetHideCountdownNumbers(true) end
  step("SetDurationCooldown", function() b:SetDurationCooldown(cd) end)
  local layer = CreateFrame("Frame", nil, b)
  layer:SetAllPoints(b)
  layer:SetFrameLevel(cd:GetFrameLevel() + 1)
  local time = layer:CreateFontString(nil, "OVERLAY", "GameFontHighlightLarge")
  time:SetAllPoints(layer)
  time:SetJustifyH("CENTER")
  time:SetJustifyV("MIDDLE")
  local AR = Nock.ForeverAuraRow
  local fmt = AR and AR.DurationFormat and AR.DurationFormat()
  if not (fmt and step("SetDurationText (bare seconds)", function() b:SetDurationText(time, fmt) end)) then
    step("SetDurationText", function() b:SetDurationText(time) end)
  end
end

-- One field of a possibly-secret aura record, never compared.
local function auraField(a, k)
  local okc, v = pcall(function() return a[k] end)
  return okc and describe(v) or "err"
end

-- What the API itself says about the target, appended to L (every read
-- guarded).
local function stingReadings(L, fams)
  local inCombat = (InCombatLockdown and InCombatLockdown()) and true or false
  local rr = {}
  for _, r in ipairs(Probe.RestrictionRows()) do rr[#rr + 1] = r[1] .. "=" .. r[2] end
  L[#L + 1] = ("  in combat: %s  restrictions: %s"):format(tostring(inCombat), #rr > 0 and table.concat(rr, " ") or "n/a")
  local function read(fn, ...)
    if type(fn) ~= "function" then return "missing" end
    local okc, v = pcall(fn, ...)
    return okc and describe(v) or "err"
  end
  L[#L + 1] = ("  target: exists %s  guid %s  dead %s"):format(
    read(_G.UnitExists, "target"), read(_G.UnitGUID, "target"), read(_G.UnitIsDead, "target"))
  local UA = _G.C_UnitAuras
  if UA and UA.GetUnitAuraInstanceIDs then
    local okc, ids = pcall(UA.GetUnitAuraInstanceIDs, "target", "HARMFUL|PLAYER")
    local okn, n = pcall(function() return #ids end)
    if not okc then
      L[#L + 1] = "  GetUnitAuraInstanceIDs: err " .. tostring(ids)
    elseif not okn then
      L[#L + 1] = "  GetUnitAuraInstanceIDs: " .. describe(ids) .. " (no length)"
    else
      L[#L + 1] = ("  GetUnitAuraInstanceIDs(target, HARMFUL|PLAYER): %d"):format(n)
      for i = 1, math.min(n, 6) do
        local id = ids[i]
        local oka, a = pcall(UA.GetAuraDataByAuraInstanceID, "target", id)
        local okd, d = pcall(UA.GetAuraDuration, "target", id)
        L[#L + 1] = ("    #%d instance %s | data %s: spellId %s name %s duration %s expires %s source %s | GetAuraDuration %s"):format(
          i, describe(id), oka and type(a) or "err",
          auraField(a, "spellId"), auraField(a, "name"), auraField(a, "duration"),
          auraField(a, "expirationTime"), auraField(a, "sourceUnit"),
          okd and type(d) or ("err " .. tostring(d)))
      end
    end
  else
    L[#L + 1] = "  GetUnitAuraInstanceIDs: missing"
  end
  if UA and UA.GetAuraDataBySpellName then
    for _, f in ipairs(fams) do
      if f.name then
        local okc, a = pcall(UA.GetAuraDataBySpellName, "target", f.name, "HARMFUL|PLAYER")
        if not okc then
          L[#L + 1] = ("  GetAuraDataBySpellName(%s): err %s"):format(f.name, tostring(a))
        elseif a == nil then
          L[#L + 1] = ("  GetAuraDataBySpellName(%s): nil"):format(f.name)
        else
          L[#L + 1] = ("  GetAuraDataBySpellName(%s): %s spellId %s duration %s expires %s"):format(f.name,
            describe(a), auraField(a, "spellId"), auraField(a, "duration"), auraField(a, "expirationTime"))
        end
      end
    end
  end
end

-- Blizzard's own target frame re-reads its container on every target change
-- (TargetFrameMixin:OnEvent -> UpdateAllAuras): the container follows the
-- unit's aura events, not the token moving to another unit. Without this the
-- tiles kept a dead mob's countdown and lost a second target's sting
-- (user, 2026-09-30). `/nock probe sting refresh` flips it, to compare.
function Probe:OnStingTarget()
  local st = self._sting
  if not st or st.refreshOff then return end
  local r = st.refresh
  local inCombat = (InCombatLockdown and InCombatLockdown()) and true or false
  r.n = r.n + 1
  if inCombat then r.inCombat = r.inCombat + 1 end
  for _, c in ipairs({ st.sting, st.control }) do
    local okc, err = pcall(c.UpdateAllAuras, c)
    if not okc then
      r.err = r.err + 1
      r.lastErr = tostring(err) .. (inCombat and " (in combat)" or "")
    end
  end
end

-- Half a second after an own sting lands, the API readings are taken for the
-- next report: nobody opens a copybox mid-fight.
local STING_SNAPS = 4
function Probe:OnStingCast(spellID)
  local st = self._sting
  local n = Nock.Flavor.Plain(Nock.API.SpellName(spellID))
  if not (st and type(n) == "string" and st.names[n]) then return end
  local T = _G.C_Timer
  if not (T and T.After) then return end
  T.After(0.5, function()
    local L = {}
    L.at = GetTime()
    L.label = ("0.5 s after %s (%s)"):format(n, tostring(spellID))
    stingReadings(L, st.fams)
    st.snaps[#st.snaps + 1] = L
    if #st.snaps > STING_SNAPS then table.remove(st.snaps, 1) end
  end)
end

function Probe:StingSpike(rest)
  local st = self._sting
  if rest == "off" then
    if st then
      pcall(function() st.slot:Hide(); st.control:Hide() end)
    end
    return "sting probe: hidden (`/nock probe sting` shows it again)"
  end
  if rest == "refresh" and st then
    st.refreshOff = not st.refreshOff or nil
  end
  local L = {}
  local function step(name, fn)
    local okc, err = pcall(fn)
    L[#L + 1] = ("  %s: %s"):format(name, okc and "ok" or ("err " .. tostring(err)))
    return okc
  end
  local inCombat = (InCombatLockdown and InCombatLockdown()) and true or false
  local nameOf = function(id)
    local n = Nock.Flavor.Plain(Nock.API.SpellName(id))
    return type(n) == "string" and n or nil
  end
  local fams = Probe.StingIds(nameOf, Nock.ForeverSpellbookNames and Nock.ForeverSpellbookNames() or nil)
  local all = {}
  L[#L + 1] = "sting ids (kept = the client names them like rank 1):"
  for _, f in ipairs(fams) do
    for _, id in ipairs(f.ids) do all[#all + 1] = id end
    L[#L + 1] = ("  %s (%s): %s | spellbook %s | dropped %d"):format(f.key, tostring(f.name),
      #f.ids > 0 and table.concat(f.ids, " ") or "none", tostring(f.book), f.dropped)
  end

  if not st then
    L[#L + 1] = ("containers (new, built %s):"):format(inCombat and "IN COMBAT" or "out of combat")
    st = { log = {}, snaps = {}, names = {}, refresh = { n = 0, inCombat = 0, err = 0 } }
    local AU = _G.AnchorUtil or {}
    local axis, dir = AU.FlowLayoutAxis or {}, AU.FlowDirection or {}
    local AR = Nock.ForeverAuraRow
    local set = AR and AR.IdTable and AR.IdTable(all) or {}
    -- the stand-in for a grid slot: Nock's own frame, the idle sting icon on it
    if not step("slot", function()
      local slot = CreateFrame("Frame", "NockProbeStingSlot", UIParent)
      slot:SetSize(STING_W, STING_H)
      slot:SetPoint("CENTER", UIParent, "CENTER", 0, -220)
      slot:SetFrameStrata("HIGH")
      local bg = slot:CreateTexture(nil, "BACKGROUND")
      bg:SetAllPoints(slot)
      bg:SetColorTexture(0, 0, 0, 1)
      local idle = slot:CreateTexture(nil, "ARTWORK")
      idle:SetPoint("TOPLEFT", slot, "TOPLEFT", 1, -1)
      idle:SetPoint("BOTTOMRIGHT", slot, "BOTTOMRIGHT", -1, 1)
      idle:SetTexture(Nock.API.SpellIcon(STING_FAMILIES[1].ids[1]))
      idle:SetTexCoord(0.08, 0.92, 0.2, 0.8)
      st.slot = slot
    end) then return table.concat(L, "\n") end
    local function build(label, name, parent, anchor, group, w, h, maxFrames, filters)
      local c
      if not step(label .. " CreateFrame", function()
        c = CreateFrame("AuraContainer", name, parent, "CustomAuraContainerTemplate")
      end) then return nil end
      step(label .. " anchor", function() anchor(c) end)
      step(label .. " SetUnit(target)", function() c:SetUnit("target") end)
      step(label .. " flow layout", function()
        c:SetFlowLayoutAxis(axis.Horizontal or 0)
        c:SetFlowLayoutGrowthDirection(dir.Right or 1, dir.Down or -1)
        c:SetFlowLayoutAnchorPoint("TOPLEFT")
      end)
      step(label .. " AddAuraGroup(HARMFUL|PLAYER)", function()
        c:AddAuraGroup(group, "HARMFUL|PLAYER", {
          maxFrameCount = maxFrames,
          candidateFilters = filters,
          initializeFrame = function(b) styleStingButton(b, w, h, st.log) end,
          layout = { elementWidth = w, elementHeight = h, elementSpacing = 2 },
        })
      end)
      step(label .. " enable + show", function() c:SetEnabled(true); c:Show() end)
      return c
    end
    -- on the slot: the filtered, one-tile container (what the feature would be)
    st.sting = build("sting", "NockProbeStingContainer", st.slot, function(c)
      c:SetPoint("TOPLEFT", st.slot, "TOPLEFT", 0, 0)
      c:SetFrameLevel(st.slot:GetFrameLevel() + 5)
    end, "sting", STING_W, STING_H, 1, { includeSpellIDs = set })
    -- under it: every own debuff of the target, unfiltered (the control)
    st.control = build("control", "NockProbeStingControl", UIParent, function(c)
      c:SetPoint("TOPLEFT", st.slot, "BOTTOMLEFT", 0, -10)
      c:SetFrameStrata("HIGH")
    end, "own", STING_CONTROL, STING_CONTROL, 6, nil)
    self._sting = st
    step("PLAYER_TARGET_CHANGED", function() self:RegisterEvent("PLAYER_TARGET_CHANGED", "OnStingTarget") end)
  else
    L[#L + 1] = "containers (existing):"
    pcall(function() st.slot:Show(); if st.control then st.control:Show() end end)
  end
  st.fams = fams
  for _, f in ipairs(fams) do if f.name then st.names[f.name] = true end end
  if st.sting then step("sting UpdateAllAuras", function() st.sting:UpdateAllAuras() end) end
  if st.control then step("control UpdateAllAuras", function() st.control:UpdateAllAuras() end) end
  -- three hand-overs per button; only a refused one is worth a line
  local handed, refused = 0, 0
  for i = 1, #st.log do
    if st.log[i]:find(": ok", 1, true) then handed = handed + 1 else refused = refused + 1; L[#L + 1] = st.log[i] end
  end
  L[#L + 1] = ("buttons built: %d (hand-overs ok %d, refused %d)"):format(math.floor(#st.log / 3 + 0.5), handed, refused)
  local r = st.refresh
  L[#L + 1] = ("re-read on target change: %s | changes %d (in combat %d) | refused %d%s"):format(
    st.refreshOff and "OFF" or "on", r.n, r.inCombat, r.err, r.lastErr and (" | last: " .. r.lastErr) or "")

  L[#L + 1] = "readings now:"
  stingReadings(L, fams)
  local now = GetTime()
  for i = 1, #st.snaps do
    local s = st.snaps[i]
    L[#L + 1] = ("readings %.0f s ago, %s:"):format(now - s.at, s.label)
    for j = 1, #s do L[#L + 1] = s[j] end
  end
  if #st.snaps == 0 then L[#L + 1] = "no sting cast seen yet (the readings after a cast are kept for this report)" end
  L[#L + 1] = "look below the screen centre: a wide sting tile (the idle icon), and a row under it for every own debuff of the target."
  L[#L + 1] = "`/nock probe sting refresh` flips the re-read on target change; `/nock probe sting off` hides both."
  return table.concat(L, "\n")
end

-- The pet Frenzy spike (feature request 2026-11-28: the pet's Frenzy proc on
-- the buff row). Frenzy procs off pet crits -- no own cast to stamp a timer
-- from -- and pet auras are secret in combat, so the only route is the
-- client-drawn container, here on `pet`: a one-tile container filtered to
-- the effect id over a Nock slot, and an unfiltered row of every pet buff
-- under it (the control, which shows the effect even if its id differs).
-- Wowhead /forever/spell=19621 (talent, 5-rank trait) and =19615 (effect,
-- 8 s, +30% attack speed); neither is in-game proven yet.
local FRENZY_W, FRENZY_H, FRENZY_CONTROL = 44, 32, 28
local FRENZY_SNAPS = 4

-- Every pet buff the API will name (out of combat; in combat it refuses).
local function frenzyReadings(L, effectName)
  local inCombat = (InCombatLockdown and InCombatLockdown()) and true or false
  local rr = {}
  for _, r in ipairs(Probe.RestrictionRows()) do rr[#rr + 1] = r[1] .. "=" .. r[2] end
  L[#L + 1] = ("  in combat: %s  restrictions: %s"):format(tostring(inCombat), #rr > 0 and table.concat(rr, " ") or "n/a")
  local function read(fn, ...)
    if type(fn) ~= "function" then return "missing" end
    local okc, v = pcall(fn, ...)
    return okc and describe(v) or "err"
  end
  L[#L + 1] = ("  pet: exists %s  dead %s  name %s"):format(
    read(_G.UnitExists, "pet"), read(_G.UnitIsDead, "pet"), read(_G.UnitName, "pet"))
  local UA = _G.C_UnitAuras
  if UA and UA.GetUnitAuraInstanceIDs then
    local okc, ids = pcall(UA.GetUnitAuraInstanceIDs, "pet", "HELPFUL")
    local okn, n = pcall(function() return #ids end)
    if not okc then
      L[#L + 1] = "  GetUnitAuraInstanceIDs(pet): err " .. tostring(ids)
    elseif not okn then
      L[#L + 1] = "  GetUnitAuraInstanceIDs(pet): " .. describe(ids) .. " (no length)"
    else
      L[#L + 1] = ("  GetUnitAuraInstanceIDs(pet, HELPFUL): %d"):format(n)
      for i = 1, math.min(n, 12) do
        local id = ids[i]
        local oka, a = pcall(UA.GetAuraDataByAuraInstanceID, "pet", id)
        L[#L + 1] = ("    #%d instance %s | spellId %s name %s duration %s expires %s source %s"):format(
          i, describe(id), auraField(a, "spellId"), auraField(a, "name"), auraField(a, "duration"),
          auraField(a, "expirationTime"), auraField(a, "sourceUnit"))
        if not oka then L[#L + 1] = "      (data: err)" end
      end
    end
  else
    L[#L + 1] = "  GetUnitAuraInstanceIDs: missing"
  end
  if UA and UA.GetAuraDataBySpellName and effectName then
    local okc, a = pcall(UA.GetAuraDataBySpellName, "pet", effectName, "HELPFUL")
    if not okc then
      L[#L + 1] = ("  GetAuraDataBySpellName(pet, %s): err %s"):format(effectName, tostring(a))
    elseif a == nil then
      L[#L + 1] = ("  GetAuraDataBySpellName(pet, %s): nil"):format(effectName)
    else
      L[#L + 1] = ("  GetAuraDataBySpellName(pet, %s): spellId %s duration %s expires %s"):format(effectName,
        auraField(a, "spellId"), auraField(a, "duration"), auraField(a, "expirationTime"))
    end
  end
end

-- A new or re-summoned pet: the container follows the unit's aura events,
-- not the token moving (the sting lesson), so re-read both.
function Probe:OnFrenzyPet(event, unit)
  local fz = self._frenzy
  if not fz or (unit and unit ~= "player") then return end
  local r = fz.refresh
  r.n = r.n + 1
  if InCombatLockdown and InCombatLockdown() then r.inCombat = r.inCombat + 1 end
  for _, c in ipairs({ fz.frenzy, fz.control }) do
    if c then
      local okc, err = pcall(c.UpdateAllAuras, c)
      if not okc then r.err = r.err + 1; r.lastErr = tostring(err) end
    end
  end
end

-- The fight just ended: the 8 s proc may still be on the pet, and the API
-- names it again -- the moment to learn the effect's real id.
function Probe:OnFrenzyRegen()
  local fz = self._frenzy
  if not fz then return end
  local L = {}
  L.at = GetTime()
  L.label = "leaving combat"
  frenzyReadings(L, fz.effectName)
  fz.snaps[#fz.snaps + 1] = L
  if #fz.snaps > FRENZY_SNAPS then table.remove(fz.snaps, 1) end
end

function Probe:FrenzySpike(rest)
  local fz = self._frenzy
  if rest == "off" then
    if fz then pcall(function() fz.slot:Hide(); if fz.control then fz.control:Hide() end end) end
    return "frenzy probe: hidden (`/nock probe frenzy` shows it again)"
  end
  local RB = Nock.Constants.REACT_BUFFS
  local L = {}
  local function step(name, fn)
    local okc, err = pcall(fn)
    L[#L + 1] = ("  %s: %s"):format(name, okc and "ok" or ("err " .. tostring(err)))
    return okc
  end
  local function plainName(id)
    local n = Nock.Flavor.Plain(Nock.API.SpellName(id))
    return type(n) == "string" and n or nil
  end
  local effectId, talentId = RB.FRENZY, RB.FRENZY_TALENT
  local effectName, talentName = plainName(effectId), plainName(talentId)
  L[#L + 1] = ("effect %d: %s | talent %d: %s"):format(effectId, tostring(effectName), talentId, tostring(talentName))
  local known = {}
  for _, fn in ipairs({ "IsPlayerSpell", "IsSpellKnown" }) do
    local f = _G[fn]
    if type(f) == "function" then
      local okc, v = pcall(f, talentId)
      known[#known + 1] = ("%s %s"):format(fn, okc and describe(v) or "err")
    end
  end
  local SB = _G.C_SpellBook
  if SB and SB.IsSpellKnown then
    local okc, v = pcall(SB.IsSpellKnown, talentId)
    known[#known + 1] = "C_SpellBook.IsSpellKnown " .. (okc and describe(v) or "err")
  end
  L[#L + 1] = "talent known: " .. (#known > 0 and table.concat(known, " | ") or "no API")
  local inCombat = (InCombatLockdown and InCombatLockdown()) and true or false

  if not fz then
    L[#L + 1] = ("containers (new, built %s):"):format(inCombat and "IN COMBAT" or "out of combat")
    fz = { log = {}, snaps = {}, refresh = { n = 0, inCombat = 0, err = 0 } }
    local AU = _G.AnchorUtil or {}
    local axis, dir = AU.FlowLayoutAxis or {}, AU.FlowDirection or {}
    local AR = Nock.ForeverAuraRow
    local set = AR and AR.IdTable and AR.IdTable({ effectId }) or { [effectId] = true }
    if not step("slot", function()
      local slot = CreateFrame("Frame", "NockProbeFrenzySlot", UIParent)
      slot:SetSize(FRENZY_W, FRENZY_H)
      slot:SetPoint("CENTER", UIParent, "CENTER", 0, -160)
      slot:SetFrameStrata("HIGH")
      local bg = slot:CreateTexture(nil, "BACKGROUND")
      bg:SetAllPoints(slot)
      bg:SetColorTexture(0, 0, 0, 1)
      local idle = slot:CreateTexture(nil, "ARTWORK")
      idle:SetPoint("TOPLEFT", slot, "TOPLEFT", 1, -1)
      idle:SetPoint("BOTTOMRIGHT", slot, "BOTTOMRIGHT", -1, 1)
      idle:SetTexture(Nock.API.SpellIcon(effectId))
      idle:SetTexCoord(0.08, 0.92, 0.2, 0.8)
      idle:SetDesaturated(true)
      idle:SetAlpha(0.4)
      fz.slot = slot
    end) then return table.concat(L, "\n") end
    local function build(label, name, parent, anchor, group, w, h, maxFrames, filters)
      local c
      if not step(label .. " CreateFrame", function()
        c = CreateFrame("AuraContainer", name, parent, "CustomAuraContainerTemplate")
      end) then return nil end
      step(label .. " anchor", function() anchor(c) end)
      step(label .. " SetUnit(pet)", function() c:SetUnit("pet") end)
      step(label .. " flow layout", function()
        c:SetFlowLayoutAxis(axis.Horizontal or 0)
        c:SetFlowLayoutGrowthDirection(dir.Right or 1, dir.Down or -1)
        c:SetFlowLayoutAnchorPoint("TOPLEFT")
      end)
      step(label .. " AddAuraGroup(HELPFUL)", function()
        c:AddAuraGroup(group, "HELPFUL", {
          maxFrameCount = maxFrames,
          candidateFilters = filters,
          initializeFrame = function(b) styleStingButton(b, w, h, fz.log) end,
          layout = { elementWidth = w, elementHeight = h, elementSpacing = 2 },
        })
      end)
      step(label .. " enable + show", function() c:SetEnabled(true); c:Show() end)
      return c
    end
    fz.frenzy = build("frenzy", "NockProbeFrenzyContainer", fz.slot, function(c)
      c:SetPoint("TOPLEFT", fz.slot, "TOPLEFT", 0, 0)
      c:SetFrameLevel(fz.slot:GetFrameLevel() + 5)
    end, "frenzy", FRENZY_W, FRENZY_H, 1, { includeSpellIDs = set })
    fz.control = build("control", "NockProbeFrenzyControl", UIParent, function(c)
      c:SetPoint("TOPLEFT", fz.slot, "BOTTOMLEFT", 0, -10)
      c:SetFrameStrata("HIGH")
    end, "petall", FRENZY_CONTROL, FRENZY_CONTROL, 8, nil)
    self._frenzy = fz
    step("UNIT_PET", function() self:RegisterEvent("UNIT_PET", "OnFrenzyPet") end)
    step("PLAYER_REGEN_ENABLED", function() self:RegisterEvent("PLAYER_REGEN_ENABLED", "OnFrenzyRegen") end)
  else
    L[#L + 1] = "containers (existing):"
    pcall(function() fz.slot:Show(); if fz.control then fz.control:Show() end end)
  end
  fz.effectName = effectName
  if fz.frenzy then step("frenzy UpdateAllAuras", function() fz.frenzy:UpdateAllAuras() end) end
  if fz.control then step("control UpdateAllAuras", function() fz.control:UpdateAllAuras() end) end
  local handed, refused = 0, 0
  for i = 1, #fz.log do
    if fz.log[i]:find(": ok", 1, true) then handed = handed + 1 else refused = refused + 1; L[#L + 1] = fz.log[i] end
  end
  L[#L + 1] = ("buttons built: %d (hand-overs ok %d, refused %d)"):format(math.floor(#fz.log / 3 + 0.5), handed, refused)
  local r = fz.refresh
  L[#L + 1] = ("re-read on pet change: changes %d (in combat %d) | refused %d%s"):format(
    r.n, r.inCombat, r.err, r.lastErr and (" | last: " .. r.lastErr) or "")

  L[#L + 1] = "readings now:"
  frenzyReadings(L, effectName)
  local now = GetTime()
  for i = 1, #fz.snaps do
    local s = fz.snaps[i]
    L[#L + 1] = ("readings %.0f s ago, %s:"):format(now - s.at, s.label)
    for j = 1, #s do L[#L + 1] = s[j] end
  end
  if #fz.snaps == 0 then L[#L + 1] = "no fight ended yet (the pet's buffs are read the moment combat drops)" end
  L[#L + 1] = "look below the screen centre: a greyed Frenzy slot (lights up with a countdown when the filtered container sees the proc), and a row under it for every pet buff."
  L[#L + 1] = "`/nock probe frenzy off` hides both; `/nock probe talents` dumps the trait tree (Frenzy's rank)."
  return table.concat(L, "\n")
end

-- The range-ladder probe (Range Finder ladder, 2026-09-24): which range
-- checks answer on Forever, whether they stay plain in combat, and in which
-- order they flip as the hunter walks away from a target. Records a row every
-- time any reading changes, until stopped. TBC's ladder items first (yards
-- from the reference WA), then other LibRangeCheck candidates, the four
-- interact distances, and the hunter's spells. Throwaway evidence tooling.
local RANGE_ITEMS = {
  { 15826, "~5 salve" }, { 8149, "~5 melee" }, { 34368, "~8" }, { 9606, "~10 vessel" }, { 32321, "~10" },
  { 4559, "~15 chu" }, { 33069, "~15" }, { 1191, "~20 marbles" }, { 10645, "~20" }, { 24268, "~25" },
  { 13289, "~25" }, { 835, "~30" }, { 7734, "~30" }, { 18904, "~35" }, { 4945, "~40" }, { 28767, "~40" },
}
local RANGE_SPELLS = {
  { 75, "Auto Shot" }, { 2973, "Raptor Strike" }, { 2974, "Wing Clip" }, { 1495, "Mongoose Bite" },
  { 19503, "Scatter Shot" }, { 5116, "Concussive Shot" }, { 3044, "Arcane Shot" }, { 1978, "Serpent Sting" },
  { 19434, "Aimed Shot" }, { 2643, "Multi-Shot" }, { 1130, "Hunter's Mark" },
}
local RANGE_MAX_ROWS = 500

-- One reading as a short token: T / F / nil / S (secret) / E (the call threw).
local function rangeToken(okc, v)
  if not okc then return "E" end
  if v == nil then return "-" end
  local isSecret = _G.issecretvalue
  if isSecret and isSecret(v) then return "S" end
  if v == true or v == 1 then return "T" end
  if v == false or v == 0 then return "F" end
  return tostring(v)
end

-- Every reading for the current target, in a fixed column order. Probed only
-- for a live hostile target: in combat the item and interact checks are
-- protected on a unit you cannot attack.
function Probe:RangeReadings(out)
  local P = Nock.Flavor.Plain
  local okx, can = pcall(function()
    return P(UnitExists("target")) == true and P(UnitIsDeadOrGhost("target")) == false
       and P(UnitCanAttack("player", "target")) == true
  end)
  if not (okx and can) then return false end
  local CI, CS = _G.C_Item, _G.C_Spell
  local n = 0
  for _, it in ipairs(RANGE_ITEMS) do
    n = n + 1
    if CI and CI.IsItemInRange then out[n] = rangeToken(pcall(CI.IsItemInRange, it[1], "target")) else out[n] = "E" end
  end
  for i = 1, 4 do
    n = n + 1
    if _G.CheckInteractDistance then out[n] = rangeToken(pcall(CheckInteractDistance, "target", i)) else out[n] = "E" end
  end
  for _, sp in ipairs(RANGE_SPELLS) do
    n = n + 1
    -- by name first (ranks are separate spells here), then by id
    local tok = "E"
    if CS and CS.IsSpellInRange then
      local nm = P(Nock.API and Nock.API.SpellName and Nock.API.SpellName(sp[1]))
      if type(nm) == "string" then tok = rangeToken(pcall(CS.IsSpellInRange, nm, "target")) end
      if tok == "-" or tok == "E" then
        local t2 = rangeToken(pcall(CS.IsSpellInRange, sp[1], "target"))
        if t2 ~= "-" and t2 ~= "E" then tok = t2 .. "#" end   -- '#': only the id answered
      end
    end
    out[n] = tok
  end
  return true
end

local function rangeHeader()
  local L = {}
  L[#L + 1] = "Nock probe range  (T in range, F out, - no answer, S secret, E error; # = id answered, name did not)"
  L[#L + 1] = "columns:"
  local c = 0
  for _, it in ipairs(RANGE_ITEMS) do c = c + 1; L[#L + 1] = ("  %2d item %d %s"):format(c, it[1], it[2]) end
  for i = 1, 4 do c = c + 1; L[#L + 1] = ("  %2d CheckInteractDistance %d"):format(c, i) end
  for _, sp in ipairs(RANGE_SPELLS) do c = c + 1; L[#L + 1] = ("  %2d spell %d %s"):format(c, sp[1], sp[2]) end
  L[#L + 1] = "rows (seconds since start, C = in combat, then columns 1..n; a row only when something changed):"
  return L
end

function Probe:RangeRecord(rest)
  rest = rest or ""
  local r = self._range
  local note = rest:match("^mark%s*(.*)$")
  if note then
    if not r then Nock:Print("Range probe is not running: /nock probe range"); return end
    r.rows[#r.rows + 1] = ("  %7.2f  -- mark: %s"):format(GetTime() - r.t0, note ~= "" and note or "(mark)")
    Nock:Print("Range probe: marked.")
    return
  end
  if r then
    -- stop: open the log
    r.ticker:Cancel()
    self._range = nil
    local L = rangeHeader()
    for i = 1, #r.rows do L[#L + 1] = r.rows[i] end
    if r.capped then L[#L + 1] = "  (row cap reached; later changes not recorded)" end
    local text = table.concat(L, "\n")
    if Nock.UI and Nock.UI.ShowCopyBox then Nock.UI.ShowCopyBox(text) else Nock:Print(text) end
    return
  end
  local T = _G.C_Timer
  if not (T and T.NewTicker) then Nock:Print("No ticker on this client."); return end
  r = { t0 = GetTime(), rows = {}, last = nil, cur = {} }
  self._range = r
  -- IsItemInRange answers only for items the client has loaded: a probe item
  -- nobody carries reads "-" from a cold cache until it is requested.
  local CI = _G.C_Item
  if CI and CI.RequestLoadItemDataByID then
    for _, it in ipairs(RANGE_ITEMS) do pcall(CI.RequestLoadItemDataByID, it[1]) end
  end
  r.ticker = T.NewTicker(0.1, function()
    local cur = r.cur
    local okr, live = pcall(self.RangeReadings, self, cur)
    local line
    if not okr then line = "probe error: " .. tostring(live)
    elseif not live then line = "no live hostile target"
    else line = table.concat(cur, " ") end
    local inCombat = Nock.Flavor.Plain(_G.InCombatLockdown and InCombatLockdown()) == true
    local key = (inCombat and "C " or "  ") .. line
    if key == r.last then return end
    r.last = key
    if #r.rows >= RANGE_MAX_ROWS then r.capped = true; return end
    r.rows[#r.rows + 1] = ("  %7.2f  %s"):format(GetTime() - r.t0, key)
  end)
  Nock:Print("Range probe running. Walk slowly from melee straight out past 41 yd and back; /nock probe range mark <note> to mark a spot, /nock probe range again to stop and open the log.")
end

-- Movement-key spike (2026-09-29): does IsKeyDown answer in combat, and
-- does W+S count as moving? The weave glide has no velocity on Forever
-- (GetUnitSpeed secret); the bound movement keys would give it radial
-- intent without rerouting anything. Throwaway evidence tooling.
local KEY_ACTIONS = {
  "MOVEFORWARD", "MOVEBACKWARD", "STRAFELEFT", "STRAFERIGHT", "TURNLEFT", "TURNRIGHT",
  "MOVEANDSTEER", "TOGGLEAUTORUN",
}
local KEY_MOUSE = { "LeftButton", "RightButton" }
local KEYS_MAX_ROWS = 600

-- Pure: the column list, one per bound key of each action plus the mouse
-- buttons. `bindingKey(action)` returns the bound keys (GetBindingKey).
function Probe.KeysColumns(bindingKey)
  local cols = {}
  for _, action in ipairs(KEY_ACTIONS) do
    local k1, k2 = bindingKey(action)
    if k1 then cols[#cols + 1] = { key = k1, action = action } end
    if k2 then cols[#cols + 1] = { key = k2, action = action } end
    if not k1 and not k2 then cols[#cols + 1] = { key = nil, action = action } end
  end
  for _, b in ipairs(KEY_MOUSE) do cols[#cols + 1] = { key = b, action = "mouse" } end
  return cols
end

function Probe:KeysReadings(cols, out)
  local IKD, IMBD = _G.IsKeyDown, _G.IsMouseButtonDown
  local n = 0
  for _, c in ipairs(cols) do
    n = n + 1
    if not c.key then out[n] = "-"
    elseif IKD then out[n] = rangeToken(pcall(IKD, c.key))
    else out[n] = "E" end
  end
  -- the same forward key with excludeBindingState = true (meaning unknown)
  local fwd = cols[1] and cols[1].key
  n = n + 1
  if fwd and IKD then out[n] = rangeToken(pcall(IKD, fwd, true)) else out[n] = "-" end
  for _, b in ipairs(KEY_MOUSE) do
    n = n + 1
    if IMBD then out[n] = rangeToken(pcall(IMBD, b)) else out[n] = "E" end
  end
  n = n + 1
  if _G.IsPlayerMoving then out[n] = rangeToken(pcall(_G.IsPlayerMoving)) else out[n] = "E" end
  n = n + 1
  local okf, f = pcall(_G.GetPlayerFacing or function() return nil end)
  f = okf and Nock.Flavor.Plain(f) or nil
  out[n] = type(f) == "number" and ("%.2f"):format(f) or rangeToken(okf, f)
  for i = n + 1, #out do out[i] = nil end
end

local function keysHeader(cols)
  local L = {}
  L[#L + 1] = "Nock probe keys  (T down, F up, - unbound/no answer, S secret, E error)"
  L[#L + 1] = "columns:"
  local c = 0
  for _, col in ipairs(cols) do c = c + 1; L[#L + 1] = ("  %2d %s  IsKeyDown(%s)"):format(c, col.action, tostring(col.key)) end
  c = c + 1; L[#L + 1] = ("  %2d MOVEFORWARD key with excludeBindingState = true"):format(c)
  for _, b in ipairs(KEY_MOUSE) do c = c + 1; L[#L + 1] = ("  %2d IsMouseButtonDown(%s)"):format(c, b) end
  c = c + 1; L[#L + 1] = ("  %2d IsPlayerMoving"):format(c)
  c = c + 1; L[#L + 1] = ("  %2d GetPlayerFacing"):format(c)
  L[#L + 1] = "rows (seconds since start, C = in combat, then columns 1..n; a row only when something changed; MOVE lines = PLAYER_STARTED/STOPPED_MOVING):"
  return L
end

function Probe:KeysRecord(rest)
  local r = self._keys
  if r then
    r.ticker:Cancel()
    self:UnregisterEvent("PLAYER_STARTED_MOVING")
    self:UnregisterEvent("PLAYER_STOPPED_MOVING")
    self._keys = nil
    local L = keysHeader(r.cols)
    for i = 1, #r.rows do L[#L + 1] = r.rows[i] end
    if r.capped then L[#L + 1] = "  (row cap reached; later changes not recorded)" end
    local text = table.concat(L, "\n")
    if Nock.UI and Nock.UI.ShowCopyBox then Nock.UI.ShowCopyBox(text) else Nock:Print(text) end
    return
  end
  local T = _G.C_Timer
  if not (T and T.NewTicker) then Nock:Print("No ticker on this client."); return end
  local GBK = _G.GetBindingKey or function() return nil end
  r = { t0 = GetTime(), rows = {}, last = nil, cur = {}, cols = Probe.KeysColumns(GBK) }
  self._keys = r
  local function mark(text)
    if #r.rows >= KEYS_MAX_ROWS then r.capped = true; return end
    r.rows[#r.rows + 1] = ("  %7.2f  %s"):format(GetTime() - r.t0, text)
  end
  self:RegisterEvent("PLAYER_STARTED_MOVING", function() mark("MOVE started") end)
  self:RegisterEvent("PLAYER_STOPPED_MOVING", function() mark("MOVE stopped") end)
  r.ticker = T.NewTicker(0.05, function()
    local cur = r.cur
    local okr, err = pcall(self.KeysReadings, self, r.cols, cur)
    local line = okr and table.concat(cur, " ") or ("probe error: " .. tostring(err))
    local inCombat = Nock.Flavor.Plain(_G.InCombatLockdown and InCombatLockdown()) == true
    local key = (inCombat and "C " or "  ") .. line
    if key == r.last then return end
    r.last = key
    mark(key)
  end)
  Nock:Print("Keys probe running. Out of combat then in combat: W, S, W+S together, a strafe, a turn, both mouse buttons; /nock probe keys again to stop and open the log.")
end

-- The Range Finder font preview (2026-09-24): one numbered row per font,
-- each with two real ladders in that font (compact with 25-28 lit, detailed
-- with the dead zone lit), so the label face can be picked by eye.
-- Candidates: Nock's bundled faces, the client's own, then every font other
-- addons registered with LibSharedMedia. `/nock probe fonts [size]` toggles.
-- Throwaway evidence tooling.
local FONT_ROWS_MAX = 24
local FONT_CANDIDATES = {
  { "Saira Extra Condensed Medium", [[Interface\AddOns\Nock\Media\SairaExtraCondensed-Medium.ttf]] },
  { "Saira Extra Condensed Bold",             [[Interface\AddOns\Nock\Media\SairaExtraCondensed-Bold.ttf]] },
  { "IBM Plex Sans Regular",                  [[Interface\AddOns\Nock\Media\IBMPlexSans-Regular.ttf]] },
  { "IBM Plex Sans Medium",                   [[Interface\AddOns\Nock\Media\IBMPlexSans-Medium.ttf]] },
  { "IBM Plex Sans SemiBold",                 [[Interface\AddOns\Nock\Media\IBMPlexSans-SemiBold.ttf]] },
  { "IBM Plex Mono Regular",                  [[Interface\AddOns\Nock\Media\IBMPlexMono-Regular.ttf]] },
  { "IBM Plex Mono Medium (current)",         [[Interface\AddOns\Nock\Media\IBMPlexMono-Medium.ttf]] },
  { "Lemon Milk Regular",                     [[Interface\AddOns\Nock\Media\LemonMilk-Regular.otf]] },
  { "Arial Narrow (client)",                  [[Fonts\ARIALN.TTF]] },
  { "Friz Quadrata (client)",                 [[Fonts\FRIZQT__.TTF]] },
}

function Probe:FontPreview(rest)
  if self._fontPreview then
    self._fontPreview:Hide()
    self._fontPreview = nil
    Nock:Print("Font preview closed.")
    return
  end
  local size = tonumber((rest or ""):match("%d+")) or 10
  local list, seen = {}, {}
  for _, c in ipairs(FONT_CANDIDATES) do list[#list + 1] = c; seen[c[2]:lower()] = true end
  local LSM = LibStub("LibSharedMedia-3.0", true)
  if LSM and LSM.HashTable then
    local names = {}
    for name, path in pairs(LSM:HashTable("font")) do
      if type(path) == "string" and not seen[path:lower()] then names[#names + 1] = name; seen[path:lower()] = true end
    end
    table.sort(names)
    local ht = LSM:HashTable("font")
    for _, name in ipairs(names) do list[#list + 1] = { name .. " (LSM)", ht[name] } end
  end
  local RL, L = Nock.UI.RangeLadder, Nock.RangeLadder
  local W, ROW_H, BAR_H = 220, 22, 14
  local rows = math.min(#list, FONT_ROWS_MAX)
  local f = CreateFrame("Frame", "NockFontPreview", UIParent, "BackdropTemplate")
  f:SetFrameStrata("DIALOG")
  f:SetSize(250 + 2 * (W + 12), 34 + rows * ROW_H)
  f:SetPoint("CENTER", UIParent, "CENTER", 0, 0)
  Nock.UI.ApplyBackdrop(f, { 0.05, 0.05, 0.06, 0.95 }, { 0, 0, 0, 1 })
  f:EnableMouse(true)
  f:SetMovable(true)
  f:RegisterForDrag("LeftButton")
  f:SetScript("OnDragStart", f.StartMoving)
  f:SetScript("OnDragStop", f.StopMovingOrSizing)
  local title = f:CreateFontString(nil, "OVERLAY", "GameFontNormal")
  title:SetPoint("TOPLEFT", f, "TOPLEFT", 10, -8)
  title:SetText(("Range Finder label fonts at %d pt. Note the row number. /nock probe fonts [size] closes."):format(size))
  local dev = Nock.UI.PixelScale(f)
  local e = Nock.UI.DeviceWidth(1, dev)
  local compact, detailed = L.Layout(8, 35, true), L.Layout(8, 35, false)
  for i = 1, rows do
    local c = list[i]
    local y = -(28 + (i - 1) * ROW_H)
    local name = f:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    name:SetPoint("TOPLEFT", f, "TOPLEFT", 10, y - 3)
    name:SetText(("%d. %s"):format(i, c[1]))
    local opts = { bg = { 0.08, 0.08, 0.08, 0.9 }, border = { 0, 0, 0, 1 }, face = c[2], size = size }
    for j, spec in ipairs({ { compact, "25_28" }, { detailed, "DEAD" } }) do
      local okc, lad = pcall(RL.Create, f, opts)
      if okc and lad then
        lad:SetSize(W, BAR_H)
        lad:SetPoint("TOPLEFT", f, "TOPLEFT", 250 + (j - 1) * (W + 12), y)
        RL.Layout(lad, spec[1], W, BAR_H, true, dev, e)
        RL.Paint(lad, spec[2], true)
        lad:Show()
      end
    end
  end
  if #list > rows then
    Nock:Print(("Font preview: showing %d of %d fonts."):format(rows, #list))
  end
  f:Show()
  self._fontPreview = f
end

-- The talent dump: spec index 0..3 (0 = omitted), tier 1..12, column 1..4.
-- The first error per index is kept (the query's rules show in it). Pure
-- over `getInfo` so it tests without a client.
function Probe.TalentReport(getInfo)
  local L = {}
  if type(getInfo) ~= "function" then return "C_SpecializationInfo.GetTalentInfo: missing" end
  local total = 0
  for spec = 0, 3 do
    local n, firstErr = 0, nil
    for tier = 1, 12 do
      for col = 1, 4 do
        local q = { tier = tier, column = col }
        if spec > 0 then q.specializationIndex = spec end
        local okc, r = pcall(getInfo, q)
        if not okc then
          firstErr = firstErr or tostring(r)
        elseif type(r) == "table" and type(r.name) == "string" and r.name ~= "" then
          n = n + 1
          L[#L + 1] = ("spec %d  tier %d  col %d  %s  spell %s  talent %s  rank %s/%s"):format(
            spec, tier, col, r.name, tostring(r.spellID), tostring(r.talentID), tostring(r.rank), tostring(r.maxRank))
        end
      end
    end
    total = total + n
    L[#L + 1] = ("-- spec index %d: %d talents%s"):format(spec, n, firstErr and ("  (first error: " .. firstErr .. ")") or "")
  end
  L[#L + 1] = ("talents found: %d"):format(total)
  return table.concat(L, "\n")
end

-- `/nock probe tracking` (Forever/Tracking.lua): the minimap tracking list
-- with the active flag, the target's creature type against the client's
-- type names and the Track spell it wants, the talent rows whose name has
-- "Track" (to pin Improved Tracking's id) and the published state. Pure
-- over `d` = { list, creatureType, typeNames, rank, improvedId, talents, state }.
function Probe.TrackingReport(d)
  local L = { "Nock probe tracking" }
  if type(d.list) ~= "table" then
    L[#L + 1] = "no tracking list (C_Minimap.GetTrackingInfo missing or secret)"
  else
    L[#L + 1] = ("-- tracking list: %d entries"):format(#d.list)
    for i, e in ipairs(d.list) do
      L[#L + 1] = ("%2d  %-4s  spell %-6s  %s"):format(i, e.active and "ON" or "off", tostring(e.spellID), tostring(e.name))
    end
  end
  L[#L + 1] = ("creature type: %s"):format(tostring(d.creatureType))
  -- The raw target reads (name = value), so a secret or an error shows as such.
  if type(d.raw) == "table" then
    local parts = {}
    for _, r in ipairs(d.raw) do parts[#parts + 1] = r[1] .. "=" .. tostring(r[2]) end
    L[#L + 1] = "raw target: " .. table.concat(parts, "  ")
  end
  if type(d.typeNames) == "table" then
    local ids = {}
    for id in pairs(d.typeNames) do ids[#ids + 1] = id end
    table.sort(ids)
    local parts = {}
    for _, id in ipairs(ids) do parts[#parts + 1] = ("%d = %s"):format(id, tostring(d.typeNames[id])) end
    L[#L + 1] = "client type names: " .. table.concat(parts, ", ")
  else
    L[#L + 1] = "client type names: none (English fallback)"
  end
  local need = Nock.TrackingForCreatureType and Nock.TrackingForCreatureType(d.creatureType, d.typeNames)
  L[#L + 1] = ("wants %s"):format(tostring(need))
  L[#L + 1] = ("Improved Tracking: id %s  rank %s"):format(tostring(d.improvedId), tostring(d.rank))
  for _, t in ipairs(d.talents or {}) do
    L[#L + 1] = ("talent  %s  spell %s  rank %s"):format(tostring(t.name), tostring(t.spellID), tostring(t.rank))
  end
  local st = d.state
  if st then
    local known = {}
    for id in pairs(st.known or {}) do known[#known + 1] = tostring(id) end
    table.sort(known)
    L[#L + 1] = ("state: activeId %s  targetTrackId %s  wrong %s  known %s"):format(
      tostring(st.activeId), tostring(st.targetTrackId), tostring(st.wrong), table.concat(known, ","))
  end
  return table.concat(L, "\n")
end

-- The retail-style talent tree (C_ClassTalents + C_Traits): the active
-- loadout's trees, or the spec's tree through the view-only loadout when no
-- loadout exists yet. One line per node entry: spell id, name, rank.
-- `api` = { CT = C_ClassTalents, T = C_Traits, SI = C_SpecializationInfo,
-- name = fn(spellID), viewID = Constants.TraitConsts.VIEW_TRAIT_CONFIG_ID }.
function Probe.TraitReport(api)
  local L = {}
  local CT, T, SI = api.CT, api.T, api.SI
  if not (T and T.GetTreeNodes and T.GetNodeInfo) then return "C_Traits: missing" end
  local function call(f, ...)
    if type(f) ~= "function" then return nil, "missing" end
    local okc, a, b = pcall(f, ...)
    if not okc then return nil, tostring(a) end
    return a, b
  end
  local specIndex = SI and call(SI.GetSpecialization)
  local specID = specIndex and SI and call(SI.GetSpecializationInfo, specIndex)
  L[#L + 1] = ("spec index %s  spec id %s"):format(tostring(specIndex), tostring(specID))
  local configID, why = CT and call(CT.GetActiveConfigID)
  L[#L + 1] = ("active config: %s%s"):format(tostring(configID), why and ("  (" .. why .. ")") or "")
  local trees = {}
  if configID then
    local info = call(T.GetConfigInfo, configID)
    for _, t in ipairs(type(info) == "table" and info.treeIDs or {}) do trees[#trees + 1] = t end
  end
  if #trees == 0 and specID and CT then
    local tree, terr = call(CT.GetTraitTreeForSpec, specID)
    L[#L + 1] = ("tree for spec %s: %s%s"):format(tostring(specID), tostring(tree), terr and ("  (" .. terr .. ")") or "")
    if tree then
      trees[1] = tree
      if not configID and api.viewID then
        local _, verr = call(CT.InitializeViewLoadout, specID, 100)
        configID = api.viewID
        L[#L + 1] = ("view loadout: %s"):format(verr and ("error " .. verr) or "ok")
      end
    end
  end
  local n = 0
  for _, tree in ipairs(trees) do
    local nodes = call(T.GetTreeNodes, tree) or {}
    L[#L + 1] = ("-- tree %s: %d nodes"):format(tostring(tree), #nodes)
    for _, nodeID in ipairs(nodes) do
      local node = call(T.GetNodeInfo, configID, nodeID)
      if type(node) == "table" then
        for _, entryID in ipairs(node.entryIDs or {}) do
          local entry = call(T.GetEntryInfo, configID, entryID)
          local def = type(entry) == "table" and entry.definitionID and call(T.GetDefinitionInfo, entry.definitionID)
          local sid = type(def) == "table" and def.spellID or nil
          local nm = (type(def) == "table" and def.overrideName) or (sid and api.name and api.name(sid)) or "?"
          n = n + 1
          L[#L + 1] = ("node %s  entry %s  spell %s  %s  rank %s/%s"):format(tostring(nodeID), tostring(entryID),
            tostring(sid), tostring(nm), tostring(node.activeRank), tostring(node.maxRanks))
        end
      end
    end
  end
  L[#L + 1] = ("entries found: %d"):format(n)
  return table.concat(L, "\n")
end

-- Cooldown catalog discovery: every spell the character could put on the
-- grid -- the spellbook and the talent tree, taken or not -- with what the
-- client says about its cooldown, so the catalog can be built from the
-- client rather than typed from a wiki. `api` (all optional, injectable):
-- book() / talents() -> { {id, name, src, passive?, rank?, max?} },
-- passive(id), baseCd(id) -> ms, gcdMs, tipCd(id) -> text, curCd(id) -> s,
-- charges(id) -> max, key(id) -> tracked catalog key, level, inCombat.
function Probe.CdCatalogReport(api)
  local function fmt(v) if v == nil then return "-" end return tostring(v) end
  local L = { ("cooldown catalog probe  level %s%s"):format(fmt(api.level),
    api.inCombat and "  (IN COMBAT: values may be hidden, rerun out of combat)" or "") }
  L[#L + 1] = "src  spellID  name | passive | baseCd/gcd ms | tooltip cooldown | current cd | charges | tracked key"
  local seen, rows = {}, {}
  for _, e in ipairs(api.book and api.book() or {}) do
    if e.id and not seen[e.id] then seen[e.id] = e; rows[#rows + 1] = e end
  end
  for _, e in ipairs(api.talents and api.talents() or {}) do
    if e.id and seen[e.id] then
      seen[e.id].src = seen[e.id].src .. "+talent"
    elseif e.id then
      seen[e.id] = e; rows[#rows + 1] = e
    end
  end
  local actives, withCd = 0, 0
  for _, e in ipairs(rows) do
    local passive = e.passive
    if passive == nil and api.passive then passive = api.passive(e.id) end
    local base, gcd
    if api.baseCd then base, gcd = api.baseCd(e.id) end
    local tip = api.tipCd and api.tipCd(e.id)
    if not passive then
      actives = actives + 1
      if (type(base) == "number" and base > 0) or tip then withCd = withCd + 1 end
    end
    L[#L + 1] = ("%-12s %7s  %s%s | %s | %s/%s | %s | %s | %s | %s"):format(e.src, fmt(e.id), fmt(e.name),
      e.rank and (" [rank " .. fmt(e.rank) .. "/" .. fmt(e.max) .. "]") or "",
      passive and "PASSIVE" or "active", fmt(base), fmt(gcd), fmt(tip),
      fmt(api.curCd and api.curCd(e.id)), fmt(api.charges and api.charges(e.id)), fmt(api.key and api.key(e.id)))
  end
  L[#L + 1] = ("spells: %d  active: %d  active with a cooldown signal: %d"):format(#rows, actives, withCd)
  return table.concat(L, "\n")
end

-- The secure-snippet probe (in-game only: every step is the client's).
function Probe.SecureReport()
  local L = {}
  local function row(k, v) L[#L + 1] = ("%s: %s"):format(k, tostring(v)) end
  row("in combat", InCombatLockdown and InCombatLockdown() or false)
  row("loadstring_untainted", type(_G.loadstring_untainted))
  row("SecureHandlerExecute", type(_G.SecureHandlerExecute))
  row("SecureHandlerWrapScript", type(_G.SecureHandlerWrapScript))
  local h = Probe._secureH
  if not h and InCombatLockdown and InCombatLockdown() then
    -- a secure frame built under lockdown comes out unprotected and every
    -- snippet on it errors: the first run must be out of combat
    row("not built yet", "run /nock probe secure once OUT of combat first (after every /reload)")
    return table.concat(L, "\n")
  end
  if not h then
    local okc, f = pcall(CreateFrame, "Frame", "NockProbeSecureHandler", UIParent, "SecureHandlerBaseTemplate")
    row("handler frame", okc and "ok" or ("error " .. tostring(f)))
    if not okc then return table.concat(L, "\n") end
    h = f
    Probe._secureH = h
    -- GetMousePosition in a snippet is relative to the frame and nil while
    -- the cursor is off it: the handler covers the whole screen
    pcall(h.SetAllPoints, h, UIParent)
  end
  local okp, prot, explicit = pcall(h.IsProtected, h)
  row("handler protected (protected, explicit)", okp and (tostring(prot) .. ", " .. tostring(explicit)) or "n/a")
  -- 1. a plain Execute. The snippet bumps a counter the addon only READS
  --    (an insecure SetAttribute on a protected frame is blocked in combat,
  --    so nothing is reset; before/after tells whether it ran THIS time).
  local combat = InCombatLockdown and InCombatLockdown() or false
  local ranBefore = h:GetAttribute("nockRuns") or 0
  local oke, err = pcall(_G.SecureHandlerExecute, h, [[ self:SetAttribute("nockRuns", (self:GetAttribute("nockRuns") or 0) + 1) ]])
  row("Execute", oke and "no error" or ("error " .. tostring(err)))
  row("Execute ran this time", (h:GetAttribute("nockRuns") or 0) > ranBefore)
  -- 2. the cursor inside a snippet (what the ring's flick would read); the
  --    handler covers the screen, so this is the cursor's screen fraction
  local mBefore = h:GetAttribute("nockMouseRuns") or 0
  local okm, merr = pcall(_G.SecureHandlerExecute, h, [[
    local x, y = self:GetMousePosition()
    self:SetAttribute("nockMx", x and string.format("%.3f,%.3f", x, y) or "nil")
    self:SetAttribute("nockMouseRuns", (self:GetAttribute("nockMouseRuns") or 0) + 1)
  ]])
  if not okm then
    row("GetMousePosition in a snippet", "error " .. tostring(merr))
  else
    row("GetMousePosition in a snippet", ((h:GetAttribute("nockMouseRuns") or 0) > mBefore)
      and tostring(h:GetAttribute("nockMx")) or "did not run")
  end
  -- 3. a wrapped OnClick on a secure button: does the pre-snippet run and can
  --    it set the button's macrotext (the in-combat cast path)?
  local b = Probe._secureB
  if not b and not (InCombatLockdown and InCombatLockdown()) then
    local okb, bf = pcall(CreateFrame, "Button", "NockProbeSecureButton", UIParent, "SecureActionButtonTemplate")
    if okb then
      b = bf
      Probe._secureB = b
      -- a square to click with the MOUSE: wrapped handlers may only run on
      -- a hardware click, not on b:Click() from addon code
      b:SetSize(48, 48)
      b:SetPoint("CENTER", UIParent, "CENTER", 0, 120)
      b:RegisterForClicks("AnyDown", "AnyUp")
      local t = b:CreateTexture(nil, "ARTWORK")
      t:SetAllPoints(b)
      t:SetColorTexture(0.9, 0.2, 0.9, 0.8)
      local fs = b:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
      fs:SetPoint("TOP", b, "BOTTOM", 0, -2)
      fs:SetText("click me, then /nock probe secure")
      local okw, werr = pcall(_G.SecureHandlerWrapScript, b, "OnClick", h, [[
        self:SetAttribute("nockClicked", (self:GetAttribute("nockClicked") or 0) + 1)
        self:SetAttribute("type", "macro")
        self:SetAttribute("macrotext", "")
      ]])
      row("WrapScript", okw and "ok" or ("error " .. tostring(werr)))
    else
      row("secure button", "error " .. tostring(bf))
    end
  end
  if b then
    if not combat then
      local before = b:GetAttribute("nockClicked") or 0
      pcall(b.Click, b)
      row("wrapped OnClick ran on b:Click()", (b:GetAttribute("nockClicked") or 0) > before)
    end
    row("clicks counted by the snippet (mouse on the pink square)", b:GetAttribute("nockClicked") or 0)
    row("macrotext set from the snippet", b:GetAttribute("type") == "macro")
  else
    row("wrapped OnClick", "button not built (run once out of combat first)")
  end
  return table.concat(L, "\n")
end

-- `/nock probe weave`: the weave helper's state and the four spec questions
-- (spec 2026-09-28 §6) answered from the helper's state, the swing samples
-- and the cast ring. Pure over `src`:
--   stage, legIn, legOut, learnedIn, learnedOut, moving, playerMovingPlain,
--   mhRangeEvents, raptorId, swings = { {t, swingType, duration} },
--   casts = { {t, ev, spellID} }
function Probe.WeaveReport(src)
  local L = {}
  local function row(s) L[#L + 1] = s end
  row(("stage: %s  moving: %s"):format(tostring(src.stage), tostring(src.moving)))
  row(("legIn %.2f (%s)  legOut %.2f (%s)  legOutBack %.2f (%s)  legOutKick %.2f (%s)"):format(src.legIn or 0, src.learnedIn and "learned" or "seed",
    src.legOut or 0, src.learnedOut and "learned" or "seed", src.legOutBack or 0, src.learnedOutBack and "learned" or "seed",
    src.legOutKick or 0, src.learnedOutKick and "learned" or "seed"))
  row(("leg: %s"):format(tostring(src.legMethod or "none")))
  row(("radial %.2f  face %d  pos %.2f  shootFrac %.2f (%s)"):format(src.radial or 0, src.face or 1, src.pos or 0,
    src.shootFrac or 0, src.learnedFrac and "learned" or "seed"))
  row(("IsPlayerMoving plain in combat: %s"):format(tostring(src.playerMovingPlain)))
  row(("MainHand PLAYER_SWING_RANGE_UPDATE events: %d"):format(src.mhRangeEvents or 0))
  row("")
  -- The helper's own ring: how the engine classed each event as it arrived
  -- (a Ranged event = shot or the client's reset), and the stage it left.
  row("helper events (how the engine classed them):")
  for _, h in ipairs(src.helper or {}) do
    if h.kind == "Ranged" then
      row(("  %.2f  Ranged  %s  stage %s"):format(h.t, h.shot and "shot" or "reset", tostring(h.stage)))
    else
      row(("  %.2f  %s  stage %s  legIn %.2f"):format(h.t, tostring(h.kind), tostring(h.stage), h.legIn or 0))
    end
  end
  row("")
  -- Every stage change with what the decision saw: zone, the swing's age,
  -- seconds until the white swing and Raptor are ready, movement.
  row("stage transitions (what the decision saw):")
  for _, x in ipairs(src.transitions or {}) do
    row(("  %.2f  %s -> %s  zone %s  age %.2f  melee %.2f  raptor %.2f  moving %s  radial %.2f  lateral %.2f  face %d"):format(
      x.t, tostring(x.from), tostring(x.to), tostring(x.zone), x.age or 0, x.melee or 0, x.raptor or 0, tostring(x.moving),
      x.radial or 0, x.lateral or 0, x.face or 1))
  end
  row("")
  row("swing events (MainHand = 0, OffHand = 1, Ranged = 2):")
  local swings = src.swings or {}
  local RANGED, MH = 2, 0
  for i = 1, #swings do
    local s = swings[i]
    row(("  %.2f  kind %s  dur %.2f"):format(s.t, tostring(s.swingType), s.duration or 0))
    if s.swingType == MH then
      local seen = false
      for j = i + 1, #swings do
        local n = swings[j]
        if n.t - s.t > 0.1 then break end
        if n.swingType == RANGED then
          row(("    Ranged event %.3f s after a MainHand hit: client reset"):format(n.t - s.t))
          seen = true
          break
        end
      end
      if not seen then row(("    no Ranged event within 0.1 s of the hit at %.2f"):format(s.t)) end
      for _, c in ipairs(src.casts or {}) do
        if c.spellID == src.raptorId and c.ev == "UNIT_SPELLCAST_SUCCEEDED" and c.t <= s.t and s.t - c.t <= 2 then
          row(("    Raptor Strike SUCCEEDED %.2f s before the hit at %.2f"):format(s.t - c.t, s.t))
        end
      end
    end
  end
  return table.concat(L, "\n")
end

-- `/nock probe aspect`: which signals can tell, IN COMBAT, that an aspect
-- dropped without a cast (a right-click on the buff, a /cancelaura)? For 60 s
-- (or until `/nock probe aspect stop`) it samples every candidate at 4 Hz and
-- logs only the changes, plus every cancel route the client runs (the global
-- cancels, /cancelaura, the default buff buttons' clicks) with its arguments
-- described plain or secret. Hooks stay installed; they log only while armed.
local ASPECT_SECONDS = 60
local aw -- the armed session, or nil

local function awLog(fmt, ...)
  if not aw then return end
  aw.L[#aw.L + 1] = ("%7.2f  " .. fmt):format(GetTime() - aw.t0, ...)
end

local function awCall(fn, ...)
  if type(fn) ~= "function" then return "n/a" end
  local okc, v = pcall(fn, ...)
  if not okc then return "ERR" end
  if type(v) == "table" then return "table" end
  return describe(v)
end

-- Every learned aspect: the base id, the learned rank's id (by name) and the
-- action slots holding it. Built when armed (out of combat ideally).
local function awAspects()
  local list = {}
  local S, API = Nock.Spells, Nock.API
  for base in pairs(S.ASPECTS) do
    local name = Nock.Flavor.Plain(API.SpellName(base))
    local learned = type(name) == "string" and select(6, API.SpellInfo(name)) or nil
    learned = Nock.Flavor.Plain(learned)
    list[#list + 1] = { base = base, name = name or ("#" .. base), id = type(learned) == "number" and learned or base, slots = {} }
  end
  table.sort(list, function(a, b) return a.base < b.base end)
  if _G.GetActionInfo then
    for slot = 1, 180 do
      local okc, kind, id = pcall(GetActionInfo, slot)
      if okc and kind == "spell" and type(Nock.Flavor.Plain(id)) == "number" then
        for _, a in ipairs(list) do
          if id == a.id or id == a.base then a.slots[#a.slots + 1] = slot end
        end
      end
    end
  end
  return list
end

-- One sample: key -> described value, every candidate signal.
local function awSample(list, out)
  local CS, CU = _G.C_Spell, _G.C_UnitAuras
  out.aurasSecret = describe(Nock.AuraCache and Nock.AuraCache.AurasSecret and Nock.AuraCache.AurasSecret())
  out.inCombat = describe(InCombatLockdown and InCombatLockdown())
  local pa = Nock.state.player.aspect
  out.stateAspect = pa and tostring(pa.name) or "nil"
  out.stateTrueshot = describe(Nock.state.player.trueshot)
  out.shapeshiftForm = awCall(_G.GetShapeshiftForm)
  for _, a in ipairs(list) do
    local k = a.name
    out[k .. " IsCurrentSpell"] = awCall(_G.IsCurrentSpell, a.id)
    out[k .. " C_Spell.IsCurrentSpell"] = awCall(CS and CS.IsCurrentSpell, a.id)
    out[k .. " GetPlayerAuraBySpellID"] = awCall(CU and CU.GetPlayerAuraBySpellID, a.id)
    out[k .. " GetAuraDataBySpellName"] = awCall(CU and CU.GetAuraDataBySpellName, "player", a.name, "HELPFUL")
    for _, slot in ipairs(a.slots) do
      out[k .. " IsCurrentAction(" .. slot .. ")"] = awCall(_G.IsCurrentAction, slot)
    end
  end
end

local function awArgs(...)
  local parts = {}
  for i = 1, select("#", ...) do parts[i] = describe((select(i, ...))) end
  return table.concat(parts, ", ")
end

local awHooked, awButtons = false, {}

-- The default buff buttons: classic BuffButtonN and the modern BuffFrame
-- pool. HookScript is a post-hook; it logs what the button can tell us.
local function awHookButtons()
  local function hook(b, label)
    if not b or awButtons[b] or not b.HookScript then return end
    awButtons[b] = true
    b:HookScript("OnClick", function(self, button)
      local icon = self.Icon or self.icon or (self.GetName and self:GetName() and _G[self:GetName() .. "Icon"])
      local info = self.buttonInfo
      awLog("CLICK %s %s  index=%s auraInstanceID=%s info.index=%s info.auraInstanceID=%s icon=%s",
        label, describe(button), describe(self.GetID and self:GetID()), describe(self.auraInstanceID),
        describe(type(info) == "table" and info.index), describe(type(info) == "table" and info.auraInstanceID),
        describe(icon and icon.GetTexture and icon:GetTexture()))
    end)
  end
  for i = 1, 40 do hook(_G["BuffButton" .. i], "BuffButton" .. i) end
  local bf = _G.BuffFrame
  if bf and type(bf.auraFrames) == "table" then
    for i, b in ipairs(bf.auraFrames) do hook(b, "auraFrames[" .. i .. "]") end
  end
  if bf and bf.AuraContainer and bf.AuraContainer.GetChildren then
    for i, b in ipairs({ bf.AuraContainer:GetChildren() }) do hook(b, "AuraContainer[" .. i .. "]") end
  end
end

local function awInstallHooks()
  if awHooked or not _G.hooksecurefunc then return end
  awHooked = true
  for _, fn in ipairs({ "CancelUnitBuff", "CancelSpellByName", "CancelPlayerBuff" }) do
    if _G[fn] then hooksecurefunc(fn, function(...) awLog("%s(%s)", fn, awArgs(...)) end) end
  end
  local CU = _G.C_UnitAuras
  if CU then
    for _, fn in ipairs({ "CancelAuraByAuraInstanceID", "CancelAuraBySpellID" }) do
      if CU[fn] then hooksecurefunc(CU, fn, function(...) awLog("C_UnitAuras.%s(%s)", fn, awArgs(...)) end) end
    end
  end
  local SC = _G.SecureCmdList
  if type(SC) == "table" and type(SC.CANCELAURA) == "function" then
    hooksecurefunc(SC, "CANCELAURA", function(msg) awLog("SecureCmdList.CANCELAURA(%s)", describe(msg)) end)
  end
  local f = CreateFrame("Frame")
  f:RegisterUnitEvent("UNIT_AURA", "player")
  f:SetScript("OnEvent", function(_, _, _, info)
    if not aw then return end
    if type(info) ~= "table" or describe(info) == "secret" then awLog("UNIT_AURA info=%s", describe(info)); return end
    -- In combat the lists are SECRET tables (bugsack 2026-10-09: `#t` threw
    -- and the line was never logged): name them, never measure or index them.
    local function open(t) return type(t) == "table" and describe(t) ~= "secret" end
    local function n(t) if open(t) then return describe(#t) end return describe(t) end
    local removed = info.removedAuraInstanceIDs
    awLog("UNIT_AURA full=%s added=%s updated=%s removed=%s removed[1]=%s",
      describe(info.isFullUpdate), n(info.addedAuras), n(info.updatedAuraInstanceIDs),
      n(removed), open(removed) and describe(removed[1]) or describe(removed))
  end)
  local c = CreateFrame("Frame")
  c:RegisterUnitEvent("UNIT_SPELLCAST_SUCCEEDED", "player")
  c:SetScript("OnEvent", function(_, _, _, _, spellID)
    if aw then awLog("CAST %s", describe(spellID)) end
  end)
end

function Probe.AspectReport(s)
  local L = { ("Nock aspect probe  %d s  aspects: %d"):format(math.floor(GetTime() - s.t0), #s.list) }
  -- Trueshot Aura: what the cancel match compares against.
  local TSA = Nock.Spells.TRUESHOT_AURA
  local ts = s.trueshot or {}
  L[#L + 1] = ("  Trueshot Aura  id %s  name %s  SpellIcon %s  cache rec at arm: spellId %s auraInstanceID %s icon %s"):format(
    tostring(TSA), describe(Nock.API.SpellName(TSA)), describe(Nock.API.SpellIcon(TSA)),
    describe(ts.spellId), describe(ts.auraInstanceID), describe(ts.icon))
  for _, a in ipairs(s.list) do
    local slots = {}
    for i, v in ipairs(a.slots) do slots[i] = tostring(v) end
    L[#L + 1] = ("  %s  base %d  learned %s  slots %s"):format(a.name, a.base, tostring(a.id),
      #slots > 0 and table.concat(slots, ",") or "-")
  end
  L[#L + 1] = "-- log (t, change or event):"
  for i = 1, #s.L do L[#L + 1] = s.L[i] end
  return table.concat(L, "\n")
end

function Probe:AspectWatch(rest)
  local function finish()
    if not aw then return end
    local s = aw
    aw = nil
    if s.ticker then s.ticker:Cancel() end
    local text = Probe.AspectReport(s)
    if Nock.UI and Nock.UI.ShowCopyBox then Nock.UI.ShowCopyBox(text) else Nock:Print(text) end
  end
  if rest == "stop" then finish(); return end
  local T = _G.C_Timer
  if not (T and T.NewTicker) then Nock:Print("No ticker on this client."); return end
  if aw then finish() end
  awInstallHooks()
  awHookButtons()
  aw = { t0 = GetTime(), L = {}, list = awAspects(), last = {}, cur = {} }
  -- The Trueshot aura as the cache sees it now (arm out of combat).
  local AC, TSA = Nock.AuraCache, Nock.Spells.TRUESHOT_AURA
  local rec = AC and AC.BySpell and AC.BySpell("player", TSA)
  if not rec and AC and AC.ByName then
    local n = Nock.Flavor.Plain(Nock.API.SpellName(TSA))
    if type(n) == "string" then rec = AC.ByName("player", n) end
  end
  aw.trueshot = rec and { spellId = rec.spellId, auraInstanceID = rec.auraInstanceID, icon = rec.icon } or nil
  local s = aw
  local ticks = 0
  s.ticker = T.NewTicker(0.25, function()
    if aw ~= s then return end
    ticks = ticks + 1
    awSample(s.list, s.cur)
    for k, v in pairs(s.cur) do
      if s.last[k] ~= v then awLog("%s = %s", k, v); s.last[k] = v end
    end
    if ticks % 8 == 0 then awHookButtons() end -- buttons made mid-fight
    if ticks >= ASPECT_SECONDS * 4 then finish() end
  end)
  Nock:Print(("Aspect probe armed for %d s: pull, cancel your aspect by right-click (and once by macro), then /nock probe aspect stop."):format(ASPECT_SECONDS))
end

function Probe:Show(which, rest)
  local text
  if which == "aspect" then self:AspectWatch(rest); return end
  -- `/nock probe windup`: the Auto Shot wind-up as the client now serves it,
  -- plus Blizzard's own swing-timer frame. The first run installs read-only
  -- hooks on that frame; shoot a few cycles and run it again for the log.
  if which == "windup" and rest == "script" then
    if Nock.UI and Nock.UI.ShowCopyBox then Nock.UI.ShowCopyBox(Probe.WindupScript()) else Nock:Print(Probe.WindupScript()) end
    return
  end
  if which == "windup" and rest == "reset" then
    local ST = Nock:GetModule("SwingTimer", true)
    if ST and ST.ResetWindupReads then ST:ResetWindupReads() end
    Nock:Print("Auto Shot wind-up reads cleared (this session and saved, every weapon): the mark is on the seed share until the next pull.")
    return
  end
  if which == "windup" then
    local fresh = not self._bzHooked
    local hooked = self:BlizzHook()
    local text = Probe.WindupReport(self:WindupData()) .. "\n\n" .. Probe.BlizzSwingReport(self:BlizzSwingData())
    if Nock.UI and Nock.UI.ShowCopyBox then Nock.UI.ShowCopyBox(text) else Nock:Print(text) end
    if fresh and hooked then Nock:Print("Blizzard swing-timer hooks installed: shoot a few cycles (its timer shown), then /nock probe windup again.") end
    return
  end
  if which == "range" then self:RangeRecord(rest); return end
  if which == "keys" then self:KeysRecord(rest); return end
  if which == "camera" then
    local CF = Nock:GetModule("CameraFlip", true)
    if CF then CF:Command(rest) else Nock:Print("The camera flip is only available on WoW Forever.") end
    return
  end
  if which == "fonts" then self:FontPreview(rest); return end
  if which == "weave" then
    local WH, ST = Nock:GetModule("WeaveHelper", true), Nock:GetModule("SwingTimer", true)
    local st = WH and WH.st or {}
    local plainMoving = _G.IsPlayerMoving and Nock.Flavor.Plain(_G.IsPlayerMoving())
    local text = Probe.WeaveReport({
      stage = st.stage, legIn = st.legIn, legOut = st.legOut, learnedIn = st.learnedIn, learnedOut = st.learnedOut,
      legOutBack = st.legOutBack, learnedOutBack = st.learnedOutBack,
      legOutKick = st.legOutKick, learnedOutKick = st.learnedOutKick, legMethod = st.leg and st.leg.method,
      moving = st.moving, playerMovingPlain = type(plainMoving) == "boolean",
      radial = st.radial, face = st.face, pos = st.pos, shootFrac = st.shootFrac, learnedFrac = st.learnedFrac,
      mhRangeEvents = WH and WH.mhRangeEvents or 0,
      raptorId = Nock.Spells and Nock.Spells.RAPTOR_STRIKE,
      helper = (WH and WH.Samples) and WH:Samples() or {},
      transitions = (WH and WH.Transitions) and WH:Transitions() or {},
      swings = (ST and ST.Samples) and ST:Samples() or {}, casts = self.Casts and self:Casts() or {},
    })
    if Nock.UI and Nock.UI.ShowCopyBox then Nock.UI.ShowCopyBox(text) else Nock:Print(text) end
    return
  end
  -- `/nock probe idshape set|list`: re-filter the live buff row with the
  -- other ID-table shape (Forever/AuraRow.lua ID_SHAPE, unverified). Put a
  -- buff that is up on the hide list, then flip until it disappears.
  -- `/nock probe ring`: the aspect ring's secure inputs vs the live screen
  -- (the drawn ring landed away from the cursor, 2026-09-26).
  if which == "ring" then
    local b, h, layer = _G.NockAspectRingButton, _G.NockAspectRingScreen, _G.NockAspectRingLayer
    local L = {}
    local function row(k, v) L[#L + 1] = ("%s: %s"):format(k, tostring(v)) end
    row("stored sw, sh", b and (tostring(b:GetAttribute("sw")) .. ", " .. tostring(b:GetAttribute("sh"))) or "no button")
    row("live UIParent w, h", ("%.1f, %.1f"):format(UIParent:GetWidth(), UIParent:GetHeight()))
    row("stored scale, dead", b and (tostring(b:GetAttribute("scale")) .. ", " .. tostring(b:GetAttribute("dead"))) or "-")
    if h then
      local l, bo, w, hh = h:GetRect()
      row("header rect (l, b, w, h)", ("%s, %s, %s, %s"):format(tostring(l), tostring(bo), tostring(w), tostring(hh)))
      row("header scale / effective", ("%s / %s"):format(tostring(h:GetScale()), tostring(h:GetEffectiveScale())))
    end
    row("UIParent effective scale", UIParent:GetEffectiveScale())
    local cx, cy = GetCursorPosition()
    local s = UIParent:GetEffectiveScale()
    row("cursor in UIParent units", ("%.1f, %.1f"):format(cx / s, cy / s))
    if layer then
      local n = layer:GetNumPoints()
      for i = 1, n do
        local p, rel, rp, x, y = layer:GetPoint(i)
        row("layer point " .. i, ("%s %s %s %.1f %.1f"):format(tostring(p), rel and rel:GetName() or "?", tostring(rp), x or 0, y or 0))
      end
      row("layer scale / effective", ("%s / %s"):format(tostring(layer:GetScale()), tostring(layer:GetEffectiveScale())))
    end
    local text = table.concat(L, "\n")
    if Nock.UI and Nock.UI.ShowCopyBox then Nock.UI.ShowCopyBox(text) else Nock:Print(text) end
    return
  end
  -- `/nock probe secure`: do secure snippets run on this client now (dead on
  -- 2026-09-24, loadstring_untainted = nil)? Each step is reported: the
  -- restricted loader, an Execute that writes an attribute, a snippet that
  -- reads the cursor (the in-combat aspect ring needs it) and a wrapped
  -- OnClick. Run it out of combat AND in combat.
  if which == "secure" then
    local text = Probe.SecureReport()
    if Nock.UI and Nock.UI.ShowCopyBox then Nock.UI.ShowCopyBox(text) else Nock:Print(text) end
    return
  end
  -- `/nock probe usable [id]`: is a spell's usability plain or secret right
  -- now (run it in combat too)? Default Mongoose Bite; also what its grid
  -- tile holds and which secret-safe setters the client has.
  if which == "usable" then
    local id = tonumber(rest) or 1495
    local isSecret = _G.issecretvalue
    local okc, u, m = pcall(Nock.API.SpellUsable, id)
    local function show(v)
      if isSecret and isSecret(v) then return "SECRET" end
      return tostring(v)
    end
    local L = {
      ("spell %d (%s)  in combat: %s"):format(id, tostring(Nock.Flavor.Plain(Nock.API.SpellName(id))),
        tostring(InCombatLockdown and InCombatLockdown() or false)),
      okc and ("usable: %s  noMana: %s"):format(show(u), show(m)) or ("error: " .. tostring(u)),
      ("reactive: %s"):format(tostring(Nock.API.IsReactiveSpell(id))),
    }
    for key, s in pairs(Nock.state and Nock.state.cooldowns or {}) do
      if s.spellId and Nock.API.IsReactiveSpell(s.spellId) then
        L[#L + 1] = ("tile %s: spell %s  usable %s  reactive %s"):format(key, tostring(s.spellId), tostring(s.usable), tostring(s.reactive))
      end
    end
    local tex = UIParent and UIParent.CreateTexture and UIParent:CreateTexture()
    L[#L + 1] = ("SetVertexColorFromBoolean: %s  SetAlphaFromBoolean: %s"):format(
      tostring(tex and tex.SetVertexColorFromBoolean ~= nil), tostring(tex and tex.SetAlphaFromBoolean ~= nil))
    if tex then tex:Hide() end
    local text = table.concat(L, "\n")
    if Nock.UI and Nock.UI.ShowCopyBox then Nock.UI.ShowCopyBox(text) else Nock:Print(text) end
    return
  end
  -- `/nock probe talents`: every talent C_SpecializationInfo.GetTalentInfo
  -- answers for, under each spec index (0 = none given), with its spell id
  -- and rank. How the Forever tree is served is unprobed (Lone Wolf, 2026-09-26).
  if which == "talents" then
    local TC = _G.Constants and _G.Constants.TraitConsts
    local text = Probe.TraitReport({
      CT = _G.C_ClassTalents, T = _G.C_Traits, SI = _G.C_SpecializationInfo,
      name = function(id) return Nock.Flavor.Plain(Nock.API.SpellName(id)) end,
      viewID = TC and TC.VIEW_TRAIT_CONFIG_ID or -3,
    }) .. "\n\n" .. Probe.TalentReport(_G.C_SpecializationInfo and _G.C_SpecializationInfo.GetTalentInfo)
    if Nock.UI and Nock.UI.ShowCopyBox then Nock.UI.ShowCopyBox(text) else Nock:Print(text) end
    return
  end
  -- `/nock probe trackmark [Name|off]`: the track-mark fonts on a PLAIN name
  -- (default Dragonkin), every kind's string stacked down the screen centre
  -- with its clip window outlined -- proves the pictures render and the D
  -- shift clips without any secret involved. `off` hides it.
  if which == "trackmark" then
    local S = Nock.Spells
    local f = self._trackMarkTest
    if rest == "off" then
      if f then f:Hide() end
      return
    end
    -- The client capitalises its names and the markers are the capitals.
    local name = (rest ~= "" and rest) or "Dragonkin"
    name = name:sub(1, 1):upper() .. name:sub(2):lower()
    local size = 44
    local em = S.TRACK_MARK_FONT * size
    local rowH = em
    if not f then
      f = CreateFrame("Frame", "NockProbeTrackMark", UIParent)
      f:SetSize(S.TRACK_MARK_WIDTH * em + 160, 8 * (rowH + 6))
      f:SetPoint("CENTER", UIParent, "CENTER", 0, 0)
      f:SetFrameStrata("DIALOG")
      f.rows = {}
      local i = 0
      for trackId, kind in pairs(S.TRACK_MARK) do
        local win = CreateFrame("Frame", nil, f, "BackdropTemplate")
        win:SetClipsChildren(true)
        win:SetSize(S.TRACK_MARK_WIDTH * em, rowH)
        win:SetPoint("TOPLEFT", f, "TOPLEFT", 160, -i * (rowH + 6))
        Nock.UI.ApplyBackdrop(win)
        win:SetBackdropColor(0, 0, 0, 0.5)
        win:SetBackdropBorderColor(0.4, 0.4, 0.4, 1)
        local tag = f:CreateFontString(nil, "OVERLAY")
        tag:SetFont(Nock.UI.GetFont(), 12, "OUTLINE")
        tag:SetPoint("RIGHT", win, "LEFT", -8, 0)
        tag:SetText(kind)
        -- Two layers, the row's geometry. SafeSetFont: a face renders BLANK
        -- on first use until its size is bounced (ruling 2026-09-23).
        local x = S.TRACK_MARK_SHIFTED[trackId] and -S.TRACK_MARK_SHIFT * em or 0
        local function layer(drawLayer, file, r, g, b)
          local fs = win:CreateFontString(nil, drawLayer)
          fs:SetJustifyH("LEFT"); fs:SetJustifyV("MIDDLE"); fs:SetWordWrap(false)
          fs:SetTextColor(r, g, b, 1)
          fs:SetSize((S.TRACK_MARK_SHIFT + S.TRACK_MARK_WIDTH + 1) * em, rowH)
          fs:SetPoint("LEFT", win, "LEFT", x, 0)
          local path = "Interface\\AddOns\\Nock\\Media\\" .. file
          Nock.UI.SafeSetFont(fs, path, em, "")
          fs.loaded = fs:GetFont() == path
          return fs
        end
        local back = layer("ARTWORK", "NockTrackMark-" .. kind .. "-back.ttf", 0.08, 0.08, 0.08)
        local fs = layer("OVERLAY", "NockTrackMark-" .. kind .. ".ttf", 1, 0.65, 0.1)
        f.rows[#f.rows + 1] = { fs = fs, back = back, tag = tag, kind = kind }
        i = i + 1
      end
      self._trackMarkTest = f
    end
    local loaded = {}
    for _, r in ipairs(f.rows) do
      r.fs:SetText(name)
      r.back:SetText(name)
      loaded[#loaded + 1] = r.kind .. "=" .. tostring(r.fs.loaded and r.back.loaded)
    end
    f:Show()
    Nock:Print(("Track mark test: '%s' in every kind (font loaded: %s). `/nock probe trackmark off` hides it."):format(name, table.concat(loaded, " ")))
    return
  end
  if which == "tracking" then
    local TM = Nock:GetModule("Tracking", true)
    -- `/nock probe tracking any`: toggle the warning free of the talent
    -- (rank 1 published) for testing; back to the tree on /reload or again.
    if rest == "any" and TM then
      TM.ignoreTalent = not TM.ignoreTalent or nil
      TM._rankAt = nil
      Nock:Print(("Tracking warning: %s"):format(TM.ignoreTalent and "ignoring the talent (testing)" or "talent required again"))
      return
    end
    local R = TM and TM.Reads
    local S, Tr = Nock.Spells, Nock.Traits
    local nameOf = function(id) return Nock.Flavor.Plain(Nock.API.SpellName(id)) end
    -- Every target read raw: SECRET, ERR:<msg>, or the value (a creature type
    -- that is secret in an instance reads nil through Flavor.Plain).
    local isSecret = _G.issecretvalue
    local function raw(fn, ...)
      if type(fn) ~= "function" then return "missing" end
      local ok, v = pcall(fn, ...)
      if not ok then return "ERR:" .. tostring(v) end
      if isSecret and v ~= nil and isSecret(v) then return "SECRET" end
      return v
    end
    local rawReads = {
      { "InCombat", raw(_G.InCombatLockdown) }, { "IsInInstance", raw(_G.IsInInstance) },
      { "UnitExists", raw(_G.UnitExists, "target") }, { "UnitName", raw(_G.UnitName, "target") },
      { "UnitGUID", raw(_G.UnitGUID, "target") },
      { "UnitCreatureType", raw(_G.UnitCreatureType, "target") },
      { "UnitCreatureType.id", raw(function() return select(2, UnitCreatureType("target")) end) },
      { "UnitCreatureFamily", raw(_G.UnitCreatureFamily, "target") },
      { "UnitClassification", raw(_G.UnitClassification, "target") },
      { "UnitCanAttack", raw(_G.UnitCanAttack, "player", "target") },
      { "UnitIsDead", raw(_G.UnitIsDead, "target") },
      { "UnitIsPlayer", raw(_G.UnitIsPlayer, "target") },
      { "UnitCreatureType(mouseover)", raw(_G.UnitCreatureType, "mouseover") },
      { "UnitCreatureType(pet)", raw(_G.UnitCreatureType, "pet") },
    }
    -- The tooltip's own lines: the creature type sits on one of them.
    local TI = _G.C_TooltipInfo
    if TI and TI.GetUnit then
      local okt, tip = pcall(TI.GetUnit, "target")
      if okt and type(tip) == "table" and type(tip.lines) == "table" then
        for i, line in ipairs(tip.lines) do
          if i > 6 then break end
          rawReads[#rawReads + 1] = { "tip" .. i, raw(function() return line.leftText end) }
        end
      else
        rawReads[#rawReads + 1] = { "tooltip", okt and tostring(tip) or ("ERR:" .. tostring(tip)) }
      end
    else
      rawReads[#rawReads + 1] = { "tooltip", "C_TooltipInfo.GetUnit missing" }
    end
    -- The auto-switch: the toggle, whether one is armed, the last one sent.
    if TM then
      local p = Nock.db and Nock.db.profile or {}
      rawReads[#rawReads + 1] = { "auto", ("%s  armed %s  last spell %s row %s ok %s %s"):format(
        p.trackingAutoSwitch == true and "ON" or "off", tostring(TM._autoArmed == true),
        tostring(TM._autoLastId), tostring(TM._autoLastIndex), tostring(TM._autoLastOk),
        TM._autoLastAt and ("%.1fs ago"):format(GetTime() - TM._autoLastAt) or "") }
      rawReads[#rawReads + 1] = { "SetTracking", tostring(_G.C_Minimap and _G.C_Minimap.SetTracking ~= nil) }
    end
    -- The in-instance flare's plain half (Forever/Warnings.lua TrackMark).
    local WM = Nock:GetModule("Warnings", true)
    if WM and WM.TrackMark then
      local okm, m = pcall(WM.TrackMark, WM)
      if okm and type(m) == "table" then
        rawReads[#rawReads + 1] = { "mark.text", (m.text ~= nil and isSecret and isSecret(m.text)) and "SECRET" or m.text }
        local ids = {}
        for id in pairs(m.show) do ids[#ids + 1] = tostring(id) end
        table.sort(ids)
        rawReads[#rawReads + 1] = { "mark.show", #ids > 0 and table.concat(ids, ",") or "none" }
      else
        rawReads[#rawReads + 1] = { "mark", "ERR:" .. tostring(m) }
      end
      local WV = Nock:GetModule("WarningsView", true)
      local tm = WV and WV.trackMark
      if tm then
        local shown = {}
        for id, s in pairs(tm.strings) do if s.fs:IsShown() then shown[#shown + 1] = tostring(id) end end
        table.sort(shown)
        rawReads[#rawReads + 1] = { "mark.strings", ("%d built, shown %s, font %s, window %.0fx%.0f"):format(
          (function() local c = 0; for _ in pairs(tm.strings) do c = c + 1 end; return c end)(),
          #shown > 0 and table.concat(shown, ",") or "none",
          tostring(tm.strings[19883] and (tm.strings[19883].fs:GetFont())), tm.window:GetWidth(), tm.window:GetHeight()) }
      end
    end
    -- Can a curve turn the secret creature type id into a displayable alpha
    -- (the pet HP square's trick)? No (2026-09-30, in a dungeon): a curve's
    -- Evaluate takes a secret only during untainted execution, and the only
    -- APIs that evaluate a curve for an addon are UnitHealthPercent and
    -- UnitPowerPercent. Kept so a client change shows up here first.
    rawReads[#rawReads + 1] = { "curveEval", raw(function()
      local c = C_CurveUtil.CreateCurve()
      c:SetType(Enum.LuaCurveType.Step)
      c:AddPoint(0, 0); c:AddPoint(7, 1); c:AddPoint(8, 0)
      local _, id = UnitCreatureType("target")
      return c:Evaluate(id)
    end) }
    local text = Probe.TrackingReport({
      list = R and R.trackingList(), creatureType = R and R.creatureType(), typeNames = R and R.creatureTypeNames(),
      raw = rawReads,
      rank = Tr and Tr.LiveRank(S.IMPROVED_TRACKING, S.IMPROVED_TRACKING_NAME), improvedId = S.IMPROVED_TRACKING,
      talents = Tr and Tr.Find("Track", _G.C_ClassTalents, _G.C_Traits, nameOf) or {},
      state = Nock.state and Nock.state.tracking,
    })
    if Nock.UI and Nock.UI.ShowCopyBox then Nock.UI.ShowCopyBox(text) else Nock:Print(text) end
    return
  end
  -- `/nock probe lonewolf`: is Lone Wolf seen as talented, and by which path
  -- (spellbook / talent / aura)? Out of combat.
  if which == "lonewolf" then
    local PM = Nock:GetModule("ForeverPet", true)
    if not (PM and PM.LoneWolf) then return end
    PM._loneWolfAt = nil
    local on = PM:LoneWolf(false)
    Nock:Print(("Lone Wolf: %s%s"):format(on and "talented" or "not seen",
      on and (" (via " .. tostring(PM._loneWolfHow) .. ")") or ""))
    return
  end
  if which == "idshape" then
    local AR = Nock.ForeverAuraRow
    if not AR then return end
    AR.lastApply = nil
    if rest == "set" or rest == "list" then
      AR.ID_SHAPE = rest
      Nock:SendMessage("NOCK_VISUALS_CHANGED")
    end
    local p = Nock.db and Nock.db.profile or {}
    local function ids(t)
      local out = {}
      for i = 1, #(t or {}) do out[#out + 1] = tostring(t[i]) end
      return #out > 0 and table.concat(out, ", ") or "(empty)"
    end
    local lines = {
      ("ID shape: %s"):format(AR.ID_SHAPE),
      ("hidden: %s"):format(ids(p.foreverBuffHide)),
      ("pinned: %s"):format(ids(p.reactBuffCustom)),
      ("in combat: %s"):format(tostring(InCombatLockdown and InCombatLockdown() or false)),
      ("apply: %s"):format(AR.lastApply or "not run (no row, in combat, or no shape given)"),
    }
    local text = table.concat(lines, "\n")
    if Nock.UI and Nock.UI.ShowCopyBox then Nock.UI.ShowCopyBox(text) else Nock:Print(text) end
    return
  end
  -- `/nock probe cdcatalog`: every spellbook and talent spell with the
  -- client's cooldown signals, for the discovered cooldown catalog. Out of combat.
  if which == "cdcatalog" then
    text = Probe.CdCatalogReport(Nock.CooldownDiscovery.ClientApi())
    if Nock.UI and Nock.UI.ShowCopyBox then Nock.UI.ShowCopyBox(text) else Nock:Print(text) end
    return
  end
  if which == "spells" then text = self:SpellbookReport()
  elseif which == "frames" then text = self:FramesReport()
  elseif which == "container" then
    text = self:ContainerSpike()
  elseif which == "sting" then
    text = self:StingSpike(rest)
  elseif which == "frenzy" then
    text = self:FrenzySpike(rest)
  elseif which == "aura" then
    local name, id = (rest or ""):match("^(.-)%s*(%d*)$")
    if name == "" then name = "Quick Shots" end
    self:WatchAura(name, tonumber(id) or 6150)
    return
  else text = self:Report() end
  if Nock.UI and Nock.UI.ShowCopyBox then Nock.UI.ShowCopyBox(text) else Nock:Print(text) end
end
