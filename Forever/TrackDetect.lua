-- Forever/TrackDetect.lua
-- From AppelSwingsForever 1.15.1 AutoTrack.lua (with permission): which tracking the target wants, hidden (instance) types too.
-- Copied as is except where marked "Nock:"; its reminder button, strip and skins are left out (Nock's TRACK warning
-- and wheel show it), and it never switches by itself (Forever/Tracking.lua's auto-switch does).
local Nock = LibStub("AceAddon-3.0"):GetAddon("Nock")
local addon_name, addon_data = "Nock", Nock.AppelEnv

-- Target tracking: the hunter's tracking follows the target. Hunters only.
-- db.track_on (false once unticked), then db.track_mode: "auto" (switches by itself; a fight's waits for its end),
-- "button" (reminder button when tracking isn't what the target wants; click or /asf track), nil or "both" (the
-- default), "none".
-- db.track_where[place] ("world", "inst", "bg"): "auto", "both", "button", "macro", "off"; none picked: as at.How.
-- db.track_skip[type]: creature types never switched to. db.track_talented: only with Improved Tracking.
-- db.track_inside: only in dungeons and raids. db.track_macro: only /asf track does anything.
-- Kept out of profiles (SettingsProfiles.lua NOT_IN_PROFILE), so loading someone's profile never turns it on.
--
-- What the game allows on Forever:
-- - Open world: the target's name and creature type read fine.
-- - Dungeons: name, type, GUID and tooltip are hidden; UnitExists, UnitCanAttack, UnitIsPlayer, UnitIsDead read.
-- - C_Minimap.SetTracking works by code, in combat too, but costs a global cooldown and can't be done while
--   casting. So never by itself in a fight, and never during a channel (Mend Pet), which it would cut: a switch
--   asked then, by press too, is made after. Eagle Eye and Eyes of the Beast: the button shows and a press
--   switches at once (ending them); Automatic waits past their end, for the same target still in view.
--
-- What the target wants, first that answers: its type (number, or the word in your language); a Beast-only
-- spell's range check; an item that works on one type only (at.ByItem, in dungeons and fights too); for Demons
-- and Giants, which have none, the target's model number (at.Model, a list that also learns); its name on the
-- TrackNames.lua list; else the game is asked: a "%t" whisper to yourself echoes the name, /point as fallback.
-- Each nameplate keeps its answer until it leaves the screen; a target change during an ask is queued.
-- Battlegrounds and arenas: Humanoids.
--
-- wanted is kept as long as the target is: the button shows whenever tracking isn't it. A hand switch is never
-- undone by itself: switching happens only on a target change, an answer, or a fight's end that was owed one.
local at = {}
addon_data.autotrack = at
Nock.TrackDetect = at

-- Was 5, too long going mob to mob; not below ANSWER_WAIT.
local EMOTE_EVERY = 2
local ANSWER_WAIT = 1.5
-- A whisper's gap: its echo is quick, and one ask at a time still holds.
local WHISPER_EVERY = 0.2
-- High ping: the answer is waited for two round trips and a margin, up to ANSWER_MAX.
local ANSWER_MAX = 2.5
-- Never near chat's flood limit: at most WHISPER_BURST whispers per WHISPER_WINDOW s. Past it the ask waits
-- (for the target then), it isn't dropped.
local WHISPER_BURST, WHISPER_WINDOW = 5, 10
local sentAt = {}
local function BudgetAt(now)
    while sentAt[1] and now - sentAt[1] >= WHISPER_WINDOW do table.remove(sentAt, 1) end
    if #sentAt < WHISPER_BURST then return now end
    return sentAt[1] + WHISPER_WINDOW
end
at.BUDGET = { WHISPER_BURST, WHISPER_WINDOW }

local TRACK = {
    Beast = 1494, Humanoid = 19883, Undead = 19884, Demon = 19878,
    Elemental = 19880, Giant = 19882, Dragonkin = 19879,
}
local BY_TYPE_ID = { 1494, 19879, 19878, 19880, 19882, 19884, 19883 }
local IS_TRACK = { [19885] = true }
for _, id in pairs(TRACK) do IS_TRACK[id] = true end

local function Hidden(v) return issecretvalue ~= nil and issecretvalue(v) end
-- The hidden test first: comparing a hidden value, even to nil, may throw.
local function Plain(v) if Hidden(v) or v == nil then return nil end return v end
local function AnswerWait()
    if not GetNetStats then return ANSWER_WAIT end
    local ok, _, _, home, world = pcall(GetNetStats)
    home, world = ok and Plain(home) or nil, ok and Plain(world) or nil
    local ms = math.max(type(home) == "number" and home or 0, type(world) == "number" and world or 0)
    return math.min(ANSWER_MAX, math.max(ANSWER_WAIT, 1 + 2 * ms / 1000))
end
local function Note(text)
    local swing = addon_data.swing
    if swing and swing.NoteKey then swing.NoteKey("trk", text) end
end

-- Nock: per character (Nock.db.char.trackDetect).
local function DB() return addon_data.DB() end
-- "none": neither Automatic nor Button (Macro alone, say).
local MODES = { button = true, auto = true, both = true, none = true }

-- Improved Tracking (Survival) learned: found in the talent tree by name, at login and on talent changes.
-- No talent API: counts as learned.
local talented, talentWhy
local function ScanTalent()
    talented = nil
    if not (GetNumTalentTabs and GetNumTalents and GetTalentInfo) then
        -- Forever has none: the talent's spell known in your current spec.
        if IsPlayerSpell then
            local okS, known = pcall(IsPlayerSpell, 24293)
            if okS and not Hidden(known) then
                talented, talentWhy = known == true, "spell 24293"
                return
            end
        end
        talented, talentWhy = true, "no talent functions" return
    end
    local ok, tabs = pcall(GetNumTalentTabs)
    if not ok or not Plain(tabs) then talented, talentWhy = true, "no talent tabs" return end
    -- The active spec's talents (dual spec).
    local km = addon_data.keymacros
    local group = km and km.SpecGroup and km.SpecGroup() or nil
    for t = 1, tabs do
        local ok2, n = pcall(GetNumTalents, t)
        for i = 1, (ok2 and Plain(n) or 0) do
            local ok3, name, _, _, _, rank = pcall(GetTalentInfo, t, i, false, false, group)
            if ok3 and (Plain(name) == "Improved Tracking"
                or Plain(name) == addon_data.core.SpellText(24293, "Improved Tracking")) then
                talented = (Plain(rank) or 0) > 0
                talentWhy = string.format("found tab %d #%d rank %s spec %s", t, i, tostring(Plain(rank)), tostring(group))
                return
            end
        end
    end
    talented, talentWhy = false, "not in the talent tree (" .. tostring(tabs) .. " tabs)"
end
function at.TalentWhy()
    if talented == nil then ScanTalent() end
    local known = IsPlayerSpell and select(2, pcall(IsPlayerSpell, 24293))
    return tostring(talentWhy) .. ", spell 24293 known " .. tostring(Plain(known))
end
function at.Talented()
    if talented == nil then ScanTalent() end
    return talented
end

-- In a dungeon or a raid.
function at.Inside()
    local ok, _, kind = pcall(IsInInstance)
    if not ok or Hidden(kind) then return false end
    return kind == "party" or kind == "raid"
end

-- Where you are: "inst", "bg" or "world".
function at.Place()
    if at.Inside() then return "inst" end
    local ok, _, kind = pcall(IsInInstance)
    if ok and not Hidden(kind) and (kind == "pvp" or kind == "arena") then return "bg" end
    return "world"
end
local WAYS = { auto = true, both = true, button = true, macro = true, off = true }
function at.How(place)
    local db = DB()
    if not db then return "off" end
    local w = type(db.track_where) == "table" and db.track_where[place]
    if WAYS[w] then return w end
    if db.track_inside and place ~= "inst" then return "off" end
    if db.track_macro then return "macro" end
    local m = db.track_mode or "both"
    return MODES[m] and m or "off"
end
function at.SetHow(place, way)
    local db = DB()
    if not db or not WAYS[way] then return end
    db.track_where = type(db.track_where) == "table" and db.track_where or {}
    db.track_where[place] = way
    at.OnTarget()
end
function at.Skips(kind)
    local db = DB()
    return db ~= nil and type(db.track_skip) == "table" and db.track_skip[kind] == true
end
function at.SetSkip(kind, on)
    local db = DB()
    if not db or not TRACK[kind] then return end
    db.track_skip = type(db.track_skip) == "table" and db.track_skip or {}
    db.track_skip[kind] = on and true or nil
    if next(db.track_skip) == nil then db.track_skip = nil end
    at.OnTarget()
end
function at.SkipsSpell(id)
    for kind, spell in pairs(TRACK) do if spell == id then return at.Skips(kind) end end
    return false
end

-- Nock: on with "Detect hidden types"; asks by itself ("auto") only with Nock's auto-switch on, else only on a press.
local function Mode()
    local p = Nock.db and Nock.db.profile
    if not p or p.trackingDetectHidden == false then return nil end
    local _, class = UnitClass("player")
    if class ~= "HUNTER" then return nil end
    -- (Only with points in Improved Tracking: the auto-switch needs them, so no ask is wasted.)
    local st = Nock.state and Nock.state.tracking
    local rank = st and st.rank
    return (p.trackingAutoSwitch == true and type(rank) == "number" and rank > 0) and "auto" or "button"
end
-- Nock: "Ask by chat" (hover read, whisper to yourself, /point).
local function AskOn()
    local p = Nock.db and Nock.db.profile
    return p ~= nil and p.trackingAskChat ~= false
end
local function On() return Mode() ~= nil end
local function AutoOn() local m = Mode() return m == "auto" or m == "both" end
local function ButtonOn() local m = Mode() return m == "button" or m == "both" end

local function English()
    local ok, loc = pcall(GetLocale)
    return not ok or type(loc) ~= "string" or loc:sub(1, 2) == "en"
end
-- Can /point here: English, or a language with its own names (TrackNames.lua).
local function CanPoint()
    return English() or addon_data.track_list_loc ~= nil
end

-- A creature type's word in other languages -> its number (1 Beast ... 7 Humanoid, 8 Critter, 9 Mechanical,
-- 10 Not specified, 11 Totem). A Chinese client in a dungeon may give the word with no number. Seeded here;
-- readable targets teach the word too (saved per language), so a wrong seed mends itself.
local KIND_SEED = {
    -- zhCN, zhTW
    ["野兽"] = 1, ["野獸"] = 1, ["龙类"] = 2, ["龍類"] = 2, ["恶魔"] = 3, ["惡魔"] = 3,
    ["元素生物"] = 4, ["元素"] = 4, ["巨人"] = 5, ["亡灵"] = 6, ["亡靈"] = 6,
    ["不死生物"] = 6, ["不死族"] = 6, ["人型生物"] = 7, ["人形生物"] = 7,
    ["人型"] = 7, ["人形"] = 7, ["小动物"] = 8, ["小動物"] = 8, ["机械"] = 9, ["機械"] = 9,
    -- deDE
    Wildtier = 1, Drachkin = 2, ["Dämon"] = 3, Elementar = 4, Riese = 5, Untoter = 6,
    -- frFR
    ["Bête"] = 1, Draconien = 2, ["Démon"] = 3, ["Élémentaire"] = 4, ["Géant"] = 5,
    ["Mort-vivant"] = 6, ["Humanoïde"] = 7,
    -- esES, esMX, ptBR
    Bestia = 1, ["Dragón"] = 2, Dragon = 2, Demonio = 3, Gigante = 5, ["No-muerto"] = 6,
    Humanoide = 7, Fera = 1, ["Dracônico"] = 2, ["Demônio"] = 3, ["Morto-vivo"] = 6,
    -- ruRU
    ["Животное"] = 1, ["Дракон"] = 2, ["Демон"] = 3, ["Элементаль"] = 4,
    ["Великан"] = 5, ["Нежить"] = 6, ["Гуманоид"] = 7,
    -- koKR
    ["야수"] = 1, ["용족"] = 2, ["악마"] = 3, ["정령"] = 4, ["거인"] = 5,
    ["언데드"] = 6, ["인간형"] = 7,
}
local function KindLearned()
    local db = DB()
    if not db then return nil end
    local ok, loc = pcall(GetLocale)
    loc = ok and type(loc) == "string" and loc or "?"
    db.track_kind_ids = db.track_kind_ids or {}
    db.track_kind_ids[loc] = db.track_kind_ids[loc] or {}
    return db.track_kind_ids[loc]
end
local function KindId(kind)
    local l = KindLearned()
    return l and l[kind] or KIND_SEED[kind]
end
local function KindLearn(kind, n)
    local l = KindLearned()
    if l and l[kind] ~= n then l[kind] = n end
end

local function SpellName(id)
    if C_Spell and C_Spell.GetSpellName then
        local ok, n = pcall(C_Spell.GetSpellName, id)
        if ok then return Plain(n) end
    end
    if GetSpellInfo then
        local ok, n = pcall(GetSpellInfo, id)
        if ok then return Plain(n) end
    end
end

local function List()
    local out = {}
    if not (C_Minimap and C_Minimap.GetNumTrackingTypes and C_Minimap.GetTrackingInfo) then return out end
    local ok, n = pcall(C_Minimap.GetNumTrackingTypes)
    n = ok and Plain(n) or 0
    for i = 1, n do
        local r = { pcall(C_Minimap.GetTrackingInfo, i) }
        if r[1] then
            local info = r[2]
            if type(info) == "table" then
                out[#out + 1] = { i = i, id = Plain(info.spellID), name = Plain(info.name), active = Plain(info.active) == true }
            else
                out[#out + 1] = { i = i, name = Plain(r[2]), active = Plain(r[4]) == true }
            end
        end
    end
    return out
end

local function Find(id)
    local name = SpellName(id)
    for _, e in ipairs(List()) do
        if (e.id and e.id == id) or (name and e.name == name) then return e end
    end
end
local function Active(id)
    local e = Find(id)
    return e ~= nil and e.active
end

-- The creature tracking on now, as its spell ID, or nil.
local function Current()
    for _, e in ipairs(List()) do
        if e.active then
            if e.id and IS_TRACK[e.id] then return e.id end
            for id in pairs(IS_TRACK) do
                if e.name and e.name == SpellName(id) then return id end
            end
        end
    end
end

local function InFight()
    if InCombatLockdown and InCombatLockdown() then return true end
    local ok, c = pcall(UnitAffectingCombat, "player")
    return ok and Plain(c) == true
end
-- Feigned: switching is a cast and gets you up, so Automatic waits until it's over. The button still shows.
local function Feigned()
    local sw = addon_data.swing
    if sw and sw.Feigning and sw.Feigning() then return true end
    -- (Where buffs are hidden: the game's own word, or your cast a moment ago.)
    local ok, on = pcall(UnitIsFeignDeath or function() end, "player")
    if ok and Plain(on) == true then return true end
    return sw and sw.feignAt ~= nil and GetTime() - sw.feignAt < 1 or false
end

-- Looking from elsewhere (Eagle Eye, Eyes of the Beast). Their end drops a far target only a moment later, so it
-- counts as going on until FAR_AFTER s and the ping have passed.
local FAR = { [6197] = true, [1002] = true }
local FAR_AFTER = 0.5
local farOn, farBy, farGen = false, -math.huge, nil
local farCast   -- the running channel is one, as its start said
local function FarNow()
    if not UnitChannelInfo then return false end
    local ok, name, _, _, _, _, _, _, id = pcall(UnitChannelInfo, "player")
    if not ok then return false end
    if not Hidden(name) and name == nil then farCast = nil return false end
    id = Plain(id)
    if id ~= nil then return FAR[id] == true end
    if farCast ~= nil then return farCast end
    if Hidden(name) then return false end
    for far in pairs(FAR) do if name == SpellName(far) then return true end end
    return false
end
local function Far()
    if FarNow() then
        if not farOn and C_Timer and C_Timer.After then
            farOn = true
            local function Look() if Far() and farOn then C_Timer.After(0.2, Look) end end
            C_Timer.After(0.2, Look)
        end
        return true
    end
    if farOn then
        farOn = false
        local after = FAR_AFTER + AnswerWait() - ANSWER_WAIT
        farBy, farGen = GetTime() + after, at.TargetGen()
        C_Timer.After(after + 0.05, function() at.OnStayEnd() end)
    end
    -- (A target picked since is a new choice: no wait.)
    return GetTime() < farBy and farGen == at.TargetGen()
end
local function Staying() return Feigned() or Far() end
-- The target isn't there, or too far for the game to show it. Hidden answers count as there.
local function Gone()
    if Plain(UnitExists("target")) == false then return true end
    if not UnitIsVisible then return false end
    local ok, seen = pcall(UnitIsVisible, "target")
    return ok and not Hidden(seen) and seen == false
end

-- What the target wants (tracking spell ID or nil), a switch owed at the fight's end, the tracking last seen on.
local wanted, owed, lastCur = nil, false, nil
-- The target's type ID while hidden (dungeons): only handed to the button's strip, never read.
local hiddenType, hasHidden = nil, false

-- A switch just asked for, until the game shows it (or SETTLE s): the button waits, or it flashes.
local SETTLE = 0.25
local asked, askedAt = nil, -math.huge
local Refresh  -- the button, below
local Want
-- Seconds left on the tracking spell's cooldown (the global one), or nil when unreadable (in a fight).
local function CdLeft(id)
    if not (C_Spell and C_Spell.GetSpellCooldown) then return nil end
    local ok, cd = pcall(C_Spell.GetSpellCooldown, id)
    if not ok or type(cd) ~= "table" then return nil end
    local s, d = Plain(cd.startTime), Plain(cd.duration)
    if type(s) ~= "number" or type(d) ~= "number" then return nil end
    if d <= 0 then return 0 end
    return math.max(0, s + d - GetTime())
end
local held
-- The tracking last asked for, until it shows: it can land after your next target, and is no hand pick.
local lastAsk
local HOLD_STEP = 0.2
-- From the press until the server answers, a cast or channel is coming though none shows.
local SENT_HOLD = 0.6
local sentCast = -math.huge
local sentGUID, sentBlind
do
    local on = addon_data.core.RegisterPlayerEvent
    on("UNIT_SPELLCAST_SENT", function(_, _, guid, spellID)
        if Plain(spellID) == 75 then return end
        sentCast, sentGUID = GetTime(), Plain(guid)
        sentBlind = Hidden(spellID) or Hidden(guid)
    end)
    -- Its answer ends the wait; a moment later, when its channel shows.
    local function Answered(left)
        return function(_, guid)
            guid = Plain(guid)
            if guid and guid == sentGUID then sentCast, sentGUID = GetTime() - SENT_HOLD + left, nil end
        end
    end
    on("UNIT_SPELLCAST_SUCCEEDED", Answered(0.1))
    for _, ev in ipairs({ "UNIT_SPELLCAST_FAILED", "UNIT_SPELLCAST_FAILED_QUIET", "UNIT_SPELLCAST_INTERRUPTED" }) do on(ev, Answered(0)) end
end
-- On now, by the game (a hidden answer is a yes).
local function Going(fn)
    if not fn then return false end
    local ok, name = pcall(fn, "player")
    return ok and (Hidden(name) or name ~= nil)
end
local function Busy(why)
    if UnitChannelInfo then
        if Going(UnitChannelInfo) then return true end
    else
        local sw = addon_data.swing
        if sw and sw.Channeling and sw.Channeling() then return true end
    end
    local since = GetTime() - sentCast
    -- (With IDs hidden, sent and answer can't be matched, so your own button press doesn't wait for it.)
    if since >= 0 and since < SENT_HOLD and not (sentBlind and why == "press") then return true end
    return why ~= "press" and Going(UnitCastingInfo)
end
local SetNow
local function Release()
    if not held then return end
    local far = held.why ~= "press" and Far()
    if not far and Busy(held.why) then C_Timer.After(HOLD_STEP, Release) return end
    local h = held
    held = nil
    if wanted == h.id and not Active(h.id) then
        if h.why == "press" then SetNow(h.id, h.why) else Want(h.id) end
    end
    Refresh()
end
function SetNow(id, why)
    local e = Find(id)
    if not e or e.active or at.skipped then return end
    if C_Timer and C_Timer.After and not (why == "press" and FarNow()) and Busy(why) then
        Note(why .. " set=" .. id .. " waits for your cast")
        if not held then C_Timer.After(HOLD_STEP, Release) end
        -- (A press stays one.)
        held = { id = id, why = held and held.id == id and held.why == "press" and "press" or why }
        return
    end
    -- Only Automatic's own: a refused click keeps its button.
    if why ~= "press" then
        -- On the global cooldown: switched once it's over, if this target still wants it and tracking wasn't
        -- changed by hand. The button waits too.
        local left = CdLeft(id)
        if left and left > 0 and C_Timer and C_Timer.After then
            asked, askedAt = id, GetTime() + left
            local before, mine = Current(), lastAsk
            Note(why .. " set=" .. id .. " after GCD " .. string.format("%.2f", left))
            C_Timer.After(left + 0.05, function()
                local cur = Current()
                if wanted == id and (cur == before or (mine and cur == mine)) then Want(id) end
            end)
            return
        end
        asked, askedAt = id, GetTime()
    end
    lastAsk = id
    local ok = pcall(C_Minimap.SetTracking, e.i, true)
    Note(why .. " set=" .. id .. (ok and "" or " failed"))
    if C_Timer and C_Timer.After then C_Timer.After(SETTLE + 0.05, function() Refresh() end) end
end
local function Settling(id)
    if held and held.id == id then return true end
    return asked == id and GetTime() - askedAt < SETTLE
end

function Want(id)
    if not id then return end
    at.skipped = at.SkipsSpell(id)
    if at.skipped then
        wanted, owed = nil, false
        Refresh()
        return
    end
    wanted = id
    -- Nock: no switch here; Forever/Tracking.lua hears the answer (Refresh) and its auto-switch decides.
    Refresh()
end

-- Nock: Appel's reminder button and strip are left out. Refresh hands the answer to Forever/Tracking.lua.
local stripValue
local unlisted = false
function Refresh()
    if at.onAnswer then at.onAnswer(wanted) end
end
at.Refresh = Refresh
function at.IconShown() return false end
function at.Icon() return nil end
function at.Wanted() return wanted end
function at.SetPreview() end

-- The button's click and /asf track: switch to what the target wants. A press during the global cooldown or a
-- cast changes nothing. Hidden mob not known yet: the press asks with /point and the answer switches at once.
local pressGen  -- the target a press is waiting on (targetGen), below
local Consider
function at.Apply()
    if not On() or at.skipped then return end
    if not wanted then
        pressGen = at.TargetGen()
        Consider()
        return
    end
    if not Active(wanted) then SetNow(wanted, "press") end
    at.OnTrackingChanged()
end

-- Tracking changed. To what the target wants: nothing owed. Else a hand pick, kept; the button reminds.
function at.OnTrackingChanged()
    local cur = Current()
    if cur == asked then asked = nil end
    if cur ~= lastCur then
        local ours = cur ~= nil and cur == lastAsk
        lastCur, lastAsk = cur, nil
        if not ours then held = nil end
        if owed and (cur == wanted or not ours) then
            if cur ~= wanted then Note("hand switch to " .. tostring(cur) .. ", kept") end
            owed = false
        end
    end
    Refresh()
end

local function PvP()
    local ok, _, kind = pcall(IsInInstance)
    if not ok or Hidden(kind) then return false end
    return kind == "pvp" or kind == "arena"
end

local emoteAt, answerBy = -math.huge, nil
-- Per nameplate token: its /point's tracking, or false (not on the list). The plate last /pointed, and whether
-- it has since gone or become another mob.
local known, pointPlate, pointLost = {}, nil, false

-- Bumped on every target change, so a queued /point doesn't point again at the same target.
local targetGen, pointGen = 0, -1
-- Beast Lore (1462) or Scare Beast (1513): their range check answers only for a beast.
local BEAST_SPELLS = { 1462, 1513 }
function at.KnowsBeast()
    for _, id in ipairs(BEAST_SPELLS) do
        local ok, known = pcall(IsPlayerSpell, id)
        if ok and Plain(known) == true then return true end
    end
    return false
end
function at.IsBeast()
    if not (C_Spell and C_Spell.IsSpellInRange and IsPlayerSpell) then return false end
    for _, id in ipairs(BEAST_SPELLS) do
        local okK, known = pcall(IsPlayerSpell, id)
        if okK and Plain(known) == true then
            local ok, r = pcall(C_Spell.IsSpellInRange, id, "target")
            if ok and not Hidden(r) and r ~= nil then return true end
        end
    end
    return false
end
function at.Clicked(id)
    local swing = addon_data.swing
    local okP, plate = pcall(function() return swing and swing.TargetPlate and swing.TargetPlate() end)
    if okP and plate then known[plate] = id end
    pointGen = targetGen
    wanted, at.skipped = id, nil
end
local waiting  -- the queued /point's timer

-- Asking by whisper: a "%t" whisper to yourself echoes the hidden mob's name, readable, in every language, with
-- no emote. A whisper with no echo falls back to /point.
--
-- Your full name: Forever names are two words; UnitName gives the first, and the second where a realm would be.
-- How they join could differ by language: until a whisper echoes, JOIN_MISSES misses in a row out of a fight
-- try the next join (see WhisperMissed). Your own /point's sender, when readable, replaces the guess. A join
-- that echoed is kept; all failed: back to the first. The space works on zhCN too, so it's first.
local MISS_LIMIT, JOIN_MISSES = 3, 2
local missRow = 0
local joinMiss = 0         -- misses in a row out of a fight (the name's join)
local missGen              -- the target whose whisper missed: /point it
-- A missed echo may still come until this: no new whisper till then, or it would pass as the new one's.
local lateUntil
local JOINS = { " ", "", "·", "-" }
local joinAt = 1
local meFull, meLearned
local joinLocked = false   -- a whisper to this name echoed
local learnedOnce = false  -- the /point's sender is taken once a session
-- Every join failed: whispers stay off for the session, loading screens too.
local joinsFailed = false
local function Me()
    if meLearned then return meLearned end
    if meFull then return meFull end
    local ok, first, second = pcall(UnitName, "player")
    first, second = ok and Plain(first) or nil, ok and Plain(second) or nil
    if type(first) ~= "string" or first == "" then return nil end
    meFull = (type(second) == "string" and second ~= "") and (first .. JOINS[joinAt] .. second) or first
    return meFull
end
-- The next way to join the name after no echo. False when all were tried (or one word, or learned).
local function NextJoin()
    if joinLocked then return false end
    if meLearned then meLearned, meFull = nil, nil return true end
    if not meFull then return false end
    local ok, _, second = pcall(UnitName, "player")
    second = ok and Plain(second) or nil
    if type(second) ~= "string" or second == "" then return false end
    if joinAt >= #JOINS then
        -- All tried: the first again for after a loading screen, /point for now.
        joinAt, meFull, joinsFailed = 1, nil, true
        return false
    end
    joinAt, meFull = joinAt + 1, nil
    return true
end
at.Me = Me
-- Tests: the name guessed afresh.
function at.ResetName()
    meLearned, meFull, joinAt, joinLocked, learnedOnce, joinsFailed = nil, nil, 1, false, false, false
    missRow, missGen, joinMiss, lateUntil = 0, nil, 0, nil
    wipe(sentAt)
end
local function IsMe(who)
    who = Plain(who)
    local me = Me()
    if type(who) ~= "string" or not me then return nil end
    if who == me or who:match("^[^-]+") == me then return true end
    local ok, first = pcall(UnitName, "player")
    first = ok and Plain(first) or nil
    return type(first) == "string" and (who == first or who:match("^[^-]+") == first)
end
-- A whisper with no echo costs only that target (/point). MISS_LIMIT in a row: /point until a loading screen
-- (in a fight: until it ends). An unechoed name moves to the next join after JOIN_MISSES out of a fight.
local whisperDead = false  -- MISS_LIMIT misses: /point until a loading screen
-- The same in a fight: /point this fight (a name-only ask is skipped), whispers again after.
local fightBad = false
local askVia               -- "whisper" or "point": how the open ask went
local echoed               -- the open whisper's echo came
local hideUntil            -- the chat lines of ASF's whisper hidden until
local sentTo               -- the name ASF's open whisper went to
-- Per whisper sent, its two lines not seen yet: "To" and the "whispers" line back, which can come a whole fight
-- late in instances, so each is waited for up to OWE_MAX s. A line with a secret sender is hidden only against
-- one of these, so a friend's whisper still shows.
local OWE_MAX, OWE_KEEP = 300, 30
-- Other lines to or from yourself (an AFK / DND reply): this long after.
local NEAR = 12
local owedLines = {}
local lastSent
local function TakeOwed(event, now)
    for i = 1, #owedLines do
        local o = owedLines[i]
        if now - o.at <= OWE_MAX and o[event] then
            o[event] = nil
            if now - o.at > NEAR then
                Note(string.format("chat line hidden %.0f s late: %s", now - o.at, event))
            end
            return true
        end
    end
    return false
end
local function Owe(now)
    for i = #owedLines, 1, -1 do
        local o = owedLines[i]
        if now - o.at > OWE_MAX or not (o.CHAT_MSG_WHISPER_INFORM or o.CHAT_MSG_WHISPER) then
            table.remove(owedLines, i)
        end
    end
    while #owedLines >= OWE_KEEP do table.remove(owedLines, 1) end
    owedLines[#owedLines + 1] = { at = now, CHAT_MSG_WHISPER_INFORM = true, CHAT_MSG_WHISPER = true }
    lastSent = now
end
-- A loading screen: owed lines are given up, so a lost one can't hide a friend's whisper later.
function at.ForgetOwed() wipe(owedLines) end
-- The filter runs once per chat frame: each gets the first frame's answer.
local lastLine, lastHide
local function LineKey(event, lineID, text, who)
    lineID = Plain(lineID)
    if lineID ~= nil then return event .. ":" .. tostring(lineID) end
    text, who = Plain(text), Plain(who)
    return event .. ":" .. GetTime() .. ":" .. tostring(type(who) == "string" and who or "?")
        .. ":" .. tostring(type(text) == "string" and text or "?")
end
local function HideLine(event, who, guid)
    local now = GetTime()
    if not lastSent then return false end
    local me
    guid = Plain(guid)
    if type(guid) == "string" and guid ~= "" then
        local ok, mine = pcall(UnitGUID, "player")
        mine = ok and Plain(mine) or nil
        if type(mine) == "string" then me = guid == mine end
    end
    if me == nil then me = IsMe(who) end
    if me == false then return false end
    if TakeOwed(event, now) then return true end
    if now - lastSent > NEAR then return false end
    if me == true then return true end
    Note(string.format("chat line shown: %s, sender unreadable, %.1f s after the whisper",
        event, now - lastSent))
    return false
end
-- ASF's own whisper and echo never show in chat (nobody else's is hidden).
local function ChatFilter(_, event, text, who, ...)
    local guid, lineID = select(10, ...), select(9, ...)
    local key = LineKey(event, lineID, text, who)
    if key == lastLine then return lastHide end
    lastLine, lastHide = key, HideLine(event, who, guid)
    return lastHide
end
-- Not with the game's New Whispers option on a new tab: a whisper opens it, which can't be hidden.
function at.WhisperInline()
    local get = GetCVar or C_CVar and C_CVar.GetCVar
    local ok, v = pcall(get or function() end, "whisperMode")
    v = ok and Plain(v) or nil
    return v ~= "popout" and v ~= "popout_and_inline"
end
-- The "No player named" line (name joined wrong), hidden the same way.
local function SystemFilter(_, _, text)
    if not hideUntil or GetTime() > hideUntil or not sentTo then return false end
    text = Plain(text)
    local fmt = ERR_CHAT_PLAYER_NOT_FOUND_S
    return type(text) == "string" and type(fmt) == "string" and text == fmt:format(sentTo)
end
do
    local util = ChatFrameUtil and ChatFrameUtil.AddMessageEventFilter
    local add = util and function(ev, fn) ChatFrameUtil.AddMessageEventFilter(ev, fn) end
        or ChatFrame_AddMessageEventFilter
    if add then
        add("CHAT_MSG_WHISPER_INFORM", ChatFilter)
        add("CHAT_MSG_WHISPER", ChatFilter)
        add("CHAT_MSG_AFK", ChatFilter)
        add("CHAT_MSG_DND", ChatFilter)
        add("CHAT_MSG_SYSTEM", SystemFilter)
    else
        at.noChatFilter = true
    end
end

local function TargetPlate()
    local swing = addon_data.swing
    if not (swing and swing.TargetPlate) then return nil end
    local ok, u = pcall(swing.TargetPlate)
    return ok and u or nil
end

-- The tracking for a name from the shipped list, or nil.
function at.ForName(name)
    -- This language's names first, then English (untranslated mobs keep it).
    local loc = addon_data.track_list_loc
    local kind = loc and loc[name]
    if not kind then
        local list = addon_data.track_list
        kind = list and list[name]
    end
    return kind and TRACK[kind]
end

-- Other languages: no pattern per language, so the longest listed name in the emote line counts. The text around
-- it is kept, so later lines give the exact name (not a listed name inside a longer unlisted one).
local around
local function NameIn(text)
    if around then
        local pre, post = around[1], around[2]
        if #text > #pre + #post and text:sub(1, #pre) == pre
            and (post == "" or text:sub(-#post) == post) then
            return text:sub(#pre + 1, #text - #post)
        end
    end
    local best
    for _, list in ipairs({ addon_data.track_list_loc or {}, addon_data.track_list or {} }) do
        for name in pairs(list) do
            if (not best or #name > #best) and #name <= #text and text:find(name, 1, true) then best = name end
        end
    end
    if best then
        local i = text:find(best, 1, true)
        around = { text:sub(1, i - 1), text:sub(i + #best) }
    end
    return best
end
at.NameIn = NameIn
-- /asf ids: whether the target's type by name and by number agree.
function at.TypeCheck()
    if Plain(UnitExists("target")) ~= true then return nil end
    local ok, kind, id = pcall(UnitCreatureType, "target")
    kind, id = ok and Plain(kind) or nil, ok and Plain(id) or nil
    if not kind or type(id) ~= "number" then return "unreadable here" end
    local a, b = TRACK[kind], BY_TYPE_ID[id]
    return string.format("%s (%d): %s", kind, id, a == b and "matches" or ("off: " .. tostring(a) .. " vs " .. tostring(b)))
end
function at.ForgetAround() around = nil end
-- /asf ids: the last emote line seen.
local lastEmote
local function State(v) return Hidden(v) and "hidden" or v == nil and "none" or "read" end
function at.Diag()
    local out = {}
    local ok, loc = pcall(GetLocale)
    local n = 0
    for _ in pairs(addon_data.track_list_loc or {}) do n = n + 1 end
    local db = DB()
    local hv = at.hover
    out[#out + 1] = string.format("hover read: %d read, %d misses in a row, %s", hv and hv.read or 0, hv and hv.misses or 0,
        hv and hv.dead and "off this session" or "on")
    out[#out + 1] = string.format("locale %s, translated names %d, mode %s, can point %s, Talented box %s, Improved Tracking %s",
        tostring(ok and loc), n, tostring(Mode()), tostring(CanPoint()),
        tostring(db and db.track_talented), tostring(at.Talented()))
    out[#out + 1] = "Improved Tracking check: " .. at.TalentWhy()
    if Plain(UnitExists("target")) == true then
        local okT, kind, id = pcall(UnitCreatureType, "target")
        local okN, name = pcall(UnitName, "target")
        local okG, guid = pcall(UnitGUID, "target")
        local g = okG and Plain(guid)
        out[#out + 1] = string.format("target name %s, type word %s (%s), type number %s (%s), mob ID %s (%s)",
            okN and State(name) or "error", okT and State(kind) or "error", tostring(okT and Plain(kind)),
            okT and State(id) or "error", tostring(okT and Plain(id)),
            okG and State(guid) or "error",
            type(g) == "string" and tostring(g:match("^%a+%-%d+%-%d+%-%d+%-%d+%-(%d+)%-")) or "-")
    end
    -- Plain answers for a hidden mob: any readable one is a way round the /point.
    if Plain(UnitExists("target")) == true then
        local function Show(label, fn, ...)
            local r = { pcall(fn, ...) }
            if not r[1] then return label .. " error" end
            local v = r[2]
            return label .. " " .. State(v) .. (Hidden(v) and "" or (" (" .. tostring(v) .. ")"))
        end
        local parts = {
            Show("level", UnitLevel, "target"),
            Show("class", UnitClassification, "target"),
            Show("family", UnitCreatureFamily or function() end, "target"),
            Show("power", UnitPowerType, "target"),
            Show("maxhp", UnitHealthMax, "target"),
            Show("Scare Beast range", C_Spell and C_Spell.IsSpellInRange, 1513, "target"),
            Show("Beast Lore range", C_Spell and C_Spell.IsSpellInRange, 1462, "target"),
        }
        out[#out + 1] = "plain facts: " .. table.concat(parts, ", ")
        local okTT, tip = pcall(function() return C_TooltipInfo and C_TooltipInfo.GetUnit("target") end)
        if okTT and type(tip) == "table" and type(tip.lines) == "table" then
            local lines = {}
            for i, l in ipairs(tip.lines) do
                local t = l.leftText
                lines[#lines + 1] = i .. ":" .. (Hidden(t) and "hidden" or tostring(t))
            end
            out[#out + 1] = "tooltip: " .. table.concat(lines, " | ")
        else
            out[#out + 1] = "tooltip: " .. (okTT and (Hidden(tip) and "hidden" or "none") or "error")
        end
    end
    do
        local byItem, silent = at.ByItem()
        local learned = 0
        for _ in pairs(type(db) == "table" and type(db.track_models) == "table" and db.track_models or {}) do learned = learned + 1 end
        out[#out + 1] = string.format("by item: %s, all silent %s; model %s -> %s, models learned %d",
            tostring(byItem), tostring(silent == true), tostring(at.ModelNow()),
            tostring(at.ModelNow() and at.ForModel(at.ModelNow())), learned)
    end
    -- The whisper: the name it goes to and how that was found.
    local okU, u1, u2 = pcall(UnitName, "player")
    out[#out + 1] = string.format("whisper: your name \"%s\" + \"%s\", sent to \"%s\" (%s), misses %d in a row, dead %s, fights off %s, answer wait %.1f s",
        tostring(okU and Plain(u1)), tostring(okU and Plain(u2)), tostring(Me()),
        meLearned and "learned from /point" or joinLocked and "echoed" or ("join " .. joinAt .. " of " .. #JOINS),
        missRow, tostring(whisperDead), tostring(fightBad), AnswerWait())
    local e = lastEmote
    if e then
        local id = e.name and at.ForName(e.name)
        out[#out + 1] = string.format("last emote: text %s, sender %s, ours %s, line \"%s\", name %s, tracking %s",
            e.textState, e.sender, tostring(e.ours), tostring(e.text), tostring(e.name), tostring(id))
    else
        out[#out + 1] = "last emote: none seen"
    end
    return out
end

function at.TargetGen() return targetGen end
local function Queue(at_)
    if waiting then return end
    local d = math.max(0.01, at_ - GetTime())
    waiting = C_Timer.NewTimer(d, function()
        waiting = nil
        Consider()
    end)
end

-- The target's name for the enemy swing bar and Predict melee: hidden in dungeons, told by the same whisper.
-- Kept per plate until it leaves; asked for the current target only (targetGen).
local plateName = {}
local targetName, nameGen = nil, -1
function at.TargetName() return nameGen == targetGen and targetName or nil end
local function NameArrived(name)
    targetName, nameGen = name, targetGen
    local sw = addon_data.swing
    if sw and sw.MobNameArrived then pcall(sw.MobNameArrived, name) end
end
-- Anything that uses a mob's name on: the enemy swing bar.
-- Nock: no enemy swing bar, so names are only ever asked for tracking.
local function NameWanted() return false end
at.NameWanted = NameWanted

-- A hidden type from items that work on one creature type: their range check answers only for that type.
-- An unloaded item answers nothing too, so they're loaded at login.
do
    local ITEMS = {
        { 10726, TRACK.Humanoid }, { 15908, TRACK.Beast }, { 277491, TRACK.Elemental },
        { 12300, TRACK.Dragonkin }, { 275347, TRACK.Undead },
    }
    function at.LoadItems()
        if not (C_Item and C_Item.RequestLoadItemDataByID) then return end
        for _, it in ipairs(ITEMS) do pcall(C_Item.RequestLoadItemDataByID, it[1]) end
    end
    function at.ByItem()
        if not (C_Item and C_Item.IsItemInRange) then return nil, false end
        for _, it in ipairs(ITEMS) do
            local ok, r = pcall(C_Item.IsItemInRange, it[1], "target")
            if ok and not Hidden(r) and r ~= nil then return it[2] end
        end
        if not C_Item.IsItemDataCachedByID then return nil, false end
        for _, it in ipairs(ITEMS) do
            local ok, have = pcall(C_Item.IsItemDataCachedByID, it[1])
            if not ok or Plain(have) ~= true then at.LoadItems() return nil, false end
        end
        return nil, true
    end
end

-- Demons and Giants by the target's model number, plain for a hidden mob too. Only asked when every item stayed
-- silent, as undead and others borrow people's and demons' models.
do
    local DEMON, GIANT, OTHER = 3, 5, 0
    local LIST = {
        [123870] = DEMON, [1100490] = DEMON,                     -- felguards
        [123441] = DEMON, [123443] = DEMON,                      -- doomguards
        [123673] = DEMON, [123769] = DEMON,                      -- dreadlords, eredar
        [123878] = DEMON, [1245325] = DEMON, [123834] = DEMON,   -- felhounds
        [124622] = DEMON, [1098889] = DEMON,                     -- imps
        [124637] = DEMON,                                        -- infernals
        [126081] = DEMON, [1380189] = DEMON,                     -- succubi
        [126369] = DEMON, [126363] = DEMON,                      -- voidwalkers
        [125427] = DEMON, [1418496] = DEMON,                     -- pit lords
        [125796] = DEMON, [1133999] = DEMON, [1134000] = DEMON,  -- satyrs
        [124952] = GIANT, [124956] = GIANT, [124957] = GIANT,    -- mountain giants
        [125830] = GIANT,                                        -- sea giants
        [126214] = GIANT, [126199] = GIANT,                      -- titan-made
        [122893] = GIANT, [122895] = GIANT, [122899] = GIANT,    -- ancients
    }
    -- A model seen with a readable type is kept (db.track_models). One worn by both, or by a type with no
    -- tracking: OTHER.
    function at.ModelLearn(model, typeId)
        local db = DB()
        if not db or type(model) ~= "number" or type(typeId) ~= "number" then return end
        local mine = type(db.track_models) == "table" and db.track_models or nil
        local old = mine and mine[model] or LIST[model]
        local now = (typeId == DEMON or typeId == GIANT) and typeId or OTHER
        if old == nil and now == OTHER or old == now then return end
        if old ~= nil then now = OTHER end
        db.track_models = mine or {}
        db.track_models[model] = now
        Note("model " .. model .. " learned: " .. now)
    end
    function at.ForModel(model)
        local db = DB()
        local mine = db and type(db.track_models) == "table" and db.track_models or nil
        return BY_TYPE_ID[mine and mine[model] or LIST[model]]
    end

    -- The number comes a moment late. fn(model or nil) once, if the target is the same.
    local WAIT = 0.5
    local frame, actor, broken
    local reading                       -- { gen, by, fns, stale, plate, have }
    local byPlate = {}                  -- plate token -> its mob's number
    local lastModel, lastGen = nil, -1  -- this target's, once read
    local function Number()
        local ok, m = pcall(actor.GetModelFileID, actor)
        m = ok and Plain(m) or nil
        return type(m) == "number" and m > 0 and m or nil
    end
    local function Step(self)
        local r = reading
        if not r then self:SetScript("OnUpdate", nil) return end
        local m = r.gen == targetGen and (r.have or Number()) or nil
        -- The last target's number still standing is no answer, unless loaded since (same model on both).
        if m and m == r.stale and not r.loaded then m = nil end
        if r.gen == targetGen and not m and GetTime() < r.by then return end
        reading = nil
        self:SetScript("OnUpdate", nil)
        if r.gen ~= targetGen then Note("kind read dropped") return end
        lastModel, lastGen = m, r.gen
        Note("kind model=" .. tostring(m) .. (r.have and " cached" or r.loaded and " loaded" or ""))
        if m and r.plate and r.plate == TargetPlate() then byPlate[r.plate] = m end
        -- Emptied, so the next mob of this model isn't taken for a stale number.
        if actor.ClearModel then pcall(actor.ClearModel, actor) end
        for _, fn in ipairs(r.fns) do fn(m) end
    end
    function at.ModelRead(fn)
        if broken then return false end
        if reading and reading.gen == targetGen then
            reading.fns[#reading.fns + 1] = fn
            return true
        end
        if not actor then
            local ok = pcall(function()
                frame = CreateFrame("ModelScene")
                actor = frame:CreateActor(nil, "ModelSceneActorTemplate")
            end)
            if not ok or not actor or not actor.SetModelByUnitCreatureDisplayID or not actor.GetModelFileID then
                broken = true
                return false
            end
            pcall(function()
                actor:HookScript("OnModelLoaded", function() if reading then reading.loaded = true end end)
            end)
        end
        local plate = TargetPlate()
        local have = lastGen == targetGen and lastModel or plate and byPlate[plate] or nil
        if have then
            reading = { gen = targetGen, by = GetTime() + WAIT, fns = { fn }, have = have }
            frame:SetScript("OnUpdate", Step)
            return true
        end
        if actor.ClearModel then pcall(actor.ClearModel, actor) end
        local stale = Number()
        local ok, took = pcall(actor.SetModelByUnitCreatureDisplayID, actor, "target")
        if not ok or Plain(took) == false then
            Note("kind ask refused" .. (ok and "" or " (error)"))
            return false
        end
        reading = { gen = targetGen, by = GetTime() + WAIT, fns = { fn }, stale = stale, plate = plate }
        frame:SetScript("OnUpdate", Step)
        return true
    end
    function at.ModelNow() return lastGen == targetGen and lastModel or nil end

    -- What kind of mob, where its name is hidden: dungeon, model, elite or not; nil elsewhere or not read yet.
    -- Mobs of one model differ, so what's kept by it is used only once two agreed (Mob.lua, SpeedFill.lua).
    function at.Kind()
        local m = at.ModelNow()
        if not m or not at.Inside() then return nil end
        local ok, rank = pcall(UnitClassification, "target")
        rank = ok and Plain(rank) or "?"
        return addon_data.bands.InstanceKey() .. "|" .. m .. "|" .. tostring(rank)
    end
    local function Mob()
        if Plain(UnitExists("target")) ~= true or Plain(UnitIsPlayer("target")) ~= false then return false end
        return Plain(UnitCanAttack("player", "target")) == true
    end
    local function Arrived(m)
        local sw = addon_data.swing
        if m and sw and sw.MobKindArrived then sw.MobKindArrived() end
    end
    -- (Once every handler has seen the new target.) What the game answers about it, for the watch.
    local function Said(f, ...)
        local ok, v = pcall(f, ...)
        return not ok and "error" or Hidden(v) and "hidden" or tostring(v)
    end
    local function Look()
        local ok, mob = pcall(Mob)
        local asked
        if ok and mob and at.Inside() then asked = at.ModelRead(Arrived) end
        local sw = addon_data.swing
        if sw and sw.Recording and sw.Recording() then
            Note(string.format("kind look exists=%s player=%s attack=%s inside=%s asked=%s",
                Said(UnitExists, "target"), Said(UnitIsPlayer, "target"), Said(UnitCanAttack, "player", "target"),
                tostring(at.Inside() and true or false), tostring(asked)))
        end
    end
    addon_data.core.RegisterEvent("PLAYER_TARGET_CHANGED", function()
        if C_Timer and C_Timer.After then C_Timer.After(0, Look) end
    end)
    local function Gone(u) if type(u) == "string" and not Hidden(u) then byPlate[u] = nil end end
    addon_data.core.RegisterEvent("NAME_PLATE_UNIT_ADDED", Gone)
    addon_data.core.RegisterEvent("NAME_PLATE_UNIT_REMOVED", Gone)

    function at.ModelSeen(typeId)
        -- The five types the items answer never need a model.
        if type(typeId) ~= "number" or BY_TYPE_ID[typeId] and typeId ~= DEMON and typeId ~= GIANT then return end
        if lastGen == targetGen then at.ModelLearn(lastModel, typeId) return end
        at.ModelRead(function(m) at.ModelLearn(m, typeId) end)
    end

    -- Every item silent: true while the model is being read (Consider comes back after), false once read.
    local askedGen
    function at.ModelWait()
        if askedGen == targetGen then return reading ~= nil and reading.gen == targetGen end
        askedGen = targetGen
        return at.ModelRead(function(m)
            local id = m and at.ForModel(m)
            Note("model " .. tostring(m) .. " -> " .. tostring(id))
            if not id then Consider() return end
            local plate = TargetPlate()
            if plate then known[plate] = id end
            unlisted = false
            Want(id)
            if pressGen == targetGen then
                pressGen = nil
                if not Active(id) then SetNow(id, "press") end
            end
            -- (The name may still be wanted.)
            Consider()
        end)
    end
end

-- True when only the game's answer can tell (type and name hidden, plate not asked yet).
local function TrackNeedsAsk(u)
    local okT, rawKind, rawId = pcall(UnitCreatureType, u)
    local kind = okT and Plain(rawKind) or nil
    local typeId = okT and Plain(rawId) or nil
    -- Other languages name the type in their words, so its number goes before the name.
    if type(typeId) == "number" then
        if kind and not TRACK[kind] then KindLearn(kind, typeId) end
        at.ModelSeen(typeId)
        Want(BY_TYPE_ID[typeId])
        return false
    end
    -- Only the word: English, a known word of this language, or one learned outside (a critter's too: no /point).
    -- An unknown word goes on to the ask below, like a hidden type.
    if kind then
        if TRACK[kind] then Want(TRACK[kind]) return false end
        local n = KindId(kind)
        if n then Want(BY_TYPE_ID[n]) return false end
        if English() then return false end
        Note("type word unknown: " .. tostring(kind))
    end
    -- Type hidden: a Beast-only spell's range check answers on a beast only, in dungeons too.
    if at.IsBeast() then Want(TRACK.Beast) return false end
    local byItem, allSilent = at.ByItem()
    if byItem then Want(byItem) return false end
    -- Type hidden but the name readable: the list by name.
    local okN, rawName = pcall(UnitName, u)
    local tname = okN and Plain(rawName) or nil
    local byName = type(tname) == "string" and at.ForName(tname)
    if byName then Want(byName) return false end
    -- Hidden: kept for the button's strip; never compared, only handed on.
    if okT and Hidden(rawId) then hiddenType, hasHidden = rawId, true end
    -- Hidden: a plate already asked about keeps its answer.
    local plate = TargetPlate()
    if plate and known[plate] ~= nil then
        if known[plate] then Want(known[plate]) else unlisted = true end
        return false
    end
    return true, allSilent
end

-- A whisper got no echo (or was refused): /point that target.
function at.WhisperMissed(gen)
    missGen = gen
    missRow = missRow + 1
    if not InFight() then joinMiss = joinMiss + 1 end
    if missRow >= MISS_LIMIT then
        missRow, joinMiss = 0, 0
        if InFight() then
            fightBad = true
            Note("whisper: " .. MISS_LIMIT .. " misses in a fight, /point till it ends")
        else
            whisperDead = true
            Note("whisper: " .. MISS_LIMIT .. " misses, /point till a loading screen")
        end
    elseif not joinLocked and not InFight() and joinMiss >= JOIN_MISSES then
        -- Never echoed: maybe the name's join is wrong here.
        missRow, joinMiss = 0, 0
        if NextJoin() then
            Note("whisper: no echo, trying the name as " .. tostring(Me()))
        else
            whisperDead = true
            Note("whisper: no echo with any join, /point from now on")
        end
    else
        Note("whisper: no echo (" .. missRow .. " in a row), /point for this target")
    end
end

-- The game blocks addon chat and emotes in a boss encounter ("ADDON BLOCKED"), and pcall doesn't catch a block.
-- So no ask while chat is locked, an encounter runs, or one was just blocked (until fight or encounter ends).
local encounterOn, chatBlocked = false, false
local function ChatLocked()
    if encounterOn or chatBlocked then return true end
    if C_ChatInfo and C_ChatInfo.InChatMessagingLockdown then
        local ok, v = pcall(C_ChatInfo.InChatMessagingLockdown)
        if ok and not Hidden(v) and v == true then return true end
    end
    if IsEncounterInProgress then
        local ok, v = pcall(IsEncounterInProgress)
        if ok and not Hidden(v) and v == true then return true end
    end
    return false
end
at.ChatLocked = ChatLocked
function at.SetEncounter(on) encounterOn = on and true or false if not on then chatBlocked = false end end
function at.ChatBlocked(fn)
    if fn == "SendChatMessage()" or fn == "PerformEmote()" or fn == "DoEmote()" then
        if not chatBlocked then Note("chat blocked by the game (" .. tostring(fn) .. "): no asks until the fight ends") end
        chatBlocked = true
    end
end
function at.ChatUnblock() chatBlocked = false end

-- The hover read: the hidden type goes in a text link under the mouse, and the game hands the link's text back
-- readable when the cursor is over it. Tried before any whisper: HOVER_TRIES reads, HOVER_AGAIN s apart.
-- With the camera held (no cursor) it's let go for the read.
local HOVER_WAIT, HOVER_FONT, HOVER_IN = 0.15, 64, 12
local HOVER_TRIES, HOVER_AGAIN = 3, 1
local hover = { misses = 0, read = 0, seq = 0, tries = 0 }
at.hover = hover
local hoverGen
local function NewHoverFrame()
    if not (CreateFrame and GetCursorPosition) then return nil end
    local f = CreateFrame("Frame", nil, UIParent)
    if not (f.SetHyperlinksEnabled and f.CreateFontString) then return nil end
    f:SetFrameStrata("TOOLTIP")
    f:SetSize(48, 48)
    f:EnableMouse(true)
    if f.SetMouseClickEnabled then pcall(f.SetMouseClickEnabled, f, false) end
    if not pcall(f.SetHyperlinksEnabled, f, true) then return nil end
    local fs = f:CreateFontString(nil, "OVERLAY")
    if not pcall(fs.SetFont, fs, STANDARD_TEXT_FONT or "Fonts\\FRIZQT__.TTF", HOVER_FONT, "") then return nil end
    fs:SetJustifyH("LEFT")
    if fs.SetWordWrap then fs:SetWordWrap(false) end
    fs:SetPoint("LEFT", f, "LEFT", 0, 0)
    fs:SetAlpha(0)
    f.fs = fs
    f:Hide()
    return f
end
local function HoverFrame()
    if hover.frame == nil then hover.frame = NewHoverFrame() or false end
    return hover.frame or nil
end
local function HoverPlace(f)
    local s = UIParent:GetEffectiveScale() or 1
    local x, y = GetCursorPosition()
    f:ClearAllPoints()
    local ox, oy = addon_data.core.Off()
    f:SetPoint("LEFT", UIParent, "BOTTOMLEFT", x / s - HOVER_IN - ox, y / s - oy)
end
-- With the left button held the game names nothing under the cursor, and freeing the camera would stop a run
-- on both buttons.
local function LeftDown()
    if not IsMouseButtonDown then return false end
    local ok, down = pcall(IsMouseButtonDown, "LeftButton")
    return ok and Plain(down) == true
end
local function HoverEnd()
    local live = hover.live
    hover.live = nil
    if hover.frame then
        hover.frame:SetScript("OnUpdate", nil)
        hover.frame:Hide()
    end
    -- The camera was let go for this read: held again if the button still is.
    if live and live.look then
        local ok, down = pcall(IsMouseButtonDown, "RightButton")
        if ok and Plain(down) == true then pcall(MouselookStart) end
    end
    return live
end
local function HoverMiss(why)
    local live = HoverEnd()
    if not live then return end
    hover.misses = hover.misses + 1
    Note("hover miss: " .. why)
    if live.gen ~= targetGen then return end
    if hover.tryGen ~= targetGen then hover.tryGen, hover.tries = targetGen, 0 end
    hover.tries = hover.tries + 1
    -- Read again by itself, HOVER_TRIES times; only then a whisper.
    if hover.tries < HOVER_TRIES and C_Timer and C_Timer.After then
        hoverGen = nil
        local gen = targetGen
        C_Timer.After(HOVER_AGAIN, function()
            if gen == targetGen and not hover.live and hoverGen ~= targetGen then Consider() end
        end)
        return
    end
    hoverGen = targetGen
    Consider()
end
local function HoverGot(body)
    local live = HoverEnd()
    if not live then return end
    hover.misses = 0
    if live.gen ~= targetGen then Note("hover: target changed meanwhile") return end
    local n, word = body:match("^(%d*):(.*)$")
    n = tonumber(n)
    if not word then word = body end
    local id = n and BY_TYPE_ID[n] or nil
    if n and word ~= "" and not TRACK[word] then KindLearn(word, n) end
    if n then at.ModelLearn(at.ModelNow(), n) end
    if not id then
        id = TRACK[word]
        local k = not id and KindId(word)
        if k then id = BY_TYPE_ID[k] end
    end
    Note("hover read: " .. tostring(n) .. " " .. tostring(word) .. " -> " .. tostring(id))
    -- A type read for sure with nothing to track (a critter): no ask.
    local sure = id ~= nil or n ~= nil or English() or KindId(word) ~= nil
    if not sure then Consider() return end
    hover.read = hover.read + 1
    if live.plate then known[live.plate] = id or false end
    if not id then
        unlisted = true
        Refresh()
        return
    end
    unlisted = false
    Want(id)
    if pressGen == targetGen then
        pressGen = nil
        if not Active(id) then SetNow(id, "press") end
    end
    Refresh()
end
local function HoverEnter(_, link, text)
    local live = hover.live
    if not live then return end
    if Hidden(link) or type(link) ~= "string" then HoverMiss("hidden link") return end
    if link ~= live.tag then return end
    if Hidden(text) or type(text) ~= "string" then HoverMiss("hidden text") return end
    HoverGot(text:match("|h(.-)|h") or text)
end
local function HoverStart(plate)
    if hover.dead or hover.live then return false end
    if IsMouselooking and IsMouselooking() then return false end
    local f = HoverFrame()
    if not f then hover.dead = true return false end
    local okT, kind, id = pcall(UnitCreatureType, "target")
    if not okT or not Hidden(kind) then return false end
    hover.seq = hover.seq + 1
    local tag = "asfkind:" .. hover.seq
    -- (Hidden values only joined and handed on, never looked at.)
    local ok, text = pcall(function() return "|H" .. tag .. "|h" .. id .. ":" .. kind .. "|h" end)
    if not ok then ok, text = pcall(function() return "|H" .. tag .. "|h:" .. kind .. "|h" end) end
    if not ok or not pcall(f.fs.SetText, f.fs, text) then HoverEnd() hover.dead = true return false end
    hover.live = { gen = targetGen, plate = plate, tag = tag, by = GetTime() + HOVER_WAIT }
    hover.triedGen = targetGen
    f:SetScript("OnHyperlinkEnter", HoverEnter)
    f:SetScript("OnUpdate", function(self)
        local live = hover.live
        if not live then self:SetScript("OnUpdate", nil) return end
        if LeftDown() then
            HoverEnd()
            if live.gen == targetGen then hoverGen = nil Consider() end
            return
        end
        if GetTime() > live.by then HoverMiss("no answer") return end
        HoverPlace(self)
    end)
    HoverPlace(f)
    f:Show()
    return true
end
at.HoverEnter = HoverEnter
-- Camera held and the name asked for isn't listed: read once the cursor is back, while still the target.
local HOVER_LATER = 30
-- again: also for a target read before (a miss, or never started).
local function HoverLater(again)
    if hover.dead or (not again and hover.triedGen == targetGen) or not (CreateFrame and IsMouselooking) then return end
    local w = hover.waiter or CreateFrame("Frame")
    hover.waiter = w
    local gen, by = targetGen, GetTime() + HOVER_LATER
    w:SetScript("OnUpdate", function(self)
        if gen ~= targetGen or hover.dead or GetTime() > by then self:SetScript("OnUpdate", nil) return end
        if IsMouselooking() or LeftDown() then return end
        self:SetScript("OnUpdate", nil)
        Note("hover: cursor back")
        HoverStart(TargetPlate())
    end)
end

-- Waits for the left button to come up, then reads. Held past a click (LEFT_AUTO s; a press: LEFT_PRESS) the
-- whisper goes instead, needing no cursor. In a fight Automatic can't switch, so LEFT_FIGHT.
-- Returns whether to wait on.
local LEFT_AUTO, LEFT_PRESS, LEFT_FIGHT = 0.35, 0.05, 2.3
local function LeftWait()
    local w = hover.leftWaiter or CreateFrame("Frame")
    hover.leftWaiter = w
    if w.gen ~= targetGen then w.gen, w.since, w.asked = targetGen, GetTime(), nil end
    w:SetScript("OnUpdate", function(self)
        if self.gen ~= targetGen then self:SetScript("OnUpdate", nil) return end
        if not LeftDown() then
            self:SetScript("OnUpdate", nil)
            Note("hover: left button up")
            Consider()
            return
        end
        local by = self.since + (pressGen == targetGen and LEFT_PRESS or InFight() and LEFT_FIGHT or LEFT_AUTO)
        if not self.asked and GetTime() >= by then
            self.asked = true
            Consider()
        end
    end)
    return not w.asked
end

local askSeq = 0        -- each whisper ask's number (its no-echo check)
local askGen            -- the target (targetGen) the open ask is for
function Consider()
    local track, names = On(), NameWanted()
    if not track and not names then return end
    if track and PvP() then Want(TRACK.Humanoid) return end
    local u = "target"
    if Plain(UnitExists(u)) ~= true then return end
    if Plain(UnitCanAttack("player", u)) ~= true then return end
    if Plain(UnitIsPlayer(u)) ~= false then return end
    if Plain(UnitIsDead(u)) ~= false then return end
    local plate = TargetPlate()
    local needTrack, allSilent
    if track then needTrack, allSilent = TrackNeedsAsk(u) end
    -- A Demon, a Giant or nothing to track: its model first, free and silent.
    if needTrack and allSilent and at.ModelWait() then return end
    -- The name: wanted only while hidden, and once per plate.
    local needName = false
    if names then
        local okN, rawName = pcall(UnitName, u)
        if okN and Hidden(rawName) then
            if plate and plateName[plate] then
                if nameGen ~= targetGen then NameArrived(plateName[plate]) end
            elseif nameGen ~= targetGen and at.WhisperInline() then
                needName = true
            end
        end
    end
    -- Only Automatic asks by itself for tracking; Button (strip needs none) and Macro wait for a press.
    if needTrack and not AutoOn() and pressGen ~= targetGen then needTrack = false end
    -- Nock: "Ask by chat" off: the silent answers only.
    if needTrack and not AskOn() then needTrack = false end
    if not needTrack and not needName then return end
    -- The hover read first (a hidden name still needs the whisper, which answers both).
    if hover.live and hover.live.gen ~= targetGen then HoverEnd() end
    if hover.live then return end
    -- (Chat locked: no whisper can go, so the read does tracking and the name waits.)
    if needTrack and (not needName or ChatLocked()) and hoverGen ~= targetGen then
        local held = not hover.dead and CreateFrame and LeftDown()
        if held and LeftWait() then return end
        -- The camera held (no cursor): read once it's back, nothing sent.
        if not held and not hover.dead and IsMouselooking and IsMouselooking() and CreateFrame then
            -- The camera is let go for the moment the read takes, then held again.
            if MouselookStop and MouselookStart and IsMouseButtonDown then
                pcall(MouselookStop)
                if not IsMouselooking() then
                    hoverGen = targetGen
                    if HoverStart(plate) then
                        hover.live.look = true
                        hover.peeks = (hover.peeks or 0) + 1
                        return
                    end
                    pcall(MouselookStart)
                else
                    hover.peekRefused = true
                end
            end
            HoverLater(true)
            return
        end
        if not held then
            hoverGen = targetGen
            if HoverStart(plate) then return end
        end
    end
    if pointGen == targetGen then return end
    if ChatLocked() then return end
    -- A whisper echoes the bare name (any language); a /point needs this language's list, for tracking only.
    local byWhisper = not whisperDead and not (fightBad and InFight())
        and missGen ~= targetGen and SendChatMessage ~= nil and Me() ~= nil
        and not at.noChatFilter and at.WhisperInline()
    if not byWhisper and not (needTrack and CanPoint()) then return end
    -- Else ask the game: at most every EMOTE_EVERY s and one at a time (a second could take the first's answer).
    -- Too soon: queued.
    local now = GetTime()
    local readyAt = emoteAt + (byWhisper and WHISPER_EVERY or EMOTE_EVERY)
    if answerBy and answerBy > readyAt then readyAt = answerBy end
    if byWhisper then
        readyAt = math.max(readyAt, BudgetAt(now))
        if lateUntil and now < lateUntil then readyAt = math.max(readyAt, lateUntil) end
        -- The open whisper, not echoed yet: its echo may still come.
        if askVia == "whisper" and not echoed and hideUntil and now < hideUntil then
            readyAt = math.max(readyAt, hideUntil)
        end
    end
    if now < readyAt then Queue(readyAt) return end
    if Plain(UnitIsDeadOrGhost("player")) == true then return end
    -- One wait for the answer, no-echo check and hidden chat lines, so a slow echo is neither missed nor shown.
    local wait = AnswerWait()
    emoteAt, answerBy = now, now + wait
    pointPlate, pointLost, pointGen, askGen = plate, false, targetGen, targetGen
    if byWhisper then
        hideUntil = now + wait + 2
        sentTo = Me()
        Owe(now)
        sentAt[#sentAt + 1] = now
        askVia, echoed = "whisper", false
        askSeq = askSeq + 1
        local seq = askSeq
        local ok = pcall(SendChatMessage, "%t", "WHISPER", nil, Me())
        Note("whisper" .. (ok and "" or " refused") .. " plate=" .. tostring(plate))
        if ok then
            local gen, forTrack = targetGen, needTrack
            local due, waited = now + wait + 0.05, false
            local function Check()
                -- (The game stood still: the answer may still come in this picture.)
                if not waited and GetTime() - due > 0.3 then
                    waited = true
                    C_Timer.After(0, Check)
                    return
                end
                -- Only this ask's own check (a later one has its own).
                if askSeq ~= seq or askVia ~= "whisper" or echoed then return end
                askVia, answerBy = nil, nil
                lateUntil = hideUntil
                at.WhisperMissed(gen)
                -- Tracking's ask: this target asked again at once.
                if forTrack and gen == targetGen and pointGen == gen then
                    pointGen, emoteAt = -1, -math.huge
                    Consider()
                end
            end
            C_Timer.After(wait + 0.05, Check)
            return
        end
        at.WhisperMissed(targetGen)
        if not (needTrack and CanPoint()) then answerBy, askVia = nil, nil return end
    end
    askVia = "point"
    local ok = pcall(DoEmote, "POINT")
    Note("point" .. (ok and "" or " failed") .. " plate=" .. tostring(plate))
end

function at.OnTarget()
    targetGen = targetGen + 1
    -- What the last target wanted isn't this one's.
    wanted, owed, hiddenType, hasHidden, unlisted = nil, false, nil, false, false
    at.skipped = nil
    Consider()
    Refresh()
end

-- Whether an answer is for your current target: by plate, else by no target change since the ask.
local function StillAsked()
    if pointPlate then return TargetPlate() == pointPlate end
    return askGen == targetGen
end

local Answered
function at.OnEmote(text, sender)
    -- The sender as written shows how this client joins a two-part name.
    local whoSeen = Plain(sender)
    lastEmote = { text = Plain(text), textState = State(text),
        sender = State(sender) .. (type(whoSeen) == "string" and (" \"" .. whoSeen .. "\"") or ""),
        ours = askVia == "point" and answerBy ~= nil and GetTime() <= answerBy }
    if askVia ~= "point" or not answerBy or GetTime() > answerBy then return end
    text = Plain(text)
    if type(text) ~= "string" then return end
    -- Only ASF's own /point ("You point at X."); English clients.
    local name
    if English() then
        name = text:match("^You point at (.+)%.$")
    else
        -- Other languages: your own emote (sender readable), the name found in it.
        local who = Plain(sender)
        local me = Plain(UnitName("player"))
        Note("emote sender " .. (Hidden(sender) and "hidden" or type(who) == "string" and "read" or "none"))
        -- Others' emotes name them ("X points at Y."); yours doesn't. A sender that isn't quite your name (seen
        -- on zhCN) still counts when the line doesn't name them.
        local short = type(who) == "string" and who:match("^[^-]+") or nil
        if short and short ~= "" and type(me) == "string" and who ~= me and short ~= me
            and text:find(short, 1, true) then
            lastEmote.name = "someone else's (" .. who .. ")"
            return
        end
        if short and type(me) == "string" and who ~= me and short ~= me then
            Note("emote sender " .. who .. " isn't " .. me .. ", line doesn't name them: ours")
        end
        -- Our own line's sender is our name as written: the whisper uses it and is tried again. Once a session,
        -- never over a join that echoed; fights keep their own rule (fightBad).
        if type(who) == "string" and who ~= "" and who ~= Me() and not joinLocked and not learnedOnce then
            meLearned, whisperDead, learnedOnce = who, false, true
            Note("name learned from /point: " .. who)
        end
        name = NameIn(text)
        lastEmote.name = name or "no listed name"
        -- Can't tell it's ours: only a listed name counts.
        if not name and (type(who) ~= "string" or type(me) ~= "string") then return end
        if not name then
            -- Ours, but no listed name in it: an unlisted mob.
            answerBy = nil
            if pointPlate and not pointLost then known[pointPlate] = false end
            if not StillAsked() then return end
            unlisted = true
            Refresh()
            return
        end
    end
    if not name then return end
    Answered(name)
end

-- The whisper's echo: the bare name. To someone readable and not you: the player's own whisper. To you, or
-- nobody readable with a listed name: ASF's answer.
function at.OnWhisper(text, to)
    if askVia ~= "whisper" or not answerBy then
        -- A late echo: too late for its target, but the name works, so take back the miss.
        if hideUntil and GetTime() <= hideUntil and IsMe(to) == true then
            joinLocked, missRow, joinMiss = true, 0, 0
            Note("whisper: late echo, name kept")
            -- A whisper held back for it goes now.
            if lateUntil then
                lateUntil = nil
                if waiting then
                    waiting:Cancel()
                    waiting = nil
                    Consider()
                end
            end
        end
        return
    end
    local mine = IsMe(to)
    if mine == false then return end
    text = Plain(text)
    lastEmote = { text = text, textState = State(text), sender = "whisper to " .. State(to), ours = true }
    if type(text) ~= "string" or text == "" then return end
    if not mine and not at.ForName(text) then return end
    echoed = true
    -- This name works: kept.
    joinLocked, missRow, joinMiss, lateUntil = true, 0, 0, nil
    if askGen ~= at.TargetGen() then
        answerBy = nil
        Note("whisper echo for an old target, dropped")
    else
        lastEmote.name = text
        if pointPlate and not pointLost then plateName[pointPlate] = text end
        NameArrived(text)
        if On() then Answered(text) else answerBy = nil end
    end
    -- A target queued behind this ask: asked now.
    if waiting and not answerBy then
        waiting:Cancel()
        waiting = nil
        Consider()
    end
end

function Answered(name)
    answerBy = nil
    -- The pointed plate went away: its token may be another mob, so drop the answer.
    if pointLost then
        Note("name=" .. name .. " plate gone")
        return
    end
    local id = at.ForName(name)
    Note("name=" .. name .. " list=" .. tostring(id))
    if pointPlate then
        known[pointPlate] = id or false
    end
    -- Tabbed off first: a plate keeps the answer; tracking waits until it's targeted again.
    if not StillAsked() then return end
    if not id then
        unlisted = true
        Refresh()
        HoverLater()
    end
    if id then
        Want(id)
        -- Asked by a press: switched now, in a fight too.
        if pressGen == targetGen then
            pressGen = nil
            if not Active(id) then SetNow(id, "press") end
        end
    end
end

local function PlateChanged(u)
    if type(u) ~= "string" or Hidden(u) then return end
    known[u] = nil
    plateName[u] = nil
    if u == pointPlate then pointLost = true end
end

-- A fight's end: the switch it owed (no hand pick since).
function at.OnFightEnd()
    -- Whispers missed in that fight: tried again in the next.
    fightBad = false
    if owed and wanted and AutoOn() and not InFight() and not Staying() then
        owed = false
        SetNow(wanted, "fight over")
    end
    Refresh()
end

function at.OnStayEnd()
    -- (Out of view: still owed to the button, never switched by itself.)
    if owed and wanted and AutoOn() and not InFight() and not Staying() and not (Gone() and not PvP()) then
        owed = false
        SetNow(wanted, "feign or far sight over")
    end
    Refresh()
end

function at.OnZone()
    if On() and PvP() then Want(TRACK.Humanoid) end
end

-- A loading screen: every plate is new.
function at.OnWorld()
    wipe(known)
    wipe(plateName)
    pointPlate, pointLost, answerBy, askVia = nil, false, nil, nil
    whisperDead, fightBad = joinsFailed, false
    missRow, missGen, joinMiss, lateUntil = 0, nil, 0, nil
    held = nil
    wanted, owed, lastCur, hiddenType, hasHidden, unlisted = nil, false, Current(), nil, false, false
    at.skipped = nil
    at.OnZone()
    Refresh()
end

function at.OnLoad()
    local db = DB()
    if not db then return end
    -- Names taught by hand, from before the list: gone.
    db.track_names = nil
    -- The two ticks before the menu: into the tick and menu.
    if db.auto_track then
        db.track_on = true
        db.track_mode = db.track_button_off and "auto" or nil
    end
    -- Older saves with Off in the menu: a mode picked means on.
    if db.track_on == nil and db.track_mode ~= nil then
        db.track_on = true
    end
    db.auto_track, db.track_button_off = nil, nil
    -- Nothing to switch with (Talented alone, from older settings): back to Automatic + Button.
    if db.track_mode == "none" and not db.track_macro then db.track_mode = nil end
    talented = nil
    lastCur = Current()
    at.LoadItems()
    Me()
end

local core = addon_data.core
core.RegisterEvent("PLAYER_TARGET_CHANGED", at.OnTarget)
core.RegisterEvent("CHAT_MSG_TEXT_EMOTE", function(text, sender) at.OnEmote(text, sender) end)
core.RegisterEvent("CHAT_MSG_WHISPER_INFORM", function(text, to) at.OnWhisper(text, to) end)
core.RegisterEvent("PLAYER_REGEN_ENABLED", function(...) at.ChatUnblock() return at.OnFightEnd(...) end)
core.RegisterEvent("ENCOUNTER_START", function() at.SetEncounter(true) end)
core.RegisterEvent("ENCOUNTER_END", function() at.SetEncounter(false) end)
core.RegisterEvent("PLAYER_ENTERING_WORLD", function() at.SetEncounter(false) end)
core.RegisterEvent("ADDON_ACTION_BLOCKED", function(who, fn)
    if who == addon_name then at.ChatBlocked(fn) end
end)
core.RegisterEvent("PLAYER_REGEN_DISABLED", function() Refresh() end)
-- The feign's end (the aura gone): the switch it held back, if no fight is on.
do
    local was, looks = false, false
    local function Look()
        local f = Feigned()
        if was and not f then at.OnStayEnd() end
        was = f
        -- (Its end may come with no buff change told: looked at until then.)
        if f and not looks and C_Timer and C_Timer.After then
            looks = true
            C_Timer.After(0.5, function() looks = false Look() end)
        end
    end
    core.RegisterPlayerEvent("UNIT_AURA", Look)
end
-- Looking from elsewhere starts or ends.
core.RegisterPlayerEvent("UNIT_SPELLCAST_CHANNEL_START", function(_, _, id)
    id = Plain(id)
    farCast = nil
    if id ~= nil then farCast = FAR[id] == true end
    if On() then Far() end
end)
core.RegisterPlayerEvent("UNIT_SPELLCAST_CHANNEL_STOP", function()
    farCast = nil
    if On() then Far() end
end)
core.RegisterEvent("MINIMAP_UPDATE_TRACKING", at.OnTrackingChanged)
core.RegisterEvent("PLAYER_ENTERING_WORLD", at.OnWorld)
core.RegisterEvent("PLAYER_ENTERING_WORLD", function() at.ForgetOwed() end)
core.RegisterEvent("NAME_PLATE_UNIT_ADDED", PlateChanged)
core.RegisterEvent("NAME_PLATE_UNIT_REMOVED", PlateChanged)
core.RegisterEvent("ZONE_CHANGED_NEW_AREA", at.OnZone)
core.RegisterEvent("PLAYER_LOGIN", at.OnLoad)
-- Talents changed: Improved Tracking looked up again.
local function TalentsChanged() talented = nil Refresh() end
core.RegisterEvent("CHARACTER_POINTS_CHANGED", TalentsChanged)
core.RegisterEvent("PLAYER_TALENT_UPDATE", TalentsChanged)
-- A spec swap may send only these.
core.RegisterEvent("ACTIVE_TALENT_GROUP_CHANGED", TalentsChanged)
core.RegisterEvent("SPELLS_CHANGED", TalentsChanged)
at.TRACK = TRACK
