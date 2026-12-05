// Fetches the talent trees and the leveling / dungeon talent paths of every class and writes TalentData.lua.
//
//   node tools/Update-TalentPaths.js            fetch everything and write TalentData.lua
//   node tools/Update-TalentPaths.js --dry-run  fetch and report, write nothing
//
// Source (plain pages, no browser, no API): for every class slug
//   https://mmonster.co/wow-forever/tools/talent-calculator/<class>   a <script type="application/json" data-tc-config>
//       block: cls.trees[].talents[] = { key, id, name, row, col, max, req = { key, rank } | null }. `id` is the game's
//       trait node id, so builds can be stored by node id (no names, nothing that depends on the game's language).
//   https://mmonster.co/wow-forever/tools/talent-path/<class>         a JSON object with plans[]: { id, goal, spec,
//       order = 51 talent keys in level order, code, tested, split }, 3 specs x leveling / dungeons / pvp.
// Only the leveling and dungeon plans are kept.
//
// Every build is checked against the tree it came with: unknown talent, rank above max, a row reached too early
// (row r needs 5 * r points in the same tree), a prerequisite not at its rank, not exactly 51 points, tree totals that
// differ from the page's own split. A build that fails is written with verified = false and the reason.
// If a page or its data cannot be read the script stops: no build is ever guessed.
"use strict";
const fs = require("fs");
const path = require("path");

const ROOT = path.resolve(__dirname, "..");
const OUT = path.join(ROOT, "TalentData.lua");
const BASE = "https://mmonster.co/wow-forever/tools";
const GOALS = ["leveling", "dungeons"];
const MAX_POINTS = 51;
const ROW_STEP = 5;   // points in a tree needed per row

// The client's classes: token, class id (UnitClass 3rd value) and the page slug.
const CLASSES = [
	{ token: "WARRIOR", id: 1, slug: "warrior" },
	{ token: "PALADIN", id: 2, slug: "paladin" },
	{ token: "HUNTER", id: 3, slug: "hunter" },
	{ token: "ROGUE", id: 4, slug: "rogue" },
	{ token: "PRIEST", id: 5, slug: "priest" },
	{ token: "SHAMAN", id: 7, slug: "shaman" },
	{ token: "MAGE", id: 8, slug: "mage" },
	{ token: "WARLOCK", id: 9, slug: "warlock" },
	{ token: "DRUID", id: 11, slug: "druid" },
];

const dryRun = process.argv.includes("--dry-run");

function die(msg) {
	console.error("STOP: " + msg);
	process.exit(1);
}

async function get(url) {
	// The English page is what the plain URL answers with, but it comes as the body of a 302 that points to the
	// visitor's language (German here), so the redirect is not followed. Talent names are stored in English.
	const res = await fetch(url, { redirect: "manual", headers: { "User-Agent": "Mozilla/5.0 (ForeverRoute data tool)" } });
	if (res.status !== 200 && res.status !== 302) die(url + " answered " + res.status);
	const text = await res.text();
	if (!/"locale":"en"/.test(text)) die(url + " did not come back in English (status " + res.status + ")");
	return text;
}

// The JSON object that starts at the first "{" at or after `from`: brace matching that respects strings.
function objectAt(html, from) {
	const start = html.indexOf("{", from);
	if (start < 0) return null;
	let depth = 0, inStr = false, esc = false;
	for (let k = start; k < html.length; k++) {
		const c = html[k];
		if (inStr) {
			if (esc) esc = false;
			else if (c === "\\") esc = true;
			else if (c === "\"") inStr = false;
		} else if (c === "\"") inStr = true;
		else if (c === "{") depth++;
		else if (c === "}" && --depth === 0) return JSON.parse(html.slice(start, k + 1));
	}
	return null;
}

// The object that holds `"plans":` (the path page's data): walk back from the key to an opening brace whose object
// contains it.
function pathData(html) {
	const key = html.indexOf("\"plans\":[");
	if (key < 0) return null;
	for (let s = key; s > Math.max(0, key - 120000); s--) {
		if (html[s] !== "{") continue;
		let obj = null;
		try { obj = objectAt(html, s); } catch (e) { continue; }
		if (obj && Array.isArray(obj.plans)) return obj;
	}
	return null;
}

