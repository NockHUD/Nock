-- Modules/WhatsNew.lua
-- The "What's new" popup's logic: after an update, once, the versions you missed for your client (Core/WhatsNew.lua's notes); seen once closed.

local Nock = LibStub("AceAddon-3.0"):GetAddon("Nock")
local WN = Nock:NewModule("WhatsNew", "AceEvent-3.0", "AceTimer-3.0")

-- Seconds after the loading screen before it opens.
WN.DELAY = 4
-- /nock news shows this many of the newest versions.
WN.COMMAND_VERSIONS = 3

local function parts(v)
  local out = {}
  if type(v) ~= "string" then return out end
  for n in v:gmatch("%d+") do out[#out + 1] = tonumber(n) end
  return out
end

-- Pure. -1, 0 or 1; numeric per part, a missing part counts as 0 ("2.2" == "2.2.0").
function Nock.WhatsNewCompare(a, b)
  local pa, pb = parts(a), parts(b)
  for i = 1, math.max(#pa, #pb) do
    local x, y = pa[i] or 0, pb[i] or 0
    if x ~= y then return x < y and -1 or 1 end
  end
  return 0
end
local Compare = Nock.WhatsNewCompare

-- Pure. The versions to show, newest first: newer than `lastSeen` and not
-- newer than `running` (no `lastSeen`: the running version only), each with
-- only this client's entries ("both" counts for either); a version left
-- with none is dropped.
function Nock.WhatsNewPick(data, client, lastSeen, running)
  local out = {}
  local versions = type(data) == "table" and data.versions
  if type(versions) ~= "table" then return out end
  for _, v in ipairs(versions) do
    local want
    if lastSeen == nil then
      want = Compare(v.version, running) == 0
    else
      want = Compare(v.version, lastSeen) > 0 and Compare(v.version, running) <= 0
    end
    if want then
      local entries = {}
      for _, e in ipairs(v.entries or {}) do
        if e.client == client or e.client == "both" then entries[#entries + 1] = e end
      end
      if #entries > 0 then out[#out + 1] = { version = v.version, entries = entries } end
    end
  end
  return out
end

-- The live reads, replaceable for the tests.
WN.Reads = {
  running = function()
    local get = _G.C_AddOns and C_AddOns.GetAddOnMetadata
    local v = get and get("Nock", "Version")
    return type(v) == "string" and v ~= "" and v or nil
  end,
  inCombat = function() return _G.InCombatLockdown and InCombatLockdown() or false end,
  data = function() return Nock.WhatsNew end,
}

local function client() return (Nock.Flavor and Nock.Flavor.forever) and "forever" or "tbc" end

-- Account-wide: { seenVersion, enabled }. false until the first check.
local function record()
  local g = Nock.db and Nock.db.global
  if not g then return nil end
  if type(g.whatsNew) ~= "table" then return nil, g end
  return g.whatsNew, g
end

function WN:OnEnable()
  self:RegisterEvent("PLAYER_ENTERING_WORLD")
end

-- Once a session, a moment after the loading screen.
function WN:PLAYER_ENTERING_WORLD()
  if self._scheduled then return end
  self._scheduled = true
  self:ScheduleTimer("Check", WN.DELAY)
end

-- The central tick's Refresh(state): the window's one per-frame job is
-- following a scroll-bar drag (no OnUpdate scripts, project rule).
function WN:Refresh()
  local V = Nock.UI and Nock.UI.WhatsNew
  local sc = V and V.scroll
  if sc and sc.dragging then sc:FollowDrag() end
end

function WN:PLAYER_REGEN_ENABLED()
  self:UnregisterEvent("PLAYER_REGEN_ENABLED")
  self:Check()
end

function WN:Check()
  local running = self.Reads.running()
  if not running then return end
  local rec, g = record()
  if not g then return end
  if not rec then
    -- A new install gets the setup wizard, not this; an existing player on
    -- the first release with the popup sees that release only.
    if not g.onboarding then
      g.whatsNew = { seenVersion = running, enabled = true }
      return
    end
    rec = { enabled = true }
    g.whatsNew = rec
  end
  if rec.seenVersion and Compare(running, rec.seenVersion) <= 0 then return end
  if rec.enabled == false then rec.seenVersion = running; return end
  local list = Nock.WhatsNewPick(self.Reads.data(), client(), rec.seenVersion, running)
  if #list == 0 then rec.seenVersion = running; return end
  if self.Reads.inCombat() then
    self:RegisterEvent("PLAYER_REGEN_ENABLED")
    return
  end
  self:Open(list, rec.seenVersion)
end

function WN:Open(list, from)
  local V = Nock.UI and Nock.UI.WhatsNew
  if V and V.Show then V:Show(list, from, self.Reads.running()) end
end

-- The window closed (X, Got it, Escape): this version is seen.
function WN:Closed()
  local running = self.Reads.running()
  local rec, g = record()
  if not g or not running then return end
  if not rec then rec = { enabled = true }; g.whatsNew = rec end
  rec.seenVersion = running
end

-- The popup's checkbox and the General page's toggle.
function WN:Enabled()
  local rec = record()
  return not (rec and rec.enabled == false)
end
function WN:SetEnabled(on)
  local rec, g = record()
  if not g then return end
  if not rec then rec = {}; g.whatsNew = rec end
  rec.enabled = on and true or false
end

-- /nock news and the settings window's link: the newest versions for this client.
function WN:Command()
  local running = self.Reads.running()
  local all = Nock.WhatsNewPick(self.Reads.data(), client(), "0", running or "999")
  local list = {}
  for i = 1, math.min(#all, WN.COMMAND_VERSIONS) do list[i] = all[i] end
  if #list == 0 then
    if Nock.Print then Nock:Print("No release notes in this build.") end
    return
  end
  self:Open(list, nil)
end
