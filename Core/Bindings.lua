-- Core/Bindings.lua
-- The Key Bindings window labels for Bindings.xml; loaded by every toc, because the client reads Bindings.xml for all of them.

local Nock = LibStub("AceAddon-3.0"):GetAddon("Nock")
local forever = Nock.Flavor and Nock.Flavor.forever

-- Written through _G: the CLICK name carries a space and a colon, and the
-- global-write check stays clean.
_G["BINDING_HEADER_NOCK"] = "Nock"

-- Practice (Modules/Practice.lua, TBC): Start/Stop toggles the fight (and
-- turns practice on for it), Focus toggles the stage between the window and
-- the HUD, Expert the two-panel mode (combat log + weave log, no stage).
_G["BINDING_NAME_NOCK_PRACTICE_STARTSTOP"] = "Practice: start / stop the fight"
_G["BINDING_NAME_NOCK_PRACTICE_FOCUS"] = "Practice: focus (stage on the HUD / workbench)"
_G["BINDING_NAME_NOCK_PRACTICE_EXPERT"] = "Practice: expert (combat log + weave log, no stage)"

-- Settings window (UI/Frame_Settings.lua): one key cycles open -> step aside
-- (hidden, nothing closed, HUD unlocked to drag) -> back.
_G["BINDING_NAME_NOCK_SETTINGS_TOGGLE"] = "Settings: open / step aside / back"

-- Aspect ring (Forever/AspectRing.lua, WoW Forever only: the button does not
-- exist on TBC, where the entry says so).
_G["BINDING_NAME_CLICK NockAspectRingButton:LeftButton"] = forever and "Aspect ring (hold)" or "Aspect ring (WoW Forever)"
-- Tracking wheel (Forever/TrackingWheel.lua): the same ring for the Track spells.
_G["BINDING_NAME_CLICK NockTrackingWheelButton:LeftButton"] = forever and "Tracking wheel (hold)" or "Tracking wheel (WoW Forever)"
-- Weave key (Forever/WeaveKey.lua): hold runs you in and out, the release strikes or shoots.
_G["BINDING_NAME_CLICK NockWeaveKey:LeftButton"] = forever and "Weave key (hold)" or "Weave key (WoW Forever)"
-- The two-key style's out key (the entry above is its in key).
_G["BINDING_NAME_CLICK NockWeaveKey:out"] = forever and "Weave key: out (hold)" or "Weave key: out (WoW Forever)"

-- Switch tracking to the target (Forever/TrackDetect.lua's press: waits out a
-- cast, asks when the type is hidden; else Forever/Tracking.lua's plain switch).
_G["BINDING_NAME_NOCK_TRACK_TARGET"] = forever and "Switch tracking to target" or "Switch tracking to target (WoW Forever)"
function Nock:TrackBinding()
  local p = self.db and self.db.profile
  local TD = self.TrackDetect
  if TD and TD.Apply and not (p and p.trackingDetectHidden == false) then TD.Apply() return end
  local T = self.GetModule and self:GetModule("Tracking", true)
  if T and T.PressSwitch then T:PressSwitch() end
end
