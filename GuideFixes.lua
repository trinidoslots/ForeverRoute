-- Steps in RestedXP's guides that are wrong and are left out. Key = the signature of the step (Parser.lua, ParseLine:
-- "step", then its "#directives" and ".commands" with their arguments, joined by "|"; the same in every language).
-- Parser.lua applies it to every guide, so a new guide release does not undo the fix.
-- tools/Audit-Guides.js (rule A8) reports an entry that no longer matches any step: RestedXP fixed it, remove the entry.
local _, ns = ...
local FR = ns.FR

FR.DROP_STEPS = {
	-- 53-54 Felwood: a stray copy of the Camp Mojache (Feralas) turn-in between two Felwood steps, with no way there.
	-- The real turn-in is in 54-55 Un'Goro Crater, after "Fly to Feralas".
	["step|.goto 1444/1,147.900,-4396.900|.turnin 4120"] = "53-54 Felwood: Talo Thornhoof in Camp Mojache, no way there",
}
