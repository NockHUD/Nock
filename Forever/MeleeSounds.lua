-- Forever/MeleeSounds.lua
-- Forever weave sounds: a clip when your own melee swing lands, and one when Windfury procs.
--
-- No combat log on Forever, so a hit is paired: a melee PLAYER_SWING opens a
-- short window, and the first UNIT_COMBAT on the target inside it decides it.
-- A physical WOUND plays the clip; any other report (MISS, DODGE, PARRY, ...)
-- closes the window silently. "On every swing" mode plays on the swing itself.
-- Windfury: SPELL_UPDATE_COOLDOWN carries the totem proc's own spell id, plain,
-- in the frame of the hit (a friend's capture: 6 of 6 procs, no false ones).
-- Same switches as the TBC twin Modules/WeaveSounds.lua for Windfury, under the
-- range cues' master switch, on the dead-zone channel.

local Nock = LibStub("AceAddon-3.0"):GetAddon("Nock")
local MS = {}
Nock.MeleeSounds = MS

-- Seconds a swing waits for its report on the target. In-game 2026-12-26: a
-- white hit's report trails the swing by 0.41-0.46 s (Raptor Strike's comes
-- in the same frame). 0.5 s: the slowest of six measured hits was 0.461 s,
-- and the lag follows ping.
MS.WINDOW   = 0.5
MS.SAME_FRAME = 0.02   -- a report this close to the swing is the swing's own frame
MS.WF_GAP   = 0.3    -- one proc never plays twice
MS.RING_MAX = 50
MS.WF_IDS   = { [8516] = true, [10608] = true, [10610] = true }   -- Windfury Totem effect, ranks 1-3
local SCHOOL_PHYSICAL = 1

local function on(p)
  return p and p.soundCuesEnabled ~= false and p.weaveMeleeHitEnabled == true
end

local function record(st, entry)
  local r = st.ring
  r[#r + 1] = entry
  if #r > MS.RING_MAX then table.remove(r, 1) end
end

-- Pure: a swing. Opens (or restarts) the window on a melee swing; in swing
-- mode the swing itself is the answer.
function MS.OnSwing(st, now, isMelee, p, kind)
  if not isMelee then return nil end
  if st.cur then st.cur = nil end   -- the previous swing got no report: it stays in the ring as none
  if not on(p) then return nil end
  st.seq = (st.seq or 0) + 1
  local entry = { t = now, kind = kind, seq = st.seq }
  record(st, entry)
  if p.weaveMeleeHitWhen == "swing" then return "play" end
  st.cur, st.openAt = entry, now
  return nil
end

-- Pure: is this UNIT_COMBAT token your target? White hits arrive under
-- "softinteract" (or a nameplate), not "target" (in-game 2026-12-26).
-- `isUnit` is UnitIsUnit. Where identity is secret (instances), any token
-- that isn't you, your pet or a group member counts.
function MS.TargetToken(unit, isUnit)
  local sec = _G.issecretvalue
  if unit == nil or (sec and sec(unit)) then return false end
  if unit == "target" then return true end
  if unit == "player" or unit == "pet" then return false end
  local same = isUnit and isUnit(unit, "target")
  if same ~= nil and not (sec and sec(same)) then return same == true end
  if unit:find("^party") or unit:find("^raid") then return false end
  local me = isUnit and isUnit(unit, "player")
  if me ~= nil and not (sec and sec(me)) and me == true then return false end
  return true
end

-- Pure: a report on a unit. Only the target's (`onTarget`, or the "target"
-- token itself when not given), only inside an open window.
function MS.OnReport(st, now, unit, event, school, p, flag, onTarget)
  local sec = _G.issecretvalue
  if sec and (sec(unit) or sec(event) or sec(school) or sec(flag)) then return nil end
  -- The dump's report log (every target report, window open or not).
  if onTarget == nil then onTarget = unit == "target" end
  local reps = st.reports
  if reps then
    st.seq = (st.seq or 0) + 1
    reps[#reps + 1] = { t = now, unit = unit, event = event, school = school, flag = flag, open = st.openAt ~= nil,
                        onTarget = onTarget, seq = st.seq }
    if #reps > MS.RING_MAX then table.remove(reps, 1) end
  end
  if not st.openAt then return nil end
  local gap = now - st.openAt
  if gap > MS.WINDOW then st.openAt, st.cur = nil, nil return nil end
  -- In-game 2026-12-26: your white hits arrive under a soft token
  -- ("softinteract", which UnitIsUnit does not equate with the target) about
  -- 0.46 s late; Raptor Strike lands on the target token in the swing's own
  -- frame; the pet's hits land on the target token at their own time. So a
  -- soft token counts across the window, the target only in the same frame,
  -- unless no soft report was ever seen (soft targeting off: late target
  -- reports are all there is).
  -- Only softinteract: the pet's hits also arrive under softenemy (dump 4),
  -- so any other soft token counts in the swing's own frame only.
  local soft = unit == "softinteract"
  local sameFrame = gap <= MS.SAME_FRAME
  if soft then
    st.softSeen = true
  elseif unit:find("^soft") then
    if not (onTarget and sameFrame) then return nil end
  elseif not (onTarget and (sameFrame or not st.softSeen)) then
    return nil
  end
  if event == "WOUND" and school ~= SCHOOL_PHYSICAL then return nil end
  local entry = st.cur
  st.openAt, st.cur = nil, nil
  if entry then entry.report, entry.gap = event, now - entry.t end
  if event == "WOUND" and on(p) and p.weaveMeleeHitWhen ~= "swing" then return "play" end
  return nil
