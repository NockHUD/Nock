-- Tests/whats_new_view_test.lua
-- UI/Frame_WhatsNew.lua's rows (Nock.WhatsNewRows) and the General page's "Show what's new after an update".
-- Run from the repo root: luajit Tests/whats_new_view_test.lua

local pass, fail = 0, 0
local function ok(c, n) if c then pass = pass + 1 else fail = fail + 1; print("FAIL: " .. n) end end

local h = dofile("Tests/lib/options_harness.lua")
local Nock, W, opts = h({ forever = true })
dofile("UI/Frame_WhatsNew.lua")
local Rows = Nock.WhatsNewRows
ok(type(Rows) == "function", "Nock.WhatsNewRows exists")

local list = {
  { version = "2.2.0", entries = { { title = "A", short = "a.", full = "a. More." }, { title = nil, short = "b.", full = "b. More." } } },
  { version = "2.1.9", entries = { { title = "C", short = "c.", full = "c. More." } } },
}
local r = Rows(list, {})
ok(#r == 7, "version, 2 entries, toggle, version, entry, toggle (got " .. #r .. ")")
ok(r[1].kind == "version" and r[1].version == "2.2.0" and r[1].latest == true, "first version row is the latest")
ok(r[2].kind == "entry" and r[2].title == "A" and r[2].text == "a.", "short text by default")
ok(r[3].title == nil and r[3].text == "b.", "an entry without a title")
ok(r[4].kind == "toggle" and r[4].version == "2.2.0" and r[4].label == "Full notes", "toggle row: Full notes")
ok(r[5].kind == "version" and r[5].latest == false, "older version is not the latest")
local o = Rows(list, { ["2.2.0"] = true })
ok(o[2].text == "a. More." and o[4].label == "Short notes" and o[6].text == "c.", "an open version shows full text, others stay short")

-- The list ends above the footer.
local V = Nock.UI.WhatsNew
ok(V.LIST_TOP and V.LIST_H and V.FOOT_H and V.HEIGHT and V.LIST_TOP + V.LIST_H + V.FOOT_H <= V.HEIGHT,
  "the footer does not cover the list: " .. tostring(V.LIST_TOP) .. "+" .. tostring(V.LIST_H) .. "+" .. tostring(V.FOOT_H) .. " <= " .. tostring(V.HEIGHT))

-- General page toggle
local function find(t, key)
  if type(t) ~= "table" then return nil end
  if t.args then
    if t.args[key] then return t.args[key] end
    for _, v in pairs(t.args) do local f = find(v, key) if f then return f end end
  end
end
local row = find(opts, "whatsNewEnabled")
ok(row ~= nil and row.type == "toggle", "General page: Show what's new after an update")
if row then
  Nock.db.global.whatsNew = false
  ok(row.get() == true, "on by default")
  row.set(nil, false)
  ok(type(Nock.db.global.whatsNew) == "table" and Nock.db.global.whatsNew.enabled == false and row.get() == false, "off: saved account-wide")
  row.set(nil, true)
  ok(Nock.db.global.whatsNew.enabled == true, "back on")
end

print(("%d passed, %d failed"):format(pass, fail))
os.exit(fail == 0 and 0 or 1)
