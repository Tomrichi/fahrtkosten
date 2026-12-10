# Homepage „Anleitungen"-Seite: alle Schritt-für-Schritt-Guides

Stand: 2026-12-10, Build 136. Sammlung aller Anleitungen/Guides aus den einzelnen
Hilfe-Ergänzungsdateien, zusammengefasst als eigenständige „Karten" im Stil von
`/Users/tom/Downloads/Main.pdf` (Kicker-Label, Titel, Lead-Satz, nummerierte Schritt-Karten,
farbige Hinweis-Boxen, grüne Ergebnis-Box, blaue Wichtig-Box). Bildvorschläge sind als
`[BILD: ...]`-Platzhalter markiert, Icon-Vorschläge als `[ICON: ...]`.

Quelldateien: `Hilfe_Ergaenzung_Kurzbefehle_GPS.md`, `Hilfe_Ergaenzung_iBeacon.md`,
`Hilfe_Ergaenzung_Fahrtenbuchmodus.md`, `Hilfe_Ergaenzung_Pause_manuell.md`.

---

## Guide 1: GPS-Fahrt automatisch per Kurzbefehl starten & stoppen

**Kicker:** Fahrtkosten · Kurzbefehle
**Titel:** GPS-Fahrt automatisch starten & stoppen
**Lead:** Für Autos ohne CarPlay: Mit zwei Automationen in der Apple-Kurzbefehle-App startet
und stoppt die GPS-Aufzeichnung automatisch, sobald sich dein iPhone mit der
Bluetooth-Freisprecheinrichtung des Autos verbindet bzw. trennt.

[ICON: Bluetooth-Symbol neben dem Kicker-Label]

### Karte „Automation 1" [ICON: ▷ Play-Dreieck, blau]
**Beim Verbinden starten**
1. **Kurzbefehle-App** öffnen → Tab **Automation** → **+** → **Neue persönliche Automation**
2. Auslöser **Bluetooth** wählen → Freisprecheinrichtung deines Autos → **Verbunden**
3. Als Aktion **Fahrtkosten** suchen → **GPS-Fahrt starten**
4. [HINWEIS-BOX, orange/gelb] **„Vor Ausführen fragen" ausschalten** – sonst läuft die
   Automation nicht automatisch im Hintergrund.
5. Automation speichern. Fertig.

### Karte „Automation 2" [ICON: ⬜ Stopp-Quadrat, rot]
**Beim Trennen stoppen**
1. Wieder **Neue persönliche Automation** anlegen
2. Auslöser **Bluetooth** → gleiches Gerät → diesmal **Getrennt**
3. Als Aktion **Fahrtkosten** suchen → **GPS-Fahrt stoppen**
4. [HINWEIS-BOX, orange/gelb] Auch hier **„Vor Ausführen fragen"** ausschalten.
5. Automation speichern. Fertig.

[ERGEBNIS-BOX, grün, ICON: ✓] Verbindet sich dein iPhone mit dem Bluetooth deines Autos,
startet die GPS-Aufzeichnung automatisch. Trennt sich die Verbindung, wird sie automatisch
gestoppt und gespeichert, ganz ohne die App zu öffnen.

[WICHTIG-BOX, blau, ICON: 📍] Der Standortzugriff für Fahrtkosten muss auf **„Immer
erlauben"** stehen (Einstellungen → Datenschutz & Sicherheit → Ortungsdienste →
Fahrtkosten), sonst funktioniert die Aufzeichnung im Hintergrund nicht.

**Zusätzliche Hinweis-Box (optional, aus der Hilfe-Ergänzung):** Auch andere Auslöser als
Bluetooth möglich, z. B. WLAN-Verbindung, Ankunft/Verlassen eines Orts, NFC-Tag/AirTag im
Auto – die Einrichtung läuft dabei immer gleich ab, nur der Auslöser in Schritt 2 ändert sich.

