# Verfahrensdokumentation: Änderungssicherheit im Fahrtenbuchmodus der App „Fahrtkosten"

Stand: 16. Dezember 2026 · Version 1.17.55 (Build 154) · Autor: Thomas Wagner

Dieses Dokument richtet sich an Steuerberater, Betriebsprüfer und Finanzbehörden und
beschreibt technisch, wie die App „Fahrtkosten" im Fahrtenbuchmodus Fahrtdaten erfasst,
Änderungen protokolliert und die Unveränderlichkeit dieses Protokolls sicherstellt. Es
ersetzt keine rechtliche Bewertung durch das zuständige Finanzamt im Einzelfall.

---

## 1. Geltungsbereich

Die hier beschriebenen Mechanismen greifen, sobald der **Fahrtenbuchmodus**
(Einstellungen → Fahrtenbuchmodus, Abo „Fahrtenbuch Plus") aktiviert ist. Ohne diesen Modus
funktioniert die App als einfache Kilometer- und Spesenerfassung ohne die unten
beschriebene Protokollierung. Eine Fahrt, die mindestens einmal protokolliert wurde, bleibt
dauerhaft an diese Protokollierung gebunden: Wird der Fahrtenbuchmodus später ausgeschaltet
(z. B. bei Ablauf des Abos), werden spätere Änderungen oder Löschungen an dieser Fahrt
weiterhin lückenlos im Änderungsprotokoll festgehalten und eine Löschung bleibt weiterhin
eine Stornierung statt eines endgültigen Löschens. Nur für Fahrten, die nie protokolliert
wurden, gilt bei ausgeschaltetem Modus die einfache Erfassung ohne Protokollierung.

## 2. Erfassung der Fahrtdaten

Im Fahrtenbuchmodus ist für jede Fahrt die Angabe von Start- und Endkilometerstand
verpflichtend, nicht nur die gefahrene Strecke.

- **Kontinuitätsprüfung:** Beim Anlegen einer neuen Fahrt schlägt die App automatisch den
  zuletzt erfassten Endkilometerstand als neuen Startwert vor (`DataStore.lastOdometerEnd`).
  Weicht der tatsächlich eingegebene Startwert davon ab, verlangt die App eine
  Freitext-Begründung für die Lücke (`odometerGapReason`), ohne die sich die Fahrt nicht
  speichern lässt.
- **Automatischer Abgleich mit der Tachodifferenz:** Sind Start- und Endkilometerstand
  erfasst, berechnet die App die gefahrenen Kilometer direkt aus deren Differenz. Eine
  händische Eingabe abweichender Kilometer ist in diesem Fall technisch ausgeschlossen.
- **Zeitnähe-Prüfung:** Eine Fahrt muss spätestens sieben Kalendertage nach Fahrtende
  erfasst werden; der Zeitpunkt der Ersterfassung wird unabhängig vom frei editierbaren
  Fahrtdatum im Änderungsprotokoll festgehalten und bei verspäteter Erfassung in Export und
  Anzeige kenntlich gemacht. Bei automatisch erfassten Fahrten (CarPlay, Kurzbefehl, iBeacon,
  GPS-light, Apple Watch), bei denen Datum, Kilometerstand und Fahrtziel bereits automatisch
  bei Fahrtende festgehalten werden, prüft die App zusätzlich eigenständig, ob der
  nachgetragene Fahrtzweck selbst innerhalb der sieben Kalendertage eingetragen wurde, und
  nicht nur, wann der Datensatz als solcher angelegt wurde.

## 3. Protokollierung von Änderungen

Jede Erstellung, Änderung oder Stornierung einer Fahrt erzeugt im Fahrtenbuchmodus
automatisch einen Eintrag im Änderungsprotokoll – das gilt gleichermaßen für manuell
erfasste Fahrten wie für automatisch erfasste Fahrten über Kurzbefehle, CarPlay, die
Apple-Watch-Verbindung sowie GPS-light/iBeacon. Diese automatischen Wege legen Fahrten
teils in einem eigenen, kurzlebigen Hintergrundprozess ohne direkten Zugriff auf die
laufende App an; der Protokolleintrag wird in diesem Fall technisch gleichwertig, aber
unmittelbar beim Anlegen direkt gegen denselben gesicherten Speicher erzeugt, nicht erst
nachträglich beim nächsten Start der Haupt-App. Eine Fahrt wird nie stillschweigend
gelöscht: eine Löschung wird als Stornierung protokolliert, die Fahrt bleibt durchgestrichen
in Liste und Export sichtbar – auch das unabhängig vom Erfassungsweg.

Jede nachträgliche Änderung einer bereits vollständig erfassten Fahrt verlangt zusätzlich
eine Freitext-Begründung (`changeReason`), die mit im Protokolleintrag gespeichert wird.

Jeder Protokolleintrag speichert einen vollständigen Vorher- und Nachher-Zustand der
betroffenen Fahrt als Rohdaten-Snapshot, nicht nur die Tatsache, dass eine Änderung
stattfand. Dadurch lässt sich jederzeit nachvollziehen, welcher Feldwert sich wann von
welchem auf welchen Wert geändert hat.

## 4. Hashkette

Jeder Protokolleintrag enthält einen SHA-256-Hash, der über folgende Werte gebildet wird:

1. den Hash des unmittelbar vorangegangenen Eintrags (beim allerersten Eintrag der
   Platzhalter `genesis`),
2. Entitätstyp und Entitäts-ID der betroffenen Fahrt,
3. die Änderungsart (angelegt, geändert, storniert),
4. den Zeitstempel der Änderung,
5. die Rohdaten-Snapshots des Vorher- und Nachher-Zustands.

Durch den Einbezug des vorangegangenen Hashes entsteht eine lückenlose Kette: Würde ein
Eintrag nachträglich verändert oder entfernt, ließe sich dessen eigener Hash nicht mehr aus
den gespeicherten Werten reproduzieren, und die Kette wäre ab dieser Stelle rechnerisch
nachweisbar unterbrochen. Die genaue Bildungsregel ist in `DataStore.changeHash`
implementiert und identisch für das erstmalige Anlegen eines Eintrags und für dessen
spätere Prüfung, damit beide niemals auseinanderlaufen können.

## 5. Gerätegebundene Signatur

Zusätzlich zur Hashkette wird jeder Eintrag mit einem ECDSA-Schlüssel (Kurve P-256) digital
signiert. Der private Schlüssel wird, sofern die Hardware dies unterstützt, in der Secure
Enclave des Geräts erzeugt und verlässt diese zu keinem Zeitpunkt im Klartext (Fallback auf
einen in der Keychain abgelegten Software-Schlüssel auf Geräten ohne Secure Enclave). Der
zugehörige öffentliche Schlüssel wird mit jedem einzelnen Protokolleintrag gespeichert
(`devicePublicKey`), damit die Signatur auch nach einem Gerätewechsel oder einer
Schlüsselerneuerung für sich allein nachprüfbar bleibt.

Diese Signatur verhindert, dass die lokale Datenbank gelöscht, durch eine manipulierte
Version ersetzt und die Hashkette dabei einfach neu berechnet wird: Ohne den
nicht extrahierbaren privaten Schlüssel des ursprünglichen Geräts lässt sich keine gültige
Signatur für eine abweichende Kette erzeugen.

## 6. Externe Zeitstempel

Zusätzlich zur Signatur wird der Hash jedes Eintrags bei zwei voneinander unabhängigen,
öffentlichen Zeitstempeldiensten nach RFC 3161 verankert (freetsa.org und der DFN-Verein).
Dabei wird ausschließlich der 32-Byte-SHA-256-Hash übertragen, keine Fahrt- oder
Ortsdaten. Beide Anfragen laufen unabhängig voneinander, sodass der Ausfall eines Anbieters
die Verankerung beim anderen nicht verzögert. Dies bindet den Eintrag zeitlich an einen
Zeitpunkt, der nicht von der (grundsätzlich manipulierbaren) Systemuhr des Geräts abhängt.

## 7. Erkennung von Rollback-Angriffen

Der jeweils letzte Stand der Kette (laufende Nummer und Hash) wird zusätzlich
gerätegebunden in der Keychain gespiegelt, ausdrücklich ausgeschlossen von iCloud- und
iTunes-Backups. Wird ein älteres Backup der App wieder eingespielt, erkennt die App
unmittelbar beim Wiederherstellen, dass die eingespielte Kette kürzer ist als der in der
Keychain hinterlegte Stand, und vermerkt dies sofort als eigenen Protokolleintrag –
unabhängig davon, ob danach noch etwas an einer Fahrt geändert wird.

## 8. Nachträgliche Prüfung

Die App prüft die gesamte Kette bei jeder Erstellung eines Fahrtenbuch-Exports automatisch
nach (`DataStore.verifyChangeLogIntegrity`) und vermerkt das Ergebnis im Export. Geprüft
werden pro Eintrag: die Verkettung zum vorangegangenen Hash, die rechnerische
Übereinstimmung des gespeicherten Hashes mit dem aus den Rohdaten neu berechneten Hash, und
die Gültigkeit der Signatur gegen den im Eintrag gespeicherten öffentlichen Schlüssel.

Für eine von der App unabhängige Prüfung enthält der CSV-Export des Änderungsprotokolls je
Eintrag: laufende Nummer, Zeitstempel, Änderungsart, vorangegangenen Hash, eigenen Hash,
vollständige Signatur, öffentlichen Schlüssel sowie die vollständigen RFC-3161-Tokens beider
Zeitstempeldienste. Damit lässt sich die Verkettung und die Signatur jedes Eintrags auch
ohne die App nachrechnen. Eine vollständige Neuberechnung des Hashes selbst (Schritt 4)
erfordert zusätzlich die Rohdaten-Snapshots, die aus Datenschutz- und Umfangsgründen nicht
im CSV-Export, sondern nur in einem vollständigen Backup der App enthalten sind.

## 9. Aufbewahrung

Ein App-Backup (Einstellungen → Backup & Wiederherstellen) sichert im Fahrtenbuchmodus das
vollständige Änderungsprotokoll samt Hashkette, Signaturen und Zeitstempeln. Nach
Wiederherstellung auf einem anderen Gerät bleibt die Nachvollziehbarkeits-Historie
vollständig erhalten und bleibt mit demselben Mechanismus (Abschnitt 8) prüfbar.

Nach § 147 Abs. 1 Nr. 1 AO sind Aufzeichnungen wie ein Fahrtenbuch grundsätzlich **10 Jahre**
aufzubewahren; die Frist verlängert sich zudem, solange der betroffene Besteuerungszeitraum
noch nicht bestandskräftig veranlagt ist (§ 147 Abs. 4 AO, z. B. während einer laufenden
Prüfung). Es wird empfohlen, in diesem Zeitraum regelmäßig ein vollständiges App-Backup an
einem von der App unabhängigen Ort zu sichern.

## 10. Einschränkungen

Der Fahrtenbuchmodus macht die App nicht automatisch zu einem behördlich zertifizierten
Fahrtenbuch – eine solche Zertifizierung gibt es für keine Software, die Finanzverwaltung
prüft stets das Ergebnis im Einzelfall. Er schließt die technischen Lücken
Kilometerstand-Pflicht, Tachostand-Kontinuität, durchgehende Erfassung von
Abwesenheitszeiten und ein unveränderliches, mehrfach technisch abgesichertes
Änderungsprotokoll. Die steuerliche Anerkennung im Einzelfall entscheidet immer das
zuständige Finanzamt.

Bekannte, bewusst nicht behobene Einschränkungen:

- **Mehrere Geräte mit aktiviertem Fahrtenbuchmodus:** Wird dieselbe App-Group-Datenbasis von
  zwei Geräten aus aktiv genutzt (z. B. iPhone und iPad mit Pro-Abo-Sync), ohne dass beide
  Geräte zwischenzeitlich synchronisiert sind, kann die Kettenprüfung einen Bruch melden,
  obwohl keine Manipulation vorliegt. Empfehlung: Fahrtenbuchmodus-relevante Eingaben nur auf
  einem Gerät vornehmen.
- **Kein eigenes Mehrfahrzeug-Modell:** Es wird aktuell ein gemeinsames Fahrtenbuch für alle
  Fahrten geführt, nicht automatisch getrennt nach Fahrzeug.
- **Änderungsgrund-Pflicht gilt je Bearbeitungsvorgang, nicht je Feld:** Werden in einer
  Bearbeitung sowohl ein noch fehlendes Pflichtfeld nachgetragen als auch ein bereits
  vorhandener Wert geändert, wird nur einmal nach einer Begründung gefragt. Der tatsächliche
  Vorher-/Nachher-Wert jedes Feldes bleibt davon unberührt vollständig im Änderungsprotokoll
  erhalten.

Dieses Dokument beschreibt den Stand der oben genannten Version. Bei wesentlichen Änderungen
an den beschriebenen Mechanismen wird eine neue Version dieses Dokuments mit aktualisiertem
Stand und Versionsnummer veröffentlicht.
