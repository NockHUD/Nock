-- Tests/onboarding_forever_test.lua
-- The Forever page script: page list, reveal keys, row keys against the Forever defaults, the warnings catalog, the start-page filter.
-- Run from the repo root: luajit Tests/onboarding_forever_test.lua

local pass, fail = 0, 0
local function ok(c, n) if c then pass = pass + 1 else fail = fail + 1; print("FAIL: " .. n) end end

local function readAll(path) local f = io.open(path, "rb"); if not f then return "" end; local s = f:read("*a"); f:close(); return s end

-- Forever defaults (the real file, Forever flag on).
local D do
  local N = { Flavor = { forever = true }, Constants = setmetatable({}, { __index = function(t, k) local v = {}; rawset(t, k, v); return v end }) }
  _G.LibStub = function() return { GetAddon = function() return N end } end
  dofile("Config/Defaults.lua")
  D = N.Defaults.profile
end

local sent = {}
local catalog = {
  { enabledKey = "warnPetDeadEnabled", name = "Pet dead", description = "d" },
  { enabledKey = "warnNotInRangeEnabled", name = "Not in range", description = "d" },
}
local Nock = {
  Constants = { SpellID = {} }, Flavor = { forever = true }, Spells = { AUTO_SHOT = 75 },
  state = { demo = {} }, isHunter = true,
  db = { profile = {}, global = {}, char = {} }, Defaults = { profile = D },
  BundledProfiles = { { key = "yaxal", name = "Yaxal", flavor = "tbc" } },
}
function Nock:SendMessage(m) sent[#sent + 1] = m end
function Nock:SetLocked(v) self.db.profile.locked = v end
function Nock.IsLocked() return Nock.db.profile.locked ~= false end
local view = { shown = false }
function view:Show() self.shown = true end
function view:Hide() if self.shown then self.shown = false; Nock.Onboarding:Teardown() end end
local mods = { OnboardingView = view, Warnings = { Catalog = catalog }, QoL = {} }
function Nock:GetModule(n) return mods[n] end
function Nock:NewModule()
  local m = {}
  function m:RegisterEvent() end
  function m:UnregisterEvent() end
  function m:ScheduleTimer() end
  function m:Print() end
  return m
end
_G.LibStub = function() return { GetAddon = function() return Nock end } end
_G.C_AddOns = { GetAddOnMetadata = function() return "2.0.1" end }
_G.C_Spell = { GetSpellTexture = function() return nil end }
_G.InCombatLockdown = function() return false end

dofile("Core/ProfileShare.lua")
dofile("Modules/Onboarding.lua")
dofile("Forever/OnboardingPages.lua")
local O = Nock.Onboarding

local keys = {}
for i, pg in ipairs(O.Pages) do keys[i] = pg.key end
ok(table.concat(keys, ",") == "start,welcome,showHud,hud,range,weave,weaveKey,weaveKeyBind,weaveKeyBindOut,corners,warnings,cues,ring,qol,done", "page order, got " .. table.concat(keys, ","))

-- The HUD on/off page: Nock HUD (recommended) or No HUD; with the HUD off the
-- pages that only dress the cluster are skipped, the weave pages are not.
do
  local byKey = {}
  for _, pg in ipairs(O.Pages) do byKey[pg.key] = pg end
  local sp = byKey.showHud
  ok(sp and sp.kind == "cards" and #sp.options == 2 and sp.options[1].value == "hud" and sp.options[1].recommended == true
     and sp.options[2].value == "none", "showHud page: Nock HUD (recommended), then No HUD")
  ok(sp.reveals and sp.reveals[1] == "hud", "showHud page reveals the HUD, so the choice is seen")
  ok(D.hudEnabled == true, "Forever default: HUD on")
  local p = { hudEnabled = true }
  Nock.db.profile = p
  ok(sp.options[1].isSelected(p) == true and sp.options[2].isSelected(p) == false, "HUD on reads as Nock HUD")
  ok(sp.options[1].isSelected({}) == true, "an unset key reads as Nock HUD")
  for _, k in ipairs({ "hud", "range", "corners" }) do ok(O:IsPageVisible(byKey[k]) == true, "HUD on: page shown: " .. k) end
  sp.options[2].apply(p)
  ok(p.hudEnabled == false and sp.options[2].isSelected(p) == true and sp.options[1].isSelected(p) == false, "No HUD clears hudEnabled")
  for _, k in ipairs({ "hud", "range", "corners" }) do ok(O:IsPageVisible(byKey[k]) == false, "No HUD: page skipped: " .. k) end
  for _, k in ipairs({ "weave", "warnings", "cues", "ring", "qol", "done" }) do ok(O:IsPageVisible(byKey[k]) == true, "No HUD: page kept: " .. k) end
  sp.options[1].apply(p)
  ok(p.hudEnabled == true, "Nock HUD switches it back on")
  Nock.db.profile = {}
end

-- The weave page: weave (recommended) switches the helper and its strip on,
-- turret switches the helper off; the choice reads back from the profile.
local wpg
for _, pg in ipairs(O.Pages) do if pg.key == "weave" then wpg = pg end end
ok(wpg and wpg.kind == "cards" and #wpg.options == 2 and wpg.options[1].value == "turret" and wpg.options[1].recommended ~= true
   and wpg.options[2].value == "weave" and wpg.options[2].tag == "Advanced" and wpg.options[2].recommended ~= true,
   "weave page: turret first, weave second tagged Advanced, neither recommended (the default is turret)")
ok(wpg and wpg.blurb:find("Quickstarts", 1, true) ~= nil and #wpg.blurb <= 110, "weave page points at the quickstart, in two lines")
ok(D.weaveHelperEnabled == false, "Forever default: helper off (turret)")
do
  local p = { weaveHelperEnabled = true, reactShowWeaveStrip = true, reactMeleeStageCue = true, reactShowMeleeBar = true }
  ok(wpg.options[2].isSelected(p) == true and wpg.options[1].isSelected(p) == false, "helper on reads as weave")
  wpg.options[1].apply(p)
  ok(p.weaveHelperEnabled == false and wpg.options[1].isSelected(p) == true and wpg.options[2].isSelected(p) == false, "turret: helper off")
  p.reactShowWeaveStrip, p.reactMeleeStageCue, p.reactShowMeleeBar = false, false, false
  wpg.options[2].apply(p)
  ok(p.weaveHelperEnabled == true and p.reactShowWeaveStrip == true and p.reactMeleeStageCue == true and p.reactShowMeleeBar == true,
     "weave: helper, strip, melee-bar words and the melee bar all on")
end

-- Every reveal key is a nudge key a Camelot-listed file registers.
local camelotSrc = ""
for line in readAll("Nock_Camelot.toc"):gmatch("[^\r\n]+") do
  local f = line:match("^%s*([^#%s][^%s]*)")
  if f and f:match("%.lua$") then camelotSrc = camelotSrc .. readAll((f:gsub("\\", "/"))) end
end
for _, pg in ipairs(O.Pages) do
  for _, k in ipairs(pg.reveals or {}) do
    if k ~= "*" then
      ok(camelotSrc:find('key%s*=%s*"' .. k:gsub("%.", "%%.") .. '"') ~= nil, "reveal key registered on Forever: " .. k)
    end
  end
end

-- Open fills the warnings page from the catalog.
Nock.db.profile = {}
for k, v in pairs(D) do Nock.db.profile[k] = v end
O:Open(1, true)
local wp
for _, pg in ipairs(O.Pages) do if pg.key == "warnings" then wp = pg end end
local catRows = 0
for _, opt in ipairs(wp.options) do
  if opt.fromCatalog then catRows = catRows + 1 end
end
ok(catRows == #catalog, "warnings page: one row per catalog entry")
ok(wp.options[2].key == "warnPetDeadEnabled" and wp.options[2].dependsOn == "showWarnings", "catalog rows keyed by enabledKey, behind the master")

-- Every keyed row names a key the Forever defaults carry.
for _, pg in ipairs(O.Pages) do
  for _, list in ipairs({ pg.options or {}, pg.toggles or {} }) do
    for _, opt in ipairs(list) do
      if opt.key and not opt.value then
        ok(D[opt.key] ~= nil, "row key has a Forever default: " .. opt.key)
      end
      if opt.slider then
        ok(opt.min < opt.max and opt.default >= opt.min and opt.default <= opt.max, "slider range sane: " .. opt.key)
        ok(D[opt.key] == opt.default, "slider default matches Defaults: " .. opt.key)
      end
    end
  end
end

-- No TBC-only module in the page script.
local src = readAll("Forever/OnboardingPages.lua")
ok(not src:find("SetupCheck") and not src:find("WeaveBind") and not src:find("hudMode"), "no TBC-only reference")

-- Start page: hidden with only a TBC bundle, first page shown is welcome.
ok(O:IsPageVisible(O.Pages[1]) == false, "start page hidden with only TBC bundles")
ok(O:CurrentPage().key == "welcome", "the run opens on Welcome")
Nock.BundledProfiles[2] = { key = "fv", name = "Fv", flavor = "forever" }
ok(O:IsPageVisible(O.Pages[1]) == true, "a Forever bundle brings the start page back")
Nock.BundledProfiles[2] = nil

-- QoL rows write through the module.
local glow
mods.QoL.SetNoGlow = function(on) glow = on; Nock.db.profile.qolNoGlow = on end
local qp
for _, pg in ipairs(O.Pages) do if pg.key == "qol" then qp = pg end end
for _, opt in ipairs(qp.options) do if opt.id == "qolNoGlow" then O:ToggleOption(qp, opt) end end
ok(glow == true, "no-glow row calls QoL.SetNoGlow")

-- The ring page writes the key and tells the ring.
local rp
for _, pg in ipairs(O.Pages) do if pg.key == "ring" then rp = pg end end
sent = {}
O:ApplyKey(rp, rp.keyCapture, "SHIFT-R")
ok(Nock.db.profile.aspectRingKey == "SHIFT-R" and sent[2] == "NOCK_ASPECT_RING_CONFIG", "ring key saved and announced")

-- Recap reads the profile.
local recap = O:BuildRecap()
ok(#recap >= 5 and #recap <= 6, "recap fits the finish page (5-6 rows)")
ok(recap[5][2] == "SHIFT-R", "recap names the ring key")
ok(recap[6] and recap[6][1] == "Weaving" and recap[6][2] == "turret", "recap: turret (the Forever default)")
Nock.db.profile.weaveHelperEnabled = true
ok(O:BuildRecap()[6][2] == "helper on, macros", "recap: helper on, the macro way")
Nock.db.profile.weaveKeyEnabled, Nock.db.profile.weaveKey = true, "SHIFT-F"
ok(O:BuildRecap()[6][2] == "helper on, weave key SHIFT-F", "recap: helper on with the key")
Nock.db.profile.weaveKey = nil
ok(O:BuildRecap()[6][2] == "helper on, weave key not set", "recap: the mode without a key yet")
Nock.db.profile.weaveKeyEnabled = false
Nock.db.profile.weaveHelperEnabled = false
-- HUD off: the two HUD rows say so, the other four keep their place.
ok(O:BuildRecap()[1][1] == "HUD" and O:BuildRecap()[1][2] ~= "off", "recap: HUD row lists the bars while it is on")
Nock.db.profile.hudEnabled = false
do
  local r = O:BuildRecap()
  ok(#r == 6 and r[1][1] == "HUD" and r[1][2] == "off" and r[2][1] == "Around it" and r[2][2] == "off", "recap: HUD off on both HUD rows")
  ok(r[5][2] == "SHIFT-R" and r[6][1] == "Weaving", "recap: the other rows keep their place")
end
Nock.db.profile.hudEnabled = true
for _, pg in ipairs(O.Pages) do
  if pg.key == "done" then ok(not (pg.blurb or ""):find("HUD"), "finish blurb does not promise a HUD") end
end

-- First run stamps seenVersion as the wizard opens.
O:Close()
Nock.db.global.onboarding = nil
O:AutoOpen()
ok(Nock.db.global.onboarding and Nock.db.global.onboarding.seenVersion == "2.0.1", "auto-open stamps the version")
O:Close()
O._autoOpenChecked = false
local scheduled = false
O.ScheduleTimer = function() scheduled = true end
O:OnEnteringWorld()
ok(scheduled == false, "stamped: no auto-open on the next login")

-- The weave key pages: only for weavers, the bind page only in key mode.
local kp, bp
for _, pg in ipairs(O.Pages) do if pg.key == "weaveKey" then kp = pg elseif pg.key == "weaveKeyBind" then bp = pg end end
local P = Nock.db.profile
P.weaveHelperEnabled, P.weaveKeyEnabled, P.weaveKeyMacroDown, P.weaveKeyMacroUp = false, false, nil, nil
ok(kp.kind == "cards" and O:IsPageVisible(kp) == false and O:IsPageVisible(bp) == false, "turret: neither page")
P.weaveHelperEnabled = true
ok(O:IsPageVisible(kp) == true and O:IsPageVisible(bp) == false, "weaver: the mode page, not the bind page yet")
ok(kp.options[1].value == "macros" and kp.options[1].isSelected(P), "macros is the live answer by default")
kp.options[2].apply(P)
ok(P.weaveKeyEnabled == true and P.weaveKeyMacroDown == nil and P.weaveKeyMacroUp == nil and kp.options[2].isSelected(P), "weave key card: mode on, bodies left unset (stock)")
ok(O:IsPageVisible(bp) == true and bp.kind == "intro" and bp.keyCapture and bp.keyCapture.get(P) == nil, "bind page appears with an empty capture")
bp.keyCapture.set(P, "SHIFT-F")
ok(P.weaveKey == "SHIFT-F", "capture stores the key")
bp.keyCapture.set(P, "")
ok(P.weaveKey == nil, "clearing the capture unsets it")
P.weaveKeyMacroUp = "/cast !Auto Shot"
kp.options[3].apply(P)
ok(P.weaveKeyEnabled == true and P.weaveKeyMacroDown == "" and P.weaveKeyMacroUp == "" and kp.options[3].isSelected(P), "empty card: both bodies blank")
kp.options[2].apply(P)
ok(P.weaveKeyMacroDown == nil and P.weaveKeyMacroUp == nil, "weave key card over two blank bodies: back to stock")
kp.options[3].apply(P)
kp.options[1].apply(P)
ok(P.weaveKeyEnabled == false and P.weaveKeyMacroDown == "" and kp.options[1].isSelected(P), "macros card: mode off, bodies untouched")
ok(kp.message == "NOCK_WEAVEKEY_CHANGED" and bp.message == "NOCK_WEAVEKEY_CHANGED", "both pages tell the module")
-- Two keys: the fourth card, and the out-key bind page only in that style.
local ob
for _, pg in ipairs(O.Pages) do if pg.key == "weaveKeyBindOut" then ob = pg end end
P.weaveHelperEnabled, P.weaveKeyEnabled, P.weaveKeyStyle, P.weaveKeyMacroDown, P.weaveKeyMacroUp = true, false, nil, nil, nil
ok(kp.options[4].value == "two" and not kp.options[4].isSelected(P) and O:IsPageVisible(ob) == false, "two keys card present, off by default; no out page")
kp.options[4].apply(P)
ok(P.weaveKeyEnabled == true and P.weaveKeyStyle == "two" and kp.options[4].isSelected(P)
  and not kp.options[2].isSelected(P) and not kp.options[3].isSelected(P), "two keys card: mode on, style two, the only selected key card")
ok(O:IsPageVisible(bp) == true and O:IsPageVisible(ob) == true and ob.message == "NOCK_WEAVEKEY_CHANGED", "both bind pages show in the two-key style")
ob.keyCapture.set(P, "SHIFT-E")
ok(P.weaveKeyOut == "SHIFT-E", "out capture stores the key")
ob.keyCapture.set(P, "")
ok(P.weaveKeyOut == nil, "clearing the out capture unsets it")
kp.options[2].apply(P)
ok(P.weaveKeyStyle == "one" and kp.options[2].isSelected(P) and O:IsPageVisible(ob) == false, "weave key card: back to one key, the out page leaves")
kp.options[4].apply(P); kp.options[3].apply(P)
ok(P.weaveKeyStyle == "one" and kp.options[3].isSelected(P), "empty card is a one-key card")
P.weaveKeyEnabled, P.weaveKeyStyle, P.weaveKeyMacroDown, P.weaveKeyMacroUp = false, nil, nil, nil

print(("onboarding_forever: %d passed, %d failed"):format(pass, fail))
os.exit(fail == 0 and 0 or 1)
