-- Tests/forever_track_press_test.lua
-- The press that switches tracking to the target (Core/Bindings.lua Nock:TrackBinding, /nock track) and the two
-- detection toggles on Utilities -> Tracking wheel (Forever).
-- Run from the repo root: luajit Tests/forever_track_press_test.lua

local pass, fail = 0, 0
local function ok(cond, name)
  if cond then pass = pass + 1 else fail = fail + 1; print("FAIL: " .. name) end
end

local h = dofile("Tests/lib/options_harness.lua")
local Nock, W, opts = h({ forever = true })
dofile("Config/OptionsForever.lua")
local tw = Nock.OptionsForever and Nock.OptionsForever.TrackingWheelPage and Nock.OptionsForever.TrackingWheelPage()
ok(tw and tw.args, "tracking page exists on Forever")
local a, p = tw and tw.args or {}, Nock.db.profile
ok(a.trackingDetectHidden ~= nil and a.trackingAskChat ~= nil, "rows: Detect hidden types, Ask by chat")
if a.trackingDetectHidden and a.trackingAskChat then
  ok(a.trackingDetectHidden.order > a.trackingAutoSwitch.order and a.trackingAskChat.order > a.trackingDetectHidden.order, "below the auto-switch")
  p.trackingDetectHidden = nil
  ok(a.trackingDetectHidden.get() == true, "Detect hidden types: on unless turned off")
  a.trackingDetectHidden.set(nil, false)
  ok(p.trackingDetectHidden == false and a.trackingAskChat.disabled() == true, "off: saved; Ask by chat greys out")
  a.trackingDetectHidden.set(nil, true)
  a.trackingAskChat.set(nil, false)
  ok(p.trackingAskChat == false and a.trackingAskChat.get() == false, "Ask by chat off: saved")
  p.trackingAskChat = nil
end

-- The press: through the detector when it is on, else the plain switch.
dofile("Core/Bindings.lua")
ok(type(Nock.TrackBinding) == "function", "Nock:TrackBinding exists")
local applied, pressed = 0, 0
Nock.TrackDetect = { Apply = function() applied = applied + 1 end }
local tracking = { PressSwitch = function() pressed = pressed + 1 end }
Nock.GetModule = function(_, name) if name == "Tracking" then return tracking end end
p.trackingDetectHidden = true
Nock:TrackBinding()
ok(applied == 1 and pressed == 0, "detector on: the press goes through it (cast hold, asks)")
p.trackingDetectHidden = false
Nock:TrackBinding()
ok(applied == 1 and pressed == 1, "detector off: the plain switch")
Nock.TrackDetect = nil
p.trackingDetectHidden = true
Nock:TrackBinding()
ok(pressed == 2, "no detector (TBC or not loaded): the plain switch, nothing thrown")

print(("%d passed, %d failed"):format(pass, fail))
os.exit(fail == 0 and 0 or 1)
