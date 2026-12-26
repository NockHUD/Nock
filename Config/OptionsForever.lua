-- Config/OptionsForever.lua
-- WoW Forever allowlist for the settings tree: keeps General, the React page
-- (as "Nock HUD") and Profiles, and drops every family, tab and row whose
-- module or feed does not exist on Forever. Loaded by Nock_Camelot.toc only.

local Nock = LibStub("AceAddon-3.0"):GetAddon("Nock")
local F = {}
Nock.OptionsForever = F

-- Top-level families that survive. Everything else at the root goes.
F.FAMILIES = { general = true, hud = true, profiles = true, alerts = true, quickstarts = true, utilities = true, ammo = true }
-- Families that keep only the listed pages (every other group inside goes):
-- Utilities is the TBC toolbox (practice, mailbox, weave binds, ...); only
-- the Quality of life page has a feed on Forever (Modules/QoL.lua), plus the
-- Forever-only Aspect ring, Tracking wheel and Camera flip pages added below.
F.KEEP_PAGES = { utilities = { qol = true, aspectRing = true, cameraFlip = true, trackingWheel = true, weaveKey = true, keyBinds = true } }

-- Dotted args paths removed inside the surviving families. A trailing `*`
-- matches every key with that prefix (same convention as OptionsLayout rows).
-- Each entry names the module or feed that is missing on Forever in M1.
F.DROP = {
  -- Alerts: the aggro flash runs on own threat state (plain in combat) and
  -- the warnings page builds from Forever/Warnings.lua's own catalog;
  -- helpers and sounds return later (the eating pill's rows move to their
  -- own page first, F.EatingPillPage). No DO NOT RELEASE banner on Forever.
  "alerts.helpers", "alerts.warnings.settings.noReleasePreview",
  -- Sounds: only the Range tab has a Forever feed (Forever/RangeCues.lua).
  "alerts.sounds.deadZone", "alerts.sounds.warnings", "alerts.sounds.weave", "alerts.sounds.other",
  -- HUD family: one HUD only, no mode switching.
  "hud.classic", "hud.fluffy", "hud.hudMode", "hud.react.hudMode", "hud.react.useLook",
  -- React bars: no clip model (no wind-up feed, haste secret in combat), no
  -- papers. The delay readout stays: Forever/SwingTimer feeds autoDelay.
  "hud.react.tabBars.grpEngine",
  -- Cooldown Grid: no consumables row (Forever/Spells.lua ROWS has no
  -- whenActive row), no Kill Command tile, and neither the action-bar glow
  -- (Modules/ActionGlow.lua) nor the weave coach loads on Forever.
  "hud.react.tabGrid.reactConsumablesAlways", "hud.react.tabGrid.reactKcProcGlow",
  "hud.react.tabGrid.reactRaptorGoGlow", "hud.react.tabGrid.kcActionBarGlow", "hud.react.tabGrid.kcHeader",
  "hud.react.tabBars.reactShowBrackets", "hud.react.tabBars.reactShowClipTicks",
  "hud.react.tabBars.reactShowGcdDivider", "hud.react.tabBars.reactShowNotation",
  -- The buff row tab lists TBC buffs (M3b). The range tab holds only the
  -- finding-ladder style, which has no feed on Forever (the three-zone
  -- finder needs no setting); the range bar's own rows live in Size & Skin.
  "hud.react.tabBuff", "hud.react.tabRange",
  -- Size & Elements: the Auto Shot wind-up row is back. The client grew a
  -- wind-up (2026-10) but raises no cast edge for it (probe 2026-10-16: no
  -- START, UnitCastingInfo nil); Forever/CastBar MODELS the record from the
  -- stop-gated measurement (Forever/SwingTimer) once W is known. The corners
  -- and the range bar came back with M3a; the melee-bar takeover and its
  -- preview with the weave helper (spec 2026-09-28).
  -- Skin: the Steady/Multi clip ticks (no clip model, and neither spell is
  -- in the game yet), brackets and the GCD divider go; the wind-up pair
  -- stays (reworded below: on Forever it is the stop-by edge).
  "hud.react.tabSkin.reactBracketWidth", "hud.react.tabSkin.reactColorBracket",
  "hud.react.tabSkin.reactColorGcdDivider", "hud.react.tabSkin.reactGcdDividerWidth",
  "hud.react.tabSkin.reactTickSteadyWidth", "hud.react.tabSkin.reactColorTickSteady",
  "hud.react.tabSkin.reactTickMultiWidth", "hud.react.tabSkin.reactColorTickMulti",
  -- Sharing: the Weave Bind macros are TBC's; Forever's weave key has its own
  -- keys, which the switch never touched.
  "profiles.sharing.grpShare.shareWithMacros",
  -- General: no cast bar, no setup check, no HUD-mode look, no profiler.
  "general.grpCastBar", "general.grpSetup", "general.grpLook",
  "general.perfPanel",
  -- The cooldown board replaces the per-row lists, the custom list and the
  -- ID form on Forever (UI/Settings_CooldownBoard.lua).
  "hud.react.tabGrid.gridNote", "hud.react.tabGrid.rcd_*", "hud.react.tabGrid.rcustHeader",
  "hud.react.tabGrid.rcust_*", "hud.react.tabGrid.addHeader", "hud.react.tabGrid.addType",
  "hud.react.tabGrid.addId", "hud.react.tabGrid.addProc", "hud.react.tabGrid.addLabel",
  "hud.react.tabGrid.addBtn",
}

-- A string renames the node; a table sets name and desc.
F.RENAME = {
  ["hud.react"] = "Nock HUD",
  -- The family intro is a description node; only the QoL page survives.
  ["utilities.intro"] = { name = "Quality-of-life helpers (what happens at a vendor, the full-screen glow, the camera and world switches the game hides), the aspect ring and the tracking wheel." },
  ["hud.react.tabBars.showWindupMark"] = {
    name = "Wind-up mark",
    desc = "The mark on the Auto Shot bar where the shot's wind-up begins. Be standing still by then: the bow cannot wind up on the move, and a stop made past the mark holds the shot until one wind-up after you stand. A fixed share of the bar, so it stays put and only the bar's speed changes with haste. Read from your own pulls: Auto Shot pressed on an empty bar, standing still, fires one wind-up later; the mark steps to the median of those reads and otherwise holds.",
  },
  ["hud.react.tabSkin.autoMarksHeader"] = "Wind-up mark",
  -- The wind-up on the cast bar: modelled from the measured wind-up here
  -- (Forever/CastBar). The inverse auto bar already paints the same window
  -- as its second phase, so with that bar on this is a double; the switch
  -- sits in Simple mode for that reason (user, 2026-10-16).
  ["hud.react.tabSize.reactShowAutoShotCast"] = {
    name = "Auto Shot wind-up on cast bar",
    desc = "The wind-up before each Auto Shot drawn on the cast bar, from the same wind-up as the mark. Off if you run the inverse auto bar: its second phase is the same window and the two would double up.",
  },
  ["hud.react.tabSize.reactShowRangeBar"] = {
    name = "Range Finder",
    desc = "The range ladder: every distance bracket from melee to out of range, the target's bracket lit.",
  },
  ["hud.react.tabSkin.reactTickWindupWidth"] = {
    name = "Wind-up mark width",
    desc = "Width of the wind-up mark on the Auto Shot bar, in real screen pixels (independent of your UI scale).",
  },
  ["hud.react.tabSkin.reactColorTickWindup"] = {
    name = "Wind-up mark",
    desc = "The mark where the next Auto Shot's wind-up begins: stop moving before it, or the shot waits one wind-up after you stand still.",
  },
}