end

-- Pure: does this cooldown update mean a Windfury proc? Stamps the throttle.
function MS.IsWf(id, now, st, p)
  if id == nil then return false end
  local sec = _G.issecretvalue
  if sec and sec(id) then return false end
  if not (p and p.soundCuesEnabled ~= false and p.weaveWfProcEnabled == true) then return false end
  if not MS.WF_IDS[id] then return false end
  if now - (st.wfAt or -1e9) < MS.WF_GAP then return false end
  st.wfAt = now
  return true
end

if not Nock.NewModule then return end

local Module = Nock:NewModule("MeleeSounds", "AceEvent-3.0")

local function profile() return Nock.db and Nock.db.profile or nil end

local function play(p, key)
  local name = p and p[key]
  if not name or name == "" or name == "None" then return end
  local LSM = LibStub("LibSharedMedia-3.0", true)
  if not LSM then return end
  local path = LSM:Fetch("sound", name)
  if path and _G.PlaySoundFile then PlaySoundFile(path, p.deadZoneSoundChannel or "Master") end
end

local function isMelee(kind)
  local E = _G.Enum and _G.Enum.PlayerSwingType
  if not E then return false end
  return kind ~= nil and kind ~= E.Ranged
end

function Module:OnInitialize()
  self.st = { ring = {}, reports = {}, wfAt = -1e9 }
end

function Module:PLAYER_SWING(_, _, kind)
  if MS.OnSwing(self.st, GetTime(), isMelee(kind), profile(), kind) then play(profile(), "weaveMeleeHitSound") end
end

local function isUnit(a, b)
  if not _G.UnitIsUnit then return nil end
  local ok, v = pcall(UnitIsUnit, a, b)
  if ok then return v end
end

function Module:OnTargetCombat(unit, event, flag, _, school)
  local onTarget = MS.TargetToken(unit, isUnit)
  if MS.OnReport(self.st, GetTime(), unit, event, school, profile(), flag, onTarget) then play(profile(), "weaveMeleeHitSound") end
end

function Module:SPELL_UPDATE_COOLDOWN(_, id)
  if MS.IsWf(id, GetTime(), self.st, profile()) then play(profile(), "weaveWfProcSound") end
end

function Module:OnEnable()
  pcall(self.RegisterEvent, self, "PLAYER_SWING")
  pcall(self.RegisterEvent, self, "SPELL_UPDATE_COOLDOWN")
  if _G.CreateFrame and not self._frame then
    local f = CreateFrame("Frame")
    -- Every unit: the target's hits arrive under several tokens (see
    -- MS.TargetToken); the dump logs them all.
    f:RegisterEvent("UNIT_COMBAT")
    f:SetScript("OnEvent", function(_, _, ...) Module:OnTargetCombat(...) end)
    self._frame = f
  end
end

-- /nock meleesound: the last swings, their report and the swing -> report gap.
function Module:Command()
  local p = profile() or {}
  local out = { "Nock melee sound dump",
    ("hit sound: %s (%s, when=%s)  wf sound: %s (%s)  master=%s"):format(
      tostring(p.weaveMeleeHitEnabled), tostring(p.weaveMeleeHitSound), tostring(p.weaveMeleeHitWhen),
      tostring(p.weaveWfProcEnabled), tostring(p.weaveWfProcSound), tostring(p.soundCuesEnabled)),
    ("window=%.2f s  swings=%d"):format(MS.WINDOW, #self.st.ring) }
  -- Swings and target reports interleaved in arrival order (seq), so the
  -- order inside one frame shows.
  local rows = {}
  for i, e in ipairs(self.st.ring) do
    rows[#rows + 1] = { t = e.t, n = e.seq or i, line = ("%.3f  SWING kind=%s  -> %s  %s"):format(e.t, tostring(e.kind), e.report or "none", e.gap and ("%.3f s"):format(e.gap) or "-") }
  end
  for i, r in ipairs(self.st.reports) do
    rows[#rows + 1] = { t = r.t, n = r.seq or i, line = ("%.3f    report %s %s school=%s flag=%s window=%s target=%s"):format(r.t, tostring(r.unit), tostring(r.event), tostring(r.school), tostring(r.flag), r.open and "open" or "closed", tostring(r.onTarget)) }
  end
  table.sort(rows, function(a, b) return a.n < b.n end)
  for _, r in ipairs(rows) do out[#out + 1] = r.line end
  local text = table.concat(out, "\n")
  if Nock.UI and Nock.UI.ShowCopyBox then Nock.UI.ShowCopyBox(text) else Nock:Print(text) end
end
