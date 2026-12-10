# Ergänzung für die Homepage-Hilfe: Fahrtenbuchmodus / Fahrtenbuch Plus

Zum Einfügen in Hilfe_vX.md als eigener Abschnitt (z. B. zwischen „Export & Backup" und
„Einstellungen") sowie als Ergänzung der FAQ am Ende. Stand: 2026-12-10 (Build 136), ersetzt
die bisherige Fassung vom 2026-12-03: der Fahrtenbuchmodus ist kein Pro-Feature mehr, sondern
ein eigenes, unabhängiges Abo "Fahrtenbuch Plus".

---

## Fahrtenbuch Plus

Für die Fahrtenbuchmethode bei **Privatnutzung eines Betriebsfahrzeugs**. Aktivierbar unter
**Einstellungen → Fahrtenbuchmodus**. Dafür ist das eigenständige Abo **Fahrtenbuch Plus**
nötig (1,99 € im Monat oder 19,99 € im Jahr), unabhängig von Fahrtkosten Pro. Wer Fahrtkosten
Pro schon vor dem 21. Dezember 2026 gekauft hat, behält den Fahrtenbuchmodus weiterhin
kostenlos und braucht das Abo nicht zusätzlich. Sobald aktiv, gelten für alle Fahrten
strengere Regeln:

- **Kilometerstand Pflicht** – Start- und End-Kilometerstand müssen bei jeder Fahrt erfasst
  werden, nicht nur die gefahrene Strecke.
- **Nur Kilometer zählen** – Uhrzeiten werden in Liste, Arbeitszeit und Spesen nicht mehr
  angezeigt, wichtig ist der lückenlose Kilometerstand.
- **Änderungsgrund Pflicht** – jede nachträgliche Änderung einer Fahrt verlangt einen kurzen
  Grund, zum Beispiel „Tippfehler korrigiert".
- **Storno statt Löschen** – eine gelöschte Fahrt wird nur durchgestrichen markiert (Liste,
  PDF, CSV) und zählt nicht mehr zur Erstattung, verschwindet aber nicht spurlos aus der
  Historie.
- **Abwesenheitszeit als durchgehende Spanne** statt Summe der Einzelzeiten.
- **Fahrt mit privater Unterbrechung** – eine Geschäftsfahrt, die durch einen privaten
  Abstecher unterbrochen wird, lässt sich über das Menü in der Fahrten-Liste als drei
  getrennte, zusammenhängende Einträge mit fortlaufendem Kilometerstand erfassen (Hinfahrt,
  private Unterbrechung, Weiterfahrt), statt als eine Zeile mit geschätztem Privatanteil.

**Hinweis:** Der Fahrtenbuchmodus macht die App nicht automatisch zu einem behördlich
zertifizierten Fahrtenbuch. Er schließt aber die technischen Lücken Kilometerstand,
Abwesenheitsspanne und ein unveränderliches Änderungsprotokoll. Die steuerliche Anerkennung
entscheidet im Einzelfall immer das zuständige Finanzamt.

### Änderungsprotokoll & Nachvollziehbarkeit

Jede Änderung oder Stornierung wird automatisch protokolliert, einsehbar unter
**Einstellungen → Fahrtenbuchmodus → Änderungsprotokoll ansehen**. Dahinter steckt mehr als
eine einfache Liste:

- **Hash-Kette** – jeder Eintrag verweist auf den Hash des vorherigen; eine nachträgliche
  Veränderung würde die Kette ab diesem Punkt sichtbar unterbrechen.
- **Geräte-Signatur** – jeder Eintrag wird mit einem gerätegebundenen Schlüssel signiert
  (Secure Enclave, wo verfügbar). Der öffentliche Schlüssel wird mitgespeichert, damit die
  Signatur auch nach einem Gerätewechsel überprüfbar bleibt.
- **Zwei unabhängige Zeitstempel** – jeder Eintrag wird zusätzlich bei zwei unabhängigen
  Zeitstempeldiensten verankert (freetsa.org und DFN-Verein), unabhängig von der Systemuhr
  des Geräts.
- **Rollback-Erkennung** – wird ein älteres Backup eingespielt, erkennt die App das anhand
  eines geräteseitig gespeicherten Standes.

**Tipp:** Der Fahrtenbuch-Export (siehe unten) prüft die komplette Kette beim Erstellen
automatisch nach und zeigt direkt, ob sie unverändert ist.

### Eigenständiger Fahrtenbuch-Export

Im Export-Menü der Übersicht gibt es neben der kombinierten Reisekostenabrechnung einen
eigenen Fahrtenbuch-Export (PDF & CSV) – ausschließlich die Fahrten, ohne Euro-Beträge:
Datum, Von/Nach mit Adresse, Kunde/Geschäftspartner, Anlass, Kilometerstand Start/Ende,
gefahrene km, geschäftlich/privat und Zeitstempel der Ersterfassung. Im Anhang das
vollständige Änderungsprotokoll inklusive Prüfergebnis der Hash-Kette.

### Backup & Wiederherstellen im Fahrtenbuchmodus

Das Backup sichert im Fahrtenbuchmodus zusätzlich das komplette Änderungsprotokoll
(Hash-Kette, Signaturen, Zeitstempel) – die Nachvollziehbarkeits-Historie bleibt beim
Wiederherstellen auf einem anderen Gerät vollständig erhalten.

---

## Ergänzung für die FAQ (Abschnitt „Häufige Fragen")

### Was ist der Fahrtenbuchmodus?

**Antwort:** Die Fahrtenbuchmethode bei Privatnutzung eines Betriebsfahrzeugs, aktivierbar
unter **Einstellungen → Fahrtenbuchmodus**. Er verlangt den Kilometerstand statt nur die
Streckenlänge, einen Grund bei jeder nachträglichen Änderung, storniert statt zu löschen und
protokolliert jede Änderung unveränderlich mit Hash-Kette, Geräte-Signatur und zwei
unabhängigen Zeitstempeln.

---

### Brauche ich dafür Fahrtkosten Pro?

**Antwort:** Nein, der Fahrtenbuchmodus ist ein eigenständiges Abo namens **Fahrtenbuch
Plus** (1,99 € im Monat oder 19,99 € im Jahr), unabhängig von Fahrtkosten Pro. Wer Fahrtkosten
Pro bereits vor dem 21. Dezember 2026 gekauft hat, behält den Fahrtenbuchmodus weiterhin
kostenlos und braucht das Abo nicht zusätzlich.

---

### Ist das ein rechtlich anerkanntes elektronisches Fahrtenbuch?

**Antwort:** Der Fahrtenbuchmodus macht die App nicht automatisch zu einem behördlich
zertifizierten Fahrtenbuch. Er schließt aber genau die technischen Lücken, die ein Finanzamt
typischerweise bemängelt: fehlender Kilometerstand, Abwesenheitszeit als Summe statt
durchgehende Spanne und nachträglich änderbare Einträge ohne Protokoll. Die steuerliche
Anerkennung entscheidet im Einzelfall immer das zuständige Finanzamt.

---

### Kann ich eine Fahrt im Fahrtenbuchmodus wirklich nicht mehr löschen?

**Antwort:** Du kannst eine Fahrt weiterhin löschen, sie wird dann aber nur storniert statt
entfernt: durchgestrichen in Liste, PDF und CSV sichtbar, zählt nicht mehr zur Erstattung,
bleibt aber in der Historie nachvollziehbar. Jede Änderung oder Stornierung verlangt
zusätzlich einen kurzen Grund.

---

### Wie sicher ist das Änderungsprotokoll gegen Manipulation?

**Antwort:** Jeder Eintrag ist Teil einer Hash-Kette (jeder Eintrag verweist auf den Hash des
vorherigen), mit einem gerätegebundenen Schlüssel signiert und zusätzlich bei zwei
unabhängigen externen Zeitstempeldiensten verankert (freetsa.org und DFN-Verein). Der
Fahrtenbuch-Export prüft die komplette Kette beim Erstellen automatisch nach und zeigt
direkt, falls sie unterbrochen wurde.

---

### Bleibt das Änderungsprotokoll auch im Backup erhalten?

**Antwort:** Ja. Backups enthalten das komplette Änderungsprotokoll inklusive Hash-Kette,
Signaturen und Zeitstempeln. Beim Wiederherstellen auf einem anderen Gerät bleibt die
Nachvollziehbarkeits-Historie dadurch vollständig erhalten.

---

### Wie exportiere ich nur das Fahrtenbuch, ohne die übrigen Kosten?

**Antwort:** Im Export-Menü der Übersicht gibt es neben der kombinierten
Reisekostenabrechnung einen eigenständigen Fahrtenbuch-Export (PDF & CSV) – ausschließlich
die Fahrten mit Datum, Von/Nach, Kunde/Geschäftspartner, Anlass, Kilometerstand und
Änderungsprotokoll, ohne Euro-Beträge.
