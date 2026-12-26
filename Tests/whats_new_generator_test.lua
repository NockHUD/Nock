-- Tests/whats_new_generator_test.lua
-- .claude/scripts/Build-Release.ps1 -WhatsNewFrom/-WhatsNewTo: CHANGELOG.md -> Core/WhatsNew.lua, run on a fixture.
-- Run from the repo root: luajit Tests/whats_new_generator_test.lua

local pass, fail = 0, 0
local function ok(c, n) if c then pass = pass + 1 else fail = fail + 1; print("FAIL: " .. n) end end

local out = os.getenv("TEMP") and (os.getenv("TEMP") .. "\\nock_whatsnew_test.lua") or "nock_whatsnew_test.lua"
os.remove(out)
local cmd = 'powershell -NoProfile -ExecutionPolicy Bypass -File .claude/scripts/Build-Release.ps1 -WhatsNewFrom Tests/fixtures/whatsnew_changelog.md -WhatsNewTo "' .. out .. '" >NUL 2>&1'
os.execute(cmd)
local chunk = loadfile(out)
ok(chunk ~= nil, "generator wrote a loadable Lua file")
if not chunk then print(("%d passed, %d failed"):format(pass, fail)) os.exit(1) end
local Nock = {}
_G.LibStub = function() return { GetAddon = function() return Nock end } end
chunk()
local W = Nock.WhatsNew
ok(W and type(W.versions) == "table", "Nock.WhatsNew.versions")
local V = W.versions
ok(#V == 10, "capped at 10 versions (got " .. #V .. ")")
ok(V[1].version == "3.0.12" and V[2].version == "3.0.11" and V[10].version == "3.0.3", "newest first, the 10 newest")

local e = V[1].entries
ok(#e == 5, "five entries in the mixed section (got " .. #e .. ")")
ok(e[1].client == "forever" and e[4].client == "both" and e[5].client == "tbc", "client tags from the headings")
ok(e[1].title == "Quoted thing", "title from the bold lead")
ok(e[1].full == 'It says "hi" at C:\\path with code and a link. Second sentence here.', "full: quotes, backslash, code and link text kept, markup gone: " .. tostring(e[1].full))
ok(e[1].short == 'It says "hi" at C:\\path with code and a link.', "short = first sentence: " .. tostring(e[1].short))
ok(e[2].full == "First part continues here. More.", "a two-line bullet joins with a space: " .. tostring(e[2].full))
ok(e[3].title == nil and e[3].short == "A bullet with no bold lead.", "no bold lead: no title, first sentence")
ok(e[4].short == "For everyone!", "short ends at '!'")
ok(e[4].full == "For everyone! Yes.\n• first point\n• second point", "sub-points become their own lines: " .. tostring(e[4].full))
ok(e[4].short == "For everyone!", "sub-points stay out of the short text")
ok(V[2].entries[1].client == "both", "a section without ### headings is for both clients")

print(("%d passed, %d failed"):format(pass, fail))
os.exit(fail == 0 and 0 or 1)
