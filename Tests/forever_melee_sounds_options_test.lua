-- Tests/forever_melee_sounds_options_test.lua
-- Alerts -> Sounds -> Weaving on Forever: the melee hit and Windfury rows, under the master switch.
-- Run from the repo root: luajit Tests/forever_melee_sounds_options_test.lua

local pass, fail = 0, 0
local function ok(cond, name)
  if cond then pass = pass + 1 else fail = fail + 1; print("FAIL: " .. name) end
end

local h = dofile("Tests/lib/options_harness.lua")
local Nock, W, opts = h({ forever = true })

local wv = opts.args.alerts and opts.args.alerts.args.sounds and opts.args.alerts.args.sounds.args.weaving
ok(wv and wv.args, "weaving tab exists on Forever")
if not (wv and wv.args) then print(("%d passed, %d failed"):format(pass, fail)) os.exit(1) end
local a, p = wv.args, Nock.db.profile
for _, k in ipairs({ "weaveMeleeHitEnabled", "weaveMeleeHitSound", "weaveMeleeHitPreview", "weaveMeleeHitWhen",
                     "weaveWfProcEnabled", "weaveWfProcSound", "weaveWfProcPreview" }) do
  ok(a[k] ~= nil, "row " .. k)
end
ok(a.weaveMeleeHitEnabled.order > a.weaveReleaseEnabled.order, "after the release cue")
ok(a.weaveWfProcEnabled.order > a.weaveMeleeHitWhen.order, "windfury after the melee rows")

p.soundCuesEnabled, p.weaveMeleeHitEnabled, p.weaveWfProcEnabled = true, true, true
ok(not a.weaveMeleeHitEnabled.disabled() and not a.weaveMeleeHitWhen.disabled() and not a.weaveWfProcSound.disabled(), "enabled with master on")
p.soundCuesEnabled = false
ok(a.weaveMeleeHitEnabled.disabled() and a.weaveMeleeHitSound.disabled() and a.weaveMeleeHitWhen.disabled()
   and a.weaveWfProcEnabled.disabled() and a.weaveWfProcSound.disabled(), "all disabled with master off")
p.soundCuesEnabled = true
a.weaveMeleeHitWhen.set(nil, "swing")
ok(p.weaveMeleeHitWhen == "swing" and a.weaveMeleeHitWhen.get() == "swing", "when set/get")
p.weaveMeleeHitWhen = nil
ok(a.weaveMeleeHitWhen.get() == "hit", "when defaults to hit")

print(("%d passed, %d failed"):format(pass, fail))
if fail > 0 then os.exit(1) end