// Tree of one class from the calculator page: [{ key, name, talents = [{ id, key, name, row, col, max, req }] }].
function readTrees(html, slug) {
	const at = html.indexOf("data-tc-config>");
	if (at < 0) die(slug + ": calculator page has no data-tc-config block");
	const cfg = objectAt(html, at);
	if (!cfg || !cfg.cls || cfg.cls.slug !== slug) die(slug + ": calculator data is not for this class");
	const byKey = {};
	const trees = cfg.cls.trees.map(t => ({
		key: t.key, name: t.name,
		talents: t.talents.map(x => {
			if (!Number.isInteger(x.id) || !Number.isInteger(x.row) || !Number.isInteger(x.col) || !Number.isInteger(x.max)) {
				die(slug + ": talent " + x.key + " has no usable id / row / col / max");
			}
			const o = { id: x.id, key: x.key, name: x.name, row: x.row, col: x.col, max: x.max, reqKey: x.req ? x.req.key : null, reqRank: x.req ? x.req.rank : null };
			byKey[x.key] = o;
			return o;
		}),
	}));
	for (const talent of Object.values(byKey)) {
		if (talent.reqKey) {
			const r = byKey[talent.reqKey];
			if (!r) die(slug + ": " + talent.key + " needs unknown talent " + talent.reqKey);
			talent.req = [r.id, talent.reqRank];
		}
	}
	// The rule for the first talent level: "... instead of starting at level 10".
	const texts = (cfg.talented && cfg.talented.texts) || [];
	const m = String(texts[0] || "").match(/instead of starting at level (\d+)/);
	return { trees, byKey, firstLevel: m ? Number(m[1]) : null };
}

// Checks one plan against its tree. Returns "" when it is fine, else the reason.
function verify(plan, cls, trees) {
	const order = plan.order;
	if (order.length !== MAX_POINTS) return "has " + order.length + " points instead of " + MAX_POINTS;
	const ranks = {}, spent = {};
	trees.forEach(t => { spent[t.key] = 0; });
	const treeOf = {};
	trees.forEach((t, i) => t.talents.forEach(x => { treeOf[x.key] = { tree: t, index: i }; }));
	for (let i = 0; i < order.length; i++) {
		const key = order[i];
		const talent = cls.byKey[key];
		if (!talent) return "level " + (i + 1) + ": unknown talent " + key;
		const owner = treeOf[key].tree;
		const have = ranks[key] || 0;
		if (have + 1 > talent.max) return "level " + (i + 1) + ": " + key + " above its max rank " + talent.max;
		if (spent[owner.key] < talent.row * ROW_STEP) {
			return "level " + (i + 1) + ": " + key + " is in row " + (talent.row + 1) + " but " + owner.key + " has only " + spent[owner.key] + " points";
		}
		if (talent.reqKey && (ranks[talent.reqKey] || 0) < talent.reqRank) {
			return "level " + (i + 1) + ": " + key + " needs " + talent.reqKey + " at rank " + talent.reqRank;
		}
		ranks[key] = have + 1;
		spent[owner.key]++;
	}
	if (Array.isArray(plan.split)) {
		const totals = trees.map(t => spent[t.key]);
		if (totals.join("/") !== plan.split.join("/")) return "tree totals " + totals.join("/") + " differ from the page's " + plan.split.join("/");
	}
	return "";
}

function lua(v) {
	return JSON.stringify(v);
}

