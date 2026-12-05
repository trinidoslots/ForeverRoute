// Audits the talent builds in TalentData.lua (read-only).
//
//   node tools/Audit-Talents.js                       the builds against their own trees and the level rule
//   node tools/Audit-Talents.js --table               also print the class x spec x goal table
//   node tools/Audit-Talents.js --saved <file>        also compare the trees with ones saved by "/fr talents dumptree":
//                                                      WTF/Account/<account>/SavedVariables/ForeverRoute.lua
//   node tools/Audit-Talents.js --game-data <file>    also compare the trees with another addon's copy of the game's trees
//                                                      (NaowhForever_Training/Data/TrainingBuilds.lua: all classes at once)
//   node tools/Audit-Talents.js --strict              exit code 1 when anything is reported
//
// Checks
//   T1  every class x spec has a leveling and a dungeon build
//   T2  every build: exactly maxPoints points, levels follow the rule in the data (first level, one per perLevel), ranks
//       count up from 1 and never pass the talent's max, no unknown talent, a row is not reached before the tree has
//       5 points per row above it, a prerequisite is at its rank, and the points are not taken twice
//   T3  builds the updater marked unverified (with its reason)
//   T4  (--saved) the dumped tree of the game against the data: talents missing on either side, max ranks, tree of a
//       talent, rows. A class that was not dumped yet is reported as "tree not dumped", not as an error
//   T5  (--game-data) the same against another addon's copy of the game's trees, which has every class
"use strict";
const fs = require("fs");
const path = require("path");

const ROOT = path.resolve(__dirname, "..");
let luaparse;
try { luaparse = require("luaparse"); } catch (e) {
	console.error("luaparse is missing: run  npm install --prefix tools");
	process.exit(1);
}

const args = process.argv.slice(2);
const flag = n => args.includes(n);
const value = n => { const i = args.indexOf(n); return i >= 0 ? args[i + 1] : null; };
const ROW_STEP = 5;
const GOALS = ["leveling", "dungeons"];

// A Lua table constructor / literal as a JS value. Tables become { array: [...], hash: Map } folded into arrays when
// they only have positional values, else objects (integer keys stay as strings).
function evalLua(node) {
	switch (node.type) {
		case "NumericLiteral": return node.value;
		case "StringLiteral": return node.value != null ? node.value : node.raw.slice(1, -1);
		case "BooleanLiteral": return node.value;
		case "NilLiteral": return null;
		case "UnaryExpression":
			if (node.operator === "-") return -evalLua(node.argument);
			break;
		case "TableConstructorExpression": {
			const arr = [], obj = {};
			let named = false;
			for (const f of node.fields) {
				if (f.type === "TableValue") arr.push(evalLua(f.value));
				else if (f.type === "TableKeyString") { named = true; obj[f.key.name] = evalLua(f.value); }
				else if (f.type === "TableKey") { named = true; obj[String(evalLua(f.key))] = evalLua(f.value); }
			}
			if (!named) return arr;
			arr.forEach((v, i) => { obj[String(i + 1)] = v; });
			return obj;
		}
	}
	throw new Error("cannot evaluate " + node.type + " at line " + (node.loc ? node.loc.start.line : "?"));
}

// The value assigned to the global/field chain `name` ("FR.TALENT_DATA", "ForeverRouteDB") in a Lua file.
function readAssigned(file, name) {
	const ast = luaparse.parse(fs.readFileSync(file, "utf8"), { luaVersion: "5.1", locations: true });
	const chain = n => n.type === "Identifier" ? n.name : n.type === "MemberExpression" ? chain(n.base) + "." + n.identifier.name : "?";
	for (const st of ast.body) {
		if (st.type === "AssignmentStatement" && chain(st.variables[0]) === name) return evalLua(st.init[0]);
	}
	return null;
}

const findings = [];
function report(rule, msg) { findings.push({ rule, msg }); }

const data = readAssigned(path.join(ROOT, "TalentData.lua"), "FR.TALENT_DATA");
if (!data) { console.error("TalentData.lua: no FR.TALENT_DATA found"); process.exit(1); }
const rule = data.rule;

// T1-T3 ----------------------------------------------------------------------------------------------------------
const table = [];
for (const [token, cls] of Object.entries(data.classes)) {
	const nodes = {};
	cls.trees.forEach((t, i) => t.talents.forEach(x => { nodes[x.id] = { tree: i, talent: x }; }));
	for (const t of cls.trees) {
		for (const goal of GOALS) {
			const b = cls.builds.find(x => x.spec === t.key && x.goal === goal);
			if (!b) report("T1", token + " " + t.key + " " + goal + ": no build");
			else table.push({ token, spec: t.key, goal, b });
		}
	}
	for (const b of cls.builds) {
		const name = b.id;
		if (b.points.length !== rule.maxPoints) report("T2", name + ": " + b.points.length + " points instead of " + rule.maxPoints);
		const rank = {}, spent = cls.trees.map(() => 0), seen = new Set();
		b.points.forEach((p, i) => {
			const [level, node, r] = p;
			const at = nodes[node];
			const where = name + " point " + (i + 1) + " (level " + level + ")";
			if (level !== rule.firstLevel + i * rule.perLevel) report("T2", where + ": level does not follow the rule (expected " + (rule.firstLevel + i * rule.perLevel) + ")");
			if (!at) { report("T2", where + ": node " + node + " is not in the tree"); return; }
			const key = node + ":" + r;
			if (seen.has(key)) report("T2", where + ": " + at.talent.name + " rank " + r + " is taken twice");
			seen.add(key);
			if (r !== (rank[node] || 0) + 1) report("T2", where + ": " + at.talent.name + " rank " + r + " does not follow rank " + (rank[node] || 0));
			if (r > at.talent.max) report("T2", where + ": " + at.talent.name + " rank " + r + " is above its max " + at.talent.max);
			if (spent[at.tree] < at.talent.row * ROW_STEP) report("T2", where + ": " + at.talent.name + " is in row " + (at.talent.row + 1) + " with only " + spent[at.tree] + " points in its tree");
			if (at.talent.req && (rank[at.talent.req[0]] || 0) < at.talent.req[1]) report("T2", where + ": " + at.talent.name + " needs " + nodes[at.talent.req[0]].talent.name + " at rank " + at.talent.req[1]);
			rank[node] = r;
			spent[at.tree]++;
		});
		if (b.verified === false) report("T3", name + " is unverified: " + b.reason);
	}
}

