-- Core/State.lua
-- Single source of truth for combat state. Read everywhere; only mutated by event handlers.

local Nock = LibStub("AceAddon-3.0"):GetAddon("Nock")

Nock.state = {
  -- Classes present in your party or raid (you included), engine tokens ->
  -- true. Written by Modules/PvPMode.lua on roster events (replaced, never
  -- mutated); read by the debuff tracker's PvP class filter.
  group = { classes = {} },
  -- PvP mode's incoming-CC alert (Modules/CCAlert.lua): { name, short, icon,
  -- caster, startTime, endTime } while a hostile casts a listed spell at you,
  -- else nil. Warnings draws it, CCAlert owns it.
  ccAlert = nil,
  player = {
    inCombat = false,
    -- PvP mode (sidebar PvP; Modules/PvPMode.lua). THE reading: every
    -- consumer checks this and its own pvp* switch, nothing re-detects.
    pvp = false,
    -- "BM" / "MM" / "SV" by talent-tab majority (Nock.SpecFromTabs), nil until
    -- the tabs have been read. Written by Core on the talent events; read by
    -- Rotations/Profiles.lua, where the Survival-only 5:4:1:1 hangs on it.
    spec = nil,
    -- A REAL cast in progress: { name, spellId, icon, startTime, endTime,
    -- isChannel } or nil. If this is set, the player is locked out — that is the
    -- invariant every consumer depends on, so nothing that merely *looks* like a
    -- cast may be put here. Read it directly; there is no filtering helper to
    -- forget to call.
    casting  = nil,
    -- The Auto Shot wind-up, kept deliberately OUT of `casting`. It is drawn like
    -- a cast but is the opposite of a lockout: it is the window in which a press
    -- is queued for free (see Nock.ClipQueueEdge). It lived in `casting` until
    -- 2026-08-12 and cost us a user-visible bug — the shot bars clip their
    -- windows at the lockout front, so they blanked for the last stretch of every
    -- cycle. Separate fields make that unrepresentable rather than merely
    -- documented. Views merge the two via Nock.CastBarSource.
    autoShotCast = nil,
    -- breath / fatigue / Feign Death (Forever/MirrorTimers.lua): a cast-bar
    -- record for the timer closest to empty, nil when none runs
    mirrorTimer = nil,
    aspect   = nil,  -- { name, spellId, icon, expirationTime, duration } or nil
    feign    = nil,  -- { icon, expirationTime, duration } while Feign Death buff is up, else nil
    dazed    = nil,  -- { name, spellId, icon, expirationTime, duration } while Dazed, else nil
    eating   = nil,  -- { icon, expirationTime, duration, spellId } while the Food aura is up (set by Auras)
    drinking = nil,  -- { icon, expirationTime, duration } while the Drink aura is up (set by Auras)
    sated    = false,  -- Sated/Exhaustion (post-Bloodlust) debuff on the player (set by Auras; drives noRelease)
    inLust   = false,
    canWeave = false,  -- true if 2H equipped (no offhand weapon)
    -- Ranged-only haste procs that pick the weave AND turret rotation
    -- notations (set by Auras; consumed with inLust by Profiles'
    -- ResolveWeave/ResolveTurret). Both-haste magnitudes are read live from
    -- GetMeleeHaste in the tick.
    rapidFire  = false,  -- Rapid Fire active
    quickShots = false,  -- Improved Aspect of the Hawk proc active
    drums      = false,  -- Drums of Battle active
    manaPct  = 100,
    manaCur  = 0,
    manaMax  = 0,
    -- Raw readings, possibly secret on Forever: for display sinks only
    -- (StatusBar:SetValue accepts a secret; never compare or do math on them).
    manaCurRaw   = nil,
    manaMaxRaw   = nil,
    healthCurRaw = nil,
    healthMaxRaw = nil,
    -- Mana regen tick / five-second rule. The raw fields (mode "tick"|"fsr",
    -- start, expire, plus the engine's own anchors) are written by
    -- Modules/ManaTick.lua on power updates; the tick derives `active` and
    -- `progress` (0..1 through the bar). Published unconditionally -- whether
    -- to draw the spark, and which way it travels, is each HUD's own setting
    -- (showManaTick / reactManaTick / fluffyManaTick + the *DirCombat/*DirOoc
    -- pairs, applied through ManaTickEngine.SparkX).
    manaTick = { mode = nil, start = 0, expire = 0, active = false, progress = 0 },
    healthPct = 100,
    -- The Steam Tonk Controller transform. Written by Modules/Auras.lua
    -- UNCONDITIONALLY — whether to act on it is Modules/TonkGuard.lua's
    -- business, and gating a producer on a behaviour setting is how the
    -- auto-shot cast bar quietly broke the shot bars for half the users.
    -- `since` is the server's application time when the aura reports a
    -- duration; otherwise it is the detection time, which lags by up to Auras'
    -- SCAN_THROTTLE and therefore errs LATE — the safe direction, because
    -- cancelling early is what welds you in place.
    tonk = { active = false, since = nil, name = nil },
  },
  -- What ELSE is bound to the keys Nock claims for itself. Written by
  -- Modules/BindCheck.lua on binding/action-bar events, never per tick —
  -- resolving a binding costs several API calls. The entry always exists;
  -- `conflict` is nil when the key is free. Published unconditionally,
  -- including while the feature is disabled: the Settings note and the warning
  -- square decide for themselves what to show.
  --
  -- Only the weave key remains. The Steam Tonk had a hold key here until 1.0.19,
  -- when PetDismiss made an in-combat exit possible and the hold — a human
  -- finger standing in for a delay the client would not let us enforce — became
  -- pointless. The map is still a map: BindCheck's conflict resolution is
  -- written per-slot, not per-feature.
  binds = {
    -- { key, enabled, ownedByNock, conflict = { kind, action, label, empty, severe } or nil }
    weave = {},
  },
  ranged = {
    swingStart     = 0,     -- GetTime() of last Auto Shot fire
    swingDuration  = 3.0,   -- effective ranged swing time (haste-adjusted)
    swingRemaining = 0,     -- derived in tick: time until next shot
    -- Auto Shot wind-up (CLEU SPELL_CAST_START -> release). It is 0.5s at BASE
    -- weapon speed and scales with the same haste multiplier as the swing, so in
    -- absolute seconds it moves with every proc — dummy-verified at 0.365s on a
    -- 2.174 eWS and 0.259s under Rapid Fire at 1.553.
    --
    -- What's actually invariant is the RATIO windup/swingDuration (= 0.5 / base
    -- weapon speed): measured 0.1679 and 0.1668 in those two runs. So the ratio
    -- is what SwingTimer measures and the absolute value is derived from it each
    -- tick — that way a haste change is reflected instantly instead of waiting
    -- for the average to re-converge. Seed assumes the common 3.0 bow.
    windupRatio    = 0.5 / 3.0,
    windup         = 0.5,   -- derived in tick: windupRatio * swingDuration
    -- Correction factor between what `1.5 / (1 + GetRangedHaste()/100)` predicts
    -- for a Steady Shot cast and what the server actually reports. Measured from
    -- UnitCastingInfo on each Steady (SwingTimer:UpdateCastHasteCorr); 1.0 means
    -- the formula is exact. Kept as a correction rather than an absolute cast
    -- time for the same reason windupRatio is a ratio: it stays valid across
    -- haste changes, so a proc is reflected instantly instead of after the next
    -- Steady. Use Nock.RangedCastTime(base) rather than reading this directly.
    castHasteCorr  = 1.0,
    repeating      = false, -- auto-shot toggle state
    autoDelay      = 0,     -- seconds the last Auto Shot fired LATE vs one weapon-speed cycle (clamped ≥0)
    -- Forever: the client's own Auto Shot range check (PLAYER_SWING_RANGE_UPDATE,
    -- plain in combat). true/false while a check is possible, nil otherwise
    -- (no target, TBC). false blanks the auto bar: a shot cannot fire.
    targetInRange  = nil,
    swingRangeSignal = false, -- true once PLAYER_SWING_RANGE_UPDATE has ever fired (then it owns targetInRange)
    -- Forever: the client's SpellQueueWindow cvar in seconds, kept current
    -- by Forever/SwingTimer for the probe. Forever has no spell-queue window
    -- in play (user 2026-10-18): nothing reads this for a mark any more.
    queueWindow    = 0.4,
    -- Forever: true once Forever/SwingTimer has published the band (at
    -- OnEnable, seeded; see THE BAND there), so the modelled wind-up bar
    -- and the marks never wait for a read. TBC leaves it false.
    windupMeasured = false,
    -- Forever: what the published share rests on: "seed" until the first
    -- switch-on read on this weapon, "switch-on" after. nil on TBC.
    windupSource   = nil,
    -- Forever: the conservative "stop by" edge as a ratio of the swing, the
    -- upper median of the stop-gated reads (raw, bar time): stop moving this
    -- long before the due mark and the shot is on time. Longer than the
    -- wind-up itself (the server picks the wind-up up on a tick after a
    -- stop). nil until a stop read exists.
    stopByRatio    = nil,
    -- The ranged fill as drawn (Nock.AutoShotHoldStep): swingRemaining, except
    -- that on Forever a shot that cannot start its wind-up holds the fill at
    -- the wind-up line (`held`) and a released hold runs one wind-up from the
    -- release. TBC mirrors swingRemaining. Views draw the fill from this; every
    -- timing consumer keeps reading swingRemaining.
    displayRemaining = 0,
    held           = false,
    -- Forever: when the shot is expected (nil while held), the last server
    -- retry of a held shot (UNIT_SPELLCAST_FAILED_QUIET, not a press) and the
    -- shot the 0.5 s retry rhythm predicts from it (probe evidence: nothing
    -- draws from it yet), and the last !Auto Shot press that went through.
    shotEta        = nil,
    retryAt        = nil,
    retryShotAt    = nil,
    pressThroughAt = nil,
  },
  melee = {
    swingStart     = 0,
    swingDuration  = 2.6,
    swingRemaining = 0,
    -- Off-hand swing (Forever: PLAYER_SWING OffHand) and whether an off-hand
    -- weapon is equipped; the React melee bar splits while dualWield is on.
    offStart       = 0,
    offDuration    = 0,
    offRemaining   = 0,
    dualWield      = false,
    -- Melee auto-attack toggled on (the client's PLAYER_ENTER_COMBAT /
    -- PLAYER_LEAVE_COMBAT pair; Forever/SwingTimer.lua keeps it, TBC leaves it).
    attacking      = false,
  },
  network = {
    latencyMs = 0,
  },
  -- Global cooldown. Derived each tick in Core:Tick by probing Steady Shot's
  -- cooldown (it has no real CD, so any reading ≤ GCD_BASE+slop IS the GCD,
  -- haste-scaled). Single source of truth — the rotation row and the GCD bar
  -- both read this instead of re-probing.
  gcd = {
    start     = 0,
    duration  = 0,
    remaining = 0,
    active    = false,
    probeStart    = 0,   -- raw API reading (Nock:ProbeGcd on SPELL_UPDATE_COOLDOWN)
    probeDuration = 0,
  },
  -- Addon restriction states (Forever; Forever/Snapshot.lua). All false on
  -- TBC. Read through Nock.Restricted(kind); never through C_Secrets in a view.
  restrict = {
    combat    = false,
    encounter = false,
    map       = false,
    chat      = false,
  },
  -- Forever: own-cast buffs from the ledger (Forever/Buffs.lua), the React
  -- buff row's item shape: { icon, exp, dur }, n entries, soonest first.
  ledgerBuffs = { n = 0 },
  -- Forever: Buff ledger timers by catalog key (Forever/Buffs.lua), e.g.
  -- ledgerTimers.Feed = { exp, dur } while Feed Pet runs. Entries are reused.
  ledgerTimers = {},
  -- Forever: the pet's happiness face for the pet buffs bar (Forever/Buffs.lua):
  -- the UI-PetHappiness cell's coords (in combat, pet out, not Happy) or false.
  petFace = false,
  petFaceTex = false,
  -- Forever: the pet (Forever/Pet.lua). happiness 1 Unhappy / 2 Content /
  -- 3 Happy, nil = no pet or unreadable; damagePct from GetPetHappiness.
  pet = { exists = false, dead = false, loneWolf = false, happiness = nil, damagePct = nil },
  -- Forever: spells cast this session that are in the spellbook, have a
  -- cooldown and are not tracked, most recent first (Forever/Cooldowns.lua).
  cdRecent = {},
  cooldowns = {
    -- keyed by entry.key: { startTime, duration, remaining, ready, procActive, icon }
  },
  target = {
    exists      = false,
    alive       = false,
    friendly    = false,
    rangeZone   = nil,  -- LEGACY classification: "TOO_CLOSE" | "SWEET" | "TOO_FAR" | "OUT" | nil
    spellOut    = {},   -- [cooldown key] = true (out of range for that slot's spell) | false | nil (unknown / not a spell); RangeFinder, 10 Hz
                        -- (feeds RangeSounds/WeaveCoach/Rotation; unchanged semantics)
    markOut     = nil,  -- Hunter's Mark: true out of cast range | false in range | nil unknown / no live hostile target; RangeFinder
    inMelee     = false,
    meleeProximity = 0, -- LEGACY anchor value (P_* constants, instant), ~[-0.15..0.15]
    rangeState  = nil,  -- display state machine: "LONG"|"CLOSE"|"SWEET"|"MELEE" | nil
    rangeProg   = -1,   -- clamp-and-snap glide estimate, -1..+1, 0 = melee boundary
    rangeBracket = nil, -- finding-ladder bracket key (RangeEngine.BRACKETS) | nil
    rangeEstimateStale = false, -- RESYNC: estimate knowably degraded
    -- Forever Range Finder ladder (Forever/RangeLadder.lua, Forever/RangeFinder.lua)
    ladderKey    = nil,   -- the segment the target is in | nil (no live hostile target)
    ladderShoot  = false, -- Auto Shot reaches the target (settled with ladderKey)
    ladderRest   = nil,   -- inside item 9606 and able to shoot (the weave rest band); nil = not known
    ladderRestRaw = nil,  -- the same from the unsettled shoot reading (the strip's SWEET SPOT: a 0.3 s run across the band has no room for the settle)
    ladderLayout = nil,   -- the segment list the Range Finder draws
    ladderRev    = 0,     -- moves whenever ladderLayout is rebuilt (spell / talent change)
    markHidden = false,  -- Forever: the target's identity is secret (instances); Forever/Auras.lua
    huntersMark = nil,  -- { name, spellId, icon, remaining, duration, fromPlayer,
                        --   sourceName } or nil. sourceName is the casting
                        --   hunter's display name, or nil when the client
                        --   won't name the caster -- which is "unknown", not
                        --   "nobody": the mark is up either way.
  },
  context = {
    moving       = false,
    -- Forever: the client's own movement edges (PLAYER_STARTED/STOPPED_MOVING,
    -- Forever/SwingTimer), GetTime() of the last of each; nil until seen. The
    -- tick's speed read is secret in combat there, so these own `moving` too.
    movingSince  = nil,
    stoppedAt    = nil,
    -- Forever: in the air after a jump (JumpOrAscendStart, cleared on landing
    -- by IsFalling). A jump in place fires no PLAYER_STARTED_MOVING, but the
    -- bow cannot wind up in the air. Kept apart from `moving` so the weave
    -- helper's key-intent model is untouched.
    airborne     = false,
    airborneAt   = nil,
    conserveMana = false,
    controlLost  = false,
  },
  rotation = {
    profileName    = nil,  -- turret notation (eWS bracket), e.g. "1:1"
    weaveName      = nil,  -- weave notation (buff-based), e.g. "6:9:1:1 3w"
    notation       = nil,  -- the one auto-selected for display (weave when weaving, else turret)
    nextAction     = nil,  -- spellId of the ability that should be NEXT, or nil
    nextNextAction = nil,  -- one-GCD-ahead foresight
    drift          = 0,    -- seconds off ideal cadence
  },
  -- Hold-to-weave coach. keyHeld/keyHeldSince are written by WeaveBind's
  -- insecure click hook; stage is derived per tick by Modules/WeaveCoach.lua:
  -- "GO" (weave window open), "HOLD" (key down, melee hit not landed yet),
  -- "STRUCK" (hit landed, still too close to shoot — move out, KEEP holding),
  -- "RELEASE" (hit landed and Auto Shot is in range — release), nil = idle.
  -- holdTouchedMelee: diagnostic breadcrumb — true once the current weave
  -- hold has reached TRUE melee (Wing Clip) range; reset on each down-edge.
  weave = {
    keyHeld      = false,
    keyHeldSince = 0,
    stage        = nil,
    -- Auto Shot reactivation retry cost (the "retry grid" — see
    -- Nock.ReleaseCost below). Derived each tick from swingRemaining minus
    -- latency; published unconditionally so the release bar and the weavelog
    -- verifier can never disagree. 0 = a release right now is free.
    releaseCost   = 0,
    releaseFreeIn = 0,   -- seconds until releaseCost next hits zero
    -- Garment auto-flip (WeaveBind): true while an auto-unequip attempt is
    -- blocked (bags full / cursor busy) — read by Warnings so the red
    -- shirt-gate warning stays up instead of being suppressed.
    garmentFlipBlocked = false,
    -- Forever weave helper (Forever/WeaveHelper.lua, engine Forever/WeaveEngine.lua):
    -- stage GO / WAIT / IN / STRIKE / OUT / RELEASE / nil; the running leg
    -- ("in"/"out", 0..1 progress from the ranged end, seconds left, stale =
    -- past the estimate while still moving); the learned leg seconds; the
    -- WAIT countdown; glide = the strip's fill (0 ranged end, 1 melee end).
    legKind      = nil,
    legProg      = 0,
    legRemaining = 0,
    legStale     = false,
    legIn        = 0,
    legOut       = 0,
    waitFor      = nil,
    glide        = 0,
    releaseAt    = nil,
    -- 2026-09-29: the glide runs on movement-key intent (WeaveHelper.Radial,
    -- + toward the target in the character's frame), face = 1 facing the
    -- anchor / -1 turned away, overshot = backed past the rest band's outer edge.
    radial       = 0,
    lateral      = 0,     -- sideways intent, strafe right +
    face         = 1,
    overshot     = false,
    legOutBack   = 0,     -- the backpedal's own learned out leg
    legOutKick   = 0,     -- a kicked leg's own (Strider Kick)
  },
  -- "Shot Bars" scrolling timeline (Fluffy-style). Written by ShotPredictor,
  -- read by the ShotBars view. Arrays are reused in place (no per-tick alloc):
  -- `n` fields track the live length; entries past it are stale and ignored.
  shotpredict = {
    active     = false,                -- rotationMode=="bars" AND a valid swing
    now        = 0,                    -- GetTime() the spans/sparks are anchored to (ShotBars renders against this)
    windowSec  = 3.4,                  -- lookahead horizon (profile.shotBarsWindow)
    profileName = "—",                 -- moved off the (hidden) swing bar (DISPLAY name — may be a user rename)
    rawNotation = nil,                 -- the built-in notation behind profileName (DisplayColor keys on this)
    nSparks    = 0,
    sparks     = {},                   -- absolute GetTime() Auto Shot fire times
    nClips     = 0,
    clips      = {},                   -- absolute clip breakpoints: last moment a Steady can still start (per cycle)
    windows    = {                     -- per ability: { n, [i]={s,e} } absolute spans
      steady = { n = 0 },
      -- The queue window: [wind-up start, shot]. Castable, but the press is held
      -- until the arrow is away rather than completing in time — a distinct
      -- colour so it can't be read as the plain Steady window next to it.
      queue  = { n = 0 },
      multi  = { n = 0 },
      arcane = { n = 0 },
      raptor = { n = 0 },
      weaveauto = { n = 0 },           -- melee-row weave window while Raptor is on CD (dim, auto-attack only)
      danger = { n = 0 },              -- ranged-row clip fill (last safe cast → shot)
      weaveclip = { n = 0 },           -- melee-row no-weave fill (mirror of danger)
    },
  },
  aspectRing = {
    -- Forever/AspectRing.lua; UI/Frame_AspectRing.lua paints it.
    open = false, cx = 0, cy = 0,  -- ring centre in UIParent units (bottom-left origin)
    hover = nil,                   -- slot index 1..6 under the flick, nil = cancel / unlearned
    known = {},                    -- [slot] = localized aspect name, nil = not learned
    short = {},                    -- [slot] = label name ("Cheetah"), every slot
    order = {},                    -- [slot] = aspect key, the dial layout (profile aspectRingOrder, cleaned)
    knownRev = 0,                  -- bumps when `known` changes (the view re-applies attributes)
    castId = {},                   -- [slot] = the learned rank's spell id (the base id when the spellbook names none)
    noMana = {},                   -- [slot] = true while that aspect lacks the mana, nil = affordable / cannot say
  },
  trackingWheel = {
    -- Forever/TrackingWheel.lua; UI/Frame_TrackingWheel.lua paints it. The
    -- aspect ring's shape with eight slots (Forever/AspectRing.lua factory).
    open = false, cx = 0, cy = 0,
    hover = nil,
    known = {},                    -- [slot] = localized Track spell name, nil = not learned
    short = {},                    -- [slot] = label ("Beasts")
    order = {},                    -- [slot] = tracking key (Nock.Spells.TRACKING_RING)
    knownRev = 0,
  },
  tracking = {
    -- Forever/Tracking.lua: the hunter's tracking as state.
    activeId       = nil,   -- the Track spell that is on (base id) | nil none
    targetTrackId  = nil,   -- the Track spell the target's creature type wants | nil (no target / no Track spell for it)
    targetTypeName = nil,   -- UnitCreatureType("target") as the client names it
    known          = {},    -- [Track spell id] = true when learned (by spellbook name)
    knownRev       = 0,
    rank           = nil,   -- Improved Tracking's rank (read out of combat, held through a fight) | nil unknown
    wrong          = false, -- a learned Track spell fits the target and is not the one on
    targetSince    = nil,   -- GetTime() of the last PLAYER_TARGET_CHANGED (the in-instance flare's grace)
  },
  warnings = {
    -- ordered array, highest severity first
    -- entries: { id, severity = "red"|"amber"|"blue", text }
  },
  helpers = {
    -- Ordered array of pre-pull / situational badges (Modules/Helpers.lua).
    -- entries: { id, status = "missing"|"expiring",
    --            phase = "missing"|"expiring"|"eating"|"applying",
    --            icon, remaining, label (band text),
    --            unit = "player"|"pet"|"mh"|"oh"|nil (the YOU / PET / MAIN / OFF strip),
    --            sub = "agi"|"str"|"mh"|"oh"|nil (which scroll / hand is missing),
    --            applyItem = item ID a click would use or nil,
    --            cdStart, cdDuration = the refill item's cooldown (0, 0 when none),
    --            applyKind = "item"|"pet"|"weapon", applySlot = 16|17 for weapon,
    --            applyName }
  },
  -- A boss's single-target mark aimed at you — Teron Gorefiend's Shadow of
  -- Death, Archimonde's Air Burst. Deliberately NOT an entry in `warnings`
  -- above: it draws as its own centre banner (UI/Frame_BossBanner.lua), not as
  -- a 44px square in the alert row. Produced by Modules/BossMarkWatch.lua.
  bossMark = {
    active    = false,
    text      = "",
    remaining = 0,
    source    = nil,   -- "log" (the combat log named you) | "unit" (he is facing you)
    encounter = nil,   -- "teron" | "archimonde" — which row of ENCOUNTERS raised it
  },
  -- Dead (not yet released) with Sated/Exhaustion still on you — the raid
  -- burned Bloodlust this attempt. Draws as DO NOT RELEASE on the same centre
  -- banner as bossMark (UI/Frame_BossBanner.lua), bossMark taking priority.
  -- Produced by Modules/Warnings.lua on its slow lane.
  -- Anetheron's Sleep vs the Sulfuron Slammer: what the clickable button
  -- draws. Produced by Modules/SlammerWatch.lua off its pure engine
  -- (Modules/SlammerEngine.lua); UI/Frame_SlammerButton.lua reads it. `visible`
  -- is the watcher's wish — the button is secure, so the frame honours it only
  -- out of combat.
  slammer = {
    visible   = false,
    state     = "idle",  -- idle | wait | now | covered | slept | exposed
    label     = "",
    value     = nil,     -- seconds under the label, or nil
    remaining = 0,       -- to the window
    verdict   = nil,     -- "covered" | "exposed" from the last cast
    count     = 0,       -- Slammers in the bag
    bossSeen  = false,
  },
  noRelease = {
    active = false,
  },
  -- The Dimensional Ripper / Ultrasafe Transporter countdown: ALT F4 a second
  -- before the teleport cast ends and you keep the side effect without the
  -- trip. Produced by Modules/RipperWatch.lua off Modules/RipperEngine.lua;
  -- UI/Frame_RipperCountdown.lua draws it. Published unconditionally — the
  -- warning's enable flag is read by the view.
  ripper = {
    active    = false,
    label     = nil,     -- "9" .. "2", then "ALT F4"; nil while idle
    go        = false,   -- the label is ALT F4
    remaining = 0,       -- seconds to the deadline (cast end - lead)
    frac      = 0,       -- progress through the cast, 0..1
    itemId    = nil,     -- 30542 / 30544
    icon      = nil,
    preview   = false,   -- /nock ripper test
  },
  -- True when a WeakAura matching a configured name prefix is loaded — i.e.
  -- the user already runs a third-party consumes-reminder pack (event-driven,
  -- set by the Helpers module). Suppresses the Helpers panel to avoid overlap.
  helpersHiddenByWA = false,
  helpersTestMode   = false,  -- /nock helpers test: bypass the instance + raid gates this session
  helpersTestCreature = nil,  -- /nock helpers test demon|undead: any target reads as a boss of that type
  misdirection = {
    hunters = {
      -- [name] = { name, target, isActive, charges, cdRemaining, cdDuration,
      --            castTime } — charges = remaining MD charges (3→1) while
      -- active and the caster's buff reports a count, else nil.
    },
  },
  -- Click-to-Misdirect tank panel. Roster is event-driven (secure buttons can
  -- only be wired out of combat); `ready` is the per-tick MD-off-cooldown flag
  -- the view uses to dim rows. See Modules/MisdirectCast + UI/Frame_Misdirect.
  mdcast = {
    tanks = {},        -- ordered list of { name, unit, class }
    ready = true,
    cdRemaining = 0,   -- seconds left on the player's Misdirection CD (0 = ready)
  },
  bufftracker = {
    player = {},   -- ordered list of { name, icon, count, duration, expirationTime }
    pet    = {},
  },
  -- Ordered list of tracked TARGET debuffs (curated + custom), each with a
  -- present/missing flag. Written by DebuffTracker, read by its grid view.
  debufftracker = {},
  totems = {
    -- Core tracking (always shown, greyed when out of range): the air aura
    -- (Grace/Wrath/NR/Tranquil) and earth. windfury is an EXTRA slot rendered
    -- on top ONLY when the WF weapon enchant is actually on you (twisting).
    air      = {},    -- { present, expirationTime, duration, icon }
    earth    = {},
    windfury = {},
  },
  -- Published by Frame_InfoRow (event-driven) so other modules can read the
  -- true ammo reserve without recomputing it. total = quiver + regular bags +
  -- maker charges.
  ammo = {
    total     = 0,
    quiver    = 0,
    hasQuiver = false,
  },
  -- Written by the Durability engine (event-driven), read by the repair bar.
  repair = {
    pct    = 100,    -- equipped-gear durability %
    needed = false,  -- enabled AND in a city zone AND pct < threshold
  },
  -- Transient preview flags owned by the onboarding wizard (Modules/Onboarding).
  -- Never persisted, always wiped on wizard teardown. Modules read these to
  -- render sample content out of combat so a wizard page can show a real frame
  -- doing something instead of an empty one.
  -- Edit focus (UI/EditMode): the key of the one frame the element list has
  -- singled out; every other keyed frame hides until it is cleared. false = none.
  editFocus = false,
  demo = {
    hudForceShow   = false,  -- keep the HUD visible even with hideOoc set
    rotationSample = false,  -- light a next-action icon with no target
    debuffTracker  = false,  -- fill the target-debuff grid with samples
    helpersSample  = false,  -- show the helpers row's preview pills
    -- Guided (spotlight) wizard: frames are revealed step by step. `revealed`
    -- = keys the screen may show so far, `live` = the current step's keys
    -- (the only editable ones). Both are key -> true tables, or false.
    guided         = false,
    revealed       = false,
    live           = false,
  },
  -- Practice mode (Modules/Practice.lua). `active` is THE gate every live
  -- producer checks before writing the fields the simulator owns — see the
  -- spec's producer-gate table. gcd/meleeHaste replace the API reads in
  -- Core:Tick while active. lastVerdict feeds the toast.
  sim = {
    active      = false,
    fightOn     = false,
    -- `fightOn` is true from the moment Start is pressed; `pulled` only once
    -- the player's first press has landed. Between the two the fight is ARMED:
    -- the clock has not started and `t0` is provisional.
    pulled      = false,
    t0          = 0,
    gcd         = { start = 0, duration = 0 },
    meleeHaste  = 0,
    notation    = nil,
    -- The symbols the CURRENT haste window's paper actually asks for, published
    -- by Practice:Step from the grader (a reused table, booleans keyed
    -- s/m/A/w/r). nil between fights = no paper = no scope. Read by the plan
    -- (its rows) and by the conveyor's weave-lane gate.
    paperSyms   = nil,
    -- The FIGHT's symbol set: the union of every window's paperSyms since the
    -- pull, seeded with the opening paper. The plan's rows read this one, so a
    -- window whose paper drops the instants (2:2 under Lust) does not take
    -- their rows off the stage and blink them back (user, 2026-08-27).
    rowSyms     = nil,
    -- THE ORACLE. The one answer to "what do I press next / when is the weave
    -- gap": a Nock.PracticePlan table owned by Modules/Practice.lua, built once
    -- per tick in Practice:Step BEFORE any module Refresh runs. The rotation
    -- row, WeaveCoach's GO, the conveyor's NEXT and the coach line
    -- all READ it (Modules/Rotation.lua copies plan.nextSpellId in a sim fight).
    -- Nothing else computes it. nil until practice enables.
    plan        = nil,
    -- Seconds the conveyor shows either side of the hit line (its Layout
    -- writes them); the plan is built to reach them, profile values as floors.
    horizonPast   = nil,
    horizonFuture = nil,
    lastVerdict = nil,   -- { t, code, ms, text, key }  key: steady|multi|arcane|auto
  },
  -- Written by the ShoppingList engine on zone/bag events, read by its view.
  -- items[] reused in place; `n` = live length, entries past it are stale.
  -- Every catalog entry is listed (stocked ones carry done = true); nNeeded
  -- counts the ones still below threshold.
  shopping = {
    active  = false,  -- in a shopping zone AND feature enabled
    zone    = "",     -- the matched zone name (display)
    n       = 0,
    nNeeded = 0,
    items   = {},     -- [i] = { key, label, have, need, icon, done }
  },
}

-- The ONE reading of the "Hide out of combat" switch (General -> Visibility).
-- Pure: profile + flags in, verdict out, so the three consumers agree and
-- the rule is testable (Tests/hide_ooc_test.lua).
--
-- HideOocApplies: the HUD itself goes when out of combat — unless the HUD is
-- unlocked (must stay grabbable), the wizard is previewing it, or PRACTICE is
-- on (the practice engine drives the HUD out of combat by design).
function Nock.HideOocApplies(p, inCombat, state)
  if not (p and p.hideOoc) then return false end
  if inCombat then return false end
  if p.locked == false then return false end
  if state and state.demo and state.demo.hudForceShow then return false end
  if state and state.sim and state.sim.active then return false end
  return true
end

-- RestedHideApplies: the same switch also puts the buff tracker and the
-- Misdirection panel away while RESTED (an inn, a city) — not out of combat:
-- both are wanted between pulls, and the MD panel anchors secure buttons, so
-- it could never be re-shown at a pull anyway. `resting` is IsResting().
function Nock.RestedHideApplies(p, resting, state)
  if not (p and p.hideOoc) then return false end
  if not resting then return false end
  if p.locked == false then return false end
  if state and state.demo and state.demo.hudForceShow then return false end
  return true
end

-- The "Hide idle swing bars" switch (General -> Visibility, Forever only): whether
-- the Auto Shot bar and the melee bar each go right now, as two returns. Out of
-- combat a bar only goes while it has nothing to say: no swing running and that
-- attack switched off, so an Auto Shot started before the pull keeps its bar. Same
-- exceptions as Hide out of combat. Space stays reserved: every HUD mode draws
-- this as alpha, so the HUD does not shift at each pull. Pure; every view reads
-- it, nothing below the views does. Off Forever the switch is ignored, even when
-- a shared profile carries it.
function Nock.SwingBarsHidden(p, state)
  if not (Nock.Flavor and Nock.Flavor.forever) then return false, false end
  if not (p and p.hideIdleSwingBars) then return false, false end
  if p.locked == false then return false, false end
  if state.player.inCombat then return false, false end
  if state.demo and state.demo.hudForceShow then return false, false end
  if state.sim and state.sim.active then return false, false end
  local r, m = state.ranged, state.melee
  local autoBusy = r.repeating or (r.swingStart > 0 and r.swingRemaining > 0)
  local meleeBusy = m.attacking or m.swingRemaining > 0
  return not autoBusy, not meleeBusy
end

-- Applies a swing bar's verdict, writing only on a change (tick path).
function Nock.SetIdleHidden(region, hidden)
  if not region or region._idleHidden == hidden then return end
  region._idleHidden = hidden
  region:SetAlpha(hidden and 0 or 1)
end

-- PanelShowApplies: a floating panel's own show-when rule, on top of the
-- global rested hide above, read from the profile keys <prefix>HideRested,
-- <prefix>HideSolo, <prefix>ShowParty and <prefix>ShowRaid. `resting` is
-- IsResting(); `group` is "RAID", "PARTY" or nil (solo). An unlocked panel
-- always shows so it stays grabbable. Hide-while-rested wins over the group
-- rule; the two group toggles only matter while hide-when-solo is on.
function Nock.PanelShowApplies(p, prefix, resting, group)
  if not p then return true end
  if p.locked == false then return true end
  if p[prefix .. "HideRested"] and resting then return false end
  if p[prefix .. "HideSolo"] then
    if group == "RAID" then return p[prefix .. "ShowRaid"] ~= false end
    if group == "PARTY" then return p[prefix .. "ShowParty"] ~= false end
    return false
  end
  return true
end
function Nock.BuffTrackerShowApplies(p, resting, group) return Nock.PanelShowApplies(p, "buffTracker", resting, group) end

-- PvP mode. `pvpMode` is "off" | "on" | "auto"; auto = a battleground or an
-- arena (`instanceType` from IsInInstance), plus a world PvP flag when the
-- profile asks for it. Pure; Modules/PvPMode.lua writes the result to
-- state.player.pvp.
function Nock.PvPActive(p, instanceType, worldFlagged)
  local mode = p and p.pvpMode or "off"
  if mode == "on" then return true end
  if mode ~= "auto" then return false end
  if instanceType == "pvp" or instanceType == "arena" then return true end
  return p.pvpAutoWorldFlag == true and worldFlagged == true
end

-- One of PvP mode's hide/mute switches applies: the mode is active AND the
-- switch (`key`, a pvp* profile key) is on. `active` defaults to the reading.
function Nock.PvPHides(p, key, active)
  if active == nil then
    local st = Nock.state and Nock.state.player
    active = st ~= nil and st.pvp == true
  end
  if not active then return false end
  return p ~= nil and p[key] == true
end

-- Guided wizard readings. A frame names itself by the `key` of its nudge
-- registration (UI/EditMode.lua). Outside the guided wizard all three fall back
-- to the plain lock, so no frame behaves differently on an ordinary unlock.
-- nil = unscoped (no focus, no guided wizard); else whether `key` is inside
-- the scope. An edit focus (one frame singled out from the element list)
-- outranks the wizard's sets; `ignoreFocus` reads the wizard alone, for the
-- element list, which must keep every row while one of them is focused.
local function scoped(field, key, ignoreFocus)
  local st = Nock.state
  if not st then return nil end
  local focus = st.editFocus
  if focus and not ignoreFocus then return key == focus end
  local d = st.demo
  if not (d and d.guided == true) then return nil end
  local set = d[field]
  if type(set) ~= "table" then return false end
  return set["*"] == true or (key ~= nil and set[key] == true)
end

-- Out of scope: the guided wizard has not reached this frame's step yet, or
-- another frame holds the edit focus. Hide it, whatever its own toggle says.
function Nock.WizardHides(key)
  if key == nil then return false end
  return scoped("revealed", key) == false
end

-- Editable now: unlocked, and inside the scope (the wizard's current step, or
-- the focused frame). `ignoreFocus`: the wizard's reading alone.
function Nock.IsLockedFor(key, ignoreFocus)
  if Nock.IsLocked() then return true end
  local l = scoped("live", key, ignoreFocus)
  if l == nil then return false end
  return not l
end

-- A transient frame (boss alert, eating pill, aggro overlay, ...) holds itself
-- open as a preview exactly while it is editable: on its own wizard step, or
-- focused, or any ordinary unlock. Earlier steps' frames stay on screen only
-- when they show on their own, so nothing pops up "at random" later.
function Nock.EditPreview(key)
  return not Nock.IsLockedFor(key)
end

-- Two class sets (token -> true) differ.
function Nock.ClassSetChanged(old, new)
  old = old or {}
  for k in pairs(new) do if not old[k] then return true end end
  for k in pairs(old) do if not new[k] then return true end end
  return false
end

-- Haste-adjusted cast time for a ranged shot, given its base cast in seconds
-- (Steady 1.5, Multi 0.5). THE single source for ability cast times — clip
-- ticks, the rotation engine and the shot bars must all go through here.
--
-- Derived from the measured wind-up, not from a haste formula. Ranged cast times
-- are divided by the SAME multiplier that scales the swing — dummy-measured, the
-- server reports Steady at 1.09s on a 2.174 eWS, and 1.5/1.09 = 1.376 = the
-- swing's own 3.0/2.174. The wind-up is already that multiplier expressed in
-- seconds (windup == AUTO_SHOT_CAST / hasteMul), so it doubles as the yardstick:
--
--   castTime = baseCast * windup / AUTO_SHOT_CAST
--
-- which needs no haste API and no quiver assumption at all. Both of those had
-- burned us: GetRangedHaste is quiver-blind, and whether to reinstate a `* 1.15`
-- on top of it is exactly the guess this replaces. (For the record the quiver
-- DOES shorten ranged casts — an earlier comment here claimed otherwise.)
--
-- castHasteCorr is the measured residual on top, and should sit near 1.0; it
-- exists so a discrepancy shows up as a number instead of a wrong bar.
function Nock.RangedCastTime(baseCast)
  local st = Nock.state
  local corr = st.ranged.castHasteCorr
  if not corr or corr <= 0 then corr = 1 end
  local ref = (Nock.Constants and Nock.Constants.AUTO_SHOT_CAST) or 0.5
  local w = st.ranged.windup
  if w and w > 0 and ref > 0 then
    return baseCast * (w / ref) * corr
  end
  -- Pre-first-shot fallback only.
  local h = (GetRangedHaste and GetRangedHaste() or 0) / 100
  return baseCast * corr / (1 + h)
end

-- The clip deadline, as a `swingRemaining` value: start a shot with this much
-- of the swing left and it is the last moment it can still complete without
-- delaying the next Auto Shot.
--
--   cast + windup + latency
--
-- There is deliberately no user-tunable safety margin on top. It existed, and
-- every non-zero value it could hold moved the tick away from the measured
-- truth — the wind-up term below is read from the player's own shots, so the
-- baseline is already the real edge.
--
-- The `windup` term is the one everything used to be missing. A cast does not
-- have to finish before the arrow leaves — it has to finish before the WIND-UP
-- starts, because you cannot begin a wind-up while casting, so any overlap
-- pushes the shot back by that much. Omitting it made every tick roughly one
-- wind-up too permissive.
--
-- THE single definition. The rotation engine, both swing bars' ticks and the
-- shot bars all resolve through here so they can never disagree about what
-- "safe" means. `baseCast` is the UNMODIFIED cast (Steady 1.5, Multi 0.5) —
-- haste is applied inside.
function Nock.ClipThreshold(baseCast)
  local st = Nock.state
  local latency = (st.network.latencyMs or 0) / 1000
  return Nock.RangedCastTime(baseCast) + (st.ranged.windup or 0) + latency
end

-- LOWER edge of the clip band. Press with less than this much swing left and the
-- client holds the request until the arrow is away, so the cast begins at the top
-- of the next cycle and costs nothing.
--
-- This is why the danger is a BAND and not a tail. Dummy-verified both ways:
--   * presses inside the wind-up came back with the cast starting at
--     rem == swingDuration (queued) and no delay;
--   * casts genuinely in flight across the wind-up delayed the shot by the
--     overlap (predicted 1.136 / 1.056, measured 1.055 / 1.069).
--
-- Deliberately NOT `windup + latency`, which is the true edge from the client's
-- side (a press at windup+latency still reaches the server inside the window).
-- The plain wind-up is the conservative choice: it warns slightly early rather
-- than promising a queue that might not land.
function Nock.ClipQueueEdge()
  return Nock.state.ranged.windup or 0
end

-- The Auto Shot wind-up in seconds, as the VIEWS draw it (the inverse auto
-- bar's second phase, the wind-up mark). TBC: the measured state.ranged.windup.
-- Forever: the same field, from the published share (Forever/SwingTimer, THE
-- BAND): seeded at login, so there is never an unmeasured phase and nothing
-- else ever stands in (Forever has no spell-queue window; the old fallback
-- to queueWindow made the mark jump at the first read). windupMeasured is
-- switch to flip when the wind-up lands there.
function Nock.AutoShotWindup()
  local r = Nock.state.ranged
  return r.windup or (Nock.Constants and Nock.Constants.AUTO_SHOT_CAST) or 0.5
end

-- The held shot (WeaponSwingTimer's rule, user ruling 2026-11-01): nothing is
-- predicted, the fill only follows what the client says. One step per tick;
-- `h` is the producer's own table, reset when the swing changes.
--   * Before the wind-up line (W before the due mark) the fill is the plain
--     progress.
--   * At the line, if the shot cannot start (`ready` false: moving, in the
--     air, casting, auto off, target out of range or dead) the fill HOLDS at
--     the line and `held` is true.
--   * Once ready, a held fill runs from where it stands to full over one
--     wind-up W. A wind-up broken by a move freezes where it is (it never
--     steps back) and runs again from there once ready.
--   * A press that went through (`pressAt`, the Forever spam bug) releases a
--     hold at once; a press before the line or inside a running wind-up
--     changes nothing. A press there may push the shot later, but the fill is
--     never slowed for a later shot (AppelSwingsForever's rule: "that felt
--     laggy"): re-timing the rest over a fresh wind-up on every spammed press
--     braked the fill 0.50 -> 0.25 -> 0.15 /s and it snapped at the shot.
--     It keeps its pace and waits full. `lead` is kept for callers, unused.
-- The server may still wait for its next 0.5 s retry after the release, so a
-- full fill can sit up to that long before the shot: never ahead of it.
--   * `pressDue`: a shot a press brought SOONER (Forever/SwingTimer's press
--     model). The fill glides to land on it (Nock.ZoneGlide, eased in over
--     PRESS_EASE), never slower than its own pace and, past the line, never
--     faster than PACE_CAP of it (the shot then comes a little short of full
--     instead of after a sprint). A shot the current pace reaches anyway
--     keeps that pace. AppelSwingsForever's ZoneStanding rules.
-- Returns displayRemaining, held, shotEta (nil while held). Pure.
-- ---------------------------------------------------------------------------
-- Copied from AppelSwingsForever 1.10.4 by Appel (SwingLap.lua's
-- swing.ZoneGlide, SwingBars.lua's PACE_CAP), with the author's permission;
-- see ATTRIBUTION.md.
-- The zone gliding to a known shot: from fill g at speed v0 (bar share per
-- second) to full in T seconds. The speed changes over the first ease
-- seconds (GLIDE_EASE unless given), then holds steady until the shot.
-- Returns the fill after tau seconds.
local GLIDE_EASE = 0.06
-- A press bringing the shot sooner picks up its pace the same quick way.
Nock.PRESS_EASE = 0.06
local PACE_CAP = 1.25
function Nock.ZoneGlide(g, v0, T, tau, ease)
  local left = 1 - g
  if left <= 0 or T <= 0 or tau >= T then return 1 end
  if tau <= 0 then return g end
  local E = math.min(ease or GLIDE_EASE, 0.4 * T)
  -- If it's nearly full and still moving fast, cap the starting speed so a
  -- steady pace is left; otherwise it filled at once and sat waiting.
  v0 = math.min(math.max(0, v0 or 0), left / E)
  local s = (left - v0 * E / 2) / (T - E / 2)
  local x
  if tau < E then
    -- The speed follows an S-curve, so the change has no hard start or end.
    local u = tau / E
    x = g + v0 * tau + (s - v0) * E * u * u * u * (1 - u / 2)
  else
    x = g + (v0 + s) / 2 * E + s * (tau - E)
  end
  return math.min(1, math.max(g, x))
end
-- (end of the AppelSwingsForever copy)

function Nock.AutoShotHoldStep(h, S, D, W, now, ready, pressAt, lead, pressDue)
  if not S or S <= 0 or not D or D <= 0 then
    h.start = nil
    return 0, false, nil
  end
  W = tonumber(W) or 0
  if W < 0 then W = 0 elseif W > D then W = D end
  lead = tonumber(lead) or 0
  if h.start ~= S then
    h.start, h.p, h.windAt, h.windFrom, h.frozen, h.press = S, nil, nil, nil, false, nil
    h.glideTo, h.v, h.lastT = nil, nil, nil
  end
  local due, line = S + D, 1 - W / D
  local nat = 1 - (due - now) / D
  if nat < 0 then nat = 0 elseif nat > 1 then nat = 1 end
  if pressAt and pressAt >= S and pressAt <= now and pressAt ~= h.press then
    h.press = pressAt
    local cur = h.p or nat
    if h.windAt then
      cur = (W > 0) and (h.windFrom + (1 - h.windFrom) * math.min(1, (now - h.windAt) / W)) or 1
    elseif not h.frozen and nat >= line then
      cur = nat
    end
    if h.frozen then
      h.frozen, h.windAt, h.windFrom = false, now, cur
    end
  end
  local p
  if h.windAt then
    if not ready then
      h.frozen, h.windAt, h.windFrom = true, nil, nil
      p = h.p or nat
    elseif W <= 0 then
      p = 1
    else
      local t = (now - h.windAt) / W
      if t > 1 then t = 1 end
      p = h.windFrom + (1 - h.windFrom) * t
    end
  elseif h.frozen then
    p = h.p or line
    if ready then h.frozen, h.windAt, h.windFrom = false, now, p end
  elseif nat >= line then
    if ready then
      h.windAt, h.windFrom = due - W, line
      p = nat
    else
      h.frozen = true
      p = line
    end
  else
    p = nat
  end
  -- A press brought the shot sooner: glide onto it (only ever faster).
  if pressDue and ready and not h.frozen and (pressDue > now or h.glideTo == pressDue) then
    if h.glideTo ~= pressDue then
      local g = h.p or p
      local barV = (g >= line and W > 0) and (1 - line) / W or 1 / D
      local cur = (h.v and h.v > 0) and math.min(h.v, barV) or barV
      local T = pressDue - now
      if T > 0 and T * cur < 1 - g then
        local s = (1 - g) / T
        if g >= line then s = math.min(s, barV * PACE_CAP) end
        local v = (h.v and h.v > 0) and h.v or s
        h.glideTo, h.glideAt, h.glideP, h.glideV, h.glideT = pressDue, now, g, v, (1 - g) / s
      else
        h.glideTo = nil   -- the current pace lands on it anyway
      end
    end
    if h.glideTo == pressDue then
      local gp = Nock.ZoneGlide(h.glideP, h.glideV, h.glideT, now - h.glideAt, Nock.PRESS_EASE)
      if gp > p then p = gp end
    end
  elseif h.frozen then
    h.glideTo = nil
  end
  if h.p and p < h.p then p = h.p end   -- never steps back
  if h.lastT and now > h.lastT and h.p then h.v = (p - h.p) / (now - h.lastT) end
  h.p, h.lastT = p, now
  local eta = h.windAt and (h.windAt + W) or nil
  if not h.frozen and not h.windAt then eta = due end
  return D * (1 - p), h.frozen == true, eta
end

-- Should the auto-swing views (React auto bar, release bar always-mode) render?
-- THE single definition — the gate was inlined in both views and both had the
-- same hole: out of combat, a stranded `repeating` (the weave key's !Auto Shot
-- re-arm landing around a kill, with no shot ever firing after) kept an expired
-- swing "live" and pinned the bar at 100% until the next real Auto Shot.
--
-- A swing in flight always draws — weaving can drop `repeating` mid-cycle, so
-- the flag must never blank a running swing. With the swing EXPIRED, in combat
-- the bar only stays full while auto is still armed (`repeating`): that full
-- bar means "held shot — fires the moment you can shoot", true while moving or
-- out of line of sight, but a lie once auto-repeat is cancelled. Stepping into
-- melee cancels it (verified in-game: the shot needs a fresh !Auto Shot press
-- plus its wind-up before anything fires), so disarmed+expired renders blank
-- until START_AUTOREPEAT_SPELL re-arms. Out of combat an expired swing never
-- draws, whatever `repeating` claims (the stranded-flag bug above).
function Nock.AutoSwingLive()
  local st = Nock.state
  local r = st.ranged
  if r.swingDuration <= 0 or r.swingStart <= 0 then return false end
  -- The client says the target is out of Auto Shot range (Forever: the mob
  -- stepped into the dead zone): no shot can fire, so nothing is drawn --
  -- not the swing in flight, not a held shot.
  if r.targetInRange == false then return false end
  if r.swingRemaining > 0 then return true end
  -- A practice fight is combat for this purpose: its held shot (a clipped
  -- auto waiting on a cast) must stay full exactly as a live one does.
  local fighting = st.player.inCombat or (st.sim and (st.sim.fightOn or st.sim.replaying))
  return (fighting and r.repeating) and true or false
end

--------------------------------------------------------------------------------
-- The rotation NAME the HUD shows — the auto-shot bar's label, the React
-- cluster's, and (the one that matters) the paper Modules/ShotPredictor.lua
-- lays the shot bars out from.
--
-- THE PAPER IS THE SCOPE here too. Core's tick resolves the live turret/weave
-- ladders off `state.ranged.swingDuration` and the range band, and in a practice
-- fight every one of those inputs is the SIM's: a `1:1` paper drill pinned to
-- eWS 1.34 read back as `1:1` while it stood at range and flipped to the WEAVE
-- rotation the moment the drill walked into melee — so the HUD named, and the
-- shot bars drew, a rotation the fight was not being graded against. The drill's
-- own notation (`state.sim.notation`, the grader's open haste window) wins for
-- as long as practice owns the HUD.
--
-- Pure: no globals beyond `state`. Covered in Tests/practice_gates_test.lua.
--------------------------------------------------------------------------------
-- Talent-tab majority -> "BM" / "MM" / "SV" (hunter tabs 1 / 2 / 3), nil when
-- the API is missing or no tab holds a point yet. Ties go to the earlier tab.
-- `getTab` is GetTalentTabInfo -- its 5th return is the points spent on the
-- Anniversary client, the same read the Cooldowns Spec row makes -- injected
-- so Tests/spec_from_tabs_test.lua can drive it. Pure.
local SPEC_BY_TAB = { "BM", "MM", "SV" }
function Nock.SpecFromTabs(getTab)
  if type(getTab) ~= "function" then return nil end
  local best, idx = 0, nil
  for i = 1, 3 do
    local called, _, _, _, _, pts = pcall(getTab, i)
    if called and type(pts) == "number" and pts > best then best, idx = pts, i end
  end
  return idx and SPEC_BY_TAB[idx] or nil
end

function Nock.HudNotation(state, turretName, weaveName, weaveEnabled, proxMin)
  local sim = state.sim
  if sim and sim.active and sim.notation then return sim.notation end
  if not (weaveEnabled and weaveName and state.player.canWeave) then return turretName end
  local t = state.target
  local band = proxMin
  if band == nil then band = -0.10 end
  -- In/near melee on a real target. rangeZone is nil (no valid target) or
  -- "OUT" (at range) → turret; meleeProximity is only trustworthy otherwise
  -- (it's hard-set to 0 when there's no target).
  local inWeaveRange = t.inMelee
    or (t.rangeZone ~= nil and t.rangeZone ~= "OUT" and (t.meleeProximity or -1) >= band)
  if inWeaveRange then return weaveName end
  return turretName
end

-- Auto Shot reactivation retry cost (the "retry grid"). After a weave the
-- release macro runs /cast !Auto Shot; while the swing is still recharging the
-- client re-checks on a ~RETRY_PULSE cadence anchored at the press, and the
-- shot fires at the first check AFTER swing-ready. So releasing with `rem`
-- seconds of swing left costs
--
--   pulse * ceil(rem / pulse) - rem
--
-- a sawtooth over the press moment: zero everywhere past ready AND at exact
-- pulse multiples before it (a check lands ON ready — the free notches), rising
-- to just under one pulse right before each notch. Unverified on Anniversary —
-- the weavelog predicted/measured lines are the in-game gate; the release bar
-- ships as an experiment until they agree.
--
-- THE single definition: the release bar and the weavelog verifier both resolve
-- through here so the bar can never promise a cost the log doesn't measure.
-- Pure on purpose (rem in, cost out — latency handling is the caller's) so it
-- runs under the standalone test harness. `pulse` overrides the constant, for
-- tests and for a corrected measured value.
function Nock.ReleaseCost(rem, pulse)
  if not rem or rem <= 0 then return 0 end
  pulse = pulse or (Nock.Constants and Nock.Constants.RETRY_PULSE) or 0.5
  -- The epsilon absorbs floating drift: a rem that is "one pulse" only up to
  -- binary error must read as a free notch, not as a near-full-pulse cost.
  local cost = pulse * math.ceil(rem / pulse - 1e-6) - rem
  if cost < 0 then return 0 end
  return cost
end

-- Seconds until the cost next hits zero: ready itself inside the last tooth,
-- otherwise the upcoming free notch. Same pulse/epsilon conventions as above.
function Nock.ReleaseFreeIn(rem, pulse)
  if not rem or rem <= 0 then return 0 end
  pulse = pulse or (Nock.Constants and Nock.Constants.RETRY_PULSE) or 0.5
  local phase = rem % pulse
  if phase >= pulse - 1e-6 then return 0 end   -- standing on a notch (mod drift)
  return phase
end

-- Mid-cycle speed change: the shot the client already scheduled fires on its
-- OLD timing — the ranged swing is not rescaled in flight; the new speed
-- applies from the NEXT shot. Dummy-evidenced twice: a DST fall-off mid-cycle
-- released the shot ~10% of a bar before the rescale-remainder model's
-- prediction (2026-08-31), and the 2026-08-12 "mixed" wind-up sample (0.2177
-- against 0.169 neighbours) is exactly old-windup / new-speed — a locked shot
-- measured against the new UnitRangedDamage, no mid-flight blend required.
--
-- So a speed change shifts swingStart to PRESERVE the release: the returned
-- start + newDur == the release already scheduled. SwingTimer feeds every
-- ranged-speed change through here; without it, swingStart + swingDuration
-- (the release every consumer derives) jumped by the full old/new difference —
-- up to ~0.65s under Bloodlust — and the auto bar / wind-up bar aborted early
-- or sat near-empty. Identity when there is nothing to carry: no swing
-- tracked, missing/equal durations, or a release already in the past (a
-- delayed shot is late for a reason — a queued cast — this model knows nothing
-- about). A fresh release (start stamped this very instant) is left alone --
-- the new cycle runs at the new speed from its own start. The
-- shifted start may exceed `now` (haste gained late in the cycle); the fill
-- math clamps its own progress — clamping here would move the release. Pure,
-- for the test harness (Tests/swing_rescale_test.lua). Ranged only by design:
-- melee DOES rescale in flight, and melee.swingStart doubles as the last-hit
-- timestamp (WeaveCoach reads it against keyHeldSince).
-- `windupRatio` (optional, windup/duration = 0.5/baseSpeed): swinglog round 2
-- refined the model — the PRE-wind-up part of the cycle is locked, but the
-- wind-up itself runs at the CURRENT speed (RF at 23.7%: gap 2.080 =
-- 2.174 - windup@old + windup@new, 9ms off, reproduced twice; DST expiry
-- likewise within 22ms). So the wind-up START is what is preserved; the
-- release moves by ratio x (newDur - oldDur). Nil/0 ratio = pure locked.
function Nock.ReanchorSwingStart(swingStart, oldDur, newDur, now, windupRatio)
  if not swingStart or swingStart <= 0 then return swingStart end
  if not oldDur or oldDur <= 0 or not newDur or newDur <= 0 then return swingStart end
  if oldDur == newDur then return swingStart end
  if now <= swingStart then return swingStart end
  local release = swingStart + oldDur
  if release <= now then return swingStart end
  local r = tonumber(windupRatio) or 0
  if r < 0 then r = 0 elseif r > 1 then r = 1 end
  -- An edge landing once the wind-up has begun leaves the shot fully locked:
  -- the wind-up commits to the speed it started with (swinglog round 3, DST
  -- at 99.9%% released on the old schedule to 2ms).
  if now >= release - r * oldDur then r = 0 end
  release = release + r * (newDur - oldDur)
  return release - newDur
end

-- The wind-up bar's end, re-checked against the live release each Refresh.
-- Modules/CastBar snapshots the predicted release into autoShotCast.endTime at
-- SPELL_CAST_START; a haste edge during the wind-up itself moves the real
-- release afterwards (RescaleSwingStart moves the grid), so the bar adopts the
-- live release whenever it is still a sane target: ahead of now (a grid stuck
-- in the past means the shot is delayed — keep the seeded end) and after the
-- bar's own start. Pure; returns the end time to draw against.
-- The wind-up always runs its full haste-scaled length from its CAST_START
-- (locked-shot gate round 3: an edge landing once the wind-up has begun is
-- fully locked). A predicted release closer than ~that after the wind-up began
-- is therefore a STALE GRID — a weave re-arm held to the client's grid tick, a
-- delayed shot, a reanchored prediction a few ms ahead — never a faster shot.
-- Both wind-up bar writers honor this floor; without it the bar is born full
-- and just fades (the 1.1.5 weave report).
Nock.WINDUP_SPAN_FLOOR = 0.75

-- The ONE definition of the wind-up bar's end at CAST_START: the predicted
-- release when it is plausible (at least the floor's worth of wind-up ahead),
-- else the full measured wind-up from now. `windup` must be > 0.
function Nock.AutoShotWindupEnd(release, now, windup)
  if release and release >= now + windup * Nock.WINDUP_SPAN_FLOOR then
    return release
  end
  return now + windup
end

-- `windup` (optional): when given, a live release that would shrink the bar
-- below the floor is refused — the same stale-grid argument as above.
function Nock.AutoShotCastEnd(curEnd, startTime, release, now, windup)
  if release and release > now and release > startTime then
    if not windup or windup <= 0
       or release >= startTime + windup * Nock.WINDUP_SPAN_FLOOR then
      return release
    end
  end
  return curEnd
end

-- What a cast bar should draw, or nil for nothing. A real cast (or the Feign
-- Death bar, which Modules/CastBar projects into the same field) always wins; the
-- Auto Shot wind-up is shown only when the calling view's own setting allows it.
--
-- `showAutoShot` is passed in rather than read here because the two cast bars
-- have separate toggles — and, more importantly, because that setting must never
-- reach anything but rendering. Deciding visibility at the producer is what let a
-- cosmetic option change engine state; the gate lives here, at the render edge,
-- so it structurally cannot.
function Nock.CastBarSource(showAutoShot)
  local p = Nock.state.player
  if p.casting then return p.casting end
  if showAutoShot and p.autoShotCast then return p.autoShotCast end
  return nil
end

-- Which of the two the bar is drawing: "auto" for the wind-up record (the
-- producer stamps it `auto = true`), "cast" for anything else, nil for none.
-- Views diff on this and recolour the fill only when it flips.
function Nock.CastFillKind(c)
  if not c then return nil end
  if c.auto then return "auto" end
  return "cast"
end

-- Quartz's latency zone on a cast bar: the last `latency` seconds of the
-- cast, where a move or the next press already reaches the server after the
-- cast has finished there. Width in the units of `trackW`, clamped to the
-- track; 0 = draw nothing (no latency, no cast length, a channel or the Auto
-- Shot wind-up, which is a queue window and not a cast). Pure.
function Nock.CastLatencyWidth(c, latencySecs, trackW)
  if not c or c.auto or c.isChannel then return 0 end
  local span = (c.endTime or 0) - (c.startTime or 0)
  local lat, w = tonumber(latencySecs) or 0, tonumber(trackW) or 0
  if span <= 0 or lat <= 0 or w <= 0 then return 0 end
  return math.min(lat / span, 1) * w
end

-- The profile colour for that kind: castKey for a cast, autoKey for the
-- wind-up, `ref` when the chosen key is missing or not a colour table. Pure;
-- shared by the classic, React and Fluffy cast bars so the three can't drift.
function Nock.CastFillColor(p, kind, castKey, autoKey, ref)
  local key
  if kind == "auto" then key = autoKey elseif kind == "cast" then key = castKey end
  local c = key and p and p[key]
  if type(c) == "table" and c[1] then return c end
  return ref
end

-- THE one reading of the HUD mode string. Every branch on the mode resolves
-- through these three, never through a raw `p.hudMode == "react"` compare —
-- half of those historically meant "classic" and half meant "not the React
-- cluster", and a third mode value would silently fall into the wrong bucket
-- at each one (project rule; see Tests/hud_mode_predicate_test.lua for the
-- full site audit). HudIsClassic gates the classic-only surfaces (classic cast
-- bar, side panels, free placement, backdrop box); HudIsReact gates the React
-- cluster's own frames. A mode that is neither is a cluster look without
-- React's frames.
function Nock.HudMode()
  -- Forever has one HUD: the React cluster, labelled "Nock HUD". The profile
  -- value is kept untouched so a shared profile still round-trips to TBC.
  if Nock.Flavor and Nock.Flavor.forever then return "react" end
  local p = Nock.db and Nock.db.profile
  return (p and p.hudMode) or "classic"
end

function Nock.HudIsClassic()
  return Nock.HudMode() == "classic"
end

function Nock.HudIsReact()
  return Nock.HudMode() == "react"
end

-- Whether free placement governs layout right now. THE single gate every
-- consumer of profile.freeLayout resolves through (HUD layout/background/drag
-- state, the free-row nudge gates, the totem tracker's unglue, the cast bar's
-- free position). freeLayout is a Classic-look setting: the cluster looks
-- (React, FluffyHUD) always grid — a cluster and its grid row share a -1px
-- seam that free placement would tear into two UIParent-anchored pieces — so a
-- flag left on from a Classic session is ignored there, not consumed. The
-- saved elementPositions survive untouched for when the user switches back.
function Nock.FreeLayoutActive()
  local p = Nock.db and Nock.db.profile
  if not p then return false end
  if not Nock.HudIsClassic() then return false end
  return p.freeLayout == true
end

-- Settling delay the Steam Tonk guard waits out before stepping the player back
-- out of the transform, floored at C.TONK_CANCEL_MIN.
--
-- THE single definition: TonkGuard (which acts on it) and Frame_TonkDial (which
-- draws the sweep down to it) both resolve through here, so the dial can never
-- promise a moment the guard doesn't act on. The floor is enforced HERE as well
-- as in the slider and MigrateProfile because those two only cover values the
-- user can reach through the GUI -- a hand-edited SavedVariables, or a profile
-- imported from an install that never ran the migration, still lands here.
function Nock.TonkCancelDelay()
  local C = Nock.Constants
  local p = Nock.db and Nock.db.profile
  local v = tonumber(p and p.tonkCancelDelay) or C.TONK_CANCEL_DELAY
  if v < C.TONK_CANCEL_MIN then return C.TONK_CANCEL_MIN end
  return v
end

-- Cooldown / aura timer digits for an icon slot's own text layer, used where
-- no cooldown-text addon (OmniCC, OmniCC GODMODE, tullaCC, ncCooldown) is there to paint the
-- Cooldown frame: tenths under ten seconds, whole seconds to 90, minutes past
-- that, nothing at zero. The buff and debuff grids read this; the cooldown
-- rows carry the same rule locally.
function Nock.FormatCD(remaining)
  if not remaining or remaining <= 0 then return "" end
  if remaining < 10 then return ("%.1f"):format(remaining) end
  if remaining < 90 then return ("%d"):format(math.ceil(remaining)) end
  return ("%dm"):format(math.floor(remaining / 60))
end