async function main() {
	const result = [];
	let sourceChecked = null, firstLevel = null;
	for (const c of CLASSES) {
		const calc = await get(BASE + "/talent-calculator/" + c.slug);
		const trees = readTrees(calc, c.slug);
		const pathHtml = await get(BASE + "/talent-path/" + c.slug);
		const data = pathData(pathHtml);
		if (!data) die(c.slug + ": the path page has no plans data");
		sourceChecked = sourceChecked || data.checked || null;
		if (trees.firstLevel) {
			if (firstLevel && firstLevel !== trees.firstLevel) die("classes disagree on the first talent level");
			firstLevel = trees.firstLevel;
		}
		const builds = [];
		for (const goal of GOALS) {
			for (const plan of data.plans.filter(p => p.goal === goal)) {
				const reason = verify(plan, trees, trees.trees);
				builds.push({ plan, reason });
			}
		}
		result.push({ c, trees, builds });
		console.log(c.slug.padEnd(8), "trees", trees.trees.map(t => t.talents.length).join("/"), " builds",
			GOALS.map(g => g + ":" + builds.filter(b => b.plan.goal === g).length).join(" "),
			" unverified:", builds.filter(b => b.reason).length);
	}
	if (!firstLevel) die("could not read the first talent level from the page (\"instead of starting at level N\")");
	if (!Number.isFinite(firstLevel)) die("bad first talent level");

	const out = [];
	out.push("-- Generated by tools/Update-TalentPaths.js. Do not edit.");
	out.push("-- Talent trees (talent ids are the game's trait node ids) and the leveling / dungeon talent paths of every class.");
	out.push("-- A build is a list of points { level, node id, rank } in the order they are taken. verified = false: the path breaks");
	out.push("-- a rule of its own tree (see `reason`); the advisor still offers it, marked as unverified.");
	out.push("local _, ns = ...");
	out.push("local FR = ns.FR");
	out.push("");
	out.push("FR.TALENT_DATA = {");
	out.push("\trule = { firstLevel = " + firstLevel + ", perLevel = 1, maxPoints = " + MAX_POINTS + " },   -- one point per level from firstLevel");
	out.push("\tfetched = " + lua(new Date().toISOString().slice(0, 10)) + ", sourceChecked = " + lua(sourceChecked) + ",");
	out.push("\tclasses = {");
	for (const { c, trees, builds } of result) {
		out.push("\t\t" + c.token + " = { classID = " + c.id + ", slug = " + lua(c.slug) + ",");
		out.push("\t\t\ttrees = {");
		for (const t of trees.trees) {
			out.push("\t\t\t\t{ key = " + lua(t.key) + ", name = " + lua(t.name) + ", talents = {");
			for (const x of t.talents) {
				out.push("\t\t\t\t\t{ id = " + x.id + ", key = " + lua(x.key) + ", name = " + lua(x.name) + ", row = " + x.row + ", col = " + x.col +
					", max = " + x.max + (x.req ? ", req = { " + x.req[0] + ", " + x.req[1] + " }" : "") + " },");
			}
			out.push("\t\t\t\t} },");
		}
		out.push("\t\t\t},");
		out.push("\t\t\tbuilds = {");
		for (const { plan, reason } of builds) {
			out.push("\t\t\t\t{ id = " + lua(c.slug + "-" + plan.spec + "-" + plan.goal) + ", spec = " + lua(plan.spec) + ", goal = " + lua(plan.goal) +
				", tested = " + (plan.tested || 0) + ", verified = " + (reason ? "false" : "true") +
				(reason ? ", reason = " + lua(reason) : "") + ", split = { " + (plan.split || []).join(", ") + " },");
			out.push("\t\t\t\t\tpoints = {");
			const rank = {};
			plan.order.forEach((key, i) => {
				const talent = trees.byKey[key];
				if (!talent) return;   // an unknown talent: the build is unverified and keeps the points it has
				rank[key] = (rank[key] || 0) + 1;
				out.push("\t\t\t\t\t\t{ " + (firstLevel + i) + ", " + talent.id + ", " + rank[key] + " },   -- " + talent.name + " " + rank[key] + "/" + talent.max);
			});
			out.push("\t\t\t\t\t} },");
		}
		out.push("\t\t\t},");
		out.push("\t\t},");
	}
	out.push("\t},");
	out.push("}");
	out.push("");

	let total = 0, bad = 0;
	for (const r of result) for (const b of r.builds) { total++; if (b.reason) { bad++; console.log("  unverified:", r.c.slug, b.plan.id, "-", b.reason); } }
	console.log("builds:", total, " unverified:", bad, " first talent level:", firstLevel);
	if (dryRun) return;
	fs.writeFileSync(OUT, out.join("\n"));
	console.log("wrote", path.relative(ROOT, OUT));
}

main().catch(e => die(e.stack || String(e)));
