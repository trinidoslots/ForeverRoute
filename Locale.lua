-- Interface texts in English and German.
--   FR.L["key"]          -> text in the current language (key = English text)
--   FR:Loc(widget, key)  -> sets the text now and again when the language changes
local _, ns = ...
local FR = ns.FR

local DE = {
	-- Window
	["Settings"] = "Einstellungen",
	["Previous step"] = "Vorheriger Schritt",
	["Next step"] = "Nächster Schritt",
	["Skips the current step."] = "Überspringt den aktuellen Schritt.",
	["Guides"] = "Guides",
	["Left-click: choose a guide"] = "Linksklick: Guide auswählen",
	["Right-click: options"] = "Rechtsklick: Optionen",
	["Drag to move the window."] = "Ziehen, um das Fenster zu verschieben.",
	["Click:"] = "Klick:",
	["tick off / untick"] = "abhaken / Haken entfernen",
	["Right-click:"] = "Rechtsklick:",
	["point the arrow here"] = "Pfeil hierhin zeigen lassen",
	["Step %d"] = "Schritt %d",
	["Step %d / %d   |   %d%%"] = "Schritt %d / %d   |   %d%%",
	["No guide selected"] = "Kein Guide ausgewählt",
	["Click the guide bar below to choose a guide."] = "Klickt auf die Guide-Leiste unten, um einen Guide auszuwählen.",
	["Right-click for options, double-click to go to this step."] = "Rechtsklick für Optionen, Doppelklick springt zu diesem Schritt.",
	["Suggested for you"] = "Für euch empfohlen",
	["Other starting zones"] = "Andere Startgebiete",
	["Choose a guide"] = "Guide auswählen",
	["Could not open the menu: this client has no dropdown menu API."] = "Menü kann nicht geöffnet werden: Dieser Client hat keine Dropdown-Menü-Funktion.",
	-- Context menu
	["Go to step %d"] = "Geh zu Schritt %d",
	["Choose another guide"] = "Einen anderen Guide auswählen",
	["Reload guide"] = "Guide neu laden",
	["Restart guide"] = "Guide neu starten",
	["Skip step"] = "Schritt überspringen",
	["Skip step %d"] = "Schritt %d überspringen",
	-- Step history
	["History"] = "Verlauf",
	["Step history"] = "Schrittverlauf",
	["No steps recorded yet."] = "Noch keine Schritte aufgezeichnet.",
	["Newest first. Copy with Ctrl+C. Right-click menu > History opens a step."] = "Neueste zuerst. Mit Strg+C kopieren. Rechtsklick-Menü > Verlauf öffnet einen Schritt.",
	["done"] = "erledigt",
	["passed"] = "übergangen",
	["skipped"] = "übersprungen",
	["left open"] = "offen gelassen",
	["guide"] = "Guide",
	["Passed steps"] = "Übergangene Schritte",
	["... and %d more"] = "... und %d weitere",
	["1 step was passed automatically."] = "1 Schritt wurde automatisch übergangen.",
	["%d steps were passed automatically."] = "%d Schritte wurden automatisch übergangen.",
	["\"%s\" is finished: 1 step was passed automatically."] = "\"%s\" ist fertig: 1 Schritt wurde automatisch übergangen.",
	["\"%s\" is finished: %d steps were passed automatically."] = "\"%s\" ist fertig: %d Schritte wurden automatisch übergangen.",
	["Click: go back to it. Right-click: hide."] = "Klick: dorthin zurück. Rechtsklick: ausblenden.",
	["%s XP/h | %s to %d"] = "%s EP/h | %s bis %d",
	["%s experience per hour, about %s to level %d"] = "%s Erfahrung pro Stunde, etwa %s bis Stufe %d",
	["the steps you finished, that were passed on their own or skipped, and why"] = "die Schritte, die ihr erledigt, die automatisch übergangen oder übersprungen wurden, und warum",
	["Show when steps are skipped"] = "Anzeigen, wenn Schritte übersprungen werden",
	["Check for new versions"] = "Auf neue Versionen prüfen",
	["Joins a hidden chat channel where ForeverRoute users share their version number (nothing else), so you hear when a newer version is out. Guild and group members are always checked."] = "Tritt einem versteckten Chatkanal bei, in dem ForeverRoute-Nutzer ihre Versionsnummer austauschen (sonst nichts), damit du erfährst, wenn eine neuere Version erschienen ist. Gilden- und Gruppenmitglieder werden immer geprüft.",
	["Show the pace and time to level"] = "Tempo und Zeit bis zur nächsten Stufe zeigen",
	["Tick off / untick"] = "Abhaken / Haken entfernen",
	["This is the last step. Load the next guide?"] = "Das ist der letzte Schritt. Den nächsten Guide laden?",
	["Restart the guide? Your manual ticks in it are cleared."] = "Guide neu starten? Eure von Hand gesetzten Haken in diesem Guide werden gelöscht.",
	["Dungeons"] = "Dungeons",
	-- Name plates, error log
	["Name Plates"] = "Namensplaketten",
	["Plates"] = "Plaketten",
	["ForeverRoute name plates"] = "ForeverRoute-Namensplaketten",
	["Use ForeverRoute's own name plates"] = "Eigene ForeverRoute-Namensplaketten benutzen",
	["Off (default): the game draws its own name plates and ForeverRoute only adds the step icon beside the name (see \"Mark the creatures of the step\"). On: enemies get a bar with name, health, level and cast bar. Friendly NPCs show only their name, like the game's floating names, without a bar (or the Classic plate, see below). Players and pets keep the game's plate. Not in instances."] = "Aus (Standard): Das Spiel zeigt seine eigenen Namensplaketten, ForeverRoute fügt nur das Schritt-Symbol neben dem Namen hinzu (siehe \"Kreaturen des Schritts markieren\"). An: Gegner bekommen einen Balken mit Name, Leben, Stufe und Zauberleiste. Freundliche NPCs zeigen nur ihren Namen wie die schwebenden Namen des Spiels, ohne Balken (oder die Classic-Plakette, siehe unten). Spieler und Begleiter behalten die Plakette des Spiels. Nicht in Instanzen.",
	["The settings on this side only apply while ForeverRoute's own name plates are on. The step icons (right) work either way."] = "Die Einstellungen auf der linken Seite gelten nur, solange die eigenen ForeverRoute-Namensplaketten an sind. Die Schritt-Symbole (rechts) funktionieren in beiden Fällen.",
	["Plate size"] = "Plaketten-Größe",
	["Plate border"] = "Plaketten-Rahmen",
	["Draws the beveled frame around the Classic NPC plate and the thin edge around enemy bars. Off: the bar without a frame. A step enemy has a teal bar."] = "Zeichnet den abgeschrägten Rahmen um die Classic-Plakette und den dünnen Rand um Gegner-Balken. Aus: der Balken ohne Rahmen. Ein Schritt-Gegner hat einen türkisen Balken.",
	["Friendly NPC plates"] = "Plaketten freundlicher NPCs",
	["Own text"] = "Eigener Text",
	["Game text"] = "Text des Spiels",
	["Name height"] = "Höhe des Namens",
	["Name size"] = "Namensgröße",
	["Friendly NPC names"] = "Namen freundlicher NPCs",
	["Distance scaling"] = "Entfernungs-Skalierung",
	["Hide the game's own NPC names"] = "Eigene NPC-Namen des Spiels ausblenden",
	["Friendly NPCs have a name plate only within the plate range (45 yards); farther away the game draws its own name, which looks different, so you see the name change when you walk closer. This switches the game's own NPC names off while ForeverRoute draws the names (Own text, Classic plate): no change of look, but NPC names are only shown within the plate range. Your own setting is restored when you switch this off."] = "Freundliche NPCs haben nur innerhalb der Plakettenreichweite (45 Meter) eine Namensplakette; weiter weg zeichnet das Spiel seinen eigenen Namen, der anders aussieht, sodass man den Wechsel beim Näherkommen sieht. Das schaltet die eigenen NPC-Namen des Spiels aus, solange ForeverRoute die Namen zeichnet (Eigener Text, Classic-Plakette): kein Wechsel des Aussehens, aber NPC-Namen erscheinen nur innerhalb der Plakettenreichweite. Deine eigene Einstellung wird zurückgesetzt, wenn du das ausschaltest.",
	["How strongly the names of friendly NPCs shrink when the camera or the creature is farther away, like the names of the game. 0 = always the same size."] = "Wie stark die Namen freundlicher NPCs schrumpfen, wenn die Kamera oder die Kreatur weiter entfernt ist, wie die Namen des Spiels. 0 = immer gleich groß.",
	["Name weight"] = "Schriftstärke",
	["Classic plate"] = "Classic-Plakette",
	["Game text (recommended): the game draws the name itself, like the names of friendly players, without a bar; ForeverRoute only adds the icon. Own text: ForeverRoute draws the name in the game's font. Classic plate: the name above a flat bar with a level badge and a cast bar."] = "Text des Spiels (empfohlen): das Spiel zeichnet den Namen selbst, wie die Namen freundlicher Spieler, ohne Balken; ForeverRoute fügt nur das Symbol hinzu. Eigener Text: ForeverRoute zeichnet den Namen in der Schrift des Spiels. Classic-Plakette: der Name über einem flachen Balken mit Stufenzeichen und Zauberleiste.",
	["Turn on the game's name plates"] = "Namensplaketten des Spiels einschalten",
	["Switches the game's name plates on (V: enemies, Shift+V: friendly NPCs). ForeverRoute can only draw plates the game creates."] = "Schaltet die Namensplaketten des Spiels ein (V: Gegner, Umschalt+V: freundliche NPCs). ForeverRoute kann nur Plaketten zeichnen, die das Spiel erzeugt.",
	["Plater and other name plate addons draw their own plates as well: switch their enemy plates off, or both show on top of each other."] = "Plater und andere Namensplaketten-Addons zeichnen ebenfalls eigene Plaketten: Schaltet deren Gegner-Plaketten aus, sonst liegen beide übereinander.",
	["Step creatures"] = "Kreaturen des Schritts",
	["Mark the creatures of the step"] = "Kreaturen des Schritts markieren",
	["Marks the enemies and NPCs of the current step on their plates and on the target frame."] = "Markiert die Gegner und NPCs des aktuellen Schritts an ihren Plaketten und am Zielfenster.",
	["Marker"] = "Markierung",
	["The mark on a step enemy: the yellow quest ! (like a quest giver), the raid icon (skull, cross, square, as on the target buttons), or both. Friendly NPCs always get their raid icon."] = "Die Markierung an einem Schritt-Gegner: das gelbe Quest-! (wie bei einem Questgeber), das Schlachtzugssymbol (Totenkopf, Kreuz, Quadrat wie auf den Ziel-Schaltflächen) oder beides. Freundliche NPCs bekommen immer ihr Schlachtzugssymbol.",
	["Quest !"] = "Quest !",
	["Raid icon"] = "Schlachtzugssymbol",
	["Both"] = "Beides",
	["Show the count (2/8)"] = "Anzahl zeigen (2/8)",
	["Under the marker of a step enemy: how many of it you have killed so far and how many the quest asks for, e.g. 2/8."] = "Unter der Markierung eines Schritt-Gegners: wie viele davon ihr schon besiegt habt und wie viele die Quest verlangt, z. B. 2/8.",
	["Marker size"] = "Markierungsgröße",
	["ForeverRoute's name plates need the game's name plates (V: enemies, Shift+V: friendly NPCs). Type /fr plates on to turn them on. Without them the step icon shows on the target frame."] = "Die Namensplaketten von ForeverRoute brauchen die Namensplaketten des Spiels (V: Gegner, Umschalt+V: freundliche NPCs). Mit /fr plates on schaltest du sie ein. Ohne sie erscheint das Symbol des Schritts am Zielfenster.",
	["The plates this step needs are off. Type /fr plates on to turn them on."] = "Die Plaketten, die dieser Schritt braucht, sind aus. Mit /fr plates on schaltest du sie ein.",
	["Custom name plates"] = "Eigene Namensplaketten",
	["show the errors ForeverRoute caused (text to copy), or clear them"] = "zeigt die von ForeverRoute verursachten Fehler (Text zum Kopieren) oder löscht sie",
	["Error log cleared."] = "Fehlerliste gelöscht.",
	["No errors from ForeverRoute were recorded."] = "Es wurden keine Fehler von ForeverRoute aufgezeichnet.",
	["ForeverRoute errors"] = "ForeverRoute-Fehler",
	["Copy this text (Ctrl+C) and send it with your bug report. /fr errors clear deletes it."] = "Kopiert diesen Text (Strg+C) und schickt ihn mit eurem Fehlerbericht mit. /fr errors clear löscht ihn.",
	["which dungeons are on for the current guide and why (for bug reports)"] = "welche Dungeons für den aktuellen Guide an sind und warum (für Fehlerberichte)",
	["Optional dungeons"] = "Optionale Dungeons",
	["Steps for a dungeon only show while it is ticked. Ticking one in a route without dungeons moves you to the matching route with dungeons. The route's own choice is only the starting point."] = "Schritte für einen Dungeon erscheinen nur, solange er angehakt ist. Wer in einer Route ohne Dungeons einen anhakt, wechselt zur passenden Route mit Dungeons. Die Vorgabe der Route ist nur der Ausgangspunkt.",
	["Route with dungeons - switch to the route without"] = "Route mit Dungeons - zur Route ohne wechseln",
	["Route without dungeons - switch to the route with"] = "Route ohne Dungeons - zur Route mit wechseln",
	["This guide has no dungeon steps."] = "Dieser Guide hat keine Dungeon-Schritte.",
	["Open guide: route with dungeons."] = "Geöffneter Guide: Route mit Dungeons.",
	["Open guide: route without dungeons."] = "Geöffneter Guide: Route ohne Dungeons.",
	["Switch to the route without dungeons"] = "Zur Route ohne Dungeons wechseln",
	["Switch to the route with dungeons"] = "Zur Route mit Dungeons wechseln",
	["Switch route"] = "Route wechseln",
	["Required Dungeons"] = "Benötigte Dungeons",
	["Optional Dungeons"] = "Optionale Dungeons",
	["These dungeons are less efficient for your class, but you can select them if you'd like to include them in your route."] = "Diese Dungeons sind für deine Klasse weniger effizient, du kannst sie aber auswählen, wenn du sie in deine Route aufnehmen möchtest.",
	["Show object sparkles"] = "Funkeln von Objekten anzeigen",
	["Shows the sparkle on lootable objects and quest objects by turning the game's outline mode off. Switching it back restores the game's defaults. Needs a /reload to take full effect."] = "Zeigt das Funkeln auf plünderbaren Objekten und Questobjekten, indem der Umrissmodus des Spiels ausgeschaltet wird. Beim Ausschalten werden die Standardwerte des Spiels wiederhergestellt. Für die volle Wirkung ist ein /reload nötig.",
	["Object sparkles changed. Type /reload to apply it fully."] = "Funkeln von Objekten geändert. Mit /reload wird es vollständig übernommen.",
	["There is no route with dungeons for this guide."] = "Für diesen Guide gibt es keine Route mit Dungeons.",
	["There is no route without dungeons for this guide."] = "Für diesen Guide gibt es keine Route ohne Dungeons.",
	["Route with dungeons: %s"] = "Route mit Dungeons: %s",
	["Route without dungeons: %s"] = "Route ohne Dungeons: %s",
	["Imported guides"] = "Importierte Guides",
	["Active party steps"] = "Aktive Gruppenschritte",
	["Share and show party steps"] = "Gruppenschritte teilen und anzeigen",
	["Tells the ForeverRoute players in your party which steps you are on and shows theirs in a window next to the guide. Not in raids. RestedXP players cannot take part: it is a different protocol."] = "Teilt den ForeverRoute-Spielern in eurer Gruppe mit, auf welchen Schritten ihr seid, und zeigt ihre in einem Fenster neben dem Guide. Nicht in Schlachtzügen. RestedXP-Spieler können nicht teilnehmen: Es ist ein anderes Protokoll.",
	["Show the window background"] = "Fensterhintergrund anzeigen",
	["Window scale"] = "Fenstergröße",
	["Show Active Party Steps"] = "Aktive Gruppenschritte anzeigen",
	["Disable Active Party Steps"] = "Aktive Gruppenschritte deaktivieren",
	["Hide Background"] = "Hintergrund ausblenden",
	["Show Background"] = "Hintergrund anzeigen",
	["Hide"] = "Ausblenden",
	["Step"] = "Schritt",
	["Level"] = "Stufe",
	["Party steps: %s, %d group member(s) with ForeverRoute sharing their steps."] = "Gruppenschritte: %s, %d Gruppenmitglied(er) mit ForeverRoute teilen ihre Schritte.",
	["show the steps of your party members (ForeverRoute users)"] = "die Schritte eurer Gruppenmitglieder zeigen (ForeverRoute-Nutzer)",
	["why an icon shows or not next to name plates; 'on' turns the game's name plates on, 'dump' lists the parts of the target's plate, 'zoomtest' measures the zoom, 'perf' shows the frame time per addon"] = "warum ein Symbol an Namensplaketten erscheint oder nicht; 'on' schaltet die Namensplaketten des Spiels ein, 'dump' listet die Teile der Plakette des Ziels auf, 'zoomtest' misst den Zoom, 'perf' zeigt die Frame-Zeit pro Addon",
	["Leveling report"] = "Level-Bericht",
	["Group & Report"] = "Gruppe & Bericht",
	["Record the leveling data"] = "Leveldaten aufzeichnen",
	["Writes down, for each level, the time it took and where its experience came from (quests or kills, solo or group, zones, deaths) for the leveling report."] = "Notiert für jede Stufe, wie lange sie gedauert hat und woher die Erfahrung kam (Quests oder Kills, allein oder in der Gruppe, Gebiete, Tode) für den Level-Bericht.",
	["Open leveling report"] = "Level-Bericht öffnen",
	["Shows the report of your levels."] = "Zeigt den Bericht über eure Stufen.",
	["There is no leveling data yet. It is recorded from now on."] = "Es gibt noch keine Leveldaten. Sie werden ab jetzt aufgezeichnet.",
	["Pick another level with the button below. You can copy the text with Ctrl+C."] = "Wählt mit dem Knopf unten eine andere Stufe. Den Text könnt ihr mit Strg+C kopieren.",
	["Level %d to %d"] = "Stufe %d bis %d",
	["Level %d (maximum)"] = "Stufe %d (Maximum)",
	["Missing data"] = "Daten fehlen",
	["Time spent"] = "Benötigte Zeit",
	["Reached level %d"] = "Stufe %d erreicht",
	["Reached the maximum level"] = "Höchststufe erreicht",
	["Started level %d"] = "Stufe %d begonnen",
	["Teamwork"] = "Teamarbeit",
	["Solo"] = "Allein",
	["Group"] = "Gruppe",
	["Experience sources"] = "Erfahrungsquellen",
	["Quests"] = "Quests",
	["Killing"] = "Töten",
	["Experience by zone"] = "Erfahrung nach Gebiet",
	["Deaths"] = "Tode",
	["Experience per hour"] = "Erfahrung pro Stunde",
	["the leveling report: time and experience of each level"] = "der Level-Bericht: Zeit und Erfahrung jeder Stufe",
	["Tips"] = "Tipps",
	["Tip"] = "Tipp",
	["Hide tips"] = "Tipps ausblenden",
	["Display Tips"] = "Tipps anzeigen",
	["Display tips"] = "Tipps anzeigen",
	["Tip window"] = "Tipp-Fenster",
	["Low health"] = "Niedrige Gesundheit",
	["Drowning"] = "Ertrinken",
	["You are drowning!"] = "Ihr ertrinkt!",
	["Advice that a guide marks as a tip (#tip) shows in a small window you can move. The bundled guides have none, imported guides can."] = "Ratschläge, die ein Guide als Tipp (#tip) markiert, erscheinen in einem kleinen Fenster, das ihr verschieben könnt. Die mitgelieferten Guides haben keine, importierte können welche haben.",
	["Outline the emergency buttons"] = "Notfall-Knöpfe umranden",
	["When your health is low, the action buttons with a healing potion, a bandage or an emergency ability get a red outline."] = "Bei niedriger Gesundheit bekommen die Aktionsleisten-Knöpfe mit einem Heiltrank, einem Verband oder einer Notfall-Fähigkeit einen roten Rand.",
	["Pulse the outline"] = "Rand pulsieren lassen",
	["Low health below"] = "Niedrig unter",
	["Warn when drowning"] = "Beim Ertrinken warnen",
	["A message and a sound when your breath is running out."] = "Eine Meldung und ein Ton, wenn der Atem ausgeht.",
	["Play a sound"] = "Ton abspielen",
	["Flash the screen red"] = "Bildschirm rot aufblitzen lassen",
	["Warn below"] = "Warnen unter",
	["Activate the Gold Assistant mode"] = "Gold-Assistent-Modus aktivieren",
	["Activate the Quest Guide mode"] = "Quest-Guide-Modus aktivieren",
	["There is no farming guide yet. Import one (a guide whose group starts with +)."] = "Es gibt noch keinen Farm-Guide. Importiert einen (ein Guide, dessen Gruppe mit + beginnt).",
	["switch between the leveling guides and the farming guides (gold mode)"] = "zwischen Level-Guides und Farm-Guides wechseln (Gold-Modus)",
	["Hardcore mode"] = "Hardcore-Modus",
	["Activate Hardcore mode"] = "Hardcore-Modus aktivieren",
	["Deactivate Hardcore mode"] = "Hardcore-Modus deaktivieren",
	["This guide is made for the other mode, so the mode cannot be changed here."] = "Dieser Guide ist für den anderen Modus gemacht, deshalb lässt sich der Modus hier nicht ändern.",
	["Hardcore mode: %s (setting: %s)"] = "Hardcore-Modus: %s (Einstellung: %s)",
	["on"] = "an",
	["off"] = "aus",
	["yes"] = "ja",
	["no"] = "nein",
	["Not in combat."] = "Nicht im Kampf.",
	["Name plates turned on:"] = "Namensplaketten eingeschaltet:",
	["The name plates for enemies and friendly NPCs were already on."] = "Die Namensplaketten für Gegner und freundliche NPCs waren schon an.",
	["Name plate icons:"] = "Symbole an Namensplaketten:",
	["guide window shown:"] = "Führungsfenster sichtbar:",
	["in an instance:"] = "in einer Instanz:",
	["Creatures of this step: %d enemies, %d friendly."] = "Kreaturen dieses Schritts: %d Gegner, %d freundliche.",
	["Game name plates: enemies %s, friendly NPCs %s."] = "Namensplaketten des Spiels: Gegner %s, freundliche NPCs %s.",
	["Name plates in view: %d, icons shown: %d."] = "Namensplaketten im Blick: %d, Symbole angezeigt: %d.",
	["(name hidden by the game)"] = "(Name vom Spiel verborgen)",
	["(GUID hidden by the game)"] = "(GUID vom Spiel verborgen)",
	["in the step"] = "im Schritt",
	["not in the step"] = "nicht im Schritt",
	["icon shown"] = "Symbol angezeigt",
	["On"] = "An",
	["Off"] = "Aus",
	["Shows the deathless variant of the steps that differ between hardcore and softcore. Automatic follows the server."] = "Zeigt die todlose Variante der Schritte, die sich zwischen Hardcore und Softcore unterscheiden. Automatisch folgt dem Server.",
	["hardcore mode: show the deathless variant of the steps"] = "Hardcore-Modus: die todlose Variante der Schritte zeigen",
	["Opens a text with the details of the current step to copy and send to the author."] = "Öffnet einen Text mit den Details des aktuellen Schritts, den ihr kopieren und dem Autor schicken könnt.",
	["Adds a guide from its text (RestedXP's text format)."] = "Fügt einen Guide aus seinem Text hinzu (Textformat von RestedXP).",
	["Report a problem"] = "Problem melden",
	["Report a problem..."] = "Problem melden...",
	["Report a problem with step %d"] = "Problem mit Schritt %d melden",
	["Describe the problem:"] = "Beschreibt das Problem:",
	["Do not change anything below this line."] = "Unterhalb dieser Zeile bitte nichts ändern.",
	["Copy this text (Ctrl+C) and send it to the author of ForeverRoute."] = "Kopiert diesen Text (Strg+C) und schickt ihn an den Autor von ForeverRoute.",
	["Select all"] = "Alles auswählen",
	["Accept"] = "Übernehmen",
	["Import guide"] = "Guide importieren",
	["Import guide..."] = "Guide importieren...",
	["Import"] = "Importieren",
	["Delete imported guide"] = "Importierten Guide löschen",
	["Delete the imported guide %s?"] = "Den importierten Guide %s löschen?",
	["Paste a guide in RestedXP's text format (#name, step, .goto, .accept ...) and click Import. It is saved and listed under Imported guides."] = "Fügt einen Guide im Textformat von RestedXP ein (#name, step, .goto, .accept ...) und klickt auf Importieren. Er wird gespeichert und unter Importierte Guides aufgelistet.",
	["Import failed: %s"] = "Import fehlgeschlagen: %s",
	["Imported: %s"] = "Importiert: %s",
	["There is no text to import."] = "Es gibt keinen Text zum Importieren.",
	["The guide has no #name line."] = "Der Guide hat keine #name-Zeile.",
	["A guide with this name already exists."] = "Ein Guide mit diesem Namen existiert schon.",
	["The guide could not be read."] = "Der Guide konnte nicht gelesen werden.",
	["The guide has no steps."] = "Der Guide hat keine Schritte.",
	["report a problem with the current step (text to copy)"] = "ein Problem mit dem aktuellen Schritt melden (Text zum Kopieren)",
	["add a guide from its text"] = "einen Guide aus seinem Text hinzufügen",
	["Recommended dungeons"] = "Empfohlene Dungeons",
	["Turns on the dungeons that pay off most for your class and faction (RestedXP's rating of travel time, quests and class) and the others off."] = "Aktiviert die Dungeons, die sich für eure Klasse und Fraktion am meisten lohnen (RestedXPs Bewertung von Reisezeit, Quests und Klasse), und deaktiviert die übrigen.",
	["Enable all dungeons"] = "Alle Dungeons aktivieren",
	["Disable all dungeons"] = "Alle Dungeons deaktivieren",
	["Options..."] = "Optionen...",
	["Lock window"] = "Fenster sperren",
	["Unlock window"] = "Fenster entsperren",
	["Hide window"] = "Fenster ausblenden",
	["Close"] = "Schließen",
	["Click here for the link"] = "Hier klicken für den Link",
	["Click to copy the link"] = "Klicken, um den Link zu kopieren",
	["Press Ctrl+C to copy the link, then paste it into your browser."] = "Drückt Strg+C, um den Link zu kopieren, und fügt ihn in euren Browser ein.",
	-- Element texts
	["Accept %s"] = "Nehmt die Quest %s an",
	["Turn in %s"] = "Gebt die Quest %s ab",
	["Quest %d"] = "Quest %d",
	["Grind to level %d"] = "Levelt bis Stufe %d",
	["Train new spells"] = "Lernt neue Fähigkeiten",
	["Get the flight path"] = "Holt euch den Flugpunkt",
	["Fly to %s"] = "Fliegt nach %s",
	["Use your Hearthstone"] = "Benutzt euren Ruhestein",
	["Set your Hearthstone"] = "Setzt euren Ruhestein",
	["Visit the vendor"] = "Besucht den Händler",
	["Visit the trainer"] = "Besucht den Lehrer",
	["Visit the stable master"] = "Besucht den Stallmeister",
	["Deposit items in the bank"] = "Lagert Gegenstände in der Bank ein",
	["Withdraw items from the bank"] = "Holt Gegenstände aus der Bank",
	["Die and respawn at the Spirit Healer"] = "Sterbt und lasst euch beim Geistheiler wiederbeleben",
	["Abandon quest %d"] = "Brecht die Quest %d ab",
	-- Arrow, boxes
	["Waypoint"] = "Wegpunkt",
	["Active Items"] = "Aktive Gegenstände",
	["Active Targets"] = "Aktive Ziele",
	["Click to target"] = "Klicken zum Anvisieren",
	-- Minimap
	["Left-click:"] = "Linksklick:",
	["show / hide guide"] = "Guide ein-/ausblenden",
	["options"] = "Optionen",
	["Shift-click:"] = "Umschalt-Klick:",
	["settings"] = "Einstellungen",
	["Drag:"] = "Ziehen:",
	["move around the minimap"] = "um die Minikarte bewegen",
	["Step %d of %d"] = "Schritt %d von %d",
	-- Chat
	["v%s loaded, %d guides. Type %s for commands."] = "v%s geladen, %d Guides. %s zeigt die Befehle.",
	["Guide finished. Loading: %s"] = "Guide abgeschlossen. Lade: %s",
	["Skipped %s: %s is turned off in your dungeon choices (right-click menu, Dungeons)."] = "%s übersprungen: %s ist in deiner Dungeon-Auswahl ausgeschaltet (Rechtsklick-Menü, Dungeons).",
	["Commands:"] = "Befehle:",
	["show / hide the guide window"] = "Guide-Fenster ein-/ausblenden",
	["choose a guide"] = "Guide auswählen",
	["open the settings"] = "Einstellungen öffnen",
	["change step"] = "Schritt wechseln",
	["restart the current guide"] = "aktuellen Guide neu starten",
	["toggle the waypoint arrow"] = "Wegpunkt-Pfeil ein-/ausschalten",
	["lock / unlock the window"] = "Fenster sperren / entsperren",
	["reset window and arrow positions"] = "Fenster- und Pfeilposition zurücksetzen",
	["Arrow on"] = "Pfeil an",
	["Arrow off"] = "Pfeil aus",
	["Window locked"] = "Fenster gesperrt",
	["Window unlocked"] = "Fenster entsperrt",
	["Window and arrow positions reset."] = "Fenster- und Pfeilposition zurückgesetzt.",
	-- Settings
	["Step-by-step leveling guide. Type /fr help for chat commands."] = "Schritt-für-Schritt-Levelguide. /fr help zeigt die Chat-Befehle.",
	["General"] = "Allgemein",
	["Guide Window"] = "Guide-Fenster",
	["Navigation"] = "Navigation",
	["Progress"] = "Fortschritt",
	["Auto-advance finished steps"] = "Erledigte Schritte automatisch überspringen",
	["Moves to the next step as soon as the current one is done."] = "Wechselt zum nächsten Schritt, sobald der aktuelle erledigt ist.",
	["Complete travel steps on arrival"] = "Laufwege bei Ankunft abhaken",
	["\"Go to\" steps tick themselves off when you reach the spot."] = "\"Lauft zu\"-Schritte haken sich ab, sobald ihr den Ort erreicht.",
	["Arrival radius"] = "Ankunftsradius",
	["Interface"] = "Oberfläche",
	["Show minimap button"] = "Minikarten-Knopf anzeigen",
	["Lock window and arrow"] = "Fenster und Pfeil sperren",
	["Prevents dragging and resizing."] = "Verhindert Verschieben und Größenänderung.",
	["Show active items"] = "Aktive Gegenstände anzeigen",
	["Buttons for quest items the current step needs. Click to use."] = "Knöpfe für Quest-Gegenstände des aktuellen Schritts. Klicken zum Benutzen.",
	["Show active targets"] = "Aktive Ziele anzeigen",
	["Buttons that target the NPCs and enemies of the current step."] = "Knöpfe, die NPCs und Gegner des aktuellen Schritts anvisieren.",
	["Language"] = "Sprache",
	["Automatic"] = "Automatisch",
	["Guide"] = "Guide",
	["Opens the guide menu."] = "Öffnet das Guide-Menü.",
	["Back to step 1, clears manual ticks of this guide."] = "Zurück zu Schritt 1, entfernt eigene Haken in diesem Guide.",
	["Reset positions"] = "Positionen zurücksetzen",
	["Moves the window and arrow back to their default spots."] = "Setzt Fenster und Pfeil an ihre Standardposition.",
	["Restore defaults"] = "Standard wiederherstellen",
	["Resets every setting."] = "Setzt alle Einstellungen zurück.",
	["Layout"] = "Layout",
	["Show step list"] = "Schrittliste anzeigen",
	["The scrollable list of all steps under the guide bar."] = "Die scrollbare Liste aller Schritte unter der Guide-Leiste.",
	["Hide finished steps in the list"] = "Erledigte Schritte in der Liste ausblenden",
	["Window width"] = "Fensterbreite",
	["Step list height"] = "Höhe der Schrittliste",
	["Scale"] = "Skalierung",
	["Look"] = "Aussehen",
	["Colour theme"] = "Farbschema",
	["Background opacity"] = "Hintergrund-Deckkraft",
	["Font size"] = "Schriftgröße",
	["Waypoint arrow"] = "Wegpunkt-Pfeil",
	["Show waypoint arrow"] = "Wegpunkt-Pfeil anzeigen",
	["Points to the next location."] = "Zeigt zum nächsten Ziel.",
	["Arrow size"] = "Pfeilgröße",
	["Map"] = "Karte",
	["Show step numbers on the world map"] = "Schrittnummern auf der Weltkarte anzeigen",
	["Numbers for the current step and the next five. Hover a number to see the step."] =
		"Nummern für den aktuellen und die nächsten fünf Schritte. Mit der Maus darüber seht ihr den Schritt.",
	["Show step numbers on the minimap"] = "Schrittnummern auf der Minikarte anzeigen",
	["The same numbers on the minimap."] = "Dieselben Nummern auf der Minikarte.",
	["Accept quests automatically"] = "Quests automatisch annehmen",
	["Accepts the quests of the current step. Hold Shift to do it by hand."] =
		"Nimmt die Quests des aktuellen Schritts an. Umschalt gedrückt halten, um es selbst zu machen.",
	["Turn in quests automatically"] = "Quests automatisch abgeben",
	["Turns in the quests of the current step when there is at most one reward. Hold Shift to do it by hand."] =
		"Gibt die Quests des aktuellen Schritts ab, wenn es höchstens eine Belohnung gibt. Umschalt gedrückt halten, um es selbst zu machen.",
	["All options live in the ForeverRoute settings window."] = "Alle Optionen findet ihr im ForeverRoute-Einstellungsfenster.",
	["Open settings"] = "Einstellungen öffnen",
	["Navy"] = "Marine", ["Red"] = "Rot", ["Gold"] = "Gold", ["Dark"] = "Dunkel",
	["Font"] = "Schriftart",
	["The game's options window could not be opened. Showing the ForeverRoute settings in their own window."] = "Das Optionsfenster des Spiels ließ sich nicht öffnen. Die ForeverRoute-Einstellungen erscheinen in einem eigenen Fenster.",
	["Center navigation bar"] = "Navigationsleiste zentrieren",
	["Puts the bar at the top of the screen, centred, 20 pixels from the edge."] = "Setzt die Leiste mittig an den oberen Bildschirmrand, 20 Pixel vom Rand entfernt.",
	["Do the Blasted Lands collection quests"] = "Erledige die Sammelquests in den Verwüsteten Landen",
	["Collect the following items:"] = "Sammle folgende Gegenstände:",
	["Grind until you are %d away from %s with %s"] = "Farme, bis du %d Punkte von %s bei %s entfernt bist",
	["Grind until you are %s into %s with %s"] = "Farme, bis du %s Punkte in %s bei %s hast",
	["Grind until you are %.0f%% into %s with %s"] = "Farme, bis du %.0f%% von %s bei %s erreicht hast",
	["Grind to %s with %s"] = "Farme bis %s bei %s",
	["Do NOT attempt this quest unless you are in a group of at least %d"] = "Versuche diese Quest NICHT, wenn du nicht in einer Gruppe mit mindestens %d Spielern bist",
	["This step is meant to be completed as a group, be careful"] = "Dieser Schritt ist für eine Gruppe gedacht, sei vorsichtig",
	["Create the targeting macro"] = "Zielmakro anlegen",
	["Keeps a game macro called FRTarget up to date with the creatures of the current step. Put it on an action bar: one press targets the nearest of them and marks it with a raid icon."] =
		"Hält ein Spielmakro namens FRTarget mit den Kreaturen des aktuellen Schritts aktuell. Leg es auf eine Aktionsleiste: Ein Druck visiert eine davon an und markiert sie mit einem Schlachtzugssymbol.",
	["current step has no targets"] = "der aktuelle Schritt hat keine Ziele",
	["Mark the creature under the cursor"] = "Kreatur unter dem Mauszeiger markieren",
	["no creature of the step under the cursor"] = "keine Kreatur des Schritts unter dem Mauszeiger",
	["does not exist"] = "existiert nicht",
	["position, map and waypoint data (for steps that do not complete)"] = "Position, Karte und Wegpunkt-Daten (für Schritte, die nicht abschließen)",
	["Trying to set a raid icon directly. If the game says an addon action was blocked, switch this off with /fr automark."] =
		"Versuche, ein Schlachtzugssymbol direkt zu setzen. Meldet das Spiel eine blockierte Addon-Aktion, schalte das mit /fr automark wieder aus.",
	["Automatic mark: %s"] = "Automatisch markiert: %s",
	["Automatic raid icons on (experimental)"] = "Automatische Schlachtzugssymbole an (experimentell)",
	["Automatic raid icons off"] = "Automatische Schlachtzugssymbole aus",
	["try to set raid icons on step creatures by itself (experimental)"] = "versucht, Schlachtzugssymbole selbst auf Kreaturen des Schritts zu setzen (experimentell)",
	["nothing"] = "nichts",
	["Mark key pressed: target %s, icon %s, mouseover %s"] = "Markier-Taste gedrückt: Ziel %s, Symbol %s, Mouseover %s",
	["Creature name corrected: %s is called %s in the game."] = "Kreaturenname korrigiert: %s heißt im Spiel %s.",
	["Creatures of this step (as the macros call them):"] = "Kreaturen dieses Schritts (so nennen die Makros sie):",
	["Creature last under the cursor:"] = "Zuletzt unter dem Mauszeiger:",
	["Creature names known:"] = "Namen der Spielsprache bekannt:",
	["To mark creatures of the step, bind a key (Key Bindings > AddOns > ForeverRoute) or put the macro FRMark on an action bar. Details: /fr macro"] =
		"Um Kreaturen des Schritts zu markieren, belege eine Taste (Tastenbelegung > AddOns > ForeverRoute) oder leg das Makro FRMark auf eine Aktionsleiste. Details: /fr macro",
	["Macros in use: %d of 120"] = "Belegte Makros: %d von 120",
	["show what the macros FRTarget and FRMark contain"] = "zeigt, was die Makros FRTarget und FRMark enthalten",
	["A targeting macro (%s) has been created. Put it on an action bar: one press targets and marks the creatures of the current step."] =
		"Ein Zielmakro (%s) wurde angelegt. Leg es auf eine Aktionsleiste: Ein Druck visiert die Kreaturen des aktuellen Schritts an und markiert sie.",
	["Pick talk options automatically"] = "Gesprächsoptionen automatisch wählen",
	["Selects the options of an NPC's talk window that the current step asks for (e.g. to set your hearthstone or train). Hold Shift to do it by hand."] =
		"Wählt die Optionen im Gesprächsfenster eines NPCs, die der aktuelle Schritt verlangt (z. B. Ruhestein setzen oder Lehrer). Umschalt gedrückt halten, um es selbst zu machen.",
	["how long the window updates take (to find lags)"] = "wie lange die Fenster-Updates dauern (zum Finden von Rucklern)",
	["No window update measured yet."] = "Noch kein Fenster-Update gemessen.",
	["Window updates: %d, average %.2f ms, slowest %.2f ms, last %.2f ms"] = "Fenster-Updates: %d, Durchschnitt %.2f ms, langsamstes %.2f ms, letztes %.2f ms",
	["Your corpse"] = "Dein Leichnam",
	["Mark targets with raid icons"] = "Ziele mit Schlachtzugssymbolen markieren",
	["Clicking a target button also puts a raid icon on the creature: skull, cross and square for enemies, star, circle, diamond and triangle for NPCs."] =
		"Ein Klick auf einen Zielknopf setzt zusätzlich ein Schlachtzugssymbol auf die Kreatur: Totenkopf, Kreuz und Quadrat für Gegner, Stern, Kreis, Diamant und Dreieck für NPCs.",
	["list the quest objectives of the current step (for bug reports)"] = "Quest-Ziele des aktuellen Schritts auflisten (für Fehlermeldungen)",
	["Button size of active items / targets"] = "Knopfgröße der aktiven Items / Ziele",
	["The font could not be loaded. Please restart the game once (new files are only found after a restart)."] =
		"Die Schrift konnte nicht geladen werden. Bitte das Spiel einmal komplett neu starten (neue Dateien findet WoW erst nach einem Neustart).",
	-- Guide groups (see FR.GroupName)
	["Leveling Route"] = "Leveling-Route",
	["Leveling Route with Dungeons"] = "Leveling-Route mit Dungeons",
	["Dungeon Quests"] = "Dungeon-Quests",
	["Hardcore Route"] = "Hardcore-Route",
	["Mage AoE Route"] = "Magier-AoE-Route",
	["Mage Route"] = "Magier-Route",
	["Mage AoE Route (Advanced)"] = "Magier-AoE-Route (Fortgeschritten)",
	["Riverglades (Standalone)"] = "Riverglades (Eigenständig)",
	["Attunements & Keys"] = "Zugänge & Schlüssel",
	["Level %s"] = "Stufe %s",
	["%s (English)"] = "%s (Englisch)",
	-- Settings (sidebar layout) and the new options
	["Range"] = "Bereich",
	["%s: %s - %s"] = "%s: %s - %s",
	["Reset"] = "Zurücksetzen",
	["Route"] = "Route",
	["Reset every setting to its default?"] = "Alle Einstellungen auf die Standardwerte zurücksetzen?",
	["Fly automatically"] = "Automatisch fliegen",
	["A \"Fly to ...\" step takes the flight as soon as you open the map of a flight master. Hold Shift to choose by hand."] =
		"Ein „Fliege nach …“-Schritt nimmt den Flug, sobald du die Karte eines Flugmeisters öffnest. Umschalt gedrückt halten, um selbst zu wählen.",
	["Skip quests the quest giver does not offer"] = "Quests überspringen, die der Questgeber nicht anbietet",
	["When you talk to the quest giver of an accept step and the quest is not in their list, the step is passed. Nothing is skipped before you have talked to them. Going back to the step shows it again."] =
		"Wenn du mit dem Questgeber eines Annahme-Schritts sprichst und die Quest nicht in seiner Liste steht, wird der Schritt übersprungen. Vor dem Gespräch wird nichts übersprungen. Geht man zum Schritt zurück, wird er wieder angezeigt.",
	-- Hearthstone (Hearth.lua)
	["Travel step when the hearthstone does not fit"] = "Reiseschritt, wenn der Ruhestein nicht passt",
	["A \"Hearth to ...\" step is hidden while your hearthstone is bound somewhere else or cooling down, and a step that sends you there by flight path or on foot is shown instead. /fr bind shows how the guide reads your hearthstone."] =
		"Ein „Ruhestein nach …“-Schritt wird ausgeblendet, solange dein Ruhestein woanders gebunden ist oder abkühlt; stattdessen erscheint ein Schritt, der dich per Flugroute oder zu Fuß dorthin schickt. /fr bind zeigt, wie der Guide deinen Ruhestein liest.",
	["Your hearthstone cannot take you to %s now (set elsewhere or cooling down). Travel there by flight path or on foot."] =
		"Dein Ruhestein bringt dich gerade nicht nach %s (anderswo gesetzt oder in der Abklingzeit). Reise per Flugroute oder zu Fuß dorthin.",
	["where the hearthstone is bound and how the guide reads it (for bug reports)"] = "wo der Ruhestein gebunden ist und wie der Guide ihn liest (für Fehlerberichte)",
	-- Fly and hearthstone steps as main steps (Parser.lua)
	["Fly and hearthstone steps are main steps"] = "Flug- und Ruhestein-Schritte sind Hauptschritte",
	["A step that only flies or only uses the hearthstone is a step of its own, with its own number, instead of a small note above another step. It is passed when you already stand at where it leads. Switched off, the guide shows it as the guide's author wrote it."] =
		"Ein Schritt, der nur fliegt oder nur den Ruhestein benutzt, ist ein eigener Schritt mit eigener Nummer statt eines kleinen Hinweises über einem anderen Schritt. Er wird übersprungen, wenn du schon dort stehst, wohin er führt. Ausgeschaltet zeigt der Guide ihn so, wie der Autor ihn geschrieben hat.",
	-- Flight paths (Flight.lua)
	["Travel step when a flight path is missing"] = "Reiseschritt, wenn eine Flugroute fehlt",
	["A \"Fly to ...\" step is hidden while you have not learned the flight path of that place, and a step that sends you to its flight master on foot is shown instead. /fr fp shows how the guide reads your flight paths."] =
		"Ein „Flug nach …“-Schritt wird ausgeblendet, solange du die Flugroute dieses Ortes nicht kennst; stattdessen erscheint ein Schritt, der dich zu Fuß zu seinem Flugmeister schickt. /fr fp zeigt, wie der Guide deine Flugrouten liest.",
	["You have not learned the flight path of %s, so you cannot fly there. Travel there on foot and talk to the flight master %s to learn it."] =
		"Du kennst die Flugroute nach %s nicht und kannst deshalb nicht dorthin fliegen. Reise zu Fuß dorthin und sprich mit dem Flugmeister %s, um sie zu lernen.",
	["You have not learned the flight path of %s, so you cannot fly there. Travel there on foot and talk to its flight master to learn it."] =
		"Du kennst die Flugroute nach %s nicht und kannst deshalb nicht dorthin fliegen. Reise zu Fuß dorthin und sprich mit dem Flugmeister, um sie zu lernen.",
	["how the step numbers on the maps are drawn (for bug reports)"] = "wie die Schrittnummern auf den Karten gezeichnet werden (für Fehlerberichte)",
	["which flight paths you have learned and how the guide reads them (for bug reports)"] = "welche Flugrouten du kennst und wie der Guide sie liest (für Fehlerberichte)",
	["quests in your log that the rest of the guide no longer mentions"] = "Quests im Questlog, die der restliche Guide nicht mehr erwähnt",
	["Quests in your log that the next %d guide(s) do not mention: %d"] = "Quests im Questlog, die die nächsten %d Guide(s) nicht erwähnen: %d",
	-- Missing quests (MissingQuest.lua)
	["Offer a route for missing quests"] = "Route für fehlende Quests anbieten",
	["When a step needs a quest that is not in your quest log (or cannot be accepted because a quest before it is missing), a card offers to create a route that gets it, or to skip it, and lists the later quests you may miss. Uses the Questie addon when it is installed."] =
		"Braucht ein Schritt eine Quest, die nicht in deinem Questlog ist (oder lässt sie sich nicht annehmen, weil eine vorherige Quest fehlt), bietet eine Karte an, eine Route dorthin zu erstellen oder die Quest zu überspringen, und zeigt die späteren Quests, die dir entgehen können. Nutzt das Addon Questie, wenn es installiert ist.",
	["quest %d"] = "Quest %d",
	["%s is not in your quest log."] = "%s ist nicht in deinem Questlog.",
	["%s cannot be accepted yet: a quest before it is missing."] = "%s kann noch nicht angenommen werden: Eine vorherige Quest fehlt.",
	["First: %s"] = "Zuerst: %s",
	["A route to get it can be created."] = "Eine Route dorthin kann erstellt werden.",
	["No route to this quest is known."] = "Eine Route zu dieser Quest ist nicht bekannt.",
	["Skipping it may cost you:"] = "Überspringen kann dich kosten:",
	["%s (%d steps, from step %d)"] = "%s (%d Schritte, ab Schritt %d)",
	["%s (step %d)"] = "%s (Schritt %d)",
	["...and %d more"] = "…und %d weitere",
	["Based on the guides only (the Questie addon is not installed)."] = "Nur nach den Guides (das Addon Questie ist nicht installiert).",
	["Create route"] = "Route erstellen",
	["Skip quest"] = "Quest überspringen",
	["Not now"] = "Nicht jetzt",
	["Leave detour"] = "Umweg verlassen",
	["Detour"] = "Umweg",
	["Route: %s"] = "Route: %s",
	["Route to %s: %d step(s). The guide goes on afterwards."] = "Route zu %s: %d Schritt(e). Danach geht der Guide weiter.",
	["Skipped %s and %d quest(s) that need it. /fr missed lists them."] = "%s und %d Quest(s), die sie brauchen, übersprungen. /fr missed listet sie auf.",
	["Forgot the quests you skipped."] = "Die übersprungenen Quests wurden vergessen.",
	["You have not skipped any quest."] = "Du hast keine Quest übersprungen.",
	["Quests you skipped (/fr missed clear forgets them):"] = "Von dir übersprungene Quests (/fr missed clear vergisst sie):",
	["list the quests you skipped from the missing-quest card, or forget them"] = "die über die Karte für fehlende Quests übersprungenen Quests auflisten oder vergessen",
	["Skipped: %s - %s does not offer it."] = "Übersprungen: %s – %s bietet sie nicht an.",
	["the quest giver"] = "der Questgeber",
	["When the guide passes steps (already done in the game, or a quest the quest giver does not offer), a note above the steps and a line in the chat say so. Click the note to go back to the first of them. Switched off, nothing is shown, but Right-click menu > History still lists them all."] =
		"Übergeht der Guide Schritte (im Spiel schon erledigt, oder eine Quest, die der Questgeber nicht anbietet), weisen ein Hinweis über den Schritten und eine Zeile im Chat darauf hin. Ein Klick auf den Hinweis führt zum ersten davon zurück. Ausgeschaltet wird nichts angezeigt, aber Rechtsklick-Menü > Verlauf listet sie weiterhin alle auf.",
	["Step advance delay"] = "Verzögerung beim Weiterschalten",
	["How long a finished step stays on screen with its ticks before the guide moves on. Lower is faster. Also sets the speed of the run forward after going back."] =
		"Wie lange ein erledigter Schritt mit seinen Haken sichtbar bleibt, bevor der Guide weiterschaltet. Niedriger ist schneller. Bestimmt auch das Tempo des Vorlaufs nach einem Zurückgehen.",
	["what Questie, the NPC dialogs and our own list say about one quest (for bug reports)"] =
		"was Questie, die NPC-Dialoge und unsere eigene Liste über eine Quest sagen (für Fehlerberichte)",
	["How close you have to get to a spot for a travel step to count as reached."] = "Wie nah du an einen Ort heran musst, damit ein Reiseschritt als erreicht gilt.",
	["The language of the guides and the menus. Automatic follows the game. A guide that has no translation stays in English."] =
		"Die Sprache der Guides und Menüs. Automatisch folgt dem Spiel. Ein Guide ohne Übersetzung bleibt englisch.",
	["Shows the ForeverRoute button at the minimap."] = "Zeigt den ForeverRoute-Knopf an der Minimap.",
	["Size of the buttons for the active items and targets."] = "Größe der Knöpfe für die aktiven Items und Ziele.",
	["Finished steps leave the step list."] = "Erledigte Schritte verschwinden aus der Schrittliste.",
	["Width of the guide window."] = "Breite des Guide-Fensters.",
	["Height of the step list under the guide bar."] = "Höhe der Schrittliste unter der Guide-Leiste.",
	["Size of the whole guide window."] = "Größe des gesamten Guide-Fensters.",
	["The colours of the guide window and of these settings."] = "Die Farben des Guide-Fensters und dieser Einstellungen.",
	["How solid the background of the guide window is."] = "Wie deckend der Hintergrund des Guide-Fensters ist.",
	["Text size in the guide window."] = "Textgröße im Guide-Fenster.",
	["The font of the guide window. Each name is written in its own font."] = "Die Schrift des Guide-Fensters. Jeder Name ist in seiner eigenen Schrift geschrieben.",
	["Size of the waypoint arrow."] = "Größe des Wegpunktpfeils.",
	["Shows the steps of this dungeon in your route."] = "Zeigt die Schritte dieses Dungeons in deiner Route.",
	["Ticks every dungeon."] = "Hakt alle Dungeons an.",
	["Unticks every dungeon."] = "Entfernt den Haken bei allen Dungeons.",
	["Changes between the route with dungeon steps and the one without."] = "Wechselt zwischen der Route mit Dungeon-Schritten und der ohne.",
	["Makes the red outline pulse."] = "Lässt den roten Rand pulsieren.",
	["The buttons are outlined while your health is below this part of the maximum."] = "Die Knöpfe werden umrandet, solange deine Gesundheit unter diesem Anteil des Maximums liegt.",
	["Plays a warning sound when your breath is running out."] = "Spielt einen Warnton ab, wenn dir die Luft ausgeht.",
	["Flashes the screen red while you are drowning."] = "Lässt den Bildschirm rot aufblitzen, während du ertrinkst.",
	["The warning starts when the breath bar is below this part of the maximum."] = "Die Warnung beginnt, wenn die Atemleiste unter diesem Anteil des Maximums liegt.",
	["The footer of the guide window shows the experience per hour and the time left to the next level, from the last half hour of play (needs the leveling data above)."] =
		"Die Fußzeile des Guide-Fensters zeigt die Erfahrung pro Stunde und die Zeit bis zur nächsten Stufe, berechnet aus der letzten halben Spielstunde (benötigt die Leveldaten oben).",
	["Draws a dark background behind the party steps window."] = "Zeichnet einen dunklen Hintergrund hinter das Fenster mit den Gruppenschritten.",
	["Size of the party steps window."] = "Größe des Fensters mit den Gruppenschritten.",
	["Size of the marker on the creatures of the step."] = "Größe der Markierung auf den Kreaturen des Schritts.",
	["The settings below only apply while ForeverRoute's own name plates are on. The step icons above work either way."] =
		"Die Einstellungen darunter gelten nur, solange die eigenen Namensplaketten von ForeverRoute an sind. Die Schrittsymbole oben funktionieren in beiden Fällen.",
	["Size of ForeverRoute's own plates."] = "Größe der eigenen Plaketten von ForeverRoute.",
	["Size of the names of friendly NPCs."] = "Größe der Namen freundlicher NPCs.",
	["Height of the name above the middle of the plate."] = "Höhe des Namens über der Mitte der Plakette.",
	["How heavy the strokes of the names are."] = "Wie kräftig die Striche der Namen sind.",
	-- Bank automation
	["Deposit and withdraw at the bank"] = "Am Bank ein- und auslagern",
	["A step with \"Deposit\" or \"Withdraw\" items moves them between your bags and the bank as soon as you open the bank window (whole stacks, only the items the step lists). Hold Shift to do it by hand."] =
		"Ein Schritt mit „Einlagern“ oder „Abholen“ von Gegenständen verschiebt sie zwischen deinen Taschen und der Bank, sobald du das Bankfenster öffnest (ganze Stapel, nur die Gegenstände, die der Schritt nennt). Umschalt gedrückt halten, um es selbst zu machen.",
	["Deposited %s"] = "Eingelagert: %s",
	["Withdrew %s"] = "Abgeholt: %s",
	["The bank has no room left."] = "In der Bank ist kein Platz mehr.",
	["Your bags have no room left."] = "In deinen Taschen ist kein Platz mehr.",
	["Could not move %s: %s"] = "%s konnte nicht verschoben werden: %s",
	["the game refused it"] = "das Spiel hat es abgelehnt",
	-- Inventory Manager
	["Inventory"] = "Inventar",
	["Inventory Manager"] = "Inventarverwaltung",
	["Enable Inventory Manager"] = "Inventarverwaltung aktivieren",
	["The switch for everything on this page: it finds the junk in your bags (grey items and the ones you mark yourself). Off: nothing below does anything."] =
		"Der Schalter für alles auf dieser Seite: Er findet den Plunder in deinen Taschen (graue Gegenstände und die, die du selbst markierst). Aus: Nichts darunter tut etwas.",
	["Show junk item indicator"] = "Plunder-Symbol anzeigen",
	["Puts a gold coin on the junk items in your bags (the game's bags and Baganator). In Baganator, choose ForeverRoute as the junk plugin (Settings > Icon); your choice there is never changed."] =
		"Setzt eine Goldmünze auf die Plunder-Gegenstände in deinen Taschen (Taschen des Spiels und Baganator). In Baganator wählst du ForeverRoute als Plunder-Plugin (Einstellungen > Symbol); deine Wahl dort wird nie geändert.",
	["Toggle junk with modified right click"] = "Plunder mit Tasten + Rechtsklick umschalten",
	["Right click on an item in your bags while holding the key below marks it as junk, or as useful if it was junk. /fr junk lists what you marked."] =
		"Ein Rechtsklick auf einen Gegenstand in deinen Taschen bei gehaltener Taste unten markiert ihn als Plunder, oder als nützlich, wenn er Plunder war. /fr junk listet auf, was du markiert hast.",
	["Right Click Modifier"] = "Taste für den Rechtsklick",
	["The key to hold for the right click above."] = "Die Taste, die beim Rechtsklick oben gehalten wird.",
	["Auto Sell Junk"] = "Plunder automatisch verkaufen",
	["Sells the junk as soon as you open a vendor window."] = "Verkauft den Plunder, sobald du ein Händlerfenster öffnest.",
	["Discard junk items if bag is full"] = "Plunder löschen, wenn die Taschen voll sind",
	["When every bag is full, deletes the cheapest piece of junk to make room. Deleted items cannot be recovered."] =
		"Sind alle Taschen voll, wird das billigste Plunderstück gelöscht, um Platz zu schaffen. Gelöschte Gegenstände sind nicht wiederherstellbar.",
	["Soul Shard Maximum"] = "Seelensplitter-Maximum",
	["Warlocks: soul shards beyond this number count as junk (not in a soul bag)."] =
		"Hexenmeister: Seelensplitter über dieser Zahl gelten als Plunder (nicht in einem Seelenbeutel).",
	["Reset Junk List"] = "Plunderliste zurücksetzen",
	["Forgets everything you marked as junk or as useful."] = "Vergisst alles, was du als Plunder oder als nützlich markiert hast.",
	["Forget everything you marked as junk or as useful?"] = "Alles vergessen, was du als Plunder oder als nützlich markiert hast?",
	["Set %s as junk"] = "%s als Plunder markiert",
	["Set %s as useful"] = "%s als nützlich markiert",
	["Sold junk items for %s"] = "Plunder verkauft für %s",
	["Inventory is full, deleting %s x%d"] = "Inventar voll, %s x%d wird gelöscht",
	["Junk in your bags: %d items, worth %s"] = "Plunder in deinen Taschen: %d Gegenstände, Wert %s",
	["The junk list was reset."] = "Die Plunderliste wurde zurückgesetzt.",
	["Marked as junk"] = "Als Plunder markiert",
	["Marked as useful"] = "Als nützlich markiert",
	["The Inventory Manager is off (Settings > Inventory)."] = "Die Inventarverwaltung ist aus (Einstellungen > Inventar).",
	["your version and the newest one other ForeverRoute users run"] = "deine Version und die neueste, die andere ForeverRoute-Nutzer haben",
	["how to get a newer version onto this PC"] = "wie du eine neuere Version auf diesen PC bekommst",
	["ForeverRoute %s is available (you have %s%s). Close WoW and update it in the CurseForge app, or type %s."] = "ForeverRoute %s ist verfügbar (du hast %s%s). Schließe WoW und aktualisiere es in der CurseForge-App, oder tippe %s.",
	["seen from %s"] = "gesehen bei %s",
	["Your version: %s."] = "Deine Version: %s.",
	["A newer version exists: %s (seen from %s). Type %s."] = "Es gibt eine neuere Version: %s (gesehen bei %s). Tippe %s.",
	["No newer version has been seen."] = "Es wurde keine neuere Version gesehen.",
	["A newer version exists: %s (you have %s)."] = "Es gibt eine neuere Version: %s (du hast %s).",
	["You have version %s. No newer one has been seen yet."] = "Du hast Version %s. Eine neuere wurde noch nicht gesehen.",
	["An addon can not update itself, the files have to be copied while the game is closed:"] = "Ein Addon kann sich nicht selbst aktualisieren, die Dateien müssen bei geschlossenem Spiel kopiert werden:",
	["1. Close World of Warcraft completely."] = "1. Schließe World of Warcraft vollständig.",
	["2. Open the CurseForge app and update ForeverRoute there."] = "2. Öffne die CurseForge-App und aktualisiere ForeverRoute dort.",
	["3. Start the game again."] = "3. Starte das Spiel neu.",
	["Update ForeverRoute"] = "ForeverRoute aktualisieren",
	["Copy this text (Ctrl+C) if you need it later."] = "Kopiere diesen Text (Strg+C), falls du ihn später brauchst.",
	-- Route suggestions (Adapt.lua)
	["Skip trip"] = "Reise überspringen",
	["Never"] = "Nie",
	["Nothing is left to do in %s: the %d steps up to the next trip are done, skipped or cannot be taken. Skip the trip and those steps?"] =
		"In %s ist nichts mehr zu tun: Die %d Schritte bis zur nächsten Reise sind erledigt, übersprungen oder nicht möglich. Die Reise und diese Schritte überspringen?",
	["Nothing is left to do after this trip: the %d steps up to the next trip are done, skipped or cannot be taken. Skip the trip and those steps?"] =
		"Nach dieser Reise ist nichts mehr zu tun: Die %d Schritte bis zur nächsten Reise sind erledigt, übersprungen oder nicht möglich. Die Reise und diese Schritte überspringen?",
	["Skipped the trip and %d step(s) after it: nothing left to do there. Step history lists them."] =
		"Reise und %d Schritt(e) danach übersprungen: Dort ist nichts mehr zu tun. Der Schrittverlauf listet sie auf.",
	["Forgot the suggestions you turned off."] = "Die abgelehnten Vorschläge wurden vergessen.",
	["Do it now"] = "Jetzt erledigen",
	["Add quest"] = "Quest hinzufügen",
	["On your way: %s (level %d, about %d%% of a level) from %s, %d yd from your route. Add it? The guide goes on afterwards."] =
		"Auf deinem Weg: %s (Stufe %d, etwa %d%% einer Stufe) von %s, %d yd von deiner Route entfernt. Hinzufügen? Danach geht der Guide weiter.",
	["(You are behind this guide's level.)"] = "(Du bist unter der Stufe dieses Guides.)",
	["Offer quests along the way"] = "Quests auf dem Weg anbieten",
	["A quest the guides do not mention, that you can accept, whose giver stands where you are (or where the next steps lead) and whose objectives and turn-in are close by, is offered on a card. \"Add quest\" runs a short detour that accepts it, does it and then goes back to the guide. Needs the Questie addon. /fr adapt shows what was found."] =
		"Eine Quest, die die Guides nicht erwähnen, die du annehmen kannst, deren Questgeber dort steht, wo du bist (oder wohin die nächsten Schritte führen), und deren Ziele und Abgabe in der Nähe liegen, wird auf einer Karte angeboten. \"Quest hinzufügen\" startet einen kurzen Umweg, der sie annimmt, erledigt und dann zum Guide zurückkehrt. Braucht das Addon Questie. /fr adapt zeigt, was gefunden wurde.",
	["Skip them"] = "Überspringen",
	["Other guide"] = "Anderer Guide",
	["Keep them"] = "Behalten",
	["You are level %d, ahead of this guide (levels %d-%d). %d quest(s) ahead give little or no XP at your level: %s. Skip them?"] =
		"Du bist Stufe %d und damit vor diesem Guide (Stufen %d-%d). %d Quest(s) davor geben auf deiner Stufe wenig oder keine Erfahrung: %s. Überspringen?",
	["Skipped %d quest(s) that give little XP at your level. /fr missed lists them."] =
		"%d Quest(s) übersprungen, die auf deiner Stufe wenig Erfahrung geben. /fr missed listet sie auf.",
	["Offer to drop low-XP quests when ahead"] = "Quests mit wenig Erfahrung anbieten zu überspringen, wenn du voraus bist",
	["When you are two or more levels above the guide, a card offers to skip the quests still ahead that are grey for you or give far less XP than the others. Quests that a quest you keep needs stay. /fr missed lists them and can bring them back. Needs the Questie addon."] =
		"Bist du zwei oder mehr Stufen über dem Guide, bietet eine Karte an, die noch kommenden Quests zu überspringen, die für dich grau sind oder viel weniger Erfahrung geben als die anderen. Quests, die eine behaltene Quest braucht, bleiben. /fr missed listet sie auf und kann sie zurückholen. Braucht das Addon Questie.",
	["Step %d (%s) is only %d yd away, while this step is %d yd away. Do it now?"] =
		"Schritt %d (%s) ist nur %d yd entfernt, dieser Schritt dagegen %d yd. Jetzt erledigen?",
	["Offer a nearby later step first"] = "Nahen späteren Schritt zuerst anbieten",
	["When the current step is far away and one of the next steps (quests you can accept, turn in or work on) is right where you stand, a card offers to do that one first. The guide goes back to the step you left once it is done. /fr adapt shows what the guide sees."] =
		"Ist der aktuelle Schritt weit weg und einer der nächsten Schritte (Quests, die du annehmen, abgeben oder bearbeiten kannst) liegt genau dort, wo du stehst, bietet eine Karte an, ihn zuerst zu erledigen. Danach kehrt der Guide zum verlassenen Schritt zurück. /fr adapt zeigt, was der Guide sieht.",
	["Offer to skip trips with nothing left to do"] = "Reisen ohne Aufgaben zum Überspringen anbieten",
	["When a flight, hearthstone or zone step leads to steps whose quests are all done, skipped or cannot be accepted (up to the next trip), a card offers to skip the trip. Nothing is skipped without your click. /fr adapt shows what the guide sees."] =
		"Führt ein Flug-, Ruhestein- oder Gebietsschritt zu Schritten, deren Quests alle erledigt, übersprungen oder nicht annehmbar sind (bis zur nächsten Reise), bietet eine Karte an, die Reise zu überspringen. Ohne deinen Klick wird nichts übersprungen. /fr adapt zeigt, was der Guide sieht.",
	["what the route suggestions (skip a trip ...) see right now, or forget the suggestions you turned off"] =
		"was die Routenvorschläge (Reise überspringen ...) gerade sehen, oder die abgelehnten Vorschläge vergessen",
	-- Talent advisor (Talents.lua, TalentsUI.lua)
	["Choose a talent build"] = "Talent-Build wählen",
	["%d talent point: %s (%s) %d/%d"] = "%d Talentpunkt: %s (%s) %d/%d",
	["%d talent points: %s (%s) %d/%d"] = "%d Talentpunkte: %s (%s) %d/%d",
	["Click: open the talent window"] = "Klick: Talentfenster öffnen",
	["ForeverRoute: talent build"] = "ForeverRoute: Talent-Build",
	["No build chosen. Click to choose one."] = "Kein Build gewählt. Klicken, um einen zu wählen.",
	["Talent build"] = "Talent-Build",
	["Primary"] = "Primär",
	["Secondary"] = "Sekundär",
	["Level up"] = "Leveln",
	["verified"] = "geprüft",
	["unverified"] = "ungeprüft",
	["Unverified build"] = "Ungeprüfter Build",
	["%s variant"] = "%s-Variante",
	["The build doesn't match the talent tree."] = "Der Build passt nicht zum Talentbaum.",
	["rank %d at %d"] = "Rang %d auf %d",
	["ForeverRoute: %s"] = "ForeverRoute: %s",
	["ForeverRoute: not in this build. Expected: %s"] = "ForeverRoute: nicht in diesem Build. Erwartet: %s",
	["Talents"] = "Talente",
	["Talent advisor"] = "Talentberater",
	["Shows where the next talent point goes: a line in the guide window while you have a point to spend, and the levels of the next picks on the talent window. Choose the build with the ForeverRoute button beside the talent window. Nothing is learned for you."] =
		"Zeigt, wohin der nächste Talentpunkt geht: eine Zeile im Guide-Fenster, solange du einen Punkt zu verteilen hast, und die Stufen der nächsten Wahlen im Talentfenster. Den Build wählst du mit dem ForeverRoute-Knopf neben dem Talentfenster. Es wird nichts für dich gelernt.",
	["Future picks shown on the talent window"] = "Kommende Wahlen im Talentfenster",
	["How many picks after the next one show their level on the talent window. 0 shows only the next pick."] =
		"Wie viele Wahlen nach der nächsten ihre Stufe im Talentfenster zeigen. 0 zeigt nur die nächste Wahl.",
	["your talent build, the next picks with their levels, unspent points and picks outside the build (for bug reports)"] =
		"dein Talent-Build, die nächsten Wahlen mit Stufen, unverteilte Punkte und Wahlen außerhalb des Builds (für Fehlerberichte)",
	["open the talent window with the build choice"] = "das Talentfenster mit der Build-Auswahl öffnen",
	["save this class's talent tree to the saved variables (for tools/Audit-Talents.js)"] =
		"den Talentbaum dieser Klasse in den gespeicherten Variablen sichern (für tools/Audit-Talents.js)",
}

