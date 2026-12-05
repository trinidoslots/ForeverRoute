-- Quests where Questie's answer is wrong for WoW Forever, found while playing the guides.
-- This is our own hand-written list, a last resort: nothing in it is taken from Questie's database.
-- Add one line per case. Fields (all optional):
--   available = true | false   what FR.QuestAvailable answers, whatever Questie says
--   givers    = { npcID, ... } creature ids that offer the quest (used to tell that you stand at the giver)
--   note      = why the line exists (for you, not shown in game)
-- /fr quest <id> shows what Questie, the NPC dialog and this list say about one quest.
local _, ns = ...
local FR = ns.FR

FR.QUEST_OVERRIDES = {
	[850] = { available = true, note = "Kolkar Leaders (Regthar Deathgate): Questie says unavailable, it is offered" },
	[855] = { available = true, note = "Centaur Bracers (Regthar Deathgate): same as 850" },
	-- [12345] = { available = false, givers = { 6789 }, note = "example of a quest that cannot be taken" },
}
