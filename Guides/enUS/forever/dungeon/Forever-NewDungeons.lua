-- Dungeon quest guides for the dungeons that are new in WoW: Forever.
-- Blackmaw Hold (Horde), Shaper's Terrace (both factions): taken from RXPReloaded Vanilla (Forever\Forever.lua, version 26).
-- Blackmaw Hold (Alliance): derived by ForeverRoute from the Horde guide and the quest data of ForeverDungeonJournal.
-- Changes for ForeverRoute: .skipto/.questcount lines and the Felwood and Winterspring reputation routes were left out,
-- the Blackmaw Hold entrance point is 38.6,33.2 in Azshara, and the Shaper's Terrace entrance point is 48.1,6.1 in Un'Goro Crater.
-- Shaper's Terrace: the sticky and requires steps were turned into normal steps, because ForeverRoute does not wait on them.
ForeverRoute.loadingLocale = "enUS"
ForeverRoute.guideFile = "forever/dungeon/Forever-NewDungeons"

ForeverRoute.RegisterGuide([[
#forever
#version 26
#group RestedXP Forever Dungeon Quests (H)
#subgroup 50-60
<< Horde
#name 127 Blackmaw Hold
#displayname 27. Blackmaw Hold
step << Paladin
#completewith next
.isQuestAvailable 99187
.isNotOnQuest 99187
.zone Tirisfal Glades >>Travel to |cFFfa9602Tirisfal Glades|r
step << Paladin
.goto 1420,17.6,67.5
>>|Tinterface/worldmap/chatbubble_64grey.blp:20|tTalk to the |cRXP_FRIENDLY_Knight of Mourning::276110|r in the mushroom ring.
.accept 93030 >>Accept The Knight of Mourning
.target Knight of Mourning::276110
step << Paladin
.isOnQuest 93030
.goto 1420,17.6,67.5
>>|Tinterface/worldmap/chatbubble_64grey.blp:20|tTalk to the |cRXP_FRIENDLY_Knight of Mourning::276110|r and listen to his tale.
.complete 93030,1 
.target Knight of Mourning::276110
step << Paladin
.isOnQuest 93030
.goto 1420,17.6,67.5
>>|Tinterface/worldmap/chatbubble_64grey.blp:20|tTalk to the |cRXP_FRIENDLY_Knight of Mourning::276110|r.
.turnin 93030 >>Turn in The Knight of Mourning
.target Knight of Mourning::276110
step << Paladin
.isQuestTurnedIn 93030
.goto 1420,17.6,67.5
>>|Tinterface/worldmap/chatbubble_64grey.blp:20|tTalk to the |cRXP_FRIENDLY_Knight of Mourning::276110|r.
.accept 99187 >>Accept The Reliquary of Tyr
.target Knight of Mourning::276110
step
+|cRXP_WARN_Twin Bears and Blackmaw Reclamation need Neutral reputation with Timbermaw Hold|r
*This guide builds it with the Legashi horns in Azshara. You can also farm it in Felwood (Deadwood Village) or Winterspring (Winterfall Village)
step
#label BlackmawAzsharaTravel
#optional
.zoneskip Felwood,1
.goto 1448/1,-338.630,5064.480
>>|Tinterface/worldmap/chatbubble_64grey.blp:20|tTalk to |cRXP_FRIENDLY_Brakkar::11900|r.
.fly Valormok >>Fly to Valormok
.target Brakkar::11900
step
#optional
.zoneskip Winterspring,1
.goto 1452/1,-4610.040,6815.130
>>|Tinterface/worldmap/chatbubble_64grey.blp:20|tTalk to |cRXP_FRIENDLY_Yugrek::11139|r.
.fly Valormok >>Fly to Valormok
.target Yugrek::11139
step
.zone Azshara >>Travel to |cFFfa9602Azshara|r
step
.goto 1447/1,-5405.600,4026.400
>>|Tinterface/worldmap/chatbubble_64grey.blp:20|tTalk to |cRXP_FRIENDLY_Ekkal::235903|r at the Ruins of Eldarath.
.accept 86746 >>Accept The Legashi Threat
.target Ekkal::235903
step
.isOnQuest 86746
#loop
.goto 1447/1,-6221.600,4614.200,45,0
.goto 1447/1,-6166.200,4613.800,45,0
.goto 1447/1,-6175.900,4615.900,45,0
>>Kill |cRXP_ENEMY_Legashi Satyrs::6200|r, |cRXP_ENEMY_Legashi Rogues::6201|r and |cRXP_ENEMY_Legashi Hellcallers::6202|r.
*Save their |T237398:0|t[|cRXP_LOOT_Severed Legashi Horns|r].
.complete 86746,1 
.mob +Legashi Satyr::6200
.complete 86746,2 
.mob +Legashi Rogue::6201
.complete 86746,3 
.mob +Legashi Hellcaller::6202
step
.isOnQuest 86746
.goto 1447/1,-5404.900,4026.700
>>|Tinterface/worldmap/chatbubble_64grey.blp:20|tTalk to |cRXP_FRIENDLY_Ekkal::235903|r.
.turnin 86746 >>Turn in The Legashi Threat
.target Ekkal::235903
step
#completewith BlackmawNeutral
#optional
.isQuestTurnedIn 86746
.reputation 576,neutral,0,1
.itemcount 235256,5
.goto 1447/1,-5404.900,4026.700
>>|Tinterface/worldmap/chatbubble_64grey.blp:20|tBring your |T237398:0|t[|cRXP_LOOT_Severed Legashi Horns|r] to |cRXP_FRIENDLY_Ekkal::235903|r.
.daily 86747 >>Accept Legashi Horns
.dailyturnin 86747 >>Turn in Legashi Horns
.target Ekkal::235903
step
#label BlackmawNeutral
#loop
.pin 1447/1,-5404.900,4026.700,|cRXP_FRIENDLY_Ekkal::235903|r
.goto 1447/1,-6221.600,4614.200,45,0
.goto 1447/1,-6166.200,4613.800,45,0
.goto 1447/1,-6175.900,4615.900,45,0
>>Loot |T237398:0|t[|cRXP_LOOT_Severed Legashi Horns|r] at the Legashi Encampment.
>>Turn in 5 horns to |cRXP_FRIENDLY_Ekkal::235903|r for 100 rep.
.reputation 576,neutral >>Reach Neutral with Timbermaw Hold
.mob Legashi Satyr::6200
.mob Legashi Rogue::6201
.mob Legashi Hellcaller::6202
step
.isQuestTurnedIn 86746
.goto 1447/1,-5404.900,4026.700
>>|Tinterface/worldmap/chatbubble_64grey.blp:20|tTalk to |cRXP_FRIENDLY_Ekkal::235903|r.
.accept 86752 >>Accept Report to Rageroar
.target Ekkal::235903
step
.isOnQuest 86752
.goto 1447/1,-5416.900,4660.700
>>|Tinterface/worldmap/chatbubble_64grey.blp:20|tTalk to |cRXP_FRIENDLY_Gatekeeper Rageroar::236573|r in Ursolan.
.turnin 86752 >>Turn in Report to Rageroar
.target Gatekeeper Rageroar::236573
step
.isQuestTurnedIn 86752
.goto 1447/1,-5416.900,4660.700
>>|Tinterface/worldmap/chatbubble_64grey.blp:20|tTalk to |cRXP_FRIENDLY_Gatekeeper Rageroar::236573|r in Ursolan.
.accept 86791 >>Accept Missing Blackmaw Scouts
.target Gatekeeper Rageroar::236573
step
.isOnQuest 86791
.goto 1447/1,-6468.100,4615.200
>>|Tinterface/worldmap/chatbubble_64grey.blp:20|tTalk to |cRXP_FRIENDLY_Korsa::236770|r outside Legashi Stronghold.
.turnin 86791 >>Turn in Missing Blackmaw Scouts
.target Korsa::236770
step
.isQuestTurnedIn 86791
.goto 1447/1,-6468.100,4615.200
>>|Tinterface/worldmap/chatbubble_64grey.blp:20|tTalk to |cRXP_FRIENDLY_Korsa::236770|r outside Legashi Stronghold.
.accept 86777 >>Accept Master Feardred
.accept 86792 >>Accept Thinning Their Forces
.target Korsa::236770
step
#completewith BlackmawGraalEscort
.isOnQuest 86792
>>Kill |cRXP_ENEMY_Legashi Hellraisers::236874|r, |cRXP_ENEMY_Legashi Soulstealers::236867|r and |cRXP_ENEMY_Legashi Blackguards::236876|r as you clear the stronghold.
.complete 86792,1 
.mob +Legashi Hellraiser::236874
.complete 86792,2 
.mob +Legashi Soulstealer::236867
.complete 86792,3 
.mob +Legashi Blackguard::236876
step
.goto 1447/1,-6653.400,4846.700
>>|Tinterface/worldmap/chatbubble_64grey.blp:20|tTalk to |cRXP_FRIENDLY_Graal::237007|r in the cage.
>>|cRXP_WARN_Clear the area first.|r
.accept 86796 >>Accept Later, Satyr
.target Graal::237007
step
#label BlackmawGraalEscort
.isOnQuest 86796
>>Escort |cRXP_FRIENDLY_Graal::237007|r out. |cRXP_WARN_Watch for ambushes at the red tents and beyond the gate.|r
.complete 86796,1 
.target Graal::237007
step
.isOnQuest 86777
.goto 1447/1,-6424.000,4468.200
>>Kill |cRXP_ENEMY_Master Feardred::236496|r at the altar. Loot him for |T133281:0|t[|cRXP_LOOT_Feardred's Amulet|r].
.complete 86777,1 
.mob Master Feardred::236496
step
.isOnQuest 86792
#loop
.goto 1447/1,-6545.100,4758.200,45,0
.goto 1447/1,-6648.900,4847.800,45,0
.goto 1447/1,-6592.600,4624.400,45,0
>>Finish killing |cRXP_ENEMY_Legashi Hellraisers::236874|r, |cRXP_ENEMY_Legashi Soulstealers::236867|r and |cRXP_ENEMY_Legashi Blackguards::236876|r.
.complete 86792,1 
.mob +Legashi Hellraiser::236874
.complete 86792,2 
.mob +Legashi Soulstealer::236867
.complete 86792,3 
.mob +Legashi Blackguard::236876
step
.isOnQuest 86777,86792,86796
.goto 1447/1,-6473.500,4615.500
>>|Tinterface/worldmap/chatbubble_64grey.blp:20|tTalk to |cRXP_FRIENDLY_Korsa::236770|r.
.turnin -86777 >>Turn in Master Feardred
.turnin -86792 >>Turn in Thinning Their Forces
.turnin -86796 >>Turn in Later, Satyr
.target Korsa::236770
step
.isQuestTurnedIn 86777
.isQuestTurnedIn 86792,86796
.goto 1447/1,-6473.500,4615.500
>>|Tinterface/worldmap/chatbubble_64grey.blp:20|tTalk to |cRXP_FRIENDLY_Korsa::236770|r.
.accept 86797 >>Accept Return to Rageroar
.target Korsa::236770
step
.isOnQuest 86797
.goto 1447/1,-5422.300,4660.400
>>|Tinterface/worldmap/chatbubble_64grey.blp:20|tTalk to |cRXP_FRIENDLY_Gatekeeper Rageroar::236573|r.
.turnin 86797 >>Turn in Return to Rageroar
.target Gatekeeper Rageroar::236573
step
.isQuestTurnedIn 86797
.goto 1447/1,-5422.300,4660.400
>>|Tinterface/worldmap/chatbubble_64grey.blp:20|tTalk to |cRXP_FRIENDLY_Gatekeeper Rageroar::236573|r.
.accept 86798 >>Accept Timbermaw Reinforcements
.target Gatekeeper Rageroar::236573
step
#completewith BlackmawCounterOffensivePickup
.isQuestAvailable 86814
.isNotOnQuest 86814
.zoneskip Felwood/Moonglade/Winterspring
.goto 1447/1,-4390.600,3664.600
>>|Tinterface/worldmap/chatbubble_64grey.blp:20|tTalk to |cRXP_FRIENDLY_Kroum::8610|r. Enter Timbermaw Hold from southern Moonglade.
*If needed, fly to Bloodvenom Post and head north.
.fly Moonglade >>Fly to Moonglade
.target Kroum::8610
step
.isOnQuest 86798
.goto 1448/1,-2108.200,7029.500
>>|Tinterface/worldmap/chatbubble_64grey.blp:20|tTalk to |cRXP_FRIENDLY_Gorn One Eye::11555|r at the junction inside Timbermaw Hold.
.turnin 86798 >>Turn in Timbermaw Reinforcements
.target Gorn One Eye::11555
step
.isQuestTurnedIn 86798
.goto 1448/1,-2108.200,7029.500
>>|Tinterface/worldmap/chatbubble_64grey.blp:20|tTalk to |cRXP_FRIENDLY_Gorn One Eye::11555|r at the junction inside Timbermaw Hold.
.accept 87346 >>Accept Chieftain Bloodmaw
.target Gorn One Eye::11555
step
.isOnQuest 87346
.goto 1448/1,-1959.800,6848.700
>>Exit into Felwood. Kill |cRXP_ENEMY_Chieftain Bloodmaw::9462|r in Felpaw Village for |T133490:0|t[|cRXP_LOOT_Bloodmaw's Basher|r].
.complete 87346,1 
.mob Chieftain Bloodmaw::9462
step
.isOnQuest 87346
.goto 1448/1,-2108.800,7030.900
>>|Tinterface/worldmap/chatbubble_64grey.blp:20|tReturn to |cRXP_FRIENDLY_Gorn One Eye::11555|r.
.turnin 87346 >>Turn in Chieftain Bloodmaw
.target Gorn One Eye::11555
step
#label BlackmawCounterOffensivePickup
.isQuestTurnedIn 87346
.goto 1448/1,-2108.800,7030.900
>>|Tinterface/worldmap/chatbubble_64grey.blp:20|tReturn to |cRXP_FRIENDLY_Gorn One Eye::11555|r.
.accept 86814 >>Accept Blackmaw Counter-Offensive
.target Gorn One Eye::11555
step
#completewith BlackmawRageroar
.isQuestAvailable 86814,92065
.zoneskip Azshara
.goto 1450/1,-2122.800,7467.100
>>Take the north tunnel into Moonglade.
>>|Tinterface/worldmap/chatbubble_64grey.blp:20|tTalk to |cRXP_FRIENDLY_Faustron::12740|r.
.fly Valormok >>Fly to Valormok
.target Faustron::12740
step
.isOnQuest 86814
.goto 1447,66.8,18.8
>>Clear the ritual circle. Click the |T133730:0|t[|cRXP_PICK_Sacrificial Bone Pile|r] while carrying the |cRXP_LOOT_Timbermaw War Banner|r.
>>Kill |cRXP_ENEMY_Prince Halanox::235892|r with the two Timbermaw allies.
.complete 86814,1 
.mob Prince Halanox::235892
step
.isOnQuest 86814
.goto 1447/1,-5423.600,4660.600
>>|Tinterface/worldmap/chatbubble_64grey.blp:20|tTalk to |cRXP_FRIENDLY_Gatekeeper Rageroar::236573|r.
.turnin 86814 >>Turn in Blackmaw Counter-Offensive
.target Gatekeeper Rageroar::236573
step
#label BlackmawRageroar
.isQuestTurnedIn 86814
.goto 1447/1,-5423.600,4660.600
>>|Tinterface/worldmap/chatbubble_64grey.blp:20|tTalk to |cRXP_FRIENDLY_Gatekeeper Rageroar::236573|r.
.accept 92065 >>Accept Blackmaw Reclamation
.target Gatekeeper Rageroar::236573
step
#label BlackmawDungeonTravel
#optional
.zoneskip Felwood,1
.goto 1448/1,-338.630,5064.480
>>|Tinterface/worldmap/chatbubble_64grey.blp:20|tTalk to |cRXP_FRIENDLY_Brakkar::11900|r.
.fly Valormok >>Fly to Valormok
.target Brakkar::11900
step
#optional
.zoneskip Winterspring,1
.goto 1452/1,-4610.040,6815.130
>>|Tinterface/worldmap/chatbubble_64grey.blp:20|tTalk to |cRXP_FRIENDLY_Yugrek::11139|r.
.fly Valormok >>Fly to Valormok
.target Yugrek::11139
step
.zone Azshara >>Travel to |cFFfa9602Azshara|r
step
.reputation 576,neutral,<0,1
.goto 1447/1,-5371.400,4663.100
>>|Tinterface/worldmap/chatbubble_64grey.blp:20|tTalk to |cRXP_FRIENDLY_Lorekeeper Nok::249853|r.
.accept 92066 >>Accept The Twin Bears
.target Lorekeeper Nok::249853
step
#optional
.goto 1447/1,-5426.400,3897.400
>>|Tinterface/worldmap/chatbubble_64grey.blp:20|tTalk to |cRXP_FRIENDLY_Ogtinc::8405|r on the ridge.
*|cRXP_WARN_Skip if unavailable.|r
.accept 92069 >>Accept Claws That Rend, Tusks that Gore
.target Ogtinc::8405
step
#optional
.xp <55,1
.goto 1447/1,-5404.900,4026.700
>>|Tinterface/worldmap/chatbubble_64grey.blp:20|tTalk to |cRXP_FRIENDLY_Ekkal::235903|r.
*Loot |T133624:0|t[|cRXP_LOOT_Blackmaw Pouches|r] near or inside Blackmaw Hold, or buy them on the Auction House.
.accept 97327 >>Accept Blackmaw Pouches
.target Ekkal::235903
step
.goto 1447/1,-4417.600,3601.000
>>|Tinterface/worldmap/chatbubble_64grey.blp:20|tTalk to |cRXP_FRIENDLY_Jediga::8587|r in Valormok.
.accept 92346 >>Accept Beneath Nordrassil
.target Jediga::8587
step
#completewith BlackmawNara
.zoneskip Thunder Bluff
.isQuestAvailable 92343
.isNotOnQuest 92343
.goto 1447/1,-4389.100,3661.400
>>|Tinterface/worldmap/chatbubble_64grey.blp:20|tTalk to |cRXP_FRIENDLY_Kroum::8610|r in Valormok.
.fly Thunder Bluff >>Fly to Thunder Bluff
.target Kroum::8610
step
.isOnQuest 92346
.goto 1456/1,-270.800,-1064.800
>>|Tinterface/worldmap/chatbubble_64grey.blp:20|tTalk to |cRXP_FRIENDLY_Nara Wildmane::5770|r on the Elder Rise.
.turnin 92346 >>Turn in Beneath Nordrassil
.target Nara Wildmane::5770
step
#label BlackmawNara
.isQuestTurnedIn 92346
.goto 1456/1,-270.800,-1064.800
>>|Tinterface/worldmap/chatbubble_64grey.blp:20|tTalk to |cRXP_FRIENDLY_Nara Wildmane::5770|r on the Elder Rise.
.accept 92343 >>Accept Get to the Roots of It
.target Nara Wildmane::5770
step
#completewith next
.xp <52,1
.zone Mulgore >>Travel to the Skywatcher Plateau north of Thunder Bluff
step
.xp <52,1
.goto Mulgore,33.4,22.5
>>|Tinterface/worldmap/chatbubble_64grey.blp:20|tTalk to |cRXP_FRIENDLY_Muln Earthfury::259118|r on the plateau northwest of Thunder Bluff.
.accept 97198 >>Accept Blackmaw Magic
.target Muln Earthfury::259118
step
#completewith BlackmawEntry
.zoneskip Azshara
.goto 1456/1,26.800,-1194.200
>>|Tinterface/worldmap/chatbubble_64grey.blp:20|tTalk to |cRXP_FRIENDLY_Tal::2995|r in Thunder Bluff.
.fly Valormok >>Fly to Valormok
.target Tal::2995
step
#label BlackmawEntry
.goto Azshara,38.6,33.2
>>|T7439230:0|tGroup up and follow the Azshara tunnel to the portal.
*|cRXP_WARN_Dungeon kills grant rep up to Friendly.|r
*Save |cRXP_LOOT_Fel-Tainted Flesh|r from |cRXP_ENEMY_Legashi Summoners::247248|r for Feeding Time!
*|cRXP_WARN_At 60, get In Demand - Titan Relics|r from |cRXP_FRIENDLY_Pix Xizzix::227853|r in Booty Bay or ask for a share.
.subzone 17311 >>Enter Blackmaw Hold
step
#completewith BlackmawExit
>>Loot the |T1535080:0|t[|cRXP_LOOT_Feathered Charm Necklace|r] from |cRXP_ENEMY_Legashi Summoners::247248|r or |cRXP_ENEMY_Swarming Imps::255247|r.
>>Use it to start the quest.
.use 249698
.accept 92070 >>Accept A Lost Memento
.mob Legashi Summoner::247248
.mob Swarming Imp::255247
step
#completewith BlackmawExit
.isOnQuest 97327
>>Loot |T133624:0|t[|cRXP_LOOT_Blackmaw Pouches|r] from |cRXP_ENEMY_Blackmaw Berserkers::247237|r or |cRXP_ENEMY_Legashi Summoners::247248|r.
.complete 97327,1 
.mob Blackmaw Berserker::247237;Legashi Summoner::247248
step
>>Follow the grove road. Turn right uphill before the bridge to Defiled Peak.
*|cRXP_WARN_Kill the summoned imps to remove the boss's damage reduction.|r
+Kill |cRXP_ENEMY_Impaan the Imprisoner::247206|r.
.mob +Impaan the Imprisoner::247206
step
>>Return to the road, backtrack a bit and and follow it north east to Festering Grotto.
*Kill |cRXP_ENEMY_Flesh Maggots::268878|r as they spawn. Prepare for Intimidating Roar.
+Kill |cRXP_ENEMY_Withermaw::247195|r inside the cave.
.mob +Withermaw::247195;Flesh Maggot::268878
step
.isOnQuest 92069
>>Loot |cRXP_ENEMY_Withermaw::247195|r for the |T134296:0|t[|cRXP_LOOT_Claws of the Great Bear|r].
.complete 92069,1 
.mob Withermaw::247195
step
>>Head southeast from the grotto entrance into Bonesnout's Thicket.
>>|cRXP_WARN_Kill all four|r |cRXP_ENEMY_Legashi Ritualists::258668|r to remove Profane Bulwark (two are also enough to just kill it).
+Kill |cRXP_ENEMY_Bonesnout the Unbroken::247198|r.
.mob +Bonesnout the Unbroken::247198;Legashi Ritualist::258668
step
.isOnQuest 92069
>>Loot |cRXP_ENEMY_Bonesnout the Unbroken::247198|r for the |T1029749:0|t[|cRXP_LOOT_Tusks of the Unbroken|r].
.complete 92069,2 
.mob Bonesnout the Unbroken::247198
step
#completewith BlackmawRootCaps
.isOnQuest 92343
>>Gather |T959842:0|t[|cRXP_PICK_Nordrassil Root Caps|r] along the cave walls past the bridge.
.complete 92343,1 
step
>>Cross the east bridge, into the cave and take the first right fork when possible.
>>|Tinterface/worldmap/chatbubble_64grey.blp:20|tTalk to |cRXP_FRIENDLY_Elder Bramblesnap::248765|r to start the encounter.
>>Destroy the three |cRXP_ENEMY_Profane Totems::248781|r as he weakens them. Control the adds.
+Kill the |cRXP_ENEMY_Unbound Spirit::247231|r.
.target +Elder Bramblesnap::248765
.mob +Profane Totem::248781;Unbound Spirit::247231
step
>>Return to the fork. Take the original left branch and clear the |cRXP_ENEMY_Blackmaw Devotees::277474|r.
>>|cRXP_WARN_Interrupt Chain Lightning|r and kill the |cRXP_ENEMY_Feral Spirits::248217|r.
+Kill |cRXP_ENEMY_Elder Shaman Bloodmane::247209|r.
.mob +Elder Shaman Bloodmane::247209;Blackmaw Devotee::277474;Feral Spirit::248217;Feral Spirit::248218
step
.isOnQuest 97198
>>Loot |cRXP_ENEMY_Elder Shaman Bloodmane::247209|r for the |T136008:0|t[|cRXP_LOOT_Blackmaw Ritual Totem|r].
.complete 97198,1 
.mob Elder Shaman Bloodmane::247209
step << Paladin
.isOnQuest 99187
>>Loot |cRXP_ENEMY_Elder Shaman Bloodmane::247209|r for the |cRXP_LOOT_Reliquary of Tyr|r.
.complete 99187,1 
.mob Elder Shaman Bloodmane::247209
step
.isOnQuest 92066
>>|TInterface/cursor/crosshair/interact.blp:20|tLoot the |T4905324:0|t[|cRXP_PICK_Totem of Ursol|r] at the far end of Bloodmane's chamber.
.complete 92066,2 
step
#completewith next
#optional
.itemcount 249695,1
>>Take the north-west passage down to the |cRXP_FRIENDLY_Flesh-Eating Lasher::249717|r.
>>Trade 1 |cRXP_LOOT_Fel-Tainted Flesh|r for 1 |cRXP_LOOT_Regurgitated Seed Pod|r.
.daily 92067 >>Accept Feeding Time!
.dailyturnin 92067 >>Turn in Feeding Time!
.target Flesh-Eating Lasher::249717
step
.isOnQuest 92066
>>Go down the north ramp and turn right.
>>|TInterface/cursor/crosshair/interact.blp:20|tLoot the |T4901295:0|t[|cRXP_PICK_Totem of Ursoc|r] on the right before the boss room.
.complete 92066,1 
step
>>Go down the north-west ramp and turn right into the boss room.
>>Focus |cRXP_ENEMY_Clawbert::247996|r first. |cRXP_WARN_Interrupt Bestial Roar and Thunder Roar.|r
+Kill |cRXP_ENEMY_Blackmaw Behemoth::247207|r.
.mob +Clawbert::247996;Blackmaw Behemoth::247207
step
>>Drop into the pool through the opening at the back.
*|cRXP_WARN_Interrupt Fear. Move out of the Crimson Wrest damage zone.|r
+Kill |cRXP_ENEMY_Varrox Bleakhoof::247234|r.
.mob +Varrox Bleakhoof::247234
step
.isOnQuest 92065
>>Loot |cRXP_ENEMY_Varrox Bleakhoof::247234|r for the |T840942:0|t[|cRXP_LOOT_Head of Varrox Bleakhoof|r].
.complete 92065,1 
.mob Varrox Bleakhoof::247234
step
.isOnQuest 96088
>>Loot |cRXP_ENEMY_Varrox Bleakhoof::247234|r for the |cRXP_LOOT_Mark of Xavius|r.
*Return to |cRXP_FRIENDLY_Pix Xizzix::227853|r in Booty Bay once you have all three relics.
.complete 96088,2 
.mob Varrox Bleakhoof::247234
step
#label BlackmawRootCaps
.isOnQuest 92343
>>Jump in the bubbles to ride the updraft.
>>Gather any remaining |T959842:0|t[|cRXP_PICK_Nordrassil Root Caps|r] along the cave walls on your way out.
.complete 92343,1 
step
#label BlackmawExit
>>Jump in the bubbles to ride the updraft.
>>Backtrack through the cave and grove. Take the portal, then follow the tunnel.
.zone Azshara >>Leave Blackmaw Hold
step
.isQuestComplete 92066
.goto 1447/1,-5377.400,4661.600
>>|Tinterface/worldmap/chatbubble_64grey.blp:20|tTalk to |cRXP_FRIENDLY_Lorekeeper Nok::249853|r in Ursolan.
.turnin 92066 >>Turn in The Twin Bears
.target Lorekeeper Nok::249853
step
.isQuestComplete 92065
.goto 1447/1,-5418.500,4664.000
>>|Tinterface/worldmap/chatbubble_64grey.blp:20|tTalk to |cRXP_FRIENDLY_Gatekeeper Rageroar::236573|r.
.turnin 92065 >>Turn in Blackmaw Reclamation
.target Gatekeeper Rageroar::236573
step
.isOnQuest 92070
.reputation 576,neutral,<0,1
.goto 1447/1,-5463.400,4727.200
>>|Tinterface/worldmap/chatbubble_64grey.blp:20|tTalk to |cRXP_FRIENDLY_Unele::249855|r.
*Rewards 100 Timbermaw Hold rep.
.turnin 92070 >>Turn in A Lost Memento
.target Unele::249855
step
#optional
.xp <55,1
.itemcount 273050,5
.goto 1447/1,-5408.000,4027.500
>>|Tinterface/worldmap/chatbubble_64grey.blp:20|tTalk to |cRXP_FRIENDLY_Ekkal::235903|r.
*|cRXP_WARN_Skip if unavailable.|r
.accept 97327 >>Accept Blackmaw Pouches
.target Ekkal::235903
step
#optional
.isQuestComplete 97327
.goto 1447/1,-5408.000,4027.500
>>|Tinterface/worldmap/chatbubble_64grey.blp:20|tTalk to |cRXP_FRIENDLY_Ekkal::235903|r.
*150 Timbermaw Hold rep for 5 pouches.
.turnin 97327 >>Turn in Blackmaw Pouches
.target Ekkal::235903
step
#completewith next
#optional
.isQuestTurnedIn 97327
.itemcount 273050,5
.goto 1447/1,-5408.000,4027.500
>>|Tinterface/worldmap/chatbubble_64grey.blp:20|tTalk to |cRXP_FRIENDLY_Ekkal::235903|r.
*100 Timbermaw Hold rep per 5 pouches.
.daily 96246 >>Accept Blackmaw Pouches
.dailyturnin 96246 >>Turn in Blackmaw Pouches
.target Ekkal::235903
step
.isQuestComplete 92069
.goto 1447/1,-5424.300,3896.800
>>|Tinterface/worldmap/chatbubble_64grey.blp:20|tTalk to |cRXP_FRIENDLY_Ogtinc::8405|r.
.turnin 92069 >>Turn in Claws That Rend, Tusks that Gore
.target Ogtinc::8405
step
#completewith BlackmawMulnTurnIn
.isOnQuest 92343,97198
.zoneskip Thunder Bluff/Mulgore
.goto 1447/1,-4389.100,3661.400
>>|Tinterface/worldmap/chatbubble_64grey.blp:20|tTalk to |cRXP_FRIENDLY_Kroum::8610|r in Valormok.
.fly Thunder Bluff >>Fly to Thunder Bluff
.target Kroum::8610
step
.isQuestComplete 92343
.goto 1456/1,-270.800,-1064.800
>>|Tinterface/worldmap/chatbubble_64grey.blp:20|tTalk to |cRXP_FRIENDLY_Nara Wildmane::5770|r on the Elder Rise.
.turnin 92343 >>Turn in Get to the Roots of It
.target Nara Wildmane::5770
step
#completewith next
.isQuestComplete 97198
.zone Mulgore >>Return to the Skywatcher Plateau north of Thunder Bluff
step
#label BlackmawMulnTurnIn
.isQuestComplete 97198
.goto Mulgore,33.4,22.5
>>|Tinterface/worldmap/chatbubble_64grey.blp:20|tTalk to |cRXP_FRIENDLY_Muln Earthfury::259118|r on the plateau northwest of Thunder Bluff.
.turnin 97198 >>Turn in Blackmaw Magic
.target Muln Earthfury::259118
step << Paladin
#completewith next
.isQuestComplete 99187
.zone Tirisfal Glades >>Travel to Tirisfal Glades
step << Paladin
.isQuestComplete 99187
.goto 1420,17.6,67.5
>>Return to Tirisfal Glades and talk to the |cRXP_FRIENDLY_Knight of Mourning::276110|r in the mushroom ring.
.turnin 99187 >>Turn in The Reliquary of Tyr
.target Knight of Mourning::276110
]])

ForeverRoute.RegisterGuide([[
#forever
#version 26
#group RXP Forever Dungeon Quests (A)
#subgroup 50-60
<< Alliance
#name 28. Blackmaw Hold
step
+|cRXP_WARN_This Alliance version was derived by ForeverRoute from the Horde guide and quest data. RestedXP has no Alliance Blackmaw Hold guide|r
*Twin Bears needs Neutral reputation with Timbermaw Hold. This guide builds it with the Legashi horns in Azshara. You can also farm it in Felwood (Deadwood Village) or Winterspring (Winterfall Village)
*|cRXP_WARN_Blackmaw Reclamation (92065) is not part of this guide: parts of its quest chain are listed as Horde-only|r
step
.zone Azshara >>Travel to |cFFfa9602Azshara|r
*|cRXP_WARN_Fly to Talrendis Point|r
step
.goto 1447/1,-5405.600,4026.400
>>|Tinterface/worldmap/chatbubble_64grey.blp:20|tTalk to |cRXP_FRIENDLY_Ekkal::235903|r at the Ruins of Eldarath.
.accept 86746 >>Accept The Legashi Threat
.target Ekkal::235903
step
.isOnQuest 86746
#loop
.goto 1447/1,-6221.600,4614.200,45,0
.goto 1447/1,-6166.200,4613.800,45,0
.goto 1447/1,-6175.900,4615.900,45,0
>>Kill |cRXP_ENEMY_Legashi Satyrs::6200|r, |cRXP_ENEMY_Legashi Rogues::6201|r and |cRXP_ENEMY_Legashi Hellcallers::6202|r.
*Save their |T237398:0|t[|cRXP_LOOT_Severed Legashi Horns|r].
.complete 86746,1 
.mob +Legashi Satyr::6200
.complete 86746,2 
.mob +Legashi Rogue::6201
.complete 86746,3 
.mob +Legashi Hellcaller::6202
step
.isOnQuest 86746
.goto 1447/1,-5404.900,4026.700
>>|Tinterface/worldmap/chatbubble_64grey.blp:20|tTalk to |cRXP_FRIENDLY_Ekkal::235903|r.
.turnin 86746 >>Turn in The Legashi Threat
.target Ekkal::235903
step
#completewith BlackmawNeutral
#optional
.isQuestTurnedIn 86746
.reputation 576,neutral,0,1
.itemcount 235256,5
.goto 1447/1,-5404.900,4026.700
>>|Tinterface/worldmap/chatbubble_64grey.blp:20|tBring your |T237398:0|t[|cRXP_LOOT_Severed Legashi Horns|r] to |cRXP_FRIENDLY_Ekkal::235903|r.
.daily 86747 >>Accept Legashi Horns
.dailyturnin 86747 >>Turn in Legashi Horns
.target Ekkal::235903
step
#label BlackmawNeutral
#loop
.pin 1447/1,-5404.900,4026.700,|cRXP_FRIENDLY_Ekkal::235903|r
.goto 1447/1,-6221.600,4614.200,45,0
.goto 1447/1,-6166.200,4613.800,45,0
.goto 1447/1,-6175.900,4615.900,45,0
>>Loot |T237398:0|t[|cRXP_LOOT_Severed Legashi Horns|r] at the Legashi Encampment.
>>Turn in 5 horns to |cRXP_FRIENDLY_Ekkal::235903|r for 100 rep.
.reputation 576,neutral >>Reach Neutral with Timbermaw Hold
.mob Legashi Satyr::6200
.mob Legashi Rogue::6201
.mob Legashi Hellcaller::6202
step
.reputation 576,neutral,<0,1
.goto 1447/1,-5371.400,4663.100
>>|Tinterface/worldmap/chatbubble_64grey.blp:20|tTalk to |cRXP_FRIENDLY_Lorekeeper Nok::249853|r.
.accept 92066 >>Accept The Twin Bears
.target Lorekeeper Nok::249853
step
#optional
.goto 1447/1,-5426.400,3897.400
>>|Tinterface/worldmap/chatbubble_64grey.blp:20|tTalk to |cRXP_FRIENDLY_Ogtinc::8405|r on the ridge.
*|cRXP_WARN_Skip if unavailable.|r
.accept 92069 >>Accept Claws That Rend, Tusks that Gore
.target Ogtinc::8405
step
#optional
.xp <55,1
.goto 1447/1,-5404.900,4026.700
>>|Tinterface/worldmap/chatbubble_64grey.blp:20|tTalk to |cRXP_FRIENDLY_Ekkal::235903|r.
*Loot |T133624:0|t[|cRXP_LOOT_Blackmaw Pouches|r] near or inside Blackmaw Hold, or buy them on the Auction House.
.accept 97327 >>Accept Blackmaw Pouches
.target Ekkal::235903
step
.goto Azshara,11.8,78.3
>>|Tinterface/worldmap/chatbubble_64grey.blp:20|tTalk to |cRXP_FRIENDLY_Commander Truesong::239822|r.
.accept 92345 >>Accept Beneath Nordrassil
.target Commander Truesong::239822
step
#completewith next
.isOnQuest 92345
.zone Darnassus >>Travel to |cFFfa9602Darnassus|r
step
.isOnQuest 92345
.goto Darnassus,35.4,8.4
>>|Tinterface/worldmap/chatbubble_64grey.blp:20|tTalk to |cRXP_FRIENDLY_Mathrengyl Bearwalker::4217|r in the Cenarion Enclave.
.turnin 92345 >>Turn in Beneath Nordrassil
.target Mathrengyl Bearwalker::4217
step
.isQuestTurnedIn 92345
.goto Darnassus,35.4,8.4
>>|Tinterface/worldmap/chatbubble_64grey.blp:20|tTalk to |cRXP_FRIENDLY_Mathrengyl Bearwalker::4217|r.
.accept 92344 >>Accept Get to the Roots of It
.target Mathrengyl Bearwalker::4217
step
#completewith next
.xp <52,1
.zone Alterac Mountains >>Travel to Dalaran in the Alterac Mountains
step
.xp <52,1
.goto Alterac Mountains,15.4,74.0
>>|Tinterface/worldmap/chatbubble_64grey.blp:20|tTalk to |cRXP_FRIENDLY_Archmage Timear::31439|r in Dalaran.
.accept 97173 >>Accept Blackmaw Magic
.target Archmage Timear::31439
step
.zone Azshara >>Travel back to |cFFfa9602Azshara|r
*|cRXP_WARN_Fly to Talrendis Point|r
step
#label BlackmawEntry
.goto Azshara,38.6,33.2
>>|T7439230:0|tGroup up and follow the Azshara tunnel to the portal.
*|cRXP_WARN_Dungeon kills grant rep up to Friendly.|r
*Save |cRXP_LOOT_Fel-Tainted Flesh|r from |cRXP_ENEMY_Legashi Summoners::247248|r for Feeding Time!
*|cRXP_WARN_At 60, get In Demand - Titan Relics|r from |cRXP_FRIENDLY_Pix Xizzix::227853|r in Booty Bay or ask for a share.
.subzone 17311 >>Enter Blackmaw Hold
step
#completewith BlackmawExit
>>Loot the |T1535080:0|t[|cRXP_LOOT_Feathered Charm Necklace|r] from |cRXP_ENEMY_Legashi Summoners::247248|r or |cRXP_ENEMY_Swarming Imps::255247|r.
>>Use it to start the quest.
.use 249698
.accept 92070 >>Accept A Lost Memento
.mob Legashi Summoner::247248
.mob Swarming Imp::255247
step
#completewith BlackmawExit
.isOnQuest 97327
>>Loot |T133624:0|t[|cRXP_LOOT_Blackmaw Pouches|r] from |cRXP_ENEMY_Blackmaw Berserkers::247237|r or |cRXP_ENEMY_Legashi Summoners::247248|r.
.complete 97327,1 
.mob Blackmaw Berserker::247237;Legashi Summoner::247248
step
>>Follow the grove road. Turn right uphill before the bridge to Defiled Peak.
*|cRXP_WARN_Kill the summoned imps to remove the boss's damage reduction.|r
+Kill |cRXP_ENEMY_Impaan the Imprisoner::247206|r.
.mob +Impaan the Imprisoner::247206
step
>>Return to the road, backtrack a bit and and follow it north east to Festering Grotto.
*Kill |cRXP_ENEMY_Flesh Maggots::268878|r as they spawn. Prepare for Intimidating Roar.
+Kill |cRXP_ENEMY_Withermaw::247195|r inside the cave.
.mob +Withermaw::247195;Flesh Maggot::268878
step
.isOnQuest 92069
>>Loot |cRXP_ENEMY_Withermaw::247195|r for the |T134296:0|t[|cRXP_LOOT_Claws of the Great Bear|r].
.complete 92069,1 
.mob Withermaw::247195
step
>>Head southeast from the grotto entrance into Bonesnout's Thicket.
>>|cRXP_WARN_Kill all four|r |cRXP_ENEMY_Legashi Ritualists::258668|r to remove Profane Bulwark (two are also enough to just kill it).
+Kill |cRXP_ENEMY_Bonesnout the Unbroken::247198|r.
.mob +Bonesnout the Unbroken::247198;Legashi Ritualist::258668
step
.isOnQuest 92069
>>Loot |cRXP_ENEMY_Bonesnout the Unbroken::247198|r for the |T1029749:0|t[|cRXP_LOOT_Tusks of the Unbroken|r].
.complete 92069,2 
.mob Bonesnout the Unbroken::247198
step
#completewith BlackmawRootCaps
.isOnQuest 92344
>>Gather |T959842:0|t[|cRXP_PICK_Nordrassil Root Caps|r] along the cave walls past the bridge.
.complete 92344,1 
step
>>Cross the east bridge, into the cave and take the first right fork when possible.
>>|Tinterface/worldmap/chatbubble_64grey.blp:20|tTalk to |cRXP_FRIENDLY_Elder Bramblesnap::248765|r to start the encounter.
>>Destroy the three |cRXP_ENEMY_Profane Totems::248781|r as he weakens them. Control the adds.
+Kill the |cRXP_ENEMY_Unbound Spirit::247231|r.
.target +Elder Bramblesnap::248765
.mob +Profane Totem::248781;Unbound Spirit::247231
step
>>Return to the fork. Take the original left branch and clear the |cRXP_ENEMY_Blackmaw Devotees::277474|r.
>>|cRXP_WARN_Interrupt Chain Lightning|r and kill the |cRXP_ENEMY_Feral Spirits::248217|r.
+Kill |cRXP_ENEMY_Elder Shaman Bloodmane::247209|r.
.mob +Elder Shaman Bloodmane::247209;Blackmaw Devotee::277474;Feral Spirit::248217;Feral Spirit::248218
step
.isOnQuest 97173
>>Loot |cRXP_ENEMY_Elder Shaman Bloodmane::247209|r for the |T136008:0|t[|cRXP_LOOT_Blackmaw Ritual Totem|r].
.complete 97173,1 
.mob Elder Shaman Bloodmane::247209
step
.isOnQuest 92066
>>|TInterface/cursor/crosshair/interact.blp:20|tLoot the |T4905324:0|t[|cRXP_PICK_Totem of Ursol|r] at the far end of Bloodmane's chamber.
.complete 92066,2 
step
#completewith next
#optional
.itemcount 249695,1
>>Take the north-west passage down to the |cRXP_FRIENDLY_Flesh-Eating Lasher::249717|r.
>>Trade 1 |cRXP_LOOT_Fel-Tainted Flesh|r for 1 |cRXP_LOOT_Regurgitated Seed Pod|r.
.daily 92067 >>Accept Feeding Time!
.dailyturnin 92067 >>Turn in Feeding Time!
.target Flesh-Eating Lasher::249717
step
.isOnQuest 92066
>>Go down the north ramp and turn right.
>>|TInterface/cursor/crosshair/interact.blp:20|tLoot the |T4901295:0|t[|cRXP_PICK_Totem of Ursoc|r] on the right before the boss room.
.complete 92066,1 
step
>>Go down the north-west ramp and turn right into the boss room.
>>Focus |cRXP_ENEMY_Clawbert::247996|r first. |cRXP_WARN_Interrupt Bestial Roar and Thunder Roar.|r
+Kill |cRXP_ENEMY_Blackmaw Behemoth::247207|r.
.mob +Clawbert::247996;Blackmaw Behemoth::247207
step
>>Drop into the pool through the opening at the back.
*|cRXP_WARN_Interrupt Fear. Move out of the Crimson Wrest damage zone.|r
+Kill |cRXP_ENEMY_Varrox Bleakhoof::247234|r.
.mob +Varrox Bleakhoof::247234
step
.isOnQuest 96088
>>Loot |cRXP_ENEMY_Varrox Bleakhoof::247234|r for the |cRXP_LOOT_Mark of Xavius|r.
*Return to |cRXP_FRIENDLY_Pix Xizzix::227853|r in Booty Bay once you have all three relics.
.complete 96088,2 
.mob Varrox Bleakhoof::247234
step
#label BlackmawRootCaps
.isOnQuest 92344
>>Jump in the bubbles to ride the updraft.
>>Gather any remaining |T959842:0|t[|cRXP_PICK_Nordrassil Root Caps|r] along the cave walls on your way out.
.complete 92344,1 
step
#label BlackmawExit
>>Jump in the bubbles to ride the updraft.
>>Backtrack through the cave and grove. Take the portal, then follow the tunnel.
.zone Azshara >>Leave Blackmaw Hold
step
.isQuestComplete 92066
.goto 1447/1,-5377.400,4661.600
>>|Tinterface/worldmap/chatbubble_64grey.blp:20|tTalk to |cRXP_FRIENDLY_Lorekeeper Nok::249853|r in Ursolan.
.turnin 92066 >>Turn in The Twin Bears
.target Lorekeeper Nok::249853
step
.isOnQuest 92070
.reputation 576,neutral,<0,1
.goto 1447/1,-5463.400,4727.200
>>|Tinterface/worldmap/chatbubble_64grey.blp:20|tTalk to |cRXP_FRIENDLY_Unele::249855|r.
*Rewards 100 Timbermaw Hold rep.
.turnin 92070 >>Turn in A Lost Memento
.target Unele::249855
step
#optional
.xp <55,1
.itemcount 273050,5
.goto 1447/1,-5408.000,4027.500
>>|Tinterface/worldmap/chatbubble_64grey.blp:20|tTalk to |cRXP_FRIENDLY_Ekkal::235903|r.
*|cRXP_WARN_Skip if unavailable.|r
.accept 97327 >>Accept Blackmaw Pouches
.target Ekkal::235903
step
#optional
.isQuestComplete 97327
.goto 1447/1,-5408.000,4027.500
>>|Tinterface/worldmap/chatbubble_64grey.blp:20|tTalk to |cRXP_FRIENDLY_Ekkal::235903|r.
*150 Timbermaw Hold rep for 5 pouches.
.turnin 97327 >>Turn in Blackmaw Pouches
.target Ekkal::235903
step
#completewith next
#optional
.isQuestTurnedIn 97327
.itemcount 273050,5
.goto 1447/1,-5408.000,4027.500
>>|Tinterface/worldmap/chatbubble_64grey.blp:20|tTalk to |cRXP_FRIENDLY_Ekkal::235903|r.
*100 Timbermaw Hold rep per 5 pouches.
.daily 96246 >>Accept Blackmaw Pouches
.dailyturnin 96246 >>Turn in Blackmaw Pouches
.target Ekkal::235903
step
.isQuestComplete 92069
.goto 1447/1,-5424.300,3896.800
>>|Tinterface/worldmap/chatbubble_64grey.blp:20|tTalk to |cRXP_FRIENDLY_Ogtinc::8405|r.
.turnin 92069 >>Turn in Claws That Rend, Tusks that Gore
.target Ogtinc::8405
step
#completewith next
.isQuestComplete 92344
.zone Darnassus >>Travel to Darnassus
step
.isQuestComplete 92344
.goto Darnassus,35.4,8.4
>>|Tinterface/worldmap/chatbubble_64grey.blp:20|tTalk to |cRXP_FRIENDLY_Mathrengyl Bearwalker::4217|r in the Cenarion Enclave.
.turnin 92344 >>Turn in Get to the Roots of It
.target Mathrengyl Bearwalker::4217
step
#completewith next
.isQuestComplete 97173
.zone Alterac Mountains >>Travel to Dalaran in the Alterac Mountains
step
.isQuestComplete 97173
.goto Alterac Mountains,15.4,74.0
>>|Tinterface/worldmap/chatbubble_64grey.blp:20|tTalk to |cRXP_FRIENDLY_Archmage Timear::31439|r in Dalaran.
.turnin 97173 >>Turn in Blackmaw Magic
.target Archmage Timear::31439
]])

ForeverRoute.RegisterGuide([[
#forever
#version 26
#group RXP Forever Dungeon Quests (A)
#subgroup 50-60
<< Alliance
#name 27. Shaper's Terrace
step
#completewith next
.zone Ironforge >>Travel to Ironforge
step
.goto 1455/0,-1281.50,-4654.29,30,0
.goto 1455/0,-1322.53,-4708.42,30,0
.goto 1455/0,-1219.83,-4591.400,30,0
.goto 1455/0,-1281.50,-4654.29
>>|Tinterface/worldmap/chatbubble_64grey.blp:20|tTalk to |cRXP_FRIENDLY_Curator Thorius|r |cRXP_WARN_he may be patroling around the Hall of Explorers|r
.accept 95924 >>Accept Panic at the Digsite
.accept 95925 >>Accept Mapping the Way Forward
step
#completewith next
.zone Un'Goro Crater >>Travel to Un'Goro Crater
step
.goto 1449/1,-1544.000,-6236.200,50,0
.goto 1449/1,-1496.400,-6137.700,30,0
.goto 1449/1,-1334.000,-6144.900,30,0
.goto 1449/1,-1279.100,-6196.800,30,0
.goto 1449/1,-1249.900,-6167.400,30,0
.goto Un'Goro Crater,48.1,6.1,15 >> Enter the Shaper's Terrace
step
>>Click the |cRXP_PICK_Partially Digested Journal|r |cRXP_WARN_to the left of the pool you jump down into|r
.accept 95790 >>Accept Digestible Research
step
.isOnQuest 95790
>>Loot |T134330:0|t[|cRXP_LOOT_Partially Digested Journal Pages|r] from |cRXP_ENEMY_Raptors|r inside the dungeon
.complete 95790,1
.mob +Ravasaur Juvenile
.mob +Ravasaur Trapper
.mob +Ravasaur Hunter
.mob +Ironhide Ravasaur
.mob +Ravasaur Matriarch
.mob +Ravasaur Trapper
step
>>Kill |cRXP_ENEMY_Ravasaur Matriarchs|r and |cRXP_ENEMY_Ironhide Ravasaurs|r as you clear the dungeon
>>Kill the devilsaur boss |cRXP_ENEMY_Venomridge|r |cRXP_WARN_he's located south of the tar pits|r
.complete 95924,2
.complete 95924,3
.complete 95924,1
.mob Ravasaur Matriarch
.mob Ironhide Ravasaur
.mob Venomridge
.isOnQuest 95924
step
>>Use the |T237386:0|t[|cRXP_LOOT_Explorers' League Cartographer's Kit|r] at the locations described below
.complete 95925,3 >>The |cRXP_PICK_Western Gates|r are located on the |cRXP_WARN_western side of the dungeon, behind the Titanosaur boss|r
.complete 95925,5 >>The |cRXP_PICK_Unearthed Stone Watcher|r is located |cRXP_WARN_east of the Western Gates|r
.complete 95925,2 >>The |cRXP_PICK_Achromatic Crystal|r is located in the |cRXP_WARN_middle of the tar pit to the east of the entrance|r
.complete 95925,4 >>The |cRXP_PICK_Regrowth Vestibule|r is a small titan temple on the |cRXP_WARN_north side of the dungeon where you can summon the boss Vitrix|r
.complete 95925,1 >>The |cRXP_PICK_Pillar of Assimilation|r is located in the |cRXP_WARN_final boss area on the east side of the dungeon|r
.use 271770
.isOnQuest 95925
step
#completewith next
.zone Ironforge >>Return to Ironforge
step
.goto 1455/0,-1281.50,-4654.29,30,0
.goto 1455/0,-1322.53,-4708.42,30,0
.goto 1455/0,-1219.83,-4591.400,30,0
.goto 1455/0,-1281.50,-4654.29
>>|Tinterface/worldmap/chatbubble_64grey.blp:20|tTalk to |cRXP_FRIENDLY_Curator Thorius|r |cRXP_WARN_he may be patroling around the Hall of Explorers|r
.turnin 95924 >>Turn in Panic at the Digsite
.turnin 95925 >>Turn in Mapping the Way Forward
.turnin 95790 >>Turn in Digestible Research
]])

ForeverRoute.RegisterGuide([[
#forever
#version 26
#group RestedXP Forever Dungeon Quests (H)
#subgroup 50-60
<< Horde
#name 128 Shaper's Terrace
#displayname 28. Shaper's Terrace
step
#completewith UCEnd
.zone Undercity >> Travel to the Undercity
step
.goto Undercity,47.46,73.34
>>|Tinterface/worldmap/chatbubble_64grey.blp:20|tTalk to |cRXP_FRIENDLY_Fuely|r
.accept 97049 >>Accept Essence of Seeping Slimes
.target Chemist Fuely
step
#label UCEnd
.goto Undercity,48.80,69.28
>>|Tinterface/worldmap/chatbubble_64grey.blp:20|tTalk to |cRXP_FRIENDLY_Faranell|r
.accept 95926 >>Accept The Dark Crystal
.target Master Apothecary Faranell
step
#completewith next
.zone Mulgore >>Travel to the Skywatcher Plateau north of Thunder Bluff
step
.goto Mulgore,34.8,22.0
>>|Tinterface/worldmap/chatbubble_64grey.blp:20|tTalk to |cRXP_FRIENDLY_Mayena|r
.accept 95928 >>Accept Crystalline Elements
.target Mayena Earthseeker
step
#completewith next
.zone Un'Goro Crater >>Travel to Un'Goro Crater
step
.goto 1449/1,-1544.000,-6236.200,50,0
.goto 1449/1,-1496.400,-6137.700,30,0
.goto 1449/1,-1334.000,-6144.900,30,0
.goto 1449/1,-1279.100,-6196.800,30,0
.goto 1449/1,-1249.900,-6167.400,30,0
.goto Un'Goro Crater,48.1,6.1,15 >> Enter the Shaper's Terrace
step
.isOnQuest 97049
>>Kill |cRXP_ENEMY_Seeping Slimes|r found in the tar pits in the middle of the dungeon. Loot them for their |T134438:0|t[|cRXP_LOOT_Essence|r]
.complete 97049,1
.mob Seeping Slime
step
.isOnQuest 95926
>>Loot the |T1033183:0|t[|cRXP_PICK_Drained Crystal Fragment|r] found next to the Achromatic Crystal in the tar pits in the middle of the dungeon
.complete 95926,1
step
.isOnQuest 95928
>>|cRXP_PICK_Loot|r all four differently coloured Crystals from their respective areas
.complete 95928,1 >>|T133238:0|t[|cRXP_PICK_Fiery Crystal|r] from the |cRXP_WARN_hill south of the waterfall in the Path of the Shapers|r where you summon the boss |cRXP_ENEMY_Cinder|r
.complete 95928,2 >>|T133248:0|t[|cRXP_PICK_Charged Crystal|r] from the area |cRXP_WARN_south of the tar pits|r where you fight the boss |cRXP_ENEMY_Venomridge|r and can summon the boss |cRXP_ENEMY_Bolt|r
.complete 95928,3 >>|T133263:0|t[|cRXP_PICK_Noxious Crystal|r] from the |cRXP_WARN_Regrowth Vestibule north of the tar pits|r where you can summon the boss |cRXP_ENEMY_Vitrix|r
.complete 95928,4 >>|T133244:0|t[|cRXP_PICK_Moist Crystal|r] from the waterfall area |cRXP_WARN_north of the Path of the Shapers|r where you summon the boss |cRXP_ENEMY_Snowtalon|r
step
#completewith next
.zone Mulgore >>Return to the Skywatcher Plateau north of Thunder Bluff
step
.goto Mulgore,34.8,22.0
>>|Tinterface/worldmap/chatbubble_64grey.blp:20|tTalk to |cRXP_FRIENDLY_Mayena|r
.turnin 95928 >>Turn in Crystalline Elements
.target Mayena Earthseeker
step
#completewith UCEndTwo
.zone Undercity >> Travel to the Undercity
step
.goto Undercity,47.46,73.34
>>|Tinterface/worldmap/chatbubble_64grey.blp:20|tTalk to |cRXP_FRIENDLY_Fuely|r
.turnin 97049 >>Turn in Essence of Seeping Slimes
.target Chemist Fuely
step
#label UCEndTwo
.goto Undercity,48.80,69.28
>>|Tinterface/worldmap/chatbubble_64grey.blp:20|tTalk to |cRXP_FRIENDLY_Faranell|r
.turnin 95926 >>Turn in The Dark Crystal
.target Master Apothecary Faranell
]])