local TABLES = { deDE = DE }
local clientLocale = GetLocale and GetLocale() or "enUS"

-- The languages the guides come in (RestedXP's translations) and the name each one calls itself.
-- The interface texts exist in English and German only; the other languages show English menus.
FR.LANGUAGES = {
	{ "enUS", "English" }, { "deDE", "Deutsch" }, { "esES", "Español" }, { "frFR", "Français" },
	{ "ptBR", "Português" }, { "zhCN", "简体中文" },
}
local LANGUAGE_OF_CLIENT = { deDE = "deDE", esES = "esES", esMX = "esES", frFR = "frFR", ptBR = "ptBR", zhCN = "zhCN" }
local KNOWN = {}
for _, l in ipairs(FR.LANGUAGES) do KNOWN[l[1]] = true end

-- The guide language that matches the game client (English for every other client).
function FR.ClientLanguage()
	return LANGUAGE_OF_CLIENT[clientLocale] or "enUS"
end

-- The languages offered in the settings: Chinese only on a Chinese client (any other client has
-- no font with those characters).
function FR.OfferedLanguages()
	local list = {}
	for _, l in ipairs(FR.LANGUAGES) do
		if l[1] ~= "zhCN" or FR.ClientLanguage() == "zhCN" then list[#list + 1] = l end
	end
	return list
end

-- "enUS", "deDE", "esES", "frFR", "ptBR" or "zhCN", from the setting ("auto" follows the game client).
function FR:Language()
	local pick = ForeverRouteDB and ForeverRouteDB.language or "auto"
	if pick == "auto" or not KNOWN[pick] then return FR.ClientLanguage() end
	return pick
end

FR.L = setmetatable({}, { __index = function(_, key)
	local t = TABLES[FR:Language()]
	return (t and t[key]) or key
end })

local registry = {}

-- Sets a widget's text now and whenever the language changes.
-- fmt (optional) receives the translated text and returns the final text.
function FR:Loc(widget, key, fmt)
	registry[#registry + 1] = { widget, key, fmt }
	local text = FR.L[key]
	widget:SetText(fmt and fmt(text) or text)
	return widget
end

function FR:ApplyLocale()
	for _, r in ipairs(registry) do
		local text = FR.L[r[2]]
		r[1]:SetText(r[3] and r[3](text) or text)
	end
end

-- Guide groups ---------------------------------------------------------------------------
-- Display names for the guide groups (the guide files keep their own names).

local GROUPS = {
	["RestedXP Forever Guide (H)"] = "Leveling Route", ["RestedXP Forever Guide (A)"] = "Leveling Route",
	["RestedXP Forever Route (H)"] = "Leveling Route", ["RestedXP Forever Route (A)"] = "Leveling Route",
	["RestedXP Forever Dungeon Guide (H)"] = "Leveling Route with Dungeons",
	["RestedXP Forever Dungeon Guide (A)"] = "Leveling Route with Dungeons",
	["RestedXP Forever Dungeonführer (H)"] = "Leveling Route with Dungeons",
	["RestedXP Forever Dungeonführer (A)"] = "Leveling Route with Dungeons",
	["RestedXP Forever Dungeon Quests (H)"] = "Dungeon Quests", ["RXP Forever Dungeon Quests (A)"] = "Dungeon Quests",
	["RestedXP Survival Guide (H)"] = "Hardcore Route", ["RestedXP Survival Guide (A)"] = "Hardcore Route",
	["RestedXP Überlebens-Guide (H)"] = "Hardcore Route", ["RestedXP Überlebens-Guide (A)"] = "Hardcore Route",
	["RestedXP Horde Mage AoE"] = "Mage AoE Route", ["RestedXP Horde Magier AoE"] = "Mage AoE Route",
	["RestedXP Alliance Mage"] = "Mage Route", ["RestedXP Allianz Magier"] = "Mage Route",
	["RestedXP ADV AoE Alliance Mage"] = "Mage AoE Route (Advanced)",
	["RestedXP ADV AoE Allianz Magier"] = "Mage AoE Route (Advanced)",
	["RestedXP Riverglades (A)"] = "Riverglades (Standalone)", ["RestedXP Riverglades (H)"] = "Riverglades (Standalone)",
	["RestedXP Endgame Guides"] = "Attunements & Keys",
	["RestedXP Guías de Contenido de Nivel Máximo"] = "Attunements & Keys",
	["RestedXP Guides Endgame"] = "Attunements & Keys",
	["Guias de Fim de Jogo"] = "Attunements & Keys",
	["RestedXP 终局指南"] = "Attunements & Keys",
	["Imported guides"] = "Imported guides",
}

function FR.GroupName(group, lang)
	local key = GROUPS[group]
	local name = key and FR.L[key] or (tostring(group):gsub("^%+", ""):gsub("^RestedXP%s+", ""):gsub("^RXP%s+", ""))
	if lang and lang ~= FR:Language() and FR:Language() ~= "enUS" then
		name = string.format(FR.L["%s (English)"], name)
	end
	return name
end

-- "Speedrun Guide 1-22", "Schnellste Route 1-22", "15-30" -> "Level 1-22"
function FR.SubgroupName(sub)
	if not sub then return nil end
	local range = tostring(sub):match("(%d+%-%d+)")
	if range then return string.format(FR.L["Level %s"], range) end
	return (tostring(sub):gsub("^RestedXP%s+", ""):gsub("^RXP%s+", ""))
end
