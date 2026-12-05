// Tests for the talent advisor's decision functions (Talents.lua, no game needed) and a syntax check of the addon's
// Lua files.
//
//   npm install --prefix tools          once (fengari, a Lua VM for Node, and luaparse; dev only, not packaged)
//   node tools/Test-Talents.js          run the tests and the syntax check (exit code 1 on a failure)
//
// Talents.lua and the generated TalentData.lua are loaded unchanged into a Lua VM with a small stand-in for the addon
// namespace; only what the decisions use (FR.L, FR.Get) exists, so a decision that reached for game state would fail here.
"use strict";
const fs = require("fs");
const path = require("path");

const ROOT = path.resolve(__dirname, "..");
let fengari, luaparse;
try {
	fengari = require("fengari");
	luaparse = require("luaparse");
} catch (e) {
	console.error("fengari / luaparse are missing: run  npm install --prefix tools");
	process.exit(1);
}
const { lua, lauxlib, lualib, to_luastring, to_jsstring } = fengari;

function read(name) { return fs.readFileSync(path.join(ROOT, name), "utf8"); }

// The tests, in Lua --------------------------------------------------------------------------------------------------
const TESTS = String.raw`
local FR, T = ns.FR, ns.FR.Talents
local passed, failed = 0, 0
local function check(name, cond, detail)
	if cond then passed = passed + 1 else failed = failed + 1; print("FAIL " .. name .. (detail and (": " .. tostring(detail)) or "")) end
end
local function eq(name, got, want) check(name, got == want, "got " .. tostring(got) .. ", wanted " .. tostring(want)) end

local D = FR.TALENT_DATA
local shaman = D.classes.SHAMAN
local function build(class, id) for _, b in ipairs(class.builds) do if b.id == id then return b end end end
local resto = build(shaman, "shaman-restoration-leveling")
check("shaman restoration leveling build exists", resto ~= nil)

-- BadgeText ------------------------------------------------------------------------------------------------------
eq("badge: single", T.BadgeText({ 10 }), "10")
eq("badge: range", T.BadgeText({ 10, 11, 12 }), "10-12")
eq("badge: two in a row", T.BadgeText({ 14, 15 }), "14-15")
eq("badge: list", T.BadgeText({ 10, 13 }), "10, 13")
eq("badge: unsorted", T.BadgeText({ 13, 10 }), "10, 13")
eq("badge: mixed", T.BadgeText({ 10, 11, 13 }), "10, 11, 13")
eq("badge: empty", T.BadgeText({}), "")

-- the data and its rule ------------------------------------------------------------------------------------------
eq("rule: first level", D.rule.firstLevel, 10)
local builds = 0
for token, class in pairs(D.classes) do
	check(token .. " has trees", #class.trees == 3)
	for _, b in ipairs(class.builds) do
		builds = builds + 1
		check(b.id .. ": 51 points", #b.points == D.rule.maxPoints, #b.points)
		local rank, ok = {}, true
		for i, p in ipairs(b.points) do
			if p[1] ~= D.rule.firstLevel + (i - 1) * D.rule.perLevel then ok = false end
			rank[p[2]] = (rank[p[2]] or 0) + 1
			if p[3] ~= rank[p[2]] then ok = false end
			if not T.NodeIndex(class)[p[2]] then ok = false end
		end
		check(b.id .. ": levels follow the rule, ranks count up, nodes are in the tree", ok)
	end
end
eq("54 builds", builds, 54)

-- NextPicks: a fresh character ------------------------------------------------------------------------------------
local function canTake(class, learned)
	return function(node, rank) return T.CanTake(class, learned, node, rank) end
end
local learned = {}
local r = T.NextPicks(resto, learned, 10, 5, { unspent = 1, canTake = canTake(shaman, learned) })
eq("fresh: next + 5 picks", #r.picks, 6)
for i = 1, 6 do eq("fresh: level of pick " .. i, r.picks[i].level, 9 + i) end
check("fresh: the next pick is due at level 10", r.picks[1].due == true)
check("fresh: later picks are not due", r.picks[2].due == false)
eq("fresh: unspent", r.unspent, 1)
check("fresh: not done", r.done == false)
eq("fresh: nothing taken", r.taken, 0)
eq("fresh: nothing missed", #r.missed, 0)

-- the badges of a fresh character: Improved Healing Wave 1-5 (10-14), then Mindfulness (15)
local groups = T.GroupPicks(r.picks)
eq("badges: two buttons", #groups, 2)
eq("badges: first text is a range", groups[1].text, "10-14")
eq("badges: first is the next pick", groups[1].index, 1)
eq("badges: second text", groups[2].text, "15")
eq("badges: second comes 6th", groups[2].index, 6)
eq("badges: first lists five ranks", #groups[1].ranks, 5)

-- fewer picks shown
local r0 = T.NextPicks(resto, {}, 10, 0, {})
eq("count 0: only the next pick", #r0.picks, 1)

-- unspent from the level when the game does not say
eq("unspent from level 12", T.NextPicks(resto, {}, 12, 0, {}).unspent, 3)
eq("unspent below the first level", T.NextPicks(resto, {}, 9, 0, {}).unspent, 0)
eq("unspent never above the total", T.NextPicks(resto, {}, 60, 0, {}).unspent, 51)

-- points taken: the picks move on
learned = {}
local ihw = resto.points[1][2]
learned[ihw] = 2
r = T.NextPicks(resto, learned, 12, 5, { canTake = canTake(shaman, learned) })
eq("taken 2: the next pick is level 12", r.picks[1].level, 12)
eq("taken 2: rank 3 of the same talent", r.picks[1].rank, 3)
eq("taken 2: two points taken", r.taken, 2)
eq("taken 2: no outside points", next(r.outside), nil)

-- a point spent outside the build does not break it
local convection = 104773
learned = { [convection] = 1 }
r = T.NextPicks(resto, learned, 10, 5, { canTake = canTake(shaman, learned) })
eq("outside: the build goes on with its first pick", r.picks[1].level, 10)
eq("outside: the extra point is noted", r.outside[convection], 1)
eq("outside: the first pick is missed (a point was spent)", #r.missed, 1)
eq("outside: the missed pick is the first", r.missed[1].level, 10)

-- a pick the tree does not allow yet is skipped, not waited for
local mind = 104734          -- Mindfulness: row 2, needs 5 points in its tree
local synthetic = { points = { { 10, mind, 1 }, { 11, ihw, 1 } } }
learned = {}
r = T.NextPicks(synthetic, learned, 11, 1, { canTake = canTake(shaman, learned) })
eq("blocked: skips to the pick that is possible", r.picks[1].node, ihw)
eq("blocked: the skipped pick is reported", #r.blocked, 1)
eq("blocked: it is the first pick", r.blocked[1].node, mind)
r = T.NextPicks(synthetic, {}, 11, 1, {})
eq("no tree check: the first pick is the next", r.picks[1].node, mind)

-- CanTake
learned = {}
check("CanTake: row 1 talent", T.CanTake(shaman, learned, ihw, 1))
check("CanTake: rank 2 before rank 1", not T.CanTake(shaman, learned, ihw, 2))
check("CanTake: row 2 with no points", not T.CanTake(shaman, learned, mind, 1))
learned = { [ihw] = 5 }
check("CanTake: row 2 with 5 points in the tree", T.CanTake(shaman, learned, mind, 1))
check("CanTake: above the max rank", not T.CanTake(shaman, learned, ihw, 6))
check("CanTake: unknown talent", not T.CanTake(shaman, learned, 999999, 1))
local healingWay, riptide = 104727, 104724
learned = { [ihw] = 5, [104731] = 3, [104733] = 3, [104732] = 1, [104738] = 5, [healingWay] = 2 }
check("CanTake: prerequisite not at its rank", not T.CanTake(shaman, learned, riptide, 1))

-- a finished build
learned = {}
for _, p in ipairs(resto.points) do learned[p[2]] = p[3] end
r = T.NextPicks(resto, learned, 60, 5, { unspent = 0 })
eq("done: no picks", #r.picks, 0)
check("done: flagged", r.done == true)
eq("done: all taken", r.taken, 51)

-- a node that is not in the tree never errors
local broken = { points = { { 10, 999999, 1 }, { 11, ihw, 1 } } }
r = T.NextPicks(broken, {}, 11, 1, { canTake = canTake(shaman, {}) })
eq("unknown node: the possible pick is next", r.picks[1].node, ihw)

-- BuildsFor ----------------------------------------------------------------------------------------------------------
for token, class in pairs(D.classes) do
	local list = T.BuildsFor(token, "Human")
	check(token .. ": has builds for a race", #list == 6, #list)
	eq(token .. ": leveling builds come first", list[1].goal, "leveling")
	eq(token .. ": dungeon builds last", list[6].goal, "dungeons")
	local order, ok = {}, true
	for i, t in ipairs(class.trees) do order[t.key] = i end
	for i = 2, 3 do if order[list[i].spec] < order[list[i - 1].spec] then ok = false end end
	check(token .. ": specs in tree order", ok)
end
eq("no such class", #T.BuildsFor("DEATHKNIGHT", "Human"), 0)

-- race variants: a variant shows first for its race and not for the others
local variant = { id = "test-variant", spec = "restoration", goal = "leveling", races = { "Tauren" }, points = {} }
table.insert(shaman.builds, variant)
eq("variant: first for Tauren", T.BuildsFor("SHAMAN", "Tauren")[1].id, "test-variant")
eq("variant: Tauren also gets the class builds", #T.BuildsFor("SHAMAN", "Tauren"), 7)
eq("variant: normalized race names", T.BuildsFor("SHAMAN", "tauren")[1].id, "test-variant")
eq("variant: not shown for an Orc", #T.BuildsFor("SHAMAN", "Orc"), 6)
check("variant: Orc never sees it", T.BuildsFor("SHAMAN", "Orc")[1].id ~= "test-variant")
table.remove(shaman.builds)

-- a class that only has race builds still gets builds
local onlyRace = { trees = shaman.trees, builds = { { id = "x", spec = "restoration", goal = "leveling", races = { "Tauren" }, points = {} } } }
D.classes.TESTCLASS = onlyRace
eq("only race builds: the class is not left without", #T.BuildsFor("TESTCLASS", "Orc"), 1)
D.classes.TESTCLASS = nil

-- Summary / FindBuild ---------------------------------------------------------------------------------------------
eq("summary", T.Summary("SHAMAN", resto), "Restoration, 0/10/41")
local found, token = T.FindBuild("shaman-restoration-leveling")
check("FindBuild", found == resto and token == "SHAMAN")
eq("FindBuild: unknown", T.FindBuild("nope"), nil)

print(string.format("%d passed, %d failed", passed, failed))
FAILED = failed
`;

