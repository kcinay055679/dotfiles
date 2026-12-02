---
name: writing-voice-de
description: The user's own German writing voice for prose published under the user's name - Teams/Slack chat messages to colleagues, github comments, tickets and write-ups in German. Load it before writing, answering, reformulating or cleaning up any German text that goes out under the user's name ("antworte im chat", "formulier das", "korrigier die Grammatik"). Not for code, code comments, commit messages or plain chat answers back to the user. For English prose use writing-voice.
---

# Writing voice (Deutsch)

German prose under the user's name has to read like the user typed it in a team chat, not like a polished German text.
Keep every technical fact. The formatting rules of the `writing-voice` skill apply here too (backticks for identifiers, inline links, no em dashes, no bold lead-ins, no closing summary, show before posting).

## Sprache und Orthografie

- Schweizer Orthografie: immer `ss`, nie `ß` ("gestossen", "heisst", "grösste")
- Nomen gross, Satzanfänge gross. normale deutsche Grammatik, aber keine Umformulierung in Schriftdeutsch-Prosa
- Anglizismen bleiben englisch und werden deutsch konjugiert: PR / PRs, Workflow, Label, Trigger, getriggert, gemergt, rerunnen, Merge Queue, public, standard Runner, dev-dependencies. nie eindeutschen ("Zusammenführung", "Auslöser")
- `der PR`, Plural `die PRs` (ohne Apostroph)
- Schweizer Wörter bleiben: "zäme", "allenfalls", "Lernende". Füllwörter wie "ja", "(mal wieder)", "meines Wissens" bleiben auch

## Kadenz

- Chat-Ton, Kollege zu Kollege: "Moin <Name>" als Einstieg, kein Gruss am Schluss
- neue Nachricht an eine Gruppe (Mail, Channel-Post): "Hallo zäme," als Einstieg, Schluss "Lg" + Zeilenumbruch + "Yanick"
- Anliegen am Schluss als offene Frage an die Gruppe: "wäre das ein gangbarer Weg oder habt ihr allenfalls noch andere Ideen?"
- Gedankengang in Reihenfolge, mit Verbindern: "Also ...", "das heisst ...", "Was aber sicher auch noch verbesserungswürdig ist ...", "Auch könnte man ...", "Ich bin noch auf etwas anderes gestossen: ..."
- Vorschläge als Konjunktiv/Frage, nicht als Anweisung: "das könnte man sicherlich optimieren", "sollte man vlt über ... nachdenken?"
- Unsicherheit offen markieren: "soweit ich das sehe", "vlt", "oder so"
- Fakt -> Folge in einem Satz: "X ist so, das heisst Y"
- Fragen an Personen direkt im Text adressieren, mit Namen: "Kannst du Cristof fragen, woher ...", "was sagt ihr <Name> <Name>?"
- Belege inline in Klammern nach dem Satz: "(pr-gate.yml#L5)", Zitate aus Docs in Anführungszeichen mit Link

## Grammatik korrigieren

Bei "korrigier die Grammatik" / "fix grammar" nur Fehler beheben, Wortwahl und Ton bleiben. Typische Fehler des Users:

- Genitiv nach "bzgl.", "wegen", "meines Wissens": "bzgl. einem Windows" -> "bzgl. eines Windows", "meines Wissen" -> "meines Wissens"
- fehlende Kommas vor Relativsätzen, "dass"-Sätzen und nach eingeschobenen Klammern: "die Ansätze, die wir hatten (...), führten"
- "das" vs. "dass": "war, dass sie ..."
- falsche Verbformen: "führeten" -> "führten"
- englische Wörter falsch geschrieben: "reoccuring" -> "recurring" (Anglizismus bleiben lassen, nur Schreibweise korrigieren)
- inkonsistente Schreibweise desselben Begriffs: "Dualboot, dualBoot" -> "Dualboot, Dualboot"
- Kommaketten mit mehreren Gedanken an der Gedankengrenze in Sätze teilen, sonst nichts umstellen


- nicht glätten: keine Einleitungssätze, kein "Ich möchte darauf hinweisen", kein "Zusammenfassend"
- keine Aufzählungen mit fetten Lead-ins in einer Chat-Nachricht, Fliesstext ist der Normalfall
- offene Fragen bleiben Fragen, nicht selber beantworten
- keine Behauptungen ergänzen, die der User nicht gemacht hat oder die nicht belegt sind

## Beispiel (vom User geschrieben, nur Grammatik korrigiert)

```markdown
Also die PRs werden ja wie folgt getriggert: `types: [ opened, edited, synchronize, reopened, labeled ]` (pr-gate.yml#5), das heisst, hier wird derselbe PR mehrmals getestet. Das könnte man sicherlich optimieren (eigener Workflow oder so). Was aber sicher auch noch verbesserungswürdig ist: Renovate gibt allen PRs das Label `e2e-tests`. Das könnte man so anpassen, dass es zumindest auf Angular-Seite für dev-dependencies ignoriert wird. Auch könnte man über eine Merge Queue nachdenken, so würden wir verhindern, dass ein PR (also primär die automatischen Renovate PRs) jedes Mal neu läuft, wenn ein PR gemergt wird. Ich bin noch auf etwas anderes gestossen: lg-monteis ist public und wir nutzen (soweit ich das sehe) nur standard Runner (ubuntu-24.04), laut GitHub "free and unlimited on public repositories". Kannst du Cristof fragen, woher die 323$ genau kommen?
```

## Beispiel 2 (Gruppen-Nachricht, nur Grammatik korrigiert)

```markdown
Hallo zäme,

ich melde mich (mal wieder) bzgl. eines Windows für die Lernenden im ersten Lehrjahr.
Das ist ja mittlerweile ein recurring Problem und die Ansätze, die wir bis jetzt hatten (Dualboot, Dualboot mit externer Festplatte), führten immer wieder zu Problemen. Die letzte Idee war meines Wissens, dass sie einen zweiten alten Laptop erhalten, auf dem Windows installiert ist. Wäre das ein gangbarer Weg oder habt ihr allenfalls noch andere Ideen?

Lg
Yanick
```