-- Rows tagged Advanced by the shared rules that are the plain feature switch
-- on Forever (one HUD, one mark): untagged so Simple mode reaches them.
F.SIMPLE = { "hud.react.tabBars.showWindupMark", "hud.react.tabSize.reactShowAutoShotCast" }

-- Table cards keep their line labels in the layout spec (Config/
-- OptionsLayoutData.lua), not on the option nodes, so RENAME cannot reach
-- them; per card, old line label -> new. Lines whose options were dropped
-- vanish on their own (Core/OptionsWalk skips a line with no cell).
F.TABLE_LINES = {
}

local function nodeAt(root, path)
  local node = root
  for seg in path:gmatch("[^%.]+") do
    node = node.args and node.args[seg]
    if type(node) ~= "table" then return nil end
  end
  return node
end

local function dropPath(root, path)
  local parentPath, key = path:match("^(.*)%.([^%.]+)$")
  local parent = parentPath and nodeAt(root, parentPath) or root
  if not (parent and parent.args) then return end
  local prefix = key:match("^(.-)%*$")
  if prefix then
    for k in pairs(parent.args) do
      if type(k) == "string" and k:sub(1, #prefix) == prefix then parent.args[k] = nil end
    end
  else
    parent.args[key] = nil
  end
end

-- Utilities -> Aspect ring (Forever/AspectRing.lua): the key and the dial.
-- Forever-only, so it is built here rather than in the shared Options.lua.
-- The cards split at the two headers. Every change is saved to the profile
-- and announced with NOCK_ASPECT_RING_CONFIG; the ring does the rest.
local DIRECTIONS = { "Up", "Up-right", "Down-right", "Down", "Down-left", "Up-left" }

local function ringProfile() return Nock.db.profile end
local function ringChanged() Nock:SendMessage("NOCK_ASPECT_RING_CONFIG") end

-- aspect key -> the name shown in the dropdown: the localized spell name
-- without the prefix every aspect shares ("Cheetah"); the key itself while
-- the client has not resolved the names.
local function aspectLabels()
  local S = Nock.Spells
  local byKey = Nock.AspectRingIdByKey()
  local full = {}
  for i, key in ipairs(S.ASPECT_RING) do
    local n = Nock.API and Nock.API.SpellName and Nock.Flavor.Plain(Nock.API.SpellName(byKey[key]))
    full[i] = type(n) == "string" and n or nil
  end
  local short = Nock.AspectRingShortNames(full)
  local out = {}
  for i, key in ipairs(S.ASPECT_RING) do
    out[key] = short[i] or (key:sub(1, 1):upper() .. key:sub(2))
  end
  return out
end

function F.AspectRingPage()
  local args = {
    intro = {
      type = "description", order = 1, fontSize = "medium",
      name = "Hold the key for a ring of your aspects at the cursor: flick toward one and let go to cast it, in or out of combat. Letting go in the middle casts nothing.\n",
    },
    keyHeader = { type = "header", name = "Key", desc = "The key that opens the ring.", order = 10 },
    aspectRingKey = {
      type = "keybinding", name = "Aspect ring key", order = 11,
      desc = "The key to hold for the ring. It can also be set in the game's Key Bindings window under Nock; when both are set, this one wins. A change made in combat applies when combat ends.",
      get = function() return ringProfile().aspectRingKey or "" end,
      set = function(_, v)
        ringProfile().aspectRingKey = (type(v) == "string" and v ~= "") and v or nil
        ringChanged()
      end,
    },
    dialHeader = { type = "header", name = "Dial", desc = "Which aspect sits in each direction; picking one that is already placed swaps the two.", order = 20 },
    aspectRingDefault = {
      type = "execute", name = "Default layout", order = 21,
      desc = "Hawk up, Cheetah down, the rest clockwise: Monkey, Wild, Pack, Beast.",
      func = function() ringProfile().aspectRingOrder = nil; ringChanged() end,
    },
    aspectRingScale = {
      type = "range", name = "Ring size", order = 20.5, isPercent = true,
      desc = "How large the ring draws; the cancel circle in the middle grows with it.",
      min = 0.75, max = 2, step = 0.05,
      get = function() return Nock.AspectRingScale(ringProfile()) end,
      set = function(_, v) ringProfile().aspectRingScale = v; ringChanged() end,
    },
  }
  for i, dir in ipairs(DIRECTIONS) do
    args["aspectRingDir" .. i] = {
      type = "select", name = dir, order = 21 + i,
      desc = ("The aspect a flick %s casts."):format(dir == "Up" and "up" or dir == "Down" and "down" or ("to the " .. dir:lower())),
      values = aspectLabels,
      sorting = Nock.Spells.ASPECT_RING,
      get = function() return Nock.AspectRingOrder(ringProfile().aspectRingOrder)[i] end,
      set = function(_, key)
        ringProfile().aspectRingOrder = Nock.AspectRingSwap(Nock.AspectRingOrder(ringProfile().aspectRingOrder), i, key)
        ringChanged()
      end,
    }
  end
  return { type = "group", name = "Aspect ring", order = 12, args = args }
end

-- Utilities -> Tracking wheel (Forever/TrackingWheel.lua): the aspect ring's
-- mechanism for the eight Track spells; the key and the size. The order is
-- fixed (Beasts up, then clockwise), so there is no dial.
local function wheelChanged() Nock:SendMessage("NOCK_TRACKING_WHEEL_CONFIG") end

function F.TrackingWheelPage()
  local args = {
    intro = {
      type = "description", order = 1, fontSize = "medium",
      name = "Hold the key for a wheel of your Track spells at the cursor: flick toward one and let go to switch to it, in or out of combat. Letting go in the middle changes nothing. Beasts sit up, then clockwise: Humanoids, Undead, Demons, Dragonkin, Elementals, Giants, Hidden. The Wrong tracking warning (Alerts → Warnings → Combat) tells you when your target wants another one.\n",
    },
    keyHeader = { type = "header", name = "Key", desc = "The key that opens the wheel.", order = 10 },
    trackingWheelKey = {
      type = "keybinding", name = "Tracking wheel key", order = 11,
      desc = "The key to hold for the wheel. It can also be set in the game's Key Bindings window under Nock; when both are set, this one wins. A change made in combat applies when combat ends.",
      get = function() return ringProfile().trackingWheelKey or "" end,
      set = function(_, v)
        ringProfile().trackingWheelKey = (type(v) == "string" and v ~= "") and v or nil
        wheelChanged()
      end,
    },
    sizeHeader = { type = "header", name = "Size", desc = "How large the wheel draws.", order = 20 },
    trackingWheelScale = {
      type = "range", name = "Wheel size", order = 21, isPercent = true,
      desc = "How large the wheel draws; the cancel circle in the middle grows with it.",
      min = 0.75, max = 2, step = 0.05,
      get = function() return Nock.TrackingWheelScale(ringProfile()) end,
      set = function(_, v) ringProfile().trackingWheelScale = v; wheelChanged() end,
    },
    autoHeader = { type = "header", name = "Automatic", desc = "Let Nock switch the tracking for you.", order = 30 },
    trackingAutoSwitch = {
      type = "toggle", name = "Switch tracking to my target", order = 31, width = "full",
      desc = "When you target something hostile out of combat, switch to the Track spell its creature type wants.\n\n• Needs points in Improved Tracking, and the Track spell learned\n• One switch per target: a tracking you pick by hand afterwards stays\n• Never in combat (each switch is a cast); a target picked mid-fight gets its tracking when combat ends\n• Not while casting, stealthed or Shadowmelded\n• In dungeons and raids too: the game hides creature types there, so Nock works them out (see Detect hidden types below); the switch waits for the answer",
      get = function() return ringProfile().trackingAutoSwitch == true end,
      set = function(_, v) ringProfile().trackingAutoSwitch = v and true or false end,
    },
    detectHeader = { type = "header", name = "Hidden types", desc = "How Nock works out a target's type where the game hides it (dungeons and raids).", order = 40 },
    trackingDetectHidden = {
      type = "toggle", name = "Detect hidden types", order = 41, width = "full",
      desc = "In dungeons and raids, work out the creature type the game hides, silently: a Beast-only spell's range, items that only work on one type, and the mob's model. The Wrong tracking warning, the automatic switch and the Switch tracking key all use it.\n\nDetection from AppelSwingsForever, with Appel's permission.",
      get = function() return ringProfile().trackingDetectHidden ~= false end,
      set = function(_, v) ringProfile().trackingDetectHidden = v and true or false end,
    },
    trackingAskChat = {
      type = "toggle", name = "Ask by chat", order = 42, width = "full",
      desc = "When the silent checks can't tell (mostly Demons and Giants), ask the game for the mob's name: a whisper to yourself that only you see (Nock hides it from your chat), or a /point emote, which players near you do see.\n\n• Only with the automatic switch on, or when you press the Switch tracking key\n• Never during a boss encounter (the game blocks it)\n• At most 5 whispers in 10 seconds",
      disabled = function() return ringProfile().trackingDetectHidden == false end,
      get = function() return ringProfile().trackingAskChat ~= false end,
      set = function(_, v) ringProfile().trackingAskChat = v and true or false end,
    },
    pressHeader = { type = "header", name = "Switch on a key", desc = "Switch to what your target wants when you choose.", order = 50 },
    pressInfo = {
      type = "description", order = 51, fontSize = "medium",
      name = "Bind \"Switch tracking to target\" in the game's Key Bindings window under Nock, or use /nock track in a macro. It works in combat too (a switch costs a global cooldown) and waits for a cast to finish. /nock trackdiag shows what each check answered.",
    },
  }
  return { type = "group", name = "Tracking wheel", order = 13, args = args }
end

-- Utilities -> Camera flip (Forever/CameraFlip.lua): its own page, it is not
-- a HUD element. Headers render as cards; profile keys cameraFlipEnabled /
-- cameraFlipGate / cameraFlipAutoFace, the setup window and the macros copybox.
function F.CameraFlipPage()
  local function CF() return Nock:GetModule("CameraFlip", true) end
  local function styleWrong()
    local get = (_G.C_CVar and _G.C_CVar.GetCVar) or _G.GetCVar
    return tostring(get and get("cameraSmoothStyle") or "?") ~= "0"
  end
  local args = {
    intro = {
      type = "description", order = 1, fontSize = "medium",
      name = "Weave with the camera fixed on the target: on the melee hit your character turns away and runs out toward the camera, on the shot it turns back. The camera itself never moves. Two macro lines drive it; the turn only happens where you allow it.\n",
    },
    turnsHeader = { type = "header", name = "Turns", desc = "When a weave may turn you.", order = 10 },
    cameraFlipEnabled = {
      type = "toggle", name = "Camera flip", order = 11, width = "full",
      desc = "Turn away on the melee hit and back for the shot.\nNeeds the camera set up once (below) and the two macro lines. While this is off the lines do nothing, so they can stay in your macros.",
      get = function() return Nock.db.profile.cameraFlipEnabled == true end,
      set = function(_, v) Nock.db.profile.cameraFlipEnabled = v and true or false end,
    },
    cameraFlipGate = {
      type = "select", name = "Where", order = 12, width = 1.1,
      desc = "Everywhere, only in a group, or only in a raid. Out in the world a weave then just casts.",
      values = { solo = "Everywhere", party = "Party and raid", raid = "Raid only" },
      sorting = { "solo", "party", "raid" },
      disabled = function() return Nock.db.profile.cameraFlipEnabled ~= true end,
      get = function() return Nock.db.profile.cameraFlipGate or "raid" end,
      set = function(_, v) Nock.db.profile.cameraFlipGate = v end,
    },
    cameraFlipAutoFace = {
      type = "toggle", name = "Turn back when in range", order = 13, width = "full",
      desc = "On the way out, turn back as soon as Auto Shot reaches the target again and you let go of the movement key, without waiting for the shot key. Never while you are still running: a turn under a held key would run you straight back in. The macro's face line stays as the fallback.",
      disabled = function() return Nock.db.profile.cameraFlipEnabled ~= true end,
      get = function() return Nock.db.profile.cameraFlipAutoFace ~= false end,
      set = function(_, v) Nock.db.profile.cameraFlipAutoFace = v and true or false end,
    },
    cameraHeader = { type = "header", name = "Camera", desc = "The reversed view the turn needs, and the macros.", order = 20 },
    cameraFlipSetup = {
      type = "execute", name = "Set up camera", order = 21, width = 1.0,
      desc = "Opens the three-step window: camera behind you, turn to face it on a live track, test it. Run it again after changing your zoom or tilt.",
      func = function()
        -- The setup window wants the whole screen (you steer the camera):
        -- close every settings surface first, as the wizard buttons do.
        if Nock.Settings then Nock.Settings:Close() end
        LibStub("AceConfigDialog-3.0"):Close("Nock")
        local blizz = _G.SettingsPanel or _G.InterfaceOptionsFrame
        if blizz and blizz.IsShown and blizz:IsShown() and _G.HideUIPanel then _G.HideUIPanel(blizz) end
        local m = CF(); if m and m.CameraSetup then m:CameraSetup() end
      end,
    },
    cameraFlipMacros = {
      type = "execute", name = "Show macros", order = 22, width = 1.0,
      desc = "Both macros with their camera lines, in a window you can copy from.",
      func = function() local m = CF(); if m and m.ShowMacros then m:ShowMacros() end end,
    },
    cameraFlipStyle = {
      type = "execute", name = "Fix camera following style", order = 23, width = 1.4,
      desc = "The turn needs Camera Following Style at \"Never adjust camera\". This sets it; the same setting lives on the Quality of life page.",
      hidden = function() return not styleWrong() end,
      func = function()
        local set = (_G.C_CVar and _G.C_CVar.SetCVar) or _G.SetCVar
        if set then set("cameraSmoothStyle", "0") end
      end,
    },
    styleNote = {
      type = "description", order = 24, fontSize = "small",
      name = function() return styleWrong() and "|cffff9900Camera Following Style is not Never adjust: the camera fights every turn.|r" or "Camera Following Style: Never adjust." end,
    },
  }
  return { type = "group", name = "Camera flip", order = 13, args = args }
end

-- Utilities -> Weave key (Forever/WeaveKey.lua): the optional weave key
-- beside the macro way, one-key or two-key style. The TBC Weave Bind page's
-- shape: mode, key(s), the bodies as text with resets, the pad switch.
-- Profile keys weaveKeyEnabled / weaveKeyStyle / weaveKey / weaveKeyOut /
-- weaveKeyMacroDown / weaveKeyMacroUp / weaveKey2*.
function F.WeaveKeyPage()
  local function WK() return Nock.WeaveKey end
  local function WM() return Nock.WeaveMacro end
  local function p() return Nock.db.profile end
  local function changed() Nock:SendMessage("NOCK_WEAVEKEY_CHANGED") end
  local function off() return p().weaveKeyEnabled ~= true end
  local function body(which)
    local d, u = WK().Bodies(p())
    return which == "down" and d or u
  end
  local function two() return WK().Style(p()) == "two" end
  local function notTwo() return not two() end
  local function body2(slot) return WK().Bodies2(p())[slot] end
  -- A key the weave key may take: not chat or the game menu, and in the
  -- two-key style not the other weave key (the later binding would
  -- silently replace the earlier one).
  local function keyAllowed(v, other)
    if not v or v == "" then return true end
    local action = GetBindingAction and GetBindingAction(v)
    if action == "OPENCHAT" or action == "OPENCHATSLASH" or action == "TOGGLEGAMEMENU" then
      Nock:Print(("Weave key: refusing to override the '%s' key, you would lose chat or the game menu."):format(_G["BINDING_NAME_" .. action] or action))
      return false
    end
    if two() and other and other ~= "" and v == other then
      Nock:Print("Weave key: the in key and the out key cannot be the same key.")
      return false
    end
    -- Utilities > Key binds: two override bindings on one key fight.
    local KB = Nock.KeyBinds
    local owner = KB and KB.KeyOwner(KB.List(p()), v, nil, nil)
    if owner then
      Nock:Print(("Weave key: %s is already the key of the bind \"%s\" (Utilities > Key binds)."):format(v, owner:sub(6)))
      return false
    end
    return true
  end
  local args = {
    intro = {
      type = "description", order = 1, fontSize = "medium",
      name = "Two ways to weave. Macros: your own Raptor Strike and Auto Shot macros with the camera lines, W does the running. Weave key: Nock's key does the running. One key: hold to run in, let go to strike, hold to run out, let go to shoot. Two keys: one key runs you in with Raptor Strike queued, the other kicks, turns and runs you out, and its release shoots. All of them use the melee bar's words and the camera flip.\n",
    },
    modeHeader = { type = "header", name = "Keys", desc = "The mode, the style and the keys.", order = 10 },
    weaveKeyStyle = {
      type = "select", name = "Style", order = 11.5, width = 1.1,
      desc = "One key carries the whole weave on its two edges. Two keys split it: an in key (run in, Raptor Strike) and an out key (Strider Kick, turn, run out; its release shoots).",
      values = { one = "One key", two = "Two keys" },
      sorting = { "one", "two" },
      disabled = off,
      get = function() return WK().Style(p()) end,
      set = function(_, v) p().weaveKeyStyle = (v == "two") and "two" or "one"; changed() end,
    },
    weaveKeyOut = {
      type = "keybinding", name = "Out key", order = 12.5,
      desc = "The key for the way out: press it in melee after the hit, hold while you run out, let go to shoot. Mouse buttons work too. Also under Nock in the game's Key Bindings.",
      disabled = off, hidden = notTwo,
      get = function() return p().weaveKeyOut or "" end,
      set = function(_, v)
        if not keyAllowed(v, p().weaveKey) then return end
        p().weaveKeyOut = (type(v) == "string" and v ~= "") and v or nil
        changed()
      end,
    },
    weaveKeyEnabled = {
      type = "toggle", name = "Weave with Nock's key", order = 11, width = "full",
      desc = "Hold to run in, let go to strike, hold to run out, let go to shoot. Wants the camera flip on: without it the second hold runs you toward the target. Off, nothing is bound and your macros work as before.",
      get = function() return p().weaveKeyEnabled == true end,
      set = function(_, v) p().weaveKeyEnabled = v and true or false; changed() end,
    },
    weaveKey = {
      type = "keybinding", name = function() return two() and "In key" or "Weave key" end, order = 12,
      desc = "The key to hold. Mouse buttons work too: click the box, then press the button. It overrides the key's normal action while the mode is on; a change made in combat applies when combat ends. Also under Nock in the game's Key Bindings.",
      disabled = off,
      get = function() return p().weaveKey or "" end,
      set = function(_, v)
        if not keyAllowed(v, p().weaveKeyOut) then return end
        p().weaveKey = (type(v) == "string" and v ~= "") and v or nil
        changed()
      end,
    },
    weaveKeyNote = {
      type = "description", order = 13, fontSize = "small",
      name = function()
        local CF = Nock.CameraFlip
        if off() then return "" end
        if not _G.MovePadForward and not (WK() and WK().LoadPad and WK():LoadPad()) then
          return "|cffff9900The Movement Pad is not available on this client: the key cannot run you.|r"
        end
        if CF and CF.Enabled and not CF.Enabled(p()) then
          return two() and "|cffff9900Camera flip is off: the out key runs you toward the target. Utilities > Camera flip.|r"
            or "|cffff9900Camera flip is off: the second hold runs you toward the target. Utilities > Camera flip.|r"
        end
        if two() and (p().weaveKeyOut or "") == "" then
          return "|cffff9900No out key is set: the in key works alone, nothing runs you out.|r"
        end
        local KB = Nock.KeyBinds
        local clash = KB and KB.PadClashes and WK().OwnsPad(p()) and KB.PadClashes(KB.List(p())) or {}
        if #clash > 0 then
          return ("|cffff9900The key bind \"%s\" clicks the Movement Pad: in a fight that turns the weave keys around (press stops, release runs) until combat ends.|r"):format(clash[1])
        end
        return "Camera flip on, Movement Pad loaded."
      end,
    },
    bodiesHeader = { type = "header", name = "What the key runs", desc = "The press body and the release body, yours to edit.", order = 20, hidden = two },
    weaveKeyMovePad = {
      type = "toggle", name = "Movement pad", order = 12.7, width = "full",
      desc = "Keep /click MovePadForward at the top of both bodies: the press starts the run, the release stops it. Off, the key only casts and you run on W.",
      disabled = off, hidden = two,
      get = function() return WM().HasMovePad(body("down")) or WM().HasMovePad(body("up")) end,
      set = function(_, v)
        local d, u = WK().Bodies(p())
        if v then
          p().weaveKeyMacroDown, p().weaveKeyMacroUp = WM().WithMovePad(d, WK().PAD_LINE), WM().WithMovePad(u, WK().PAD_LINE)
        else
          p().weaveKeyMacroDown, p().weaveKeyMacroUp = WM().WithoutMovePad(d), WM().WithoutMovePad(u)
        end
        changed()
      end,
    },
    weaveKeyMacroDown = {
      type = "input", order = 22, width = "full", multiline = 3,
      name = function() return "Press" .. (WK().IsStock(body("down"), WK().STOCK_DOWN) and "" or "  (edited)") end,
      desc = "Runs on the key press. A cast here would go off before you arrive; keep it to the pad line.",
      disabled = off, hidden = two,
      get = function() return body("down") end,
      set = function(_, v) p().weaveKeyMacroDown = v or ""; changed() end,
    },
    weaveKeyResetDown = {
      type = "execute", name = "Reset press", order = 23, width = 0.8,
      desc = "Back to the stock press body.",
      hidden = two,
      disabled = function() return off() or WK().IsStock(body("down"), WK().STOCK_DOWN) end,
      func = function() p().weaveKeyMacroDown = nil; changed() end,
    },
    weaveKeyMacroUp = {
      type = "input", order = 23.5, width = "full", multiline = 6,
      name = function() return "Release" .. (WK().IsStock(body("up"), WK().STOCK_UP) and "" or "  (edited)") end,
      desc = "Runs when you let go. The stock order matters: Raptor Strike before /startattack (the ready swing must carry it), !Auto Shot as the last attack line (it wins the attack state). NockCamFlip() arms the turn away, NockCamFace() turns you back at range.",
      disabled = off, hidden = two,
      get = function() return body("up") end,
      set = function(_, v) p().weaveKeyMacroUp = v or ""; changed() end,
    },
    weaveKeyResetUp = {
      type = "execute", name = "Reset release", order = 23.7, width = 0.8,
      desc = "Back to the stock release body.",
      hidden = two,
      disabled = function() return off() or WK().IsStock(body("up"), WK().STOCK_UP) end,
      func = function() p().weaveKeyMacroUp = nil; changed() end,
    },
    otherHeader = { type = "header", name = "Around it", desc = "The red error text the failing lines print, and the report.", order = 30 },
    weaveKeyErrors = {
      type = "toggle", name = "Hide red error text", order = 31, width = "full",
      desc = "The release body fails a line on purpose wherever you stand (too close, out of range, not ready). This hides the red text; it is the same switch as on the Quality of life page.",
      get = function() return p().qolHideErrors == true end,
      set = function(_, v)
        local m = Nock:GetModule("QoL", true)
        if m and m.SetHideErrors then m.SetHideErrors(v and true or false) else p().qolHideErrors = v and true or false end
      end,
    },
    weaveKeyReport = {
      type = "execute", name = "Show report", order = 32, width = 1.0,
      desc = "The key, both bodies as bound, the pad state and the last edges and casts, in a window you can copy from (/nock weavekey).",
      func = function() local m = Nock:GetModule("WeaveKey", true); if m and m.Command then m:Command("") end end,
    },
  }
  -- The two-key style's macros card: the pad note, a quick fill, then the In
  -- key and the Out key as a titled pair of boxes each. The pad line is
  -- the engine's, never part of the text; the note says what it adds.
  local W = Nock.OptionsWalk
  local function meta(node, key, value) if W and W.SetMeta then W.SetMeta(node, key, value) end end
  local function fill(kind)
    local t = WK().Fill2(kind)
    for _, slot in ipairs(WK().SLOTS2) do p()[WK().PROFILE2[slot]] = t[slot] end
    changed()
  end
  meta(args.modeHeader, "icon", { glyph = "keyboard" })
  args.weaveKey2Pad = {
    type = "toggle", name = "Movement pad", order = 12.7, width = "full",
    desc = "The keys run you through the game's Movement Pad: the first key down starts the run, the last key up stops it. Off, the keys only cast and turn, and you run on W.",
    disabled = off, hidden = notTwo,
    get = function() return WK().Pad2(p()) end,
    set = function(_, v) p().weaveKey2Pad = v and true or false; changed() end,
  }
  args.weaveKey2FillHeader = { type = "header", name = "The macros", order = 24, hidden = notTwo,
    desc = "Four short bodies, one per key edge. Quick fill writes all four; the boxes below are yours to edit." }
  meta(args.weaveKey2FillHeader, "icon", { glyph = "text" })
  meta(args.weaveKey2FillHeader, "segments", { label = "Quick fill", desc = "Replaces all four bodies; edit from there.", options = {
    { "Stock", "Raptor Strike in, Strider Kick out", "weaveKey2FillStock" },
    { "With trap", "stock plus Immolation Trap on the in release", "weaveKey2FillTrap" },
    { "Empty", "four blank bodies, type your own", "weaveKey2FillEmpty" },
  } })
  args.weaveKey2PadNote = {
    type = "description", order = 24.1, fontSize = "small", hidden = notTwo,
    name = function()
      if WK().Pad2(p()) then
        return "Movement pad on: Nock adds " .. WK().PAD_LINE .. " in front of a body on the edge where your run starts or stops (the first key down, the last key up). It is not part of the text below, so the two keys can never leave you running."
      end
      return "Movement pad off: the keys only cast and turn, and you run on W."
    end,
  }
  args.weaveKey2FillStock = { type = "execute", name = "Stock", order = 24.2, hidden = notTwo, disabled = off,
    desc = "All four bodies back to stock: Raptor Strike on the way in, Strider Kick and the turn on the way out, the shot on the last release.",
    func = function() fill("stock") end }
  args.weaveKey2FillTrap = { type = "execute", name = "With trap", order = 24.3, hidden = notTwo, disabled = off,
    desc = "Stock, plus Immolation Trap when you let go of the in key. The trap takes the weave's one global cooldown whenever it is ready, so that weave has no kick.",
    func = function() fill("trap") end }
  args.weaveKey2FillEmpty = { type = "execute", name = "Empty", order = 24.4, hidden = notTwo, disabled = off,
    desc = "All four bodies blank, for lines of your own. The keys still run you while the Movement pad switch is on.",
    func = function() fill("empty") end }
  -- A full-width title row ahead of each pair of boxes. It names the key and
  -- it ends the line before it: sized rows pack onto the previous row's line
  -- wherever they fit, and on the Quickstarts page (rows copied without
  -- their card headers) the boxes paired up with the button before them.
  args.weaveKey2InTitle = { type = "description", order = 25, fontSize = "medium", hidden = notTwo,
    name = "|cffffffffIn key|r  hold on GO IN to run at the target, let go in melee." }
  args.weaveKey2OutTitle = { type = "description", order = 26, fontSize = "medium", hidden = notTwo,
    name = "|cffffffffOut key|r  press after the hit to kick, turn and run out; let go on RELEASE to shoot." }
  local BOX2 = {
    { slot = "indown", key = "weaveKey2InDown", name = "Press (on GO IN)", order = 25.1, lines = 3,
      desc = "Runs when you press the in key. Raptor Strike queues here for the first swing in reach." },
    { slot = "inup", key = "weaveKey2InUp", name = "Release (in melee)", order = 25.2, lines = 3,
      desc = "Runs when you let go of the in key. Empty in the stock flow: a trap or Mongoose Bite here takes the global cooldown the kick needs." },
    { slot = "outdown", key = "weaveKey2OutDown", name = "Press (after the hit)", order = 26.1, lines = 3,
      desc = "Runs when you press the out key, in melee and still facing the target. One global-cooldown ability fits in a weave: put the one you want first, a failed line ahead of it can swallow it. NockCamFlip(true) turns you away at once." },
    { slot = "outup", key = "weaveKey2OutUp", name = "Release (on RELEASE)", order = 26.2, lines = 3,
      desc = "Runs when you let go of the out key. !Auto Shot turns the ranged attack on, NockCamFace() turns you back, and the shot leaves once you face the target." },
  }
  -- Width 1.7: two boxes share a line (press left, release right) instead
  -- of four full-width rows; the names carry the key and the moment because
  -- a clustered row shows no description.
  for _, bx in ipairs(BOX2) do
    args[bx.key] = {
      type = "input", order = bx.order, width = 1.7, multiline = bx.lines,
      name = function() return bx.name .. (WK().IsStock(body2(bx.slot), WK().Stock2()[bx.slot]) and "" or "  (edited)") end,
      desc = bx.desc, disabled = off, hidden = notTwo,
      get = function() return body2(bx.slot) end,
      set = function(_, v) p()[bx.key] = v or ""; changed() end,
    }
  end
  return { type = "group", name = "Weave key", order = 14, args = args }
end

-- Utilities -> Key binds (Forever/KeyBinds.lua): one card drawn as a board
-- (UI/Settings_KeyBinds.lua: the bind list on the left, these rows on the
-- right). Every row edits the SELECTED bind (KeyBinds.selected) and hides
-- while the list is empty, except New. Profile key keyBinds.
local REFUSE_ACTIONS = { OPENCHAT = true, OPENCHATSLASH = true, TOGGLEGAMEMENU = true }

function F.KeyBindsPage()
  local function KB() return Nock.KeyBinds end
  local function p() return Nock.db.profile end
  local function list() return KB().List(p()) end
  local function cur() return list()[KB().selected] end
  local function empty() return cur() == nil end
  local function changed() Nock:SendMessage("NOCK_KEYBINDS_CHANGED") end
  local function say(msg) Nock:Print("Key binds: " .. msg) end
  local function body(which, label)
    return {
      type = "input", multiline = 4, width = "full",
      name = function()
        local b = cur()
        return ("%s  ·  %d / %d"):format(label, #((b and b[which]) or ""), KB().MAX_BODY)
      end,
      desc = which == "down" and "Runs when you push the key." or "Runs when you let go, whether or not the press fired.",
      hidden = empty,
      get = function() local b = cur(); return b and b[which] or "" end,
      set = function(_, v)
        local b = cur(); if not b then return end
        v = v or ""
        if #v > KB().MAX_BODY then
          say(("that macro is %d characters; the game runs at most %d."):format(#v, KB().MAX_BODY))
          return
        end
        b[which] = v
        changed()
      end,
    }
  end
  local args = {
    kbHeader = { type = "header", name = "Key binds", order = 1,
      desc = "One key, two tries: press runs one macro, release runs the other." },
    kbNew = {
      type = "execute", name = "+ New bind", order = 2,
      desc = "Add an empty bind and select it.",
      func = function() KB().selected = KB().New(list()); changed() end,
    },
    kbName = {
      type = "input", name = "Name", order = 10, hidden = empty,
      get = function() local b = cur(); return b and b.name or "" end,
      set = function(_, v)
        local b = cur(); if not b then return end
        v = tostring(v or ""):gsub("^%s+", ""):gsub("%s+$", "")
        b.name = v ~= "" and v or "Untitled bind"
        changed()
      end,
    },
    kbKey = {
      type = "keybinding", name = "Key", order = 11, hidden = empty,
      desc = "The key to press and let go. Mouse buttons work too. It overrides the key's normal action while it's set; a change made in combat applies when combat ends. Right-click to clear.",
      get = function() local b = cur(); return b and b.key or "" end,
      set = function(_, v)
        local b = cur(); if not b then return end
        if type(v) ~= "string" or v == "" then b.key = nil; changed(); return end
        local action = GetBindingAction and GetBindingAction(v)
        if REFUSE_ACTIONS[action] then
          say(("refusing %s: you would lose chat or the game menu."):format(v))
          return
        end
        local owner = KB().KeyOwner(list(), v, KB().selected, p().weaveKey)
        if not owner and p().weaveKeyStyle == "two" and p().weaveKeyOut == v then owner = "weave key" end
        if owner then
          say(("%s is already the %s."):format(v, owner == "weave key" and "weave key" or ("key of \"" .. owner:sub(6) .. "\"")))
          return
        end
        b.key = v
        changed()
      end,
    },
    kbConflict = {
      type = "description", order = 12, fontSize = "small", hidden = empty,
      name = function()
        local b = cur()
        local action = b and b.key and GetBindingAction and GetBindingAction(b.key)
        if type(action) ~= "string" or action == "" or action:find("^CLICK Nock") then return "" end
        local label = _G["BINDING_NAME_" .. action] or action
        return ("|cffd9b866%s is also \"%s\" in the game's Key Bindings. Nock's bind wins while it's set.|r"):format(b.key, label)
      end,
    },
    kbPadClash = {
      type = "description", order = 12.5, fontSize = "small",
      hidden = function()
        local WK = Nock.WeaveKey
        return empty() or not (WK and WK.OwnsPad and WK.OwnsPad(p())) or not KB().ClicksPad(cur())
      end,
      name = "|cffff9900This bind clicks the Movement Pad while the two-key weave key runs it: in a fight that turns the weave keys around (press stops, release runs) until combat ends.|r",
    },
    kbDuplicate = {
      type = "execute", name = "Duplicate", order = 30, hidden = empty,
      desc = "A copy of this bind, without its key.",
      func = function() KB().selected = KB().Duplicate(list(), KB().selected); changed() end,
    },
    kbDelete = {
      type = "execute", name = "Delete", order = 31, hidden = empty,
      desc = "Remove this bind. Its key goes back to its normal action.",
      func = function() KB().selected = KB().Remove(list(), KB().selected); changed() end,
    },
    kbStatus = {
      type = "description", order = 32, fontSize = "small", hidden = empty,
      name = function()
        if KB():Pending() then return "|cffd9b866Waiting for combat to end to apply.|r" end
        return "Saved as you type. Combat edits apply after combat."
      end,
    },
  }
  args.kbDown = body("down", "↓ On press"); args.kbDown.order = 20
  args.kbUp = body("up", "↑ On release"); args.kbUp.order = 21
  local W = Nock.OptionsWalk
  if W and W.SetMeta then
    W.SetMeta(args.kbHeader, "board", "keybinds")
    W.SetMeta(args.kbHeader, "icon", { glyph = "keyboard" })
    W.SetMeta(args.kbHeader, "actions", { "kbNew" })
  end
  return { type = "group", name = "Binds / Grounded", order = 14.5, args = args }
end

-- Alerts -> Eating pill (UI/Frame_ConsumeBanner.lua): the pill's own rows,
-- lifted out of the TBC Helpers page before that page is dropped (the
-- consumables badge row has no feed on Forever). Same nodes, same profile keys.
local PILL_ROWS = { "consumeBannerEnabled", "consumeBannerSound", "consumeBannerSize", "consumeBannerResetPos" }

function F.EatingPillPage(settings)
  local args = {
    pillHeader = { type = "header", name = "Eating / drinking pill", order = 1,
      desc = "Centre-screen while the Food or Drink aura is on you; flashes WELL FED when the buff lands." },
  }
  for i, key in ipairs(PILL_ROWS) do
    local n = settings[key]
    if type(n) == "table" then n.order = 1 + i; args[key] = n end
  end
  return { type = "group", name = "Eating pill", order = 3, args = args }
end

-- Alerts -> Eyes of the Beast pulse (Forever/EotbPulse.lua, UI/Frame_EotbPulse.lua):
-- a HUD row on the cast bar. Opt-in, not in the setup wizard.
function F.EotbPulsePage()
  local function p() return Nock.db.profile end
  local function changed() Nock:SendMessage("NOCK_VISUALS_CHANGED") end
  local function off() return p().eotbPulseEnabled ~= true end
  local args = {
    intro = {
      type = "description", order = 1, fontSize = "medium",
      name = "While you control your pet with Eyes of the Beast, it pulls nearby mobs on a fixed beat. This counts that beat down so you can time your moves between pulses, on a bar stacked on the HUD's cast bar. It runs in combat while Eyes of the Beast is channelled, and out of combat too if you switch that on. Right-click the bar (or type /nock pulse) to resync it when the pet's pulse drifts; /nock pulse log shows what the timer saw.\n",
    },
    pulseHeader = { type = "header", name = "Pulse timer", desc = "The countdown, and how long the beat is.", order = 10 },
    eotbPulseEnabled = {
      type = "toggle", name = "Eyes of the Beast pulse", order = 11, width = "full",
      desc = "Count down to the pet's next pulse while Eyes of the Beast is channelled in combat.",
      get = function() return p().eotbPulseEnabled == true end,
      set = function(_, v) p().eotbPulseEnabled = v and true or false; changed() end,
    },
    eotbPulseOutOfCombat = {
      type = "toggle", name = "Also out of combat", order = 12, width = "full",
      desc = "Show the countdown while Eyes of the Beast is channelled out of combat too. The beat counts from the start of the channel until you resync it.",
      disabled = off,
      get = function() return p().eotbPulseOutOfCombat == true end,
      set = function(_, v) p().eotbPulseOutOfCombat = v and true or false; changed() end,
    },
    eotbPulseResetOnPull = {
      type = "toggle", name = "Restart at the pull", order = 13, width = "full",
      desc = "Restart the countdown when combat starts. Off, the beat keeps running from the start of the channel through the pull, which is what Nock measured; switch it on if your bar falls out of step right after a pull.",
      disabled = off,
      get = function() return p().eotbPulseResetOnPull == true end,
      set = function(_, v) p().eotbPulseResetOnPull = v and true or false end,
    },
    eotbPulsePeriod = {
      type = "range", name = "Pulse interval", order = 14, width = "full",
      desc = "Seconds between two pulses. 5.5 to 5.6 is what players measure; nudge it if the bar drifts from what you see.",
      min = 1, max = 10, step = 0.05, bigStep = 0.1,
      disabled = off,
      get = function() return tonumber(p().eotbPulsePeriod) or 5.6 end,
      set = function(_, v) p().eotbPulsePeriod = v end,
    },
  }
  local W = Nock.OptionsWalk
  if W and W.SetMeta then W.SetMeta(args.pulseHeader, "icon", { glyph = "eye" }) end
  return { type = "group", name = "Eyes of the Beast pulse", order = 3.2, args = args }
end

-- Quickstarts -> Weaving (Forever/Quickstart.lua): the checklist page. Every
-- row is a COPY of the option node on its home page: same get, set and
-- profile key, so nothing is stored twice. The walker's metadata
-- (Simple/Advanced, segmented, chips) is a side table keyed by node, so it is
-- copied with the node.
local function copyNode(src, order)
  local W = Nock.OptionsWalk
  local c = {}
  for k, v in pairs(src) do c[k] = v end
  c.order = order
  local m = W and W.Meta and W.Meta(src)
  if m then for k, v in pairs(m) do W.SetMeta(c, k, v) end end
  return c
end

-- A get/set that reads its profile key off info[#info] would see the copy's
-- key. The master sits under `enabled`, so its handlers are given the home key.
local function withKey(fn, key)
  if type(fn) ~= "function" then return fn end
  return function(info, ...)
    local i = {}
    for k, v in pairs(info or {}) do i[k] = v end
    i[math.max(#i, 1)] = key
    return fn(i, ...)
  end
end

function F.QuickstartPage(root)
  local Q = Nock.Quickstart
  if not Q then return nil end
  local W = Nock.OptionsWalk
  local function profile() return Nock.db.profile end
  local page = { type = "group", name = "Weaving", order = 1, args = {} }
  for i, card in ipairs(Q.WEAVE) do
    local cardKey, cardName = card.key, card.name
    local args = {
      info = {
        type = "description", order = 1, fontSize = "medium",
        name = function()
          local st = Q.StatusFor("quickstarts.weaving")
          local s = st and st[cardKey]
          return (s and s.line) or cardName
        end,
      },
    }
    local master = card.master and nodeAt(root, card.master)
    if master then
      local homeKey = card.master:match("([^%.]+)$")
      local c = copyNode(master, 2)
      c.get, c.set = withKey(master.get, homeKey), withKey(master.set, homeKey)
      args.enabled = c
    end
    for j, spec in ipairs(card.rows) do
      local src = nodeAt(root, spec[1])
      if src then
        local c = copyNode(src, 10 + j)
        if spec.adv and W and W.SetMeta then W.SetMeta(c, "advanced", true) end
        if spec.fix then
          local rule = spec.fix
          c.hidden = function() return not rule(profile()) end
        end
        args[spec[1]:match("([^%.]+)$")] = c
      end
    end
    local g = { type = "group", inline = true, name = cardName, order = 10 * i, args = args }
    if card.hidden then
      local rule = card.hidden
      g.hidden = function() return rule(profile()) end
    end
    page.args["quick_" .. cardKey] = g
  end
  return { type = "group", name = "Quickstarts", order = 3.5, args = { weaving = page } }
end

-- Rows that move to another card on Forever: path -> order. The delay
-- readout toggle leads its own card (Bars -> Delay readout) instead of
-- sitting in the Auto Shot card as it does on TBC.
F.REORDER = {
  ["hud.react.tabBars.reactShowDelay"] = 37.505,
}

-- Profiles on Forever: one page, no tabs. The shared tree's three tabs
-- (Profiles, Dual spec, Sharing) fold into cards: Profile, Dual spec, Share,
-- plus the starter card, which stays hidden until a Forever bundle exists.
-- The rows are the same nodes; only their grouping changes. Runs after DROP,
-- so the weave-macro switch is already gone; a flat page is left alone.
function F.FlattenProfiles(root)
  local p = root.args.profiles
  if type(p) ~= "table" or type(p.args) ~= "table" or not p.args.manage then return end
  local manage = p.args.manage.args
  local dual = p.args.dualSpec
  local share = p.args.sharing and p.args.sharing.args or {}
  local function rows(list)
    local out = {}
    for i, e in ipairs(list) do
      local n = e[1].args and e[1].args[e[2]]
      if n then n.order = i; out[e[2]] = n end
    end
    return out
  end
  local cur, house = manage.grpCurrent, manage.grpManage
  local exp, imp = share.grpShare or { args = {} }, share.grpImport or { args = {} }
  local back = imp.args.shareBack
  if back then
    back.name = function()
      local n = Nock.db.char and Nock.db.char.lastOwnProfile
      return n and ("Back to '" .. n .. "'") or "Back to my own profile"
    end
  end
  local args = {
    grpProfile = { type = "group", name = "Profile", inline = true, order = 2,
      args = rows({ { cur, "profileActive" }, { cur, "profileNew" }, { house, "profileCopy" },
                    { house, "profileDelete" }, { house, "profileReset" } }) },
    grpShare = { type = "group", name = "Share", inline = true, order = 3,
      args = rows({ { exp, "shareWithPositions" }, { exp, "shareExport" },
                    { imp, "shareImportPaste" }, { imp, "shareBack" } }) },
  }
  local ds = dual and dual.args and dual.args.grpDualSpec
  if ds then
    ds.name, ds.order, ds.hidden = "Dual spec", 1, dual.hidden
    args.grpDualSpec = ds
  end
  if share.grpStarter then
    share.grpStarter.order = 4
    args.grpStarter = share.grpStarter
  end
  p.args = args
end

-- Ammo (Forever/AmmoSwitch.lua, UI/Frame_AmmoBar.lua): its own sidebar item
-- between Alerts and Utilities. One page, three cards. The boss / everyday
-- picks are per character (db.char): an alt's ammo isn't yours.
function F.AmmoPage()
  local function p() return Nock.db.profile end
  local function c() return Nock.db.char end
  local function visuals() Nock:SendMessage("NOCK_VISUALS_CHANGED") end
  local function settings() Nock:SendMessage("NOCK_AMMO_SETTINGS") end
  local function toggle(key, name, order, desc, after)
    return {
      type = "toggle", name = name, order = order, desc = desc,
      get = function() return p()[key] == true end,
      set = function(_, v) p()[key] = v and true or false; (after or settings)() end,
    }
  end
  local function itemName(id)
    local f = C_Item and C_Item.GetItemNameByID or _G.GetItemInfo
    local ok, n = pcall(f, id)
    n = ok and Nock.Flavor.Plain(n) or nil
    return type(n) == "string" and n or ("Item " .. id)
  end
  local function seenValues()
    local v = { [""] = "None" }
    for id in pairs(c().ammoSeen or {}) do v[tostring(id)] = itemName(id) end
    return v
  end
  local function pick(key, name, order, desc)
    return {
      type = "select", name = name, order = order, desc = desc, values = seenValues,
      get = function() local id = c()[key]; return id and tostring(id) or "" end,
      set = function(_, v) c()[key] = tonumber(v) or false; settings(); visuals() end,
    }
  end
  local function bossOff() return p().ammoBoss ~= true end
  local boss = {
    ammoBoss = toggle("ammoBoss", "Load boss ammo on a pull", 1,
      "Out of combat, before a boss fight: loads the boss ammo when a pull countdown runs or a raid boss is targeted."),
    ammoBossId = pick("ammoBossId", "Boss ammo", 2, "The ammo for boss fights. Lists every ammo Nock has seen in your bags."),
    ammoEverydayId = pick("ammoEverydayId", "Everyday ammo", 3, "The ammo for everything else, loaded again after a boss fight."),
    ammoBossCountdown = toggle("ammoBossCountdown", "Pull countdown counts", 4,
      "A pull countdown loads the boss ammo too, also in a dungeon or on trash."),
    ammoBossDungeon = toggle("ammoBossDungeon", "Dungeon bosses too", 5,
      "Also load the boss ammo on a dungeon boss target, not only in raids."),
    ammoBackAfter = toggle("ammoBackAfter", "Back to everyday after", 6,
      "When the fight ends, load the everyday ammo again. Ammo you picked yourself is left alone."),
  }
  for k, n in pairs(boss) do if k ~= "ammoBoss" then n.disabled = bossOff end end
  return {
    type = "group", name = "Ammo", order = 4,
    desc = "The ammo pop-out on the HUD and boss ammo for boss fights.",
    args = {
      grpBar = { type = "group", name = "Ammo bar", inline = true, order = 1, args = {
        ammoBar = toggle("ammoBar", "Ammo bar", 1,
          "The loaded ammo and its count; the other ammo in your bags pops out next to it. Click one to load it, in or out of combat.", visuals),
        ammoBarOpen = {
          type = "select", name = "Opens", order = 2,
          desc = "When the other ammo pops out.",
          values = { hover = "On mouse-over", click = "On click" }, sorting = { "hover", "click" },
          get = function() return p().ammoBarOpen == "click" and "click" or "hover" end,
          set = function(_, v) p().ammoBarOpen = v; visuals() end,
        },
        ammoBarIconSize = {
          type = "range", name = "Icon size", order = 3, min = 20, max = 48, step = 1,
          desc = "How large the ammo icons draw.",
          get = function() return tonumber(p().ammoBarIconSize) or 32 end,
          set = function(_, v) p().ammoBarIconSize = v; visuals() end,
        },
      } },
      grpBoss = { type = "group", name = "Boss ammo", inline = true, order = 2, args = boss },
      grpCount = { type = "group", name = "Ammo count", inline = true, order = 3, args = {
        ammoLowWarn = toggle("ammoLowWarn", "Low ammo warning", 1,
          "The ammo bar's edge turns red when the loaded ammo runs low.", settings),
        ammoLowCount = {
          type = "range", name = "Warn below", order = 2, min = 50, max = 2000, step = 50,
          desc = "The count the warning starts at.",
          disabled = function() return p().ammoLowWarn ~= true end,
          get = function() return tonumber(p().ammoLowCount) or 500 end,
          set = function(_, v) p().ammoLowCount = v; settings() end,
        },
        ammoLowBoss = toggle("ammoLowBoss", "Warn for boss ammo too", 3,
          "Also warn when the boss ammo runs low.", settings),
      } },
    },
  }
end

function F.Apply(root)
  if type(root) ~= "table" or type(root.args) ~= "table" then return end
  local alerts = root.args.alerts
  local hs = type(alerts) == "table" and alerts.args and alerts.args.helpers
  hs = type(hs) == "table" and hs.args and hs.args.tabSettings
  if type(hs) == "table" and type(hs.args) == "table" and not alerts.args.eating then
    alerts.args.eating = F.EatingPillPage(hs.args)
  end
  if type(alerts) == "table" and type(alerts.args) == "table" and not alerts.args.eotbPulse then
    alerts.args.eotbPulse = F.EotbPulsePage()
  end
  -- Built once; the prune below keeps it (KEEP_PAGES), a re-Apply finds it.
  local util = root.args.utilities
  if type(util) == "table" and type(util.args) == "table" and not util.args.aspectRing and Nock.AspectRingOrder then
    util.args.aspectRing = F.AspectRingPage()
  end
  if type(util) == "table" and type(util.args) == "table" and not util.args.cameraFlip then
    util.args.cameraFlip = F.CameraFlipPage()
  end
  if type(util) == "table" and type(util.args) == "table" and not util.args.weaveKey and Nock.WeaveKey then
    util.args.weaveKey = F.WeaveKeyPage()
  end
  if type(util) == "table" and type(util.args) == "table" and not util.args.keyBinds and Nock.KeyBinds then
    util.args.keyBinds = F.KeyBindsPage()
  end
  if type(util) == "table" and type(util.args) == "table" and not util.args.trackingWheel and Nock.TrackingWheelScale then
    util.args.trackingWheel = F.TrackingWheelPage()
  end
  -- Rebuilt on every Apply (unlike the pages above): its rows are copies, and
  -- a rebuild may have refilled the nodes they were copied from.
  if Nock.Quickstart then root.args.quickstarts = F.QuickstartPage(root) end
  for k, v in pairs(root.args) do
    if type(v) == "table" and v.type == "group" and not F.FAMILIES[k] then root.args[k] = nil end
  end
  for fam, keep in pairs(F.KEEP_PAGES) do
    local node = root.args[fam]
    if type(node) == "table" and type(node.args) == "table" then
      for k, v in pairs(node.args) do
        if type(v) == "table" and v.type == "group" and not keep[k] then node.args[k] = nil end
      end
    end
  end
  for _, path in ipairs(F.DROP) do dropPath(root, path) end
  F.FlattenProfiles(root)
  if not root.args.ammo then root.args.ammo = F.AmmoPage() end
  for path, order in pairs(F.REORDER) do
    local n = nodeAt(root, path)
    if n then n.order = order end
  end
  for path, name in pairs(F.RENAME) do
    local n = nodeAt(root, path)
    if n then
      if type(name) == "table" then
        n.name = name.name or n.name
        if name.desc then n.desc = name.desc end
      else
        n.name = name
      end
    end
  end
  local W = Nock.OptionsWalk
  if not W then return end
  for _, path in ipairs(F.SIMPLE) do
    local n = nodeAt(root, path)
    if n then W.SetMeta(n, "advanced", nil) end
  end
  for path, map in pairs(F.TABLE_LINES) do
    local n = nodeAt(root, path)
    local spec = n and W.Meta(n) and W.Meta(n).table
    if spec then
      -- A copy: the spec object is the layout data itself, shared by every
      -- rebuild, and the TBC labels must survive in it.
      local rows = {}
      for i, rs in ipairs(spec.rows) do
        local label = type(rs[1]) == "string" and map[rs[1]] or rs[1]
        rows[i] = { label, rs[2] }
      end
      W.SetMeta(n, "table", { cols = spec.cols, rows = rows, grid = spec.grid })
    end
  end
end
