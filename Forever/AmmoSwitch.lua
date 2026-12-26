-- Forever/AmmoSwitch.lua
-- Ammo switching (WoW Forever): boss ammo loaded before a boss pull and everyday ammo after it, plus the reads behind the ammo pop-out. Idea by Adrym (Adam) and FunDinosaur.

local Nock = LibStub("AceAddon-3.0"):GetAddon("Nock")

-- ---------------------------------------------------------------------------
-- Pure decisions (Tests/ammo_switch_test.lua). `r` is a table of game reads,
-- `o` the settings (profile keys plus bossId / everydayId from db.char).
-- ---------------------------------------------------------------------------
local AS = {}
Nock.AmmoSwitch = AS

AS.COUNTDOWN_GRACE = 10   -- a countdown that ended this long ago still counts
AS.SLOT_CAP = 8           -- the most ammo the pop-out lists

-- Projectile subclass -> the ranged weapon subclasses it fits.
local FITS = {
  [2] = { [2] = true, [18] = true },   -- arrows: bow, crossbow
  [3] = { [3] = true },                -- bullets: gun
}

function AS.Fits(ammoSubclass, weaponSubclass)
  local t = ammoSubclass and FITS[ammoSubclass]
  return t ~= nil and weaponSubclass ~= nil and t[weaponSubclass] == true
end

-- A living, attackable boss on target. Raids: UnitIsBossMob or level -1
-- (both plain in a fight). Dungeons, when asked: UnitIsBossMob alone, since
-- dungeon bosses show a normal level.
function AS.IsBossTarget(r, o)
  if not (r.exists and not r.dead and r.canAttack) then return false end
  if r.instanceType == "raid" then
    return r.isBossMob == true or r.level == -1
  end
  if r.instanceType == "party" and o.ammoBossDungeon then
    return r.isBossMob == true
  end
  return false
end

function AS.WantBoss(r, o)
  if r.inCombat then return false end
  local ends = r.countdownEndsAt
  if o.ammoBossCountdown and ends and r.now and r.now <= ends + AS.COUNTDOWN_GRACE then
    return true
  end
  return AS.IsBossTarget(r, o)
end

local function usable(r, id)
  if not id then return false end
  local n = r.bagCount and r.bagCount[id] or 0
  return n > 0 and AS.Fits(r.subclassOf and r.subclassOf[id], r.weaponSubclass)
end

function AS.PlanSwap(r, o)
  if not o.ammoBoss then return nil end
  local id = o.bossId
  if not id or r.loadedId == id or not usable(r, id) then return nil end
  if not AS.WantBoss(r, o) then return nil end
  return id
end

-- After the fight: back to everyday, but only from boss ammo Nock loaded
-- (a hand pick is never undone).
function AS.PlanBack(r, o)
  if not (o.ammoBackAfter and r.autoLoaded) then return nil end
  local id = o.everydayId
  if not id or r.loadedId == id or not usable(r, id) then return nil end
  return id
end

