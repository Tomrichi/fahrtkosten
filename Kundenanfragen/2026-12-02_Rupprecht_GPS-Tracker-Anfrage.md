# Kundenanfrage: Daniela Rupprecht – GPS-/OBD-Tracker für Fahrtenbuch

**Datum:** 2026-12-02
**Thema:** Steuerberater empfiehlt elektronisches Fahrtenbuch mit GPS-Tracker über OBD-II-Schnittstelle, unabhängig vom Handy, möglichst ohne laufende Abo-Kosten.

## Anfrage von Frau Rupprecht (sinngemäß)

Ihr Steuerberater hat ihr aus Erfahrung mit Betriebsprüfungen empfohlen, ein elektronisches Fahrtenbuch mit einem direkt am Fahrzeug angeschlossenen GPS-Tracker zu nutzen (z. B. über OBD-II), um möglichst wenig Angriffsfläche gegenüber dem Finanzamt zu bieten. Sie möchte ungern auf eine andere App wechseln und fragt, ob sich die bestehende App mit einem handelsüblichen GPS-Tracker koppeln lässt, der unabhängig vom Handy aufzeichnet, inklusive Kilometerstand und Dokumentation von Aufzeichnungslücken, idealerweise ohne laufende Abo-Kosten.

## Rechercheergebnis (Stand 2026-12-02)

- Keine gesetzliche GPS-Pflicht des Finanzamts. Laut BFH-Beschluss VI B 37/23 muss ein elektronisches Fahrtenbuch dieselben Kriterien erfüllen wie ein handschriftliches: vollständig, zeitnah (Fahrtzweck innerhalb von ca. 7 Tagen nachgetragen, laut OFD Rheinland) und manipulationssicher (nachträgliche Änderungen müssen nachvollziehbar protokolliert sein). GPS ist nur eine mögliche Erfassungsmethode, keine Voraussetzung.
- Die App zeichnet Fahrten bereits automatisch per GPS auf (`LocationTracker.swift`, CoreLocation, Pro-Feature), inkl. automatischer Pause-/Stopp-Erkennung bei Stillstand. Kein manuelles Fahrtenbuch.
- Keine bestehende Bluetooth-/OBD-Anbindung im Code (geprüft: keine Treffer für Bluetooth, CoreBluetooth, OBD, CBCentralManager).
- Einfache Bluetooth-OBD2-Dongles haben keinen eigenen GPS-Empfänger, die Position käme weiterhin vom Handy.
- Geschlossene Fertiglösungen mit eigenem GPS-Chip + SIM-Karte (PAJ, Vimcar, YUKAtrack) kosten ca. 50–70 € Hardware, danach meist 8–10 €/Monat laufend. Kein Reseller-/API-Zugang für kleine Drittanbieter, nur Affiliate-Programme (z. B. Vimcar 20 % Provision, Kunde landet aber in deren eigener App, keine Integration möglich).
- Günstigere Alternative (noch nicht umgesetzt, nur Konzept): generische 4G-OBD-GPS-Tracker (Marke Jimi/Concox, GT06-Protokollfamilie) + eigene IoT-SIM (1NCE, ca. 12 € einmalig für 10 Jahre/500 MB, kein Abo) + Open-Source-Server Traccar (Apache-2.0, selbst gehostet) zur Protokoll-Auswertung. Realistische Kosten für den Kunden: ca. 70–100 € einmalig (Gerät + SIM), danach fast keine laufenden Kosten. Für mich: kleiner geteilter Serverkosten-Posten (ca. 5–10 €/Monat über alle Nutzer) plus spürbarer Entwicklungsaufwand (Pairing-Konzept, ggf. erstmals Cloud-Account-System, da aktuell nur lokale App-Group-/iCloud-Sync ohne Server-Accounts existiert).
- Eigener Hardwarevertrieb/Lager wäre Risiko (Lagerkosten ohne Nachfrage). Realistischerer Ansatz: kein eigenes Lager, Kunde kauft das empfohlene Trackermodell selbst, ich liefere nur die Software-Integration.

