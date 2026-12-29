// Tests for the guide engine (parser, step rules, quest automation, events) without the game.
//
//   npm install --prefix tools                 once (fengari, a Lua VM for Node; dev only, not packaged)
//   node tools/Test-Engine.js                  run all tests (exit code 1 on a failure)
//   node tools/Test-Engine.js --root <folder>  run them against the addon files of another folder (e.g. an older version)
//
// The engine files are loaded unchanged, in the order of the .toc, into a Lua VM with a stand-in for the game: tools/engine-stub.lua
// holds a small world (level, bags, quest log, spells, zone ...) that the tests change. Every test in tools/engine-tests.lua
// runs in a fresh VM, so none of them can influence another one.
"use strict";
const fs = require("fs");
const path = require("path");

const rootArg = process.argv.indexOf("--root");
const ROOT = rootArg > 0 ? path.resolve(process.argv[rootArg + 1]) : path.resolve(__dirname, "..");
let fengari;
try { fengari = require("fengari"); } catch (e) {
	console.error("fengari is missing: run  npm install --prefix tools");
	process.exit(1);
}
const { lua, lauxlib, lualib, to_luastring, to_jsstring } = fengari;

const ENGINE = ["Core.lua", "FlightData.lua", "Locale.lua", "Conditions.lua", "QuestOverrides.lua", "CoordFixes.lua",
	"GuideFixes.lua", "Parser.lua", "Engine.lua", "HearthAreas.lua", "Hearth.lua", "FlightPlaces.lua", "Flight.lua"];
const LATE = ["Events.lua", "QuestAuto.lua"];

const cache = {};
function bytes(file) {
	if (!cache[file]) cache[file] = to_luastring(fs.readFileSync(file, "utf8").replace(/^\uFEFF/, ""));
	return cache[file];
}

function newVm() {
	const L = lauxlib.luaL_newstate();
	lualib.luaL_openlibs(L);
	const fail = () => { throw new Error(to_jsstring(lua.lua_tostring(L, -1))); };
	const run = (code, name, args) => {
		if (lauxlib.luaL_loadbuffer(L, code, code.length, to_luastring("=" + name)) !== lua.LUA_OK) fail();
		for (const a of args) a();
		if (lua.lua_pcall(L, args.length, 0, 0) !== lua.LUA_OK) fail();
	};
	const addonFile = (name) => run(bytes(path.join(ROOT, name)), name, [
		() => lua.lua_pushstring(L, to_luastring("ForeverRoute")),
		() => lua.lua_getglobal(L, to_luastring("ns")),
	]);
	// LoadAddonFile("Settings.lua"): lets a test load a further file of the addon.
	lua.lua_pushcfunction(L, (l) => {
		const name = to_jsstring(lua.lua_tostring(l, 1));
		const code = bytes(path.join(ROOT, name));
		if (lauxlib.luaL_loadbuffer(l, code, code.length, to_luastring("=" + name)) !== lua.LUA_OK) return lua.lua_error(l);
		lua.lua_pushstring(l, to_luastring("ForeverRoute"));
		lua.lua_getglobal(l, to_luastring("ns"));
		lua.lua_call(l, 2, 0);
		return 0;
	});
	lua.lua_setglobal(L, to_luastring("LoadAddonFile"));
	return { L, run, addonFile };
}

// { name, setup } of every test: "setup" (optional) runs before the addon is loaded (class, language ...).
function listTests() {
	const vm = newVm();
	vm.run(bytes(path.join(__dirname, "engine-tests.lua")), "engine-tests.lua", []);
	vm.run(to_luastring("NAMES = {} for i, t in ipairs(TESTS) do NAMES[i] = t.name end NAMES = table.concat(NAMES, '\\n')"), "names", []);
	lua.lua_getglobal(vm.L, to_luastring("NAMES"));
	return to_jsstring(lua.lua_tostring(vm.L, -1)).split("\n");
}

function runTest(i) {
	const vm = newVm();
	vm.run(bytes(path.join(__dirname, "engine-stub.lua")), "engine-stub.lua", []);
	vm.run(bytes(path.join(__dirname, "engine-tests.lua")), "engine-tests.lua", []);
	vm.run(to_luastring(`T = TESTS[${i + 1}] if T.setup then T.setup() end`), "setup", []);
	for (const f of ENGINE) vm.addonFile(f);
	vm.run(to_luastring("AfterEngine()"), "stub", []);
	for (const f of LATE) vm.addonFile(f);
	vm.run(to_luastring("Fire('PLAYER_LOGIN') Tick(1) T.run()"), "test", []);
}

const only = process.argv.indexOf("--only") > 0 ? process.argv[process.argv.indexOf("--only") + 1] : null;
let passed = 0, failed = 0;
listTests().forEach((name, i) => {
	if (only && !name.includes(only)) return;
	try { runTest(i); passed++; }
	catch (e) { failed++; console.log("FAIL " + name + "\n     " + e.message.split("\n")[0]); }
});
console.log(`engine: ${passed} passed, ${failed} failed`);
process.exit(failed ? 1 : 0);
