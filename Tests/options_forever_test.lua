-- Tests/options_forever_test.lua
-- Config/OptionsForever.lua prunes the built options tree to what runs on WoW
-- Forever: General, the React page as "Nock HUD", Profiles; every TBC-only
-- family, tab and row is gone. Run from the repo root: luajit Tests/options_forever_test.lua

local pass, fail = 0, 0
local function ok(cond, name)
  if cond then pass = pass + 1 else fail = fail + 1; print("FAIL: " .. name) end
end

local h = dofile("Tests/lib/options_harness.lua")
local Nock, W, opts = h()
dofile("Config/OptionsForever.lua")
-- The aspect ring page reads the ring's pure layout helpers.
dofile("Forever/Spells.lua")
function Nock:NewModule() return { RegisterEvent = function() end, RegisterMessage = function() end } end
dofile("Forever/AspectRing.lua")
dofile("Forever/TrackingWheel.lua")
ok(type(Nock.OptionsForever) == "function" or type(Nock.OptionsForever) == "table", "OptionsForever registered")
local F = Nock.OptionsForever

local function nodeAt(root, path)
  local n = root
  for seg in path:gmatch("[^%.]+") do n = n.args and n.args[seg]; if type(n) ~= "table" then return nil end end
  return n
end

-- Before: the TBC tree is whole.
ok(nodeAt(opts, "hud.classic") and nodeAt(opts, "utilities.practice") and nodeAt(opts, "hud.react.tabGrid"), "harness built the full TBC tree")

F.Apply(opts)