## Antwort an Frau Rupprecht (Entwurf, Stand 2026-12-02)

Sehr geehrte Frau Rupprecht,

vielen Dank für Ihre Rückmeldung und dass Sie das Thema mit Ihrem Steuerberater besprochen haben.

Ich habe mir die Frage genau angeschaut und möchte Ihnen ehrlich meine Einschätzung geben.

Vorab: Das Finanzamt schreibt keine GPS-Hardware vor, soweit ich das recherchiert habe. Entscheidend ist, dass Fahrten vollständig, zeitnah und nachvollziehbar erfasst werden, also nicht nachträglich unbemerkt änderbar sind. Meine App zeichnet Fahrten bereits automatisch per GPS auf (Pro-Funktion), das ist also schon kein manuelles Fahrtenbuch. Den Punkt der nachträglichen Nachvollziehbarkeit möchte ich mir für die App noch genauer anschauen, unabhängig von der Hardware-Frage.

Zum OBD-Tracker muss ich ehrlich sein, auch wenn es nicht die Antwort ist, die Sie sich erhofft haben. Es gibt zwei Arten von Geräten: Einfache Bluetooth-OBD-Stecker haben keinen eigenen GPS-Empfänger, die Position käme also weiterhin vom Handy und das würde nichts verbessern. Geräte, die wirklich unabhängig vom Handy die Position erfassen, etwa von PAJ oder Vimcar, haben dagegen einen eigenen GPS-Chip mit eingebauter SIM-Karte. Das macht sie zwangsläufig kostenpflichtig: Üblich sind etwa 50 bis 70 Euro für die Hardware, danach monatlich weitere 8 bis 10 Euro für die Datenübertragung. Keiner dieser Anbieter öffnet seine Schnittstelle zudem für kleine, unabhängige Apps wie meine.

Es gibt aber eine Richtung, die ich mir ansehen möchte und die für Sie günstiger wäre. Die Idee dahinter: Ich lege ein konkretes, von meiner App unterstütztes Trackermodell fest, das einen eigenen GPS-Empfänger und eine SIM-Karte besitzt, aber ohne monatliches Abo auskommt. Sie würden dieses Gerät selbst bei einem Händler kaufen, ich verschicke und lagere keine Hardware. Nach dem Einbau am OBD-Anschluss Ihres Fahrzeugs würde das Gerät sich dann mit meiner App verbinden und die Fahrten automatisch aufzeichnen, unabhängig vom Handy. Die ungefähren Kosten dafür wären einmalig etwa 70 bis 100 Euro für Gerät und SIM-Karte zusammen, danach laufend nahezu keine weiteren Kosten mehr.

Das ist allerdings noch ein größeres Entwicklungsprojekt, das ich mir erst in Ruhe anschauen muss, und ich kann Ihnen dazu noch keinen festen Zeitplan nennen.

Mein Vorschlag: Lassen Sie uns zunächst schauen, ob die bestehende automatische GPS-Aufzeichnung zusammen mit einer besseren Nachvollziehbarkeit bei Änderungen für Ihren Steuerberater ausreicht. Das trifft meiner Recherche nach den eigentlichen Punkt, den Finanzämter prüfen, ganz ohne zusätzliche Kosten für Sie.

Beste Grüße
Thomas Wagner

## Offene Punkte / nächste Schritte

1. Noch nicht entschieden: ob/wann die Manipulationssicherheits-Verbesserung (unveränderliche Fahrten, protokollierte Korrekturen) umgesetzt wird.
2. Noch nicht entschieden: ob die OBD-Tracker-Integration (Traccar + 1NCE-SIM + generische Hardware) überhaupt verfolgt wird. Nur Konzept, kein Commitment gegenüber der Kundin.
3. Noch zu klären bei Umsetzung: Cloud-Account-System nötig (aktuell nur lokale App-Group-/iCloud-Sync), DSGVO-Pflichten bei eigenem Server mit Standortdaten, konkrete Wahl des unterstützten Trackermodells.