[BILD: Screenshot der Kurzbefehle-App mit „Neue persönliche Automation"-Dialog]
[BILD: Screenshot des Aktionsauswahl-Bildschirms mit „Fahrtkosten" in der Suche]

---

## Guide 2: GPS-Fahrt automatisch per iBeacon starten & stoppen

**Kicker:** Fahrtkosten · iBeacon
**Titel:** GPS-Fahrt automatisch per iBeacon starten & stoppen
**Lead:** Für Autos ohne CarPlay und ohne Bluetooth-Freisprecheinrichtung: Ein kleiner
batteriebetriebener iBeacon-Sender im Auto startet und stoppt die GPS-Aufzeichnung
automatisch, sobald dein iPhone in Reichweite kommt bzw. sie wieder verlässt.

[ICON: Funk-/Radiowellen-Symbol neben dem Kicker-Label]

### Karte „Welchen iBeacon brauche ich?" [ICON: 🛒 Einkaufssymbol]
- Muss im **Apple-iBeacon-Format** senden (nicht nur Eddystone oder ein herstellereigenes
  Format)
- Hersteller-App zeigt **UUID** und meist auch **Major/Minor** an
- Batterielaufzeit mehrere Monate bis Jahre üblich

[HINWEIS-BOX, grau/neutral] Fahrtkosten verkauft selbst keine Hardware, das bleibt ein ganz
normaler Elektronik-Kauf bei einem Händler deiner Wahl.

**Getestete Empfehlung:** LinTech Bluetooth Smart Beacon (Batterie-Variante) → Partnerlink:
https://link.amazon/B0h9QTo26
*(Partnerlink, kein eigener Verkauf: kleine Provision bei Kauf über den Link, der Kauf selbst
läuft über den Händler.)*

[BILD: Produktfoto des LinTech Bluetooth Smart Beacon]

### Karte „Einmalige Einrichtung" [ICON: ⚙️ Zahnrad]
1. Beacon an einer festen, gut erreichbaren Stelle im Auto anbringen (z. B. unter dem Sitz
   oder im Handschuhfach)
2. Mit der Hersteller-App des Beacons die **UUID** (und falls vorhanden Major/Minor) ablesen.
   Sendet er nicht von sich aus im iBeacon-Format, in der Hersteller-App auf
   **„iBeacon-Modus"** umstellen
3. In Fahrtkosten unter **Einstellungen → iBeacon-Automatik** den Schalter
   **„iBeacon-Automatik aktivieren"** einschalten
4. [HINWEIS-BOX, orange/gelb] Die abgelesene **Beacon-UUID** eintragen, optional auch
   **Major** und **Minor**

[WICHTIG-BOX, blau, ICON: 📍] Die iBeacon-Automatik benötigt den Standortzugriff **„Immer
erlauben"** (Einstellungen → Datenschutz & Sicherheit → Ortungsdienste → Fahrtkosten), damit
das Auto auch bei beendeter App erkannt wird.

[ERGEBNIS-BOX, grün, ICON: ✓] Gestartet wird erst, wenn nach dem Erkennen des Beacons auch
tatsächlich Bewegung gemessen wird, bloßes Vorbeigehen oder Kofferraum beladen löst keine
Fahrt aus. Beim Verlassen der Reichweite wartet die App vor dem Stoppen erst ab, ob sich das
iPhone wirklich entfernt, ein kurzer Ampelstopp beendet die Fahrt also nicht vorzeitig.

### Karte „Nähe-Prüfung" (optional) [ICON: 🎯 Zielscheibe]
Wird der Beacon auch deutlich außerhalb des Autos erkannt (z. B. schon vom Gehweg aus), lässt
sich unter **Einstellungen → iBeacon-Automatik** zusätzlich die **Nähe-Prüfung** aktivieren.
Prüft vor der Bewegungsmessung kurz, ob das iPhone wirklich in unmittelbarer Nähe ist.

[BILD: Screenshot Einstellungen → iBeacon-Automatik mit ausgefüllten UUID/Major/Minor-Feldern]
[BILD: Screenshot der Hersteller-App mit sichtbarer UUID]

---

## Guide 3: Fahrtenbuchmodus aktivieren

**Kicker:** Fahrtkosten · Fahrtenbuch Plus
**Titel:** Fahrtenbuchmodus aktivieren
**Lead:** Für die Fahrtenbuchmethode bei Privatnutzung eines Betriebsfahrzeugs: Kilometerstand
statt nur Streckenlänge, unveränderliches Änderungsprotokoll, Storno statt Löschen.

[ICON: Geschlossenes Buch/Schloss-Symbol]

### Karte „Einrichtung" [ICON: ⚙️ Zahnrad]
1. **Einstellungen → Fahrtenbuchmodus** öffnen
2. Schalter **„Fahrtenbuchmodus aktivieren"** einschalten
3. Ohne aktives Abo öffnet sich der Kaufbildschirm **Fahrtenbuch Plus** (1,99 €/Monat oder
   19,99 €/Jahr) → Laufzeit wählen → Abo abschließen
4. Modus ist sofort aktiv, für jede neue Fahrt sind jetzt Start- und End-Kilometerstand Pflicht

[WICHTIG-BOX, blau, ICON: 📍] Wer Fahrtkosten Pro bereits vor dem 21. Dezember 2026 gekauft
hat, behält den Fahrtenbuchmodus kostenlos und braucht das Abo nicht zusätzlich.

[ERGEBNIS-BOX, grün, ICON: ✓] Jede Erstellung, Änderung oder Stornierung einer Fahrt wird ab
jetzt automatisch und unveränderlich protokolliert (Hash-Kette, Geräte-Signatur, zwei externe
Zeitstempel).

[BILD: Screenshot Einstellungen → Fahrtenbuchmodus-Schalter]
[BILD: Screenshot des Fahrtenbuch-Plus-Kaufbildschirms mit Monat/Jahr-Auswahl]

---

## Guide 4: Fahrt mit privater Unterbrechung erfassen

**Kicker:** Fahrtkosten · Fahrtenbuch Plus
**Titel:** Geschäftsfahrt mit privater Unterbrechung erfassen
**Lead:** Wird eine Geschäftsfahrt durch einen privaten Abstecher unterbrochen, verlangt die
Rechtslage drei getrennte Fahrtenbuch-Einträge, nicht eine Zeile mit geschätztem
Privatanteil. Ein geführter Dialog legt alle drei automatisch an.

[ICON: Verzweigungs-Pfeil-Symbol]

### Karte „Ablauf" [ICON: 🔢 Nummerierung]
1. In der Fahrten-Liste über das **Menü** den Punkt **„Fahrt mit privater Unterbrechung"**
   wählen
2. **Etappe 1 von 3 · Hinfahrt** (geschäftlich): Von, Nach, Zweck, Kunde (optional),
   Kilometerstand Start/Ende → **Weiter**
3. **Etappe 2 von 3 · Private Unterbrechung** (privat): Nach, Kilometerstand Ende → **Weiter**
4. **Etappe 3 von 3 · Weiterfahrt** (geschäftlich): Nach, Zweck, Kunde (optional),
   Kilometerstand Ende → **Speichern**

[ERGEBNIS-BOX, grün, ICON: ✓] Alle drei Fahrten erscheinen in der Liste, mit fortlaufendem
Kilometerstand (Ende einer Etappe = Start der nächsten), und werden im Export korrekt als
separate Fahrten mit jeweils eigenem Kilometerstand ausgewiesen.

[BILD: Screenshots der drei Dialog-Schritte (Etappe 1/2/3)]

---

## Guide 5: GPS-light aktivieren

**Kicker:** Fahrtkosten · GPS / CarPlay
**Titel:** GPS-light für automatische Fahrten
**Lead:** Für reine Bluetooth-Automation ohne CarPlay: statt durchgehender Streckenaufzeichnung
nur ein Standort bei Start und einer bei Ziel, zuverlässiger und akkuschonender.

[ICON: Batterie-/Akku-Symbol]

### Karte „Einrichtung" [ICON: ⚙️ Zahnrad]
1. **Einstellungen → GPS / CarPlay** öffnen
2. Schalter **„GPS-light für automatische Fahrten"** einschalten

[WICHTIG-BOX, blau, ICON: 📍] Gilt nur für automatisch gestartete Fahrten (Bluetooth-Automation
/ CarPlay / iBeacon). Manuelles Starten über die Fahrten-Liste zeichnet weiterhin die volle
Route auf.

[BILD: Screenshot Einstellungen → GPS/CarPlay mit GPS-light-Schalter]

---

## Guide 6: Automatischen CarPlay-GPS-Start einrichten

**Kicker:** Fahrtkosten · CarPlay
**Titel:** GPS automatisch bei CarPlay-Verbindung starten
**Lead:** Mit CarPlay lässt sich die GPS-Aufzeichnung ganz ohne Kurzbefehle oder iBeacon
automatisch starten und stoppen.

[ICON: Auto-/CarPlay-Symbol]

### Karte „Einrichtung" [ICON: ⚙️ Zahnrad]
1. **Einstellungen → GPS / CarPlay** öffnen
2. Schalter **„GPS bei CarPlay-Verbindung automatisch starten"** einschalten

[ERGEBNIS-BOX, grün, ICON: ✓] Verbindet sich das iPhone mit CarPlay, startet die
GPS-Aufzeichnung automatisch. Trennt sich die Verbindung, wird sie automatisch gestoppt und
gespeichert.

[WICHTIG-BOX, blau, ICON: 📍] Lässt sich auch per Kurzbefehl umschalten (Aktion
„Automatischen GPS-Start umschalten"), z. B. für eine Automation, die es nur werktags aktiviert.

[BILD: Screenshot Einstellungen → GPS/CarPlay mit CarPlay-Automatik-Schalter]
[BILD: Screenshot des CarPlay-Dashboards mit laufender Aufzeichnung]

---

## Vorschlag Seitenstruktur „Anleitungen"

Übersichtskachel pro Guide (Icon + Titel + 1-Satz-Teaser), Klick öffnet die jeweilige Karte
mit vollem Inhalt wie oben. Reihenfolge nach Einstiegshürde, vom Einfachsten zum
Voraussetzungsreichsten:

1. CarPlay-Automatik (kein Zusatzgerät, nur Schalter)
2. Kurzbefehle/Bluetooth (kein Zusatzgerät, etwas Einrichtung)
3. iBeacon (zusätzliche Hardware nötig)
4. GPS-light (Zusatzoption zu 1-3)
5. Fahrtenbuchmodus aktivieren (eigenes Abo)
6. Fahrt mit privater Unterbrechung (setzt Fahrtenbuchmodus voraus, aber auch ohne nutzbar)