// T4: trees dumped in game --------------------------------------------------------------------------------------------
if (value("--saved")) {
	const db = readAssigned(value("--saved"), "ForeverRouteDB");
	const dumps = (db && db.talentTrees) || {};
	for (const [token, cls] of Object.entries(data.classes)) {
		const dump = dumps[token];
		if (!dump) { report("T4", token + ": tree not dumped (run /fr talents dumptree on a " + token.toLowerCase() + ")"); continue; }
		const live = {};
		(dump.trees || []).forEach((t, i) => {
			const list = Array.isArray(t.nodes) ? t.nodes : Object.values(t.nodes || {});
			// rows from the node positions: the distinct y values in order
			const ys = [...new Set(list.map(n => Math.round(n.y)))].sort((a, b) => a - b);
			list.forEach(n => { live[n.id] = { tree: i, max: n.max, row: ys.indexOf(Math.round(n.y)) }; });
		});
		const mine = {};
		cls.trees.forEach((t, i) => t.talents.forEach(x => { mine[x.id] = { tree: i, max: x.max, row: x.row, name: x.name }; }));
		for (const id of Object.keys(mine)) {
			if (!live[id]) report("T4", token + ": " + mine[id].name + " (" + id + ") is not in the game's tree");
			else {
				if (live[id].max !== mine[id].max) report("T4", token + ": " + mine[id].name + " max rank " + mine[id].max + " in the data, " + live[id].max + " in the game");
				if (live[id].tree !== mine[id].tree) report("T4", token + ": " + mine[id].name + " is in tree " + (mine[id].tree + 1) + " in the data, " + (live[id].tree + 1) + " in the game");
				if (live[id].row !== mine[id].row) report("T4", token + ": " + mine[id].name + " is in row " + (mine[id].row + 1) + " in the data, " + (live[id].row + 1) + " in the game");
			}
		}
		for (const id of Object.keys(live)) if (!mine[id]) report("T4", token + ": game talent " + id + " is not in the data");
	}
}

// T5: another addon's copy of the game's trees ---------------------------------------------------------------------------
if (value("--game-data")) {
	// [classID] = { specs, talents = { [node] = { spell, ranks, row (1-based), spec (1-based), column, prerequisite node } } }
	const game = readAssigned(value("--game-data"), "ns.TrainingBuilds");
	if (!game) console.error("--game-data: no ns.TrainingBuilds in " + value("--game-data"));
	for (const [token, cls] of Object.entries(data.classes)) {
		const g = game && game[String(cls.classID)];
		if (!g) { report("T5", token + ": class " + cls.classID + " not in the game data"); continue; }
		const theirs = g.talents;
		const mine = {};
		cls.trees.forEach((t, i) => t.talents.forEach(x => { mine[x.id] = { tree: i, x }; }));
		for (const id of Object.keys(mine)) {
			const t = theirs[id];
			const m = mine[id].x;
			if (!t) { report("T5", token + ": " + m.name + " (" + id + ") is not in the game data"); continue; }
			if (t[1] !== m.max) report("T5", token + ": " + m.name + " max rank " + m.max + " vs " + t[1]);
			if (t[2] - 1 !== m.row) report("T5", token + ": " + m.name + " row " + (m.row + 1) + " vs " + t[2]);
			if (t[3] - 1 !== mine[id].tree) report("T5", token + ": " + m.name + " tree " + (mine[id].tree + 1) + " vs " + t[3]);
			if (t[4] - 1 !== m.col) report("T5", token + ": " + m.name + " column " + (m.col + 1) + " vs " + t[4]);
			const req = m.req ? m.req[0] : null;
			if ((t[5] || null) !== req) report("T5", token + ": " + m.name + " prerequisite " + req + " vs " + (t[5] || null));
		}
		for (const id of Object.keys(theirs)) if (!mine[id]) report("T5", token + ": game talent " + id + " is not in the data");
	}
}

// Output -----------------------------------------------------------------------------------------------------------------
if (flag("--table")) {
	console.log("class".padEnd(8), "spec".padEnd(14), "goal".padEnd(9), "verified");
	for (const r of table) console.log(r.token.padEnd(8), r.spec.padEnd(14), r.goal.padEnd(9), r.b.verified === false ? "unverified: " + r.b.reason : "verified");
}
for (const f of findings) console.log(f.rule + "  " + f.msg);
const builds = Object.values(data.classes).reduce((n, c) => n + c.builds.length, 0);
console.log(findings.length + " findings; " + Object.keys(data.classes).length + " classes, " + builds + " builds");
process.exit(flag("--strict") && findings.length ? 1 : 0);