// Run in the Lua VM ----------------------------------------------------------------------------------------------------
function runTests() {
	const L = lauxlib.luaL_newstate();
	lualib.luaL_openlibs(L);
	const load = (code, name) => {
		const bytes = to_luastring(code);
		if (lauxlib.luaL_loadbuffer(L, bytes, bytes.length, to_luastring("=" + name)) !== lua.LUA_OK) {
			throw new Error(to_jsstring(lua.lua_tostring(L, -1)));
		}
	};
	const call = (nargs) => {
		if (lua.lua_pcall(L, nargs, 0, 0) !== lua.LUA_OK) throw new Error(to_jsstring(lua.lua_tostring(L, -1)));
	};

	// The stand-in namespace.
	load(`
		ns = { FR = { L = setmetatable({}, { __index = function(_, k) return k end }) } }
		function ns.FR:Get(key) return nil end
	`, "stub");
	call(0);
	// Addon files are called like the game does: chunk(addonName, ns).
	for (const file of ["TalentData.lua", "Talents.lua"]) {
		load(read(file), file);
		lua.lua_pushstring(L, to_luastring("ForeverRoute"));
		lua.lua_getglobal(L, to_luastring("ns"));
		call(2);
	}
	load(TESTS, "tests");
	call(0);
	lua.lua_getglobal(L, to_luastring("FAILED"));
	return lua.lua_tointeger(L, -1);
}

// Syntax check ---------------------------------------------------------------------------------------------------------
function syntaxCheck() {
	let bad = 0, n = 0;
	for (const f of fs.readdirSync(ROOT).filter(f => f.endsWith(".lua"))) {
		n++;
		try { luaparse.parse(read(f), { luaVersion: "5.1" }); }
		catch (e) { bad++; console.log("SYNTAX " + f + ": " + e.message); }
	}
	console.log("syntax: " + n + " Lua files, " + bad + " with errors");
	return bad;
}

const failedTests = runTests();
const badSyntax = syntaxCheck();
process.exit(failedTests || badSyntax ? 1 : 0);