function AS.Slots(r, cap)
  local out = {}
  for id in pairs(r.bagCount or {}) do
    if id ~= r.loadedId and usable(r, id) then out[#out + 1] = id end
  end
  table.sort(out)
  for i = #out, (cap or AS.SLOT_CAP) + 1, -1 do out[i] = nil end
  return out
end

function AS.IsLow(count, o, isBoss)
  if not o.ammoLowWarn then return false end
  if isBoss and not o.ammoLowBoss then return false end
  return (tonumber(count) or 0) < (tonumber(o.ammoLowCount) or 0)
end

if not Nock.NewModule then return end

-- ---------------------------------------------------------------------------
-- The module: game reads, swaps out of combat, state.ammoSwitch for the pop-out.
-- ---------------------------------------------------------------------------
local M = Nock:NewModule("AmmoSwitch", "AceEvent-3.0")

local PROJECTILE = 6
local RANGED_SLOT, AMMO_SLOT = 18, 0

local function plain(v) return Nock.Flavor.Plain(v) end
local function call(fn, ...)
  if type(fn) ~= "function" then return nil end
  local ok, a, b = pcall(fn, ...)
  if not ok then return nil end
  return plain(a), plain(b)
end

local function itemClass(id)
  local f = C_Item and C_Item.GetItemInfoInstant or _G.GetItemInfoInstant
  if not (id and f) then return nil end
  local ok, _, _, _, _, icon, classID, subclassID = pcall(f, id)
  if not ok then return nil end
  return plain(classID), plain(subclassID), plain(icon)
end

local function itemName(id)
  local f = C_Item and C_Item.GetItemNameByID or _G.GetItemInfo
  return call(f, id)
end

local function slotItem(bag, slot)
  if C_Container and C_Container.GetContainerItemInfo then
    local ok, info = pcall(C_Container.GetContainerItemInfo, bag, slot)
    if not ok or not info then return nil end
    return plain(info.itemID), plain(info.stackCount) or 1
  end
  return nil
end

local function numSlots(bag)
  local f = C_Container and C_Container.GetContainerNumSlots or _G.GetContainerNumSlots
  return call(f, bag) or 0
end

local function opts()
  local p, c = Nock.db.profile, Nock.db.char
  return {
    ammoBoss = p.ammoBoss, ammoBossCountdown = p.ammoBossCountdown,
    ammoBossDungeon = p.ammoBossDungeon, ammoBackAfter = p.ammoBackAfter,
    ammoLowWarn = p.ammoLowWarn, ammoLowCount = p.ammoLowCount, ammoLowBoss = p.ammoLowBoss,
    bossId = c.ammoBossId, everydayId = c.ammoEverydayId,
  }
end

local countdownEndsAt
local autoLoaded = false
local expectId          -- the ammo Nock just equipped, until it shows up loaded
local lastLoaded

function M:Read()
  local r = { bagCount = {}, subclassOf = {}, iconOf = {} }
  r.now = GetTime()
  r.inCombat = InCombatLockdown() and true or false
  r.loadedId = call(_G.GetInventoryItemID, "player", AMMO_SLOT)
  r.loadedCount = call(_G.GetInventoryItemCount, "player", AMMO_SLOT) or 0
  local _, wsub = itemClass(call(_G.GetInventoryItemID, "player", RANGED_SLOT))
  r.weaponSubclass = wsub
  local seen = Nock.db.char.ammoSeen
  for bag = 0, 4 do
    for slot = 1, numSlots(bag) do
      local id, n = slotItem(bag, slot)
      if id then
        local cls, sub, icon = itemClass(id)
        if cls == PROJECTILE then
          r.bagCount[id] = (r.bagCount[id] or 0) + n
          r.subclassOf[id], r.iconOf[id] = sub, icon
          if seen[id] ~= sub then seen[id] = sub end
        end
      end
    end
  end
  if r.loadedId then
    local _, sub, icon = itemClass(r.loadedId)
    r.subclassOf[r.loadedId], r.iconOf[r.loadedId] = sub, icon
    -- The loaded stack counts as in the bags (the slot holds a reference).
    if (r.bagCount[r.loadedId] or 0) < r.loadedCount then r.bagCount[r.loadedId] = r.loadedCount end
  end
  r.exists = call(_G.UnitExists, "target") == true
  r.dead = call(_G.UnitIsDeadOrGhost, "target") == true
  r.canAttack = call(_G.UnitCanAttack, "player", "target") == true
  r.isBossMob = call(_G.UnitIsBossMob, "target") == true
  r.level = call(_G.UnitLevel, "target")
  local _, kind = call(_G.IsInInstance)
  r.instanceType = kind
  r.countdownEndsAt = countdownEndsAt
  r.autoLoaded = autoLoaded
  return r
end

function M:Equip(id, line)
  if InCombatLockdown() then return end
  local f = C_Item and C_Item.EquipItemByName or _G.EquipItemByName
  if not f then return end
  if pcall(f, id) then
    expectId = id
    -- An equip that never lands (the item moved) must not block the next.
    C_Timer.After(2, function() if expectId == id then expectId = nil end end)
    local name = itemName(id) or ("item " .. id)
    Nock:Print(line:format(name))
  end
end

function M:Publish(r, o)
  if not r then r = self:Read() end
  o = o or opts()
  local st = Nock.state.ammoSwitch or { rev = 0 }
  Nock.state.ammoSwitch = st
  st.loadedId, st.count = r.loadedId, r.loadedCount
  st.icon = r.loadedId and r.iconOf[r.loadedId]
  st.isBoss = r.loadedId ~= nil and r.loadedId == o.bossId
  st.low = r.loadedId ~= nil and AS.IsLow(r.loadedCount, o, st.isBoss)
  st.countOf = r.bagCount
  if not r.inCombat then
    local ids = AS.Slots(r, AS.SLOT_CAP)
    local key = table.concat(ids, ",") .. "|" .. tostring(r.loadedId)
    if key ~= st.key then
      st.key, st.rev = key, st.rev + 1
      local slots = {}
      for i, id in ipairs(ids) do
        slots[i] = { id = id, icon = r.iconOf[id], isBoss = id == o.bossId }
      end
      st.slots = slots
      self:SendMessage("NOCK_AMMO_CHANGED")
    end
  end
end

function M:Check()
  if not Nock.isHunter then return end
  local r, o = self:Read(), opts()
  -- A loaded ammo Nock didn't put there is a hand pick: never undone.
  if r.loadedId ~= lastLoaded then
    if expectId and r.loadedId == expectId then
      expectId = nil
    else
      autoLoaded = false
    end
    lastLoaded = r.loadedId
  end
  if not r.inCombat and not expectId then
    local id = AS.PlanSwap(r, o)
    if id then
      autoLoaded = true
      self:Equip(id, "Boss ammo: loaded %s.")
    end
  end
  self:Publish(r, o)
end

function M:OnCombatEnd()
  if not Nock.isHunter then return end
  local r, o = self:Read(), opts()
  r.autoLoaded = autoLoaded
  local id = AS.PlanBack(r, o)
  if id then
    autoLoaded = false
    self:Equip(id, "Everyday ammo: loaded %s.")
  end
  self:Check()
end

function M:OnCountdown(_, _, seconds)
  local s = tonumber(plain(seconds))
  countdownEndsAt = s and (GetTime() + s) or nil
  self:Check()
end

function M:OnCountdownCancel()
  countdownEndsAt = nil
  self:Check()
end

-- /nock ammo: a copybox with the reads, the plan and the view's state.
function M:Command()
  local out = { "Nock ammo dump" }
  out[#out + 1] = "module enabled: " .. tostring(self:IsEnabled()) .. "  hunter=" .. tostring(Nock.isHunter)
    .. "  usesAmmo=" .. tostring(_G.UnitUsesAmmo and call(_G.UnitUsesAmmo, "player"))
  local ok, r = pcall(self.Read, self)
  if not ok then
    out[#out + 1] = "READ ERROR: " .. tostring(r)
  else
    local o = opts()
    out[#out + 1] = ("loaded: %s x%s  weaponSubclass=%s  inCombat=%s  instance=%s"):format(tostring(r.loadedId),
      tostring(r.loadedCount), tostring(r.weaponSubclass), tostring(r.inCombat), tostring(r.instanceType))
    for id, n in pairs(r.bagCount) do
      out[#out + 1] = ("  bag ammo %d x%d  subclass=%s fits=%s"):format(id, n, tostring(r.subclassOf[id]),
        tostring(AS.Fits(r.subclassOf[id], r.weaponSubclass)))
    end
    out[#out + 1] = "slots: " .. table.concat(AS.Slots(r, AS.SLOT_CAP), ",")
    out[#out + 1] = ("picks: boss=%s everyday=%s  ammoBar=%s ammoBoss=%s"):format(tostring(o.bossId),
      tostring(o.everydayId), tostring(Nock.db.profile.ammoBar), tostring(o.ammoBoss))
    out[#out + 1] = ("target: exists=%s dead=%s attack=%s bossMob=%s level=%s  wantBoss=%s  countdownEndsAt=%s"):format(
      tostring(r.exists), tostring(r.dead), tostring(r.canAttack), tostring(r.isBossMob), tostring(r.level),
      tostring(AS.WantBoss(r, o)), tostring(countdownEndsAt))
    out[#out + 1] = "autoLoaded=" .. tostring(autoLoaded) .. " expect=" .. tostring(expectId)
  end
  local st = Nock.state.ammoSwitch
  out[#out + 1] = st and ("state.ammoSwitch: loaded=%s count=%s rev=%s slots=%d"):format(tostring(st.loadedId),
    tostring(st.count), tostring(st.rev), st.slots and #st.slots or 0) or "state.ammoSwitch: nil"
  local V = Nock:GetModule("AmmoBarView", true)
  if V and V.DumpLines then V:DumpLines(out) else out[#out + 1] = "view: missing" end
  local text = table.concat(out, "\n")
  if Nock.UI and Nock.UI.ShowCopyBox then Nock.UI.ShowCopyBox(text) else Nock:Print(text) end
end

function M:OnEnable()
  if not Nock.isHunter then return end
  if _G.UnitUsesAmmo and call(_G.UnitUsesAmmo, "player") == false then return end
  local function on(ev, fn) pcall(self.RegisterEvent, self, ev, fn) end
  on("START_PLAYER_COUNTDOWN", "OnCountdown")
  on("CANCEL_PLAYER_COUNTDOWN", "OnCountdownCancel")
  on("PLAYER_TARGET_CHANGED", "Check")
  on("BAG_UPDATE_DELAYED", "Check")
  on("PLAYER_ENTERING_WORLD", "Check")
  on("PLAYER_REGEN_ENABLED", "OnCombatEnd")
  pcall(self.RegisterEvent, self, "UNIT_INVENTORY_CHANGED", function(_, unit)
    if unit == "player" then self:Check() end
  end)
  self:RegisterMessage("NOCK_AMMO_SETTINGS", "Check")
  self:Check()
end