-- Families.
local top = {}
for k, v in pairs(opts.args) do if type(v) == "table" and v.type == "group" then top[#top + 1] = k end end
table.sort(top)
ok(table.concat(top, ",") == "alerts,ammo,general,hud,profiles,utilities", "alerts/ammo/general/hud/profiles/utilities remain, got " .. table.concat(top, ","))
-- Utilities keeps only Quality of life (Modules/QoL.lua runs on Forever).
ok(nodeAt(opts, "utilities.qol") ~= nil and nodeAt(opts, "utilities.qol.qolFog") ~= nil, "utilities: the Quality of life page with the camera card")
-- The Error messages card: both rows kept, shown on Forever, hidden on TBC.
do
  local he, ms = nodeAt(opts, "utilities.qol.qolHideErrors"), nodeAt(opts, "utilities.qol.qolMuteErrorSpeech")
  ok(he and ms and he.type == "toggle" and ms.type == "toggle", "qol: error text + speech toggles kept")
  local was = Nock.Flavor
  Nock.Flavor = { forever = true }
  ok(he and he.hidden() == false and ms.hidden() == false, "qol: error rows shown on Forever")
  Nock.Flavor = { forever = false }
  ok(he and he.hidden() == true and ms.hidden() == true, "qol: error rows hidden on TBC")
  Nock.Flavor = was
end
local upages = {}
for k, v in pairs(nodeAt(opts, "utilities").args) do if type(v) == "table" and v.type == "group" then upages[#upages + 1] = k end end
table.sort(upages)
ok(#upages == 4 and upages[1] == "aspectRing" and upages[2] == "cameraFlip" and upages[3] == "qol" and upages[4] == "trackingWheel", "utilities: Quality of life + Aspect ring + Camera flip + Tracking wheel, got " .. table.concat(upages, ","))
-- The tracking wheel page (Forever/TrackingWheel.lua): the key and the size.
do
  local key = nodeAt(opts, "utilities.trackingWheel.trackingWheelKey")
  ok(key and key.type == "keybinding" and key.name == "Tracking wheel key", "tracking wheel: key row")
  ok(nodeAt(opts, "utilities.trackingWheel.keyHeader") and nodeAt(opts, "utilities.trackingWheel.sizeHeader"), "tracking wheel: the Key and Size cards")
  local sent = {}
  Nock.SendMessage = function(_, m) sent[#sent + 1] = m end
  key.set(nil, "SHIFT-T")
  ok(Nock.db.profile.trackingWheelKey == "SHIFT-T" and sent[#sent] == "NOCK_TRACKING_WHEEL_CONFIG", "key: saved and the wheel told")
  Nock.db.profile.trackingWheelKey = nil
  local size = nodeAt(opts, "utilities.trackingWheel.trackingWheelScale")
  ok(size and size.type == "range" and size.get() == 1, "size row at 100%")
  size.set(nil, 1.25)
  ok(Nock.db.profile.trackingWheelScale == 1.25 and sent[#sent] == "NOCK_TRACKING_WHEEL_CONFIG", "size: saved and the wheel told")
  Nock.db.profile.trackingWheelScale = nil
  ok(nodeAt(opts, "utilities.trackingWheel.trackingWheelDir1") == nil, "no dial: the order is fixed")
  local auto = nodeAt(opts, "utilities.trackingWheel.trackingAutoSwitch")
  ok(nodeAt(opts, "utilities.trackingWheel.autoHeader") and auto and auto.type == "toggle" and auto.get() == false, "tracking wheel: Automatic card, the auto-switch off")
  auto.set(nil, true)
  ok(Nock.db.profile.trackingAutoSwitch == true and auto.get() == true, "auto-switch: saved")
  Nock.db.profile.trackingAutoSwitch = nil
end
-- The aspect ring page (Forever/AspectRing.lua): the key and the dial.
do
  local key = nodeAt(opts, "utilities.aspectRing.aspectRingKey")
  ok(key and key.type == "keybinding" and key.name == "Aspect ring key", "aspect ring: key row")
  ok(nodeAt(opts, "utilities.aspectRing.keyHeader") and nodeAt(opts, "utilities.aspectRing.dialHeader"), "aspect ring: two cards (Key, Dial)")
  local sent = {}
  Nock.SendMessage = function(_, m) sent[#sent + 1] = m end
  Nock.db.profile.aspectRingKey = nil
  ok(key.get() == "", "key: unset reads empty")
  key.set(nil, "SHIFT-Q")
  ok(Nock.db.profile.aspectRingKey == "SHIFT-Q" and sent[#sent] == "NOCK_ASPECT_RING_CONFIG", "key: saved and the ring told")
  local size = nodeAt(opts, "utilities.aspectRing.aspectRingScale")
  ok(size and size.type == "range" and size.min == 0.75 and size.max == 2 and size.isPercent and size.get() == 1, "aspect ring: size slider, 100% by default")
  size.set(nil, 1.25)
  ok(Nock.db.profile.aspectRingScale == 1.25 and sent[#sent] == "NOCK_ASPECT_RING_CONFIG", "size: saved and the ring told")
  Nock.db.profile.aspectRingScale = nil
  local names = { "Up", "Up-right", "Down-right", "Down", "Down-left", "Up-left" }
  for i = 1, 6 do
    local d = nodeAt(opts, "utilities.aspectRing.aspectRingDir" .. i)
    ok(d and d.type == "select" and d.name == names[i], "dial row " .. i .. ": " .. names[i])
  end
  local up, down = nodeAt(opts, "utilities.aspectRing.aspectRingDir1"), nodeAt(opts, "utilities.aspectRing.aspectRingDir4")
  local vals = up.values()
  ok(vals.hawk and vals.cheetah and vals.beast and #up.sorting == 6 and up.sorting[1] == "hawk", "dial: six aspects, default order")
  Nock.db.profile.aspectRingOrder = nil
  ok(up.get() == "hawk" and down.get() == "cheetah", "dial: the default layout")
  up.set(nil, "cheetah")
  ok(up.get() == "cheetah" and down.get() == "hawk" and sent[#sent] == "NOCK_ASPECT_RING_CONFIG", "dial: picking Cheetah for Up swaps Hawk down, ring told")
  local reset = nodeAt(opts, "utilities.aspectRing.aspectRingDefault")
  ok(reset and reset.type == "execute", "dial: default-layout button")
  reset.func()
  ok(Nock.db.profile.aspectRingOrder == nil and up.get() == "hawk", "default layout restores Hawk up")
  ok(not W.IsAdvanced(key) and not W.IsAdvanced(up), "key and dial rows are Simple")
end
local uintro = nodeAt(opts, "utilities.intro")
ok(uintro and type(uintro.name) == "string" and not uintro.name:find("mailbox") and uintro.name:find("camera"), "utilities: the intro no longer lists the TBC toolbox")
ok(nodeAt(opts, "alerts.aggro") ~= nil, "aggro page kept")
for _, p in ipairs({ "alerts.helpers", "alerts.warnings.settings.noReleasePreview", "alerts.sounds.deadZone", "alerts.sounds.warnings", "alerts.sounds.weave", "alerts.sounds.other" }) do ok(nodeAt(opts, p) == nil, p .. " gone") end
ok(nodeAt(opts, "alerts.sounds") ~= nil, "sounds page kept for the Range tab")
-- The eating pill (UI/Frame_ConsumeBanner.lua) runs on Forever: its rows
-- move from the dropped Helpers page onto their own page, and nothing else.
do
  local pg = nodeAt(opts, "alerts.eating")
  ok(pg and pg.type == "group" and pg.name == "Eating pill", "alerts.eating page")
  local keys = {}
  for k in pairs(pg and pg.args or {}) do keys[#keys + 1] = k end
  table.sort(keys)
  ok(table.concat(keys, ",") == "consumeBannerEnabled,consumeBannerResetPos,consumeBannerSize,consumeBannerSound,pillHeader",
    "eating page: header + the four pill rows, got " .. table.concat(keys, ","))
  local en = nodeAt(opts, "alerts.eating.consumeBannerEnabled")
  ok(en and en.type == "toggle" and en.get() == true, "pill toggle reads the profile (on by default)")
  local order = {}
  for k, v in pairs(pg.args) do order[#order + 1] = { k, v.order } end
  table.sort(order, function(a, b) return a[2] < b[2] end)
  ok(order[1][1] == "pillHeader" and order[2][1] == "consumeBannerEnabled", "header first, then the switch")
end
ok(nodeAt(opts, "alerts.warnings") ~= nil and nodeAt(opts, "alerts.warnings.settings.previewButton") ~= nil, "warnings page kept with its preview (Forever/Warnings.lua supplies the catalog)")

-- HUD: React only, renamed.
ok(nodeAt(opts, "hud.react") ~= nil, "react page kept")
ok(nodeAt(opts, "hud.classic") == nil and nodeAt(opts, "hud.fluffy") == nil, "classic and fluffy pages gone")
ok(nodeAt(opts, "hud.react").name == "Nock HUD", "react page renamed to Nock HUD")
ok(nodeAt(opts, "hud.hudMode") == nil and nodeAt(opts, "hud.react.hudMode") == nil and nodeAt(opts, "hud.react.useLook") == nil, "hud mode switches gone")

-- Tabs without a module or a feed in M1.
for _, p in ipairs({ "hud.react.tabBuff", "hud.react.tabRange", "hud.react.tabBars.grpEngine",
                     "hud.react.tabGrid.reactConsumablesAlways", "hud.react.tabGrid.reactKcProcGlow",
                     "hud.react.tabGrid.reactRaptorGoGlow", "hud.react.tabGrid.kcActionBarGlow" }) do
  ok(nodeAt(opts, p) == nil, p .. " gone")
end
ok(nodeAt(opts, "hud.react.tabGrid.gridGcdSwipe") and nodeAt(opts, "hud.react.tabGrid.gridIconZoom"), "grid: GCD swipe and icon zoom kept on Forever")
local ac = nodeAt(opts, "hud.react.tabSize.reactShowAutoShotCast")
ok(ac and ac.type == "toggle" and (ac.desc or ""):find("inverse auto bar") and not (ac.desc or ""):find("0.5s"), "cast bar wind-up toggle reworded for Forever (the inverse bar doubles it)")
local lo = nodeAt(opts, "hud.react.tabGrid.reactHideUnlearned")
ok(lo and lo.type == "toggle" and lo.name == "Learned spells only" and (lo.desc or ""):find("left out of the grid"), "grid: Learned spells only on Forever")
local hk = nodeAt(opts, "hud.react.tabGrid.gridHawkBars")
ok(hk and hk.type == "toggle" and hk.name == "Hawk bars on the tile" and (hk.desc or ""):find("one bar per hawk"),
   "grid: Hawk bars on the tile on Forever")
for _, p in ipairs({ "hud.react.tabBars", "hud.react.tabSize", "hud.react.tabSkin", "hud.react.tabGrid" }) do
  ok(nodeAt(opts, p) ~= nil, p .. " kept")
end
-- The pet buffs bar (2026-11-29): its card on the Buff Row tab.
do
  local on, sz, rs = nodeAt(opts, "hud.react.tabProcs.petBuffBar"), nodeAt(opts, "hud.react.tabProcs.petBuffIconSize"), nodeAt(opts, "hud.react.tabProcs.petBuffReset")
  ok(on and on.type == "toggle" and on.name == "Pet buffs bar" and (on.desc or ""):find("Frenzy"), "pet buffs bar: the switch")
  ok(sz and sz.type == "range" and sz.min == 16 and sz.max == 40 and sz.step == 1, "pet buffs bar: icon size 16..40")
  ok(rs and rs.type == "execute" and rs.name == "Reset position", "pet buffs bar: reset position")
  local prof = Nock.db.profile
  ok(on.get() == true, "on by default")
  on.set(nil, false)
  ok(prof.petBuffBar == false and sz.disabled() == true and rs.disabled() == true, "off: size and reset greyed")
  on.set(nil, true)
  ok(prof.petBuffBar == true and not sz.disabled(), "on again: size enabled")
  sz.set(nil, 30)
  ok(prof.petBuffIconSize == 30 and sz.get() == 30, "the size is stored")
  prof.petBuffPosition = { point = "CENTER", x = 1, y = 2 }
  rs.func()
  ok(prof.petBuffPosition == false, "reset clears the stored position")
  prof.petBuffIconSize, prof.petBuffBar = nil, nil
end

-- The cooldown board (UI/Settings_CooldownBoard.lua) replaces the per-row
-- lists, the custom list and the ID form on Forever.
ok(nodeAt(opts, "hud.react.tabGrid.rcd_en_1_1") == nil, "hud.react.tabGrid.rcd_en_1_1 gone (rows list replaced by the board)")
ok(nodeAt(opts, "hud.react.tabGrid.cdBoardReset") ~= nil, "hud.react.tabGrid.cdBoardReset kept")
ok(nodeAt(opts, "hud.react.tabGrid.addId") == nil, "hud.react.tabGrid.addId gone (ID form replaced by the board)")

-- Rows without a feed on Forever.
for _, p in ipairs({
  "hud.react.tabBars.reactShowBrackets", "hud.react.tabBars.reactShowClipTicks",
  "hud.react.tabBars.reactShowGcdDivider", "hud.react.tabBars.reactShowNotation",
  "hud.react.tabSkin.reactColorTickSteady", "hud.react.tabSkin.reactTickSteadyWidth", "hud.react.tabSkin.reactTickMultiWidth",
  "hud.react.tabSkin.reactColorTickMulti", "hud.react.tabSkin.reactColorBracket", "hud.react.tabSkin.reactGcdDividerWidth",
  "general.grpCastBar", "general.grpSetup", "general.grpLook", "general.perfPanel",
}) do
  ok(nodeAt(opts, p) == nil, p .. " gone")
end
for _, p in ipairs({
  -- the Auto Shot wind-up as a cast: modelled from the stop-gated measurement (2026-10)
  "hud.react.tabSize.reactShowAutoShotCast",
  -- the weave helper (spec 2026-09-28) gives the takeover and the preview a feed
  "hud.react.tabSize.reactMeleeStageCue", "hud.react.tabSize.stagePreview",
  "hud.react.tabSize.weaveHelperEnabled", "hud.react.tabSize.weaveLegSeed", "hud.react.tabSize.weaveStartWindow", "hud.react.tabSize.reactShowWeaveStrip",
  "hud.react.tabSize.reactWeaveH", "hud.react.tabSize.weaveLegsReset",
  "hud.react.tabBars.reactDirAuto", "hud.react.tabBars.reactDirMelee",
  -- the delay readout has a Forever feed (Forever/SwingTimer autoDelay, 2026-10-03)
  "hud.react.tabBars.reactShowDelay", "hud.react.tabBars.delayHeader", "hud.react.tabBars.reactDelayFont",
  "hud.react.tabBars.reactDelayFontSize", "hud.react.tabBars.reactDelayFontThick", "hud.react.tabBars.reactDelayAnchor",
  "hud.react.tabBars.reactDelayOffsetX", "hud.react.tabBars.reactDelayOffsetY", "hud.react.tabBars.reactColorDelayGood",
  "hud.react.tabBars.reactColorDelayLow", "hud.react.tabBars.reactColorDelayMid", "hud.react.tabBars.reactColorDelayHigh",
  "hud.react.tabSize.reactShowAutoBar", "hud.react.tabSize.reactShowMeleeBar", "hud.react.tabSize.reactShowManaBar",
  "hud.react.tabSize.reactScale", "hud.react.tabSize.reactWidth", "hud.react.tabSize.order_up_1",
  "hud.react.tabSize.reactShowCastBar", "hud.react.tabSize.castBarCard", "hud.react.tabSize.hideBlizzardCastBar", "hud.react.tabSize.reactShowGrid", "hud.react.tabSize.reactShowPetRow", "hud.react.tabSize.reactPetRowW", "hud.react.tabSize.reactPetRowH",
  "hud.react.tabSize.reactCastH", "hud.react.tabSkin.reactColorCastFill",
  "hud.react.tabSize.reactShowRangeBar", "hud.react.tabSize.reactShowAspectIcon", "hud.react.tabSize.reactShowMarkIcon",
  "hud.react.tabSize.cornersCard", "hud.react.tabSize.reactCornerIconSize", "hud.react.tabProcs.reactBuffIconSize", "hud.react.tabProcs.reactBuffRowsF", "hud.react.tabProcs.petBuffBar", "hud.react.tabProcs.petBuffIconSize", "hud.react.tabProcs.petBuffReset", "hud.react.tabProcs.procNowRefresh", "hud.react.tabProcs.procPinAdd", "hud.react.tabProcs.procHideAdd", "hud.react.tabSkin.reactColorRangeSweet",
  "hud.react.tabSize.reactManaTick", "hud.react.tabSize.reactManaTickDirCombat",
  "hud.react.tabSize.reactAutoH", "hud.react.tabSize.barHeightsCard", "hud.react.tabSkin.reactColorAutoFill", "hud.react.tabSkin.reactFont", "hud.react.tabSkin.reactBarTexture",
  "general.scale", "general.lockAll", "general.minimapIcon", "general.grpMedia", "general.grpVisibility", "general.editGridShow",
  "profiles.grpProfile", "profiles.grpShare",
}) do
  ok(nodeAt(opts, p) ~= nil, p .. " kept")
end

-- Delay readout card (2026-10-03): shown on Forever, and the toggle moves
-- into it from the Auto Shot card so the card holds every readout control.
do
  local bars = nodeAt(opts, "hud.react.tabBars")
  local hdr, tog, dir = bars.args.delayHeader, bars.args.reactShowDelay, bars.args.dirHeader
  local was = Nock.Flavor.forever
  Nock.Flavor.forever = true
  ok(hdr and hdr.hidden and hdr.hidden() == false, "delay readout header shown on Forever")
  Nock.Flavor.forever = was
  ok(tog.order > hdr.order and tog.order < bars.args.reactDelayFont.order, "the toggle leads the delay readout card on Forever")
  ok(hdr.order > bars.args.reactDirMelee.order and hdr.order > dir.order, "the card sits after Fill direction")
end

-- The Range Finder ladder (2026-09-24): the range-bar row reads as the ladder,
-- the segment-labels row survives the prune.
local rb = nodeAt(opts, "hud.react.tabSize.reactShowRangeBar")
ok(rb and rb.name == "Range Finder" and (rb.desc or ""):find("bracket"), "range bar row renamed to Range Finder")
ok(nodeAt(opts, "hud.react.tabSize.reactRangeLabels") ~= nil, "segment labels row kept on Forever")
ok(nodeAt(opts, "hud.react.tabSize.reactRangeStyle") ~= nil, "Range Finder style row kept on Forever")

-- Idempotent: a second Apply (RebuildOptionsArgs re-applies) changes nothing.
local before = 0
local function count(n) local c = 0; for _, v in pairs(n.args or {}) do if type(v) == "table" then c = c + 1 + count(v) end end; return c end
before = count(opts)
F.Apply(opts)
ok(count(opts) == before, "second Apply is a no-op")

-- The hook is wired in both registration paths and only the Camelot toc loads the file.
local function readAll(p) local f = io.open(p, "rb"); local s = f:read("*a"); f:close(); return s end
local src = readAll("Config/Options.lua")
local _, hooks = src:gsub("OptionsForever%.Apply", "")
ok(hooks == 2, "Options.lua applies OptionsForever in RegisterOptions and RebuildOptionsArgs (found " .. hooks .. ")")
ok(readAll("Nock_Camelot.toc"):find("Config\\OptionsForever.lua", 1, true) ~= nil, "Camelot toc lists OptionsForever")
ok(readAll("Nock.toc"):find("OptionsForever", 1, true) == nil, "TBC toc does not list OptionsForever")

-- The spell-queue mark keeps the wind-up pair's width and colour, renamed.
local qw = nodeAt(opts, "hud.react.tabSkin.reactTickWindupWidth")
local qc = nodeAt(opts, "hud.react.tabSkin.reactColorTickWindup")
ok(qw and qw.name == "Wind-up mark width" and (qw.desc or ""):find("wind%-up mark"), "wind-up mark width kept and reworded")
ok(qc and qc.name == "Wind-up mark" and (qc.desc or ""):find("stop moving"), "wind-up mark colour kept and reworded (the stop-by edge)")
ok((nodeAt(opts, "hud.react.tabSkin.autoMarksHeader") or {}).name == "Wind-up mark", "marks header")
local qt = nodeAt(opts, "hud.react.tabBars.showWindupMark")
ok(qt and qt.type == "toggle" and qt.name == "Wind-up mark" and (qt.desc or ""):find("standing still") and (qt.desc or ""):find("fixed share of the bar") and not (qt.desc or ""):find("queue window"), "wind-up mark toggle on the Bars tab: stop-by meaning, a fixed share, no queue-window talk")
-- The one feature switch the auto bar has on Forever is reachable in Simple.
ok(qt and not W.IsAdvanced(qt), "queue mark toggle is Simple on Forever")
-- The Skin card's table: the dropped Steady/Multi/bracket/GCD lines are gone
-- (no empty labelled rows) and the wind-up line keeps its own label (the
-- "Spell-queue mark" relabel went when the wind-up got a Forever feed).
local card = nodeAt(opts, "hud.react.tabSkin.autoShotColoursCard")
local spec = card and W.Meta(card) and W.Meta(card).table
local labels = {}
for _, rs in ipairs(spec and spec.rows or {}) do labels[#labels + 1] = rs[1] end
ok(spec and table.concat(labels, ","):find("Wind%-up mark") and not table.concat(labels, ","):find("Spell%-queue"), "Forever skin table line is the wind-up mark, got " .. table.concat(labels, ","))
W.SetMode("advanced")
local skinCards = W.Cards({ key = "tabSkin", name = "Skin", node = nodeAt(opts, "hud.react.tabSkin"), path = { "hud", "react", "tabSkin" } }, "Nock")
local drawn
for _, c in ipairs(skinCards) do if c.tableRows and c.name == "Auto Shot colours" then drawn = c.tableRows end end
local dl = {}
for _, r in ipairs(drawn and drawn.rows or {}) do dl[#dl + 1] = r.label .. "(" .. #r.cells[1] .. "," .. #r.cells[2] .. ")" end
ok(drawn and #drawn.rows == 1 and drawn.rows[1].label == "Wind-up mark" and #drawn.rows[1].cells[1] == 1 and #drawn.rows[1].cells[2] == 1, "drawn skin table: one line, colour + width; got " .. table.concat(dl, ",") .. " cards=" .. #skinCards)
ok(drawn and not drawn.one, "drawn skin table: the surviving line is drawn WITH its label (2026-09-23: it drew colour + width and nothing to say what for)")

ok(nodeAt(opts, "general.runWizard") and nodeAt(opts, "general.runWizardGuided"), "Forever keeps both wizard buttons")

-- The HUD master switch (hudless): its TBC home, hud.classic.layout, is gone
-- on Forever, so General > Visibility carries it, first in the card.
do
  local he = nodeAt(opts, "general.grpVisibility.hudEnabled")
  ok(he and he.type == "toggle" and he.name == "HUD", "general: HUD switch on the Visibility tab")
  local was = Nock.Flavor.forever
  Nock.Flavor.forever = true
  ok(he and he.hidden() == false, "HUD switch shown on Forever")
  Nock.Flavor.forever = false
  ok(he and he.hidden() == true, "HUD switch hidden on TBC (it lives on the Classic Layout page there)")
  Nock.Flavor.forever = was
  ok(he and not W.IsAdvanced(he), "HUD switch is Simple")
  local card, op = nodeAt(opts, "general.grpVisibility.visibilityCard"), nodeAt(opts, "general.grpVisibility.opacity")
  ok(he and card and op and he.order > card.order and he.order < op.order, "HUD switch leads the Visibility card")
  local sent = {}
  local send = Nock.SendMessage
  Nock.SendMessage = function(_, m) sent[#sent + 1] = m end
  Nock.db.profile.hudEnabled = nil
  ok(he.get() == true, "HUD switch: unset reads on")
  he.set(nil, false)
  ok(Nock.db.profile.hudEnabled == false and he.get() == false and sent[#sent] == "NOCK_VISUALS_CHANGED", "HUD switch off: saved, the HUD told")
  he.set(nil, true)
  ok(Nock.db.profile.hudEnabled == true, "HUD switch back on")
  Nock.db.profile.hudEnabled = nil
  Nock.SendMessage = send
end

-- The Buff Row tab on Forever (user, 2026-09-26): the row's switch and size,
-- the buffs up now with Pin / Hide (read out of combat), and the pin and
-- hide lists as icon tables with an add form.
do
  Nock.Flavor.forever = true
  dofile("Forever/AuraRow.lua")
  local auras = {
    { spellId = 6150, name = "Quick Shots", icon = 11, sourceUnit = "player", duration = 12 },
    { spellId = 28520, name = "Flask of Relentless Assault", icon = 12, sourceUnit = "player", duration = 7200 },
  }
  Nock.AuraCache = {
    ForEach = function(_, fn) for _, a in ipairs(auras) do fn(a) end end,
    ByName = function(_, n) for _, a in ipairs(auras) do if a.name == n then return a end end end,
  }
  local combat = false
  _G.InCombatLockdown = function() return combat end
  local p = Nock.db.profile
  p.reactBuffCustom, p.foreverBuffHide, p.hudMode = { 28520 }, {}, "react"
  Nock:RebuildOptionsArgs()
  local t = nodeAt(opts, "hud.react.tabProcs")
  ok(t and t.hidden() == false, "buff row tab shown on Forever")
  for _, k in ipairs({ "buffRowCard", "buffsUpNowCard", "pinnedBuffsCard", "hiddenBuffsCard" }) do
    ok(t and t.args[k] and t.args[k].type == "header" and not t.args[k].hidden, "buff row tab: card " .. k)
  end
  local a = t.args
  ok(a.procNow_1_lbl and a.procNow_1_lbl.name:find("Quick Shots", 1, true) and a.procNow_1_lbl.name:find("6150", 1, true)
     and a.procNow_1_lbl.name:find("shown", 1, true), "buffs up now: Quick Shots first, with its id and 'shown'")
  ok(a.procNow_2_lbl and a.procNow_2_lbl.name:find("pinned", 1, true) and a.procNow_2_pin.name == "Unpin", "a pinned buff says so and offers Unpin")
  ok(a.procNow_1_hide.name == "Hide" and a.procNowNote.hidden() == true, "Hide offered; the empty note hidden while buffs are listed")
  ok(a.procPin_1_lbl and a.procPin_1_lbl.name:find("28520", 1, true) and a.procPin_1_rm.name == "X", "pinned list: a row with its remove button")
  ok(a.procPinNote.hidden() == true and a.procHideNote.hidden() == false, "empty-list notes: pinned has rows, hidden says nothing hidden")
  -- Hide from the buffs-up-now list: stored, the tab rebuilt.
  a.procNow_1_hide.func()
  ok(p.foreverBuffHide[1] == 6150, "Hide writes the hide list")
  a = nodeAt(opts, "hud.react.tabProcs").args
  ok(a.procNow_1_hide.name == "Unhide" and a.procHide_1_lbl and a.procHide_1_lbl.name:find("6150", 1, true), "rebuilt: Unhide offered, the hidden list shows it")
  -- Pinning a hidden id moves it: one list at a time.
  a.procNow_1_pin.func()
  ok(p.reactBuffCustom[2] == 6150 and #p.foreverBuffHide == 0, "pin takes the id off the hide list")
  -- The add form: a name up now resolves to the aura's own id.
  a = nodeAt(opts, "hud.react.tabProcs").args
  a.procHideAdd.set(nil, "Flask of Relentless Assault")
  ok(a.procHideAddBtn.disabled() == false, "add enabled for a resolvable name")
  a.procHideAddBtn.func()
  ok(p.foreverBuffHide[1] == 28520 and a.procHideAdd.get() == "", "added by name, the field cleared")
  a = nodeAt(opts, "hud.react.tabProcs").args
  a.procHideAdd.set(nil, "Not A Buff")
  ok(a.procHideAddBtn.disabled() == true, "add disabled for an unknown name")
  -- In combat nothing is read: the list empties, the note says why.
  combat = true
  Nock:RebuildOptionsArgs()
  a = nodeAt(opts, "hud.react.tabProcs").args
  ok(a.procNow_1_lbl == nil and a.procNowNote.hidden() == false and a.procNowNote.name() == "Leave combat to list your buffs.", "in combat: no list, the note explains")
  combat = false
  Nock.Flavor.forever = false
end

-- Utilities -> Weave key (Forever/WeaveKey.lua): the mode, the key, both
-- bodies with resets, the pad switch, the report.
Nock.SendMessage = Nock.SendMessage or function() end
Nock.Print = Nock.Print or function() end
dofile("Core/WeaveMacro.lua")
dofile("Forever/WeaveKey.lua")
F.Apply(opts)
local wk = nodeAt(opts, "utilities.weaveKey")
ok(wk ~= nil and wk.type == "group", "the Weave key page survives the prune")
for _, k in ipairs({ "weaveKeyEnabled", "weaveKey", "weaveKeyMovePad", "weaveKeyMacroDown", "weaveKeyResetDown", "weaveKeyMacroUp", "weaveKeyResetUp", "weaveKeyErrors", "weaveKeyReport" }) do
  ok(nodeAt(opts, "utilities.weaveKey." .. k) ~= nil, "row " .. k)
end
local p = Nock.db.profile
p.weaveKeyEnabled, p.weaveKeyMacroDown, p.weaveKeyMacroUp = true, nil, nil
ok(wk.args.weaveKeyMacroUp.get() == Nock.WeaveKey.STOCK_UP, "release box shows the stock body while unset")
wk.args.weaveKeyMovePad.set(nil, false)
ok(not Nock.WeaveMacro.HasMovePad(p.weaveKeyMacroDown) and not Nock.WeaveMacro.HasMovePad(p.weaveKeyMacroUp), "pad switch off strips the pad line from both")
wk.args.weaveKeyMovePad.set(nil, true)
ok(p.weaveKeyMacroDown == Nock.WeaveKey.PAD_LINE and p.weaveKeyMacroUp:sub(1, #Nock.WeaveKey.PAD_LINE) == Nock.WeaveKey.PAD_LINE, "pad switch on puts the FORWARD line back on top of both")
wk.args.weaveKeyMacroUp.set(nil, "/cast !Auto Shot")
ok(p.weaveKeyMacroUp == "/cast !Auto Shot", "typing stores the body verbatim")
wk.args.weaveKeyResetUp.func()
ok(p.weaveKeyMacroUp == nil and wk.args.weaveKeyMacroUp.get() == Nock.WeaveKey.STOCK_UP, "reset returns the box to stock (unset)")
ok(wk.args.weaveKey.type == "keybinding", "the key row is a keybinding control")
ok(wk.args.weaveKey.disabled() == false, "key row live while the mode is on")
p.weaveKeyEnabled = false
ok(wk.args.weaveKey.disabled() == true, "key row greyed while the mode is off")
-- Two-key style rows: keys card, quick fill, an In key and an Out key card.
for _, k in ipairs({ "weaveKeyStyle", "weaveKeyOut", "weaveKey2Pad", "weaveKey2FillHeader", "weaveKey2PadNote", "weaveKey2FillStock", "weaveKey2FillTrap",
                     "weaveKey2FillEmpty", "weaveKey2InTitle", "weaveKey2InDown", "weaveKey2InUp", "weaveKey2OutTitle", "weaveKey2OutDown", "weaveKey2OutUp" }) do
  ok(wk.args[k] ~= nil, "two-key row " .. k)
end
ok(wk.args.weaveKey2InDownReset == nil, "the four reset buttons are gone (quick fill replaces them)")
-- Split view: a full-width title row, then press and release sharing a line.
do
  local a = wk.args
  ok(a.weaveKey2InTitle.type == "description" and a.weaveKey2InTitle.width == nil and a.weaveKey2OutTitle.type == "description", "each pair has a full-width title row")
  ok(a.weaveKey2InTitle.order < a.weaveKey2InDown.order and a.weaveKey2InDown.order < a.weaveKey2InUp.order
    and a.weaveKey2InUp.order < a.weaveKey2OutTitle.order and a.weaveKey2OutTitle.order < a.weaveKey2OutDown.order
    and a.weaveKey2OutDown.order < a.weaveKey2OutUp.order, "title, press, release; in before out")
  ok(a.weaveKey2InDown.width == 1.7 and a.weaveKey2OutUp.width == 1.7, "the boxes are sized to share a line")
  local Q = Nock.Quickstart
  if Q and Q.Card and Q.Card("key") then
    local seq = {}
    for _, r in ipairs(Q.Card("key").rows) do seq[#seq + 1] = r[1]:match("([^%.]+)$") end
    local joined = table.concat(seq, ",")
    ok(joined:find("weaveKey2InTitle,weaveKey2InDown,weaveKey2InUp,weaveKey2OutTitle,weaveKey2OutDown,weaveKey2OutUp", 1, true), "the quickstart card lists each title right ahead of its pair")
  end
end
p.weaveKeyEnabled, p.weaveKeyStyle = true, nil
ok(wk.args.weaveKeyStyle.get() == "one" and wk.args.weaveKeyOut.hidden() == true and wk.args.weaveKey2OutDown.hidden() == true
  and wk.args.weaveKey2InTitle.hidden() == true and wk.args.weaveKey2FillHeader.hidden() == true and wk.args.weaveKey2Pad.hidden() == true
  and wk.args.weaveKeyMacroUp.hidden() == false and wk.args.bodiesHeader.hidden() == false, "one-key style: the two-key cards and rows hide")
wk.args.weaveKeyStyle.set(nil, "two")
ok(p.weaveKeyStyle == "two" and wk.args.weaveKeyOut.hidden() == false and wk.args.weaveKeyMacroUp.hidden() == true
  and wk.args.weaveKeyMovePad.hidden() == true and wk.args.bodiesHeader.hidden() == true and wk.args.weaveKey2OutTitle.hidden() == false, "two-key style: the one-key card and the one-key pad switch hide")
ok(wk.args.weaveKey2OutDown.get() == Nock.WeaveKey.Stock2().outdown and not wk.args.weaveKey2OutDown.name():find("edited", 1, true), "a box shows stock while unset, unmarked")
wk.args.weaveKey2InUp.set(nil, "/cast Frost Trap")
ok(p.weaveKey2InUp == "/cast Frost Trap" and wk.args.weaveKey2InUp.name():find("(edited)", 1, true), "typing stores the body verbatim and marks the box edited")
wk.args.weaveKey2FillTrap.func()
ok(p.weaveKey2InUp == "/cast Immolation Trap" and p.weaveKey2InDown == nil and p.weaveKey2OutDown == nil and p.weaveKey2OutUp == nil, "quick fill With trap: stock plus the trap on the in release")
wk.args.weaveKey2FillEmpty.func()
ok(p.weaveKey2InDown == "" and p.weaveKey2InUp == "" and p.weaveKey2OutDown == "" and p.weaveKey2OutUp == "", "quick fill Empty: four blank bodies")
wk.args.weaveKey2FillStock.func()
ok(p.weaveKey2InDown == nil and p.weaveKey2InUp == nil and p.weaveKey2OutDown == nil and p.weaveKey2OutUp == nil, "quick fill Stock: all four unset")
ok(wk.args.weaveKey2Pad.get() == true and wk.args.weaveKey2PadNote.name():find("/click MovePadForward", 1, true), "movement pad on by default; the note shows the line Nock adds")
wk.args.weaveKey2Pad.set(nil, false)
ok(p.weaveKey2Pad == false and wk.args.weaveKey2PadNote.name():find("run on W", 1, true), "pad off: stored, and the note says you run yourself")
wk.args.weaveKey2Pad.set(nil, true)
ok(p.weaveKey2Pad == true, "pad back on")
do
  local W = Nock.OptionsWalk
  local m = W and W.Meta and W.Meta(wk.args.weaveKey2FillHeader)
  ok(not W or (m and m.segments and m.segments.options[2][3] == "weaveKey2FillTrap"), "the quick fill card carries its segments")
end
p.weaveKey, p.weaveKeyOut = "E", nil
wk.args.weaveKeyOut.set(nil, "E")
ok(p.weaveKeyOut == nil, "the out key refuses the in key's key")
wk.args.weaveKeyOut.set(nil, "SHIFT-E")
ok(p.weaveKeyOut == "SHIFT-E", "out key stored")
wk.args.weaveKey.set(nil, "SHIFT-E")
ok(p.weaveKey == "E", "and the in key refuses the out key's key")
p.weaveKeyStyle, p.weaveKeyOut, p.weaveKey, p.weaveKeyEnabled, p.weaveKey2Pad = nil, nil, nil, false, nil

-- Utilities -> Key binds (Forever/KeyBinds.lua): the list card with the
-- editor rows bound to the selected bind.
do
  local sent = 0
  local was = Nock.SendMessage
  Nock.SendMessage = function(_, m) if m == "NOCK_KEYBINDS_CHANGED" then sent = sent + 1 end end
  _G.GetBindingAction = _G.GetBindingAction or function() return "" end
  Nock.Print = Nock.Print or function() end
  dofile("Forever/KeyBinds.lua")
  local KB = Nock.KeyBinds
  p.keyBinds = {}
  KB.selected = 1
  F.Apply(opts)
  local kb = nodeAt(opts, "utilities.keyBinds")
  ok(kb and kb.type == "group" and kb.name == "Binds / Grounded", "the page is called Binds / Grounded in the menu")
  local a = kb and kb.args or {}
  for _, k in ipairs({ "kbHeader", "kbNew", "kbName", "kbKey", "kbConflict", "kbDown", "kbUp", "kbDuplicate", "kbDelete", "kbStatus" }) do
    ok(a[k] ~= nil, "row " .. k)
  end
  ok(a.kbFill == nil and a.kbEmpty == nil, "no Start from: a bind always starts empty")
  ok(a.kbPadClash ~= nil and a.kbPadClash.hidden() == true, "pad clash row: hidden with no bind")
  local Wm = Nock.OptionsWalk
  ok(Wm.Meta(a.kbHeader) and Wm.Meta(a.kbHeader).board == "keybinds", "the card is the key binds board")
  ok(a.kbName.hidden() == true and a.kbNew.hidden ~= true, "empty: the editor hides, New stays")
  a.kbNew.func()
  ok(#p.keyBinds == 1 and a.kbName.hidden() == false and sent >= 1, "New makes a bind and shows the editor")
  ok(p.keyBinds[1].down == "" and p.keyBinds[1].up == "", "a new bind starts empty")
  a.kbDown.set(nil, "/cast Raptor Strike")
  ok(p.keyBinds[1].down == "/cast Raptor Strike", "typing stores the press body")
  a.kbDown.set(nil, string.rep("x", 256))
  ok(p.keyBinds[1].down == "/cast Raptor Strike", "a 256-character body is refused")
  a.kbDown.set(nil, string.rep("x", 255))
  ok(#p.keyBinds[1].down == 255, "255 characters are stored")
  a.kbKey.set(nil, "SHIFT-E")
  ok(p.keyBinds[1].key == "SHIFT-E" and a.kbKey.get() == "SHIFT-E", "the key is stored")
  a.kbNew.func()
  ok(KB.selected == 2, "New selects the new bind")
  a.kbKey.set(nil, "SHIFT-E")
  ok(p.keyBinds[2].key == nil, "a key bind 1 holds is refused for bind 2")
  p.weaveKey = "G"
  a.kbKey.set(nil, "G")
  ok(p.keyBinds[2].key == nil, "the weave key's key is refused")
  p.weaveKey = nil
  p.weaveKeyStyle, p.weaveKeyOut = "two", "H"
  a.kbKey.set(nil, "H")
  ok(p.keyBinds[2].key == nil, "two keys: the out key's key is refused")
  p.weaveKeyStyle = "one"
  a.kbKey.set(nil, "H")
  ok(p.keyBinds[2].key == "H", "one key: the unused out key does not block")
  p.weaveKeyStyle, p.weaveKeyOut, p.keyBinds[2].key = nil, nil, nil
  a.kbDelete.func()
  ok(#p.keyBinds == 1 and KB.selected == 1, "Delete removes it and selects the neighbour")
  a.kbDelete.func()
  ok(#p.keyBinds == 0 and a.kbName.hidden() == true, "Delete the last one: the editor hides")
  -- the weave key refuses a key a bind holds (both overrides on one key fight)
  p.keyBinds = { { name = "Mine", key = "SHIFT-Q", down = "", up = "" } }
  p.weaveKeyEnabled, p.weaveKey = true, nil
  wk.args.weaveKey.set(nil, "SHIFT-Q")
  ok(p.weaveKey == nil, "the weave key refuses a bind's key")
  wk.args.weaveKey.set(nil, "SHIFT-R")
  ok(p.weaveKey == "SHIFT-R", "a free key is taken")
  p.weaveKeyStyle = "two"
  wk.args.weaveKeyOut.set(nil, "SHIFT-Q")
  ok(p.weaveKeyOut == nil, "the out key refuses a bind's key")
  p.weaveKeyStyle, p.weaveKeyOut = nil, nil
  p.weaveKey, p.weaveKeyEnabled, p.keyBinds = nil, false, {}
  Nock.SendMessage = was
end

print(("options_forever: %d passed, %d failed"):format(pass, fail))
os.exit(fail == 0 and 0 or 1)
