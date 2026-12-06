# Ergänzung für die Homepage-Hilfe: GPS-Fahrt automatisch per Kurzbefehle starten/stoppen

Zum Einfügen in Hilfe_vX.md als eigener Abschnitt (z. B. direkt nach „GPS-Aufzeichnung &
Live Activity"), sowie als Ergänzung der FAQ. Stand: 2026-12-04.

---

## GPS-Fahrt automatisch starten/stoppen ohne CarPlay

Für Fahrzeuge ohne CarPlay lässt sich die automatische GPS-Aufzeichnung über die
**Kurzbefehle-App** von Apple nachbauen – ganz ohne zusätzliche Hardware. Fahrtkosten stellt
dafür zwei Aktionen bereit: **„GPS-Fahrt starten"** und **„GPS-Fahrt stoppen"**.

### Einmalige Einrichtung

1. Öffne die **Kurzbefehle-App** auf dem iPhone.
2. Wechsle zum Tab **Automation** und tippe auf **+** → **Neue persönliche Automation**.
3. Wähle als Auslöser **Bluetooth**, dann das Bluetooth-Gerät deines Autos (die
   Freisprecheinrichtung), Option **Verbunden**.
4. Als Aktion **Fahrtkosten** suchen und **GPS-Fahrt starten** auswählen.
5. Wichtig: **„Vor Ausführen fragen"** ausschalten, sonst erscheint jedes Mal eine
   Bestätigung und die Automation läuft nicht automatisch im Hintergrund.
6. Eine zweite Automation genauso anlegen, diesmal mit Auslöser **Getrennt** und der Aktion
   **GPS-Fahrt stoppen**.

Danach startet und stoppt die GPS-Aufzeichnung automatisch, sobald sich das iPhone mit der
Bluetooth-Freisprecheinrichtung des Autos verbindet bzw. die Verbindung trennt – genau wie
bei CarPlay, nur über Bluetooth statt über CarPlay ausgelöst.

<div class="note">Die GPS-Aufzeichnung benötigt den Standortzugriff „Immer erlauben"
(Einstellungen → Datenschutz → Ortungsdienste → Fahrtkosten), damit sie auch im Hintergrund
funktioniert – das ist dieselbe Berechtigung, die auch für CarPlay nötig ist.</div>

Im **Fahrtenbuchmodus** öffnet sich beim nächsten Öffnen der App automatisch das
Bearbeiten-Sheet der per Kurzbefehl aufgezeichneten Fahrt, damit du Start-/Zielort und
weitere Angaben noch kontrollieren und korrigieren kannst. Ohne Fahrtenbuchmodus wird die
Fahrt direkt und ohne Rückfrage gespeichert.

<div class="note">Der Kurzbefehl-Stopp speichert die Fahrt zuerst immer sofort mit den Kilometern,
noch bevor die Adresse feststeht – das Speichern selbst wird dadurch nie durch eine
Netzwerk-Wartezeit gefährdet. Start- und Zielort werden anschließend im Hintergrund ergänzt,
sofern das schnell genug klappt; bei schlechtem Empfang bleiben sie als „Startort"/„Zielort"
stehen und lassen sich jederzeit im Bearbeiten-Sheet nachtragen.</div>

<div class="note">Zwischen dem Auslösen von „GPS-Fahrt starten" und dem ersten frischen
GPS-Fix können einige Sekunden vergehen, in denen das Auto bereits fährt. Ist eine von iOS
zwischengespeicherte letzte Position vorhanden, nicht älter als 2 Minuten und ausreichend
genau, wird sie als Startpunkt übernommen – der erste echte Live-Fix zählt die Strecke dann
ab dort weiter, statt eine Lücke zu lassen. Ist der zwischengespeicherte Wert zu alt oder zu
ungenau, wird er verworfen.</div>

### GPS-light: zuverlässiger bei reiner Bluetooth-Automation

Ohne CarPlay läuft die GPS-Aufzeichnung komplett im Hintergrund, ohne dass das Telefon dabei
in der Hand liegt oder der Bildschirm an ist – das ist für iOS die unzuverlässigste
Umgebung für eine lange, durchgehende Standortaufzeichnung. Unter **Einstellungen → GPS /
CarPlay** lässt sich dafür **„GPS-light für automatische Fahrten"** aktivieren: Statt die
Fahrt durchgehend aufzuzeichnen, erfasst die App dann nur einen Standort beim Start und
einen beim Ziel und bildet daraus die Luftlinie als Kilometerangabe. Das ist deutlich
robuster (kein Risiko, dass eine lange Fahrt durch einen zwischenzeitlich beendeten
Hintergrundprozess verloren geht) und schont den Akku, dafür fehlt die aufgezeichnete Route
im Export. Gilt nur für automatisch gestartete Fahrten (Bluetooth-Automation/CarPlay);
manuelles Starten über die Fahrten-Liste zeichnet weiterhin die volle Route auf.

### Auch andere Auslöser als Bluetooth möglich

„GPS-Fahrt starten" und „GPS-Fahrt stoppen" sind ganz normale Kurzbefehle-Aktionen – sie lassen
sich mit **jedem** Auslöser kombinieren, den die Kurzbefehle-App als persönliche Automation
anbietet, nicht nur mit Bluetooth. Zum Beispiel:

- **WLAN:** Start, sobald sich das iPhone mit dem WLAN der Firma/Garage verbindet; Stopp beim
  Trennen.
- **Ankunft/Verlassen eines Orts:** Start beim Verlassen eines hinterlegten Orts (z. B. zu
  Hause), Stopp bei Ankunft am Ziel.
- **NFC-Tag:** Ein NFC-Tag oder AirTag im Auto löst beim Antippen mit dem iPhone „GPS-Fahrt
  starten" aus.

Die Einrichtung läuft dabei immer gleich ab wie oben beschrieben – nur der Auslöser in Schritt
3 ändert sich.

### Automatischen CarPlay-GPS-Start per Kurzbefehl umschalten

Die Einstellung „GPS bei CarPlay-Verbindung automatisch starten" (Einstellungen → GPS/CarPlay)
lässt sich auch per Kurzbefehl umschalten – mit der Aktion **„Automatischen GPS-Start
umschalten"**. Praktisch z. B. für eine eigene Automation, die das automatische Starten nur
während der Arbeitswoche aktiviert.

---

## Ergänzung für die FAQ

### Mein Auto hat kein CarPlay – geht die automatische GPS-Aufzeichnung trotzdem?

**Antwort:** Ja, über die Kurzbefehle-App. Richte dort eine Automation ein, die beim
Verbinden mit der Bluetooth-Freisprecheinrichtung deines Autos die Aktion „GPS-Fahrt
starten" ausführt, und eine zweite, die beim Trennen „GPS-Fahrt stoppen" ausführt. Wichtig:
„Vor Ausführen fragen" in der Automation ausschalten, sonst läuft sie nicht automatisch.
