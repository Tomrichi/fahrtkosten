# Fahrtkosten – Änderungsprotokoll

---

## Version 1.17.56 Build 201 (Januar 2027)

- **Fix: Zwischenziele verschwanden.** Automatisch erfasste Fahrten wurden bis zu 60 Minuten später angehängt, wenn sie höchstens 150 m vom letzten Ziel begannen, also nach fast jedem Parken. Angehängt wird jetzt nur noch bis 5 Minuten Pause.
- **Fix: Ankunftszeit rund 3 Minuten zu spät.** Bei automatischem Stopp (iBeacon, Kurzbefehl, CarPlay) zählt die letzte Fahrbewegung statt des Speicherzeitpunkts. GPS-light ist ausgenommen.
- **Neu: Protokolleintrag**, wenn eine Fahrt an die vorherige angehängt wird.

## Version 1.17.56 Build 200 (Januar 2027)

- **Fix: iBeacon-Fahrt startete erst nach dem Öffnen der App.** Hatte iOS die App beendet, weckte der Beacon sie zwar, iOS hielt sie aber nach rund 30 Sekunden wieder an (Bugreport 2027-01-01, zwei Fahrten). Der Wachhalter nutzt jetzt zusätzlich eine im Vordergrund begonnene Standort-Sitzung (`CLServiceSession` mit `CLLocationUpdate.liveUpdates`). iOS startet die App damit nach dem Beenden selbst neu, und sie zeichnet ohne Öffnen weiter auf. Im Simulator mit iOS 27.3 geprüft.
- **Geändert: Mitteilung "Auto erkannt" nur noch im Notfall.** Sie erscheint nur, wenn iOS die App am Auto trotz der Sitzung anhält.
- **Geändert: Hinweise zum Standort angepasst.** Die iBeacon-Automatik fragt nicht mehr nur den ungefähren Standort ab. Einstellungstext und Datenschutzhinweise in allen vier Sprachen sind angepasst. Die Positionen werden weiterhin weder gespeichert noch übertragen.
- **Neu: Links zu Nutzungsbedingungen und Datenschutz auf der Kaufseite von Fahrtenbuch Plus.** Apple verlangt sie bei Abos.

## Version 1.17.55 Build 199 (Januar 2027)

- **Fix: Aufzeichnung ohne Fahrt.** Ein einzelner fehlerhafter GPS-Geschwindigkeitswert im Stand genügte für den Fahrt-Start. Nötig sind jetzt mindestens drei schnelle Messwerte in Folge mit echter Strecke oder eine deutliche Entfernung oberhalb der GPS-Ungenauigkeit.
- **Fix: Fahrt im falschen Auto aufgezeichnet.** Parkt ein zweites Auto neben dem eigenen, ist der iBeacon dort beim Losfahren ebenfalls zu empfangen (Bugreport 2027-01-01, 14 km). Vom iBeacon gestartete Fahrten gelten jetzt als vorläufig, bis der Beacon fern vom Startort nachgewiesen ist. Fehlt er 90 Sekunden lang, wird die Aufzeichnung verworfen. Das gilt auch für die Rettung unterbrochener Fahrten. Startet zusätzlich CarPlay, ein Kurzbefehl oder der Nutzer die Fahrt, bleibt sie erhalten.
- **Geändert: Keine Mini-Fahrten mehr.** Vom iBeacon gestartete Fahrten unter 200 m werden nicht gespeichert.
- **Fix: iCloud-Sendeschleife, App hängt beim Start.** Der Schutz vom 18.12.2026 verglich die gesendeten Bytes, dieselbe Liste wurde aber jedes Mal in anderer Reihenfolge kodiert und galt deshalb immer als neu. War der iCloud-Speicher voll, löste jede abgelehnte Übertragung sofort die nächste aus (Bugreport 2027-01-01: rund 180 in 2 Sekunden). Listen werden jetzt immer gleich kodiert, und die Meldung "Speicher voll" startet keinen neuen Abgleich mehr. Abgelehnte Daten werden beim nächsten Abgleich oder Speichern erneut gesendet.

## Version 1.17.55 Build 198 (Dezember 2026)

- **Fix: Drohender Datenverlust bei großem Änderungsprotokoll.** iOS behält UserDefaults nur bis 4 MB, darüber gehen alle neuen Werte beim nächsten App-Start verloren. Das Protokoll (rund 20 KB je Eintrag) liegt jetzt in einer eigenen Datei, der bisherige Stand zieht beim ersten Start unverändert um. Hashes, Signaturen und Zeitstempel bleiben gleich.
- **Fix: iCloud-Abgleich blockiert.** Das Protokoll überschritt das iCloud-Limit von 1 MB, dadurch wurden auch Fahrten und Spesen nicht abgeglichen. Es wird nicht mehr über iCloud abgeglichen, bleibt aber im Backup enthalten.
- **Neu: Warnung bei Speicherproblemen.** Die App meldet sich, wenn das Protokoll nicht gespeichert werden kann oder der Speicher für Einträge fast voll ist.
- **Fix: Fahrt verloren, wenn iOS die App unterwegs beendet.** Start und letzter Punkt werden laufend gesichert. Nach der Ankunft legt die App die Fahrt mit berechneter Strecke an und kennzeichnet sie in der Notiz als geschätzt.

## Version 1.17.55 Build 197 (Dezember 2026)

- **Fix: iBeacon-Fahrten im Hintergrund weiterhin nicht oder nur bruchstückhaft aufgezeichnet.** Build 196 (Standort-Session) hat das nicht behoben. Ursache jetzt im Simulator mit iOS 27.3 nachgestellt: iOS hält eine App trotz "Immer"-Berechtigung nach rund 30 Sekunden an, wenn GPS erst im Hintergrund gestartet wurde. Solange die iBeacon-Automatik eingeschaltet ist, läuft deshalb ab dem Öffnen der App durchgehend eine grobe, sparsame Standortabfrage. Die Positionen werden nicht gespeichert. Einstellungstext und Datenschutzhinweise sind ergänzt.
- **Neu: Mitteilung "Auto erkannt".** Hat iOS die App beendet, kann sie die Fahrt nicht selbst aufzeichnen. Am Auto erinnert dann eine Mitteilung daran, die App kurz zu öffnen (höchstens alle 30 Minuten).
- **Fix: 0,01 km nach einer Aufzeichnungslücke.** Fehlen zwischendurch Standort-Punkte, zählt jetzt mindestens die Luftlinie.
- **Geändert: Datenschutzhinweise in allen vier Sprachen korrigiert.** Sie nannten GPS-Koordinaten als nicht gespeichert, obwohl die Route mit der Fahrt gespeichert wird. Außerdem berichtigt: iCloud-Abgleich mit Pro, Tankerkönig-Suchradius (50 km) und automatische Abfrage, Start- und Zielkoordinaten an Apple, Abo Fahrtenbuch Plus.

## Version 1.17.55 Build 196 (Dezember 2026)

- **Fix: iBeacon-Fahrt im Hintergrund nicht erkannt.** iOS suspendierte die App während der Bewegungsbestätigung weiterhin, der 120-Sekunden-Timeout lief teils erst nach 10 bzw. 49 Minuten (Bugreport 2026-12-30, Rückfahrt verloren). Die App hält jetzt eine Standort-Session mit "Immer"-Berechtigung, startet GPS sofort beim Betreten der Beacon-Region statt erst nach der 8-sekündigen Nähe-Prüfung und zeigt dabei den Standort-Hinweis an. Wacht sie trotzdem verspätet auf, startet die Fahrt noch, sofern gerade gefahren wird. Das Protokoll nennt jetzt Wartezeit und Anzahl der Standort-Fixe.
- **Fix: "Startort"/"Zielort" statt Adressen im Kontroll-Formular.** Die kurz nach dem Speichern ermittelten Adressen erscheinen jetzt auch im bereits geöffneten Formular. Eigene Eingaben bleiben erhalten.
- **Geändert: iBeacon-Fahrt endet nach dem Abstellen deutlich schneller.** Bisher vergingen in Fahrzeugnähe immer 3 Minuten. Jetzt endet die Fahrt, sobald man 30 m vom letzten Fahrpunkt entfernt ist oder das Auto 45 Sekunden steht (Prüfung alle 10 Sekunden), beim Öffnen der App schon nach 10 Sekunden Stillstand. Das Sicherheitsnetz nach 180 Sekunden bleibt.
- **Fix: Fahrt konnte beim Wechsel der Startart abbrechen.** Wurde während der iBeacon-Bewegungsbestätigung manuell eine Fahrt gestartet, fing die Bestätigung deren Standort-Updates ab.

## Version 1.17.55 Build 195 (Dezember 2026)

- **Geändert: Automatischer Fahrt-Start über iBeacon wurde übersprungen, wenn man beim Aktivieren/Neustart des Monitorings schon in Reichweite des Beacons war.** iOS meldet einen Regions-Eintritt nur bei einem frischen Übergang von außerhalb nach innerhalb – war man beim (Neu-)Start des iBeacon-Monitorings (z. B. gerade erst in den Einstellungen aktiviert) bereits in Reichweite, blieb die Bewegungsbestätigung bisher dauerhaft unausgelöst, obwohl kurz danach tatsächlich losgefahren wurde. Die aktive Zustandsabfrage nach Monitoring-Start löst jetzt auch bei "bereits innerhalb" dieselbe Bewegungsbestätigung wie ein echter Regions-Eintritt aus.

## Version 1.17.55 Build 194 (Dezember 2026)

- **Geändert: CarPlay-Fahrt konnte nach dem Trennen endlos als "aktiv" stehen bleiben.** Der automatische Stopp nach Trennen von CarPlay (15 Sekunden Gnadenfrist, falls sich CarPlay nicht sofort wieder verbindet) hatte bislang keinerlei Absicherung gegen eine App-Suspendierung während dieser Wartezeit – steht das Fahrzeug bereits, kamen mit dem sonst üblichen GPS-Distanzfilter keine weiteren Standort-Updates mehr rein, und iOS konnte die App suspendieren, bevor der automatische Stopp je feuerte. Jetzt bleibt die App über die gesamte Gnadenfrist als aktiver Hintergrundprozess angemeldet, mit durchgehenden GPS-Updates ohne Distanzschwelle. Zusätzlich protokolliert der gesamte CarPlay-Start/Stopp-Ablauf jetzt im Diagnoseprotokoll, damit ein künftiger Fall sofort erkennbar ist.

## Version 1.17.55 Build 192 (Dezember 2026)

- **Geändert: Weitere Absicherung gegen App-Suspendierung während der iBeacon-Bewegungsbestätigung.** Während der bis zu 2-minütigen Bewegungsbestätigung liefert GPS jetzt durchgehend Updates ohne Distanzschwelle statt erst wieder nach 10m Bewegung – stand das Fahrzeug noch, kam sonst nach dem ersten Fix kein weiteres Update mehr rein, und iOS konnte die App währenddessen suspendieren. Zusätzlich prüft jetzt jedes eingehende Standort-Update selbst, ob die 2 Minuten bereits überschritten sind, statt sich allein auf den separat geplanten Timer zu verlassen, der nach einer zwischenzeitlichen Suspendierung teils erst Minuten zu spät feuerte.

## Version 1.17.55 Build 191 (Dezember 2026)

- **Fix: Echte iBeacon-Fahrt während der Bewegungsbestätigung manchmal komplett verloren, ohne jeden Hinweis im Protokoll.** Die App wurde während der bis zu 2-minütigen Bewegungsbestätigung nach Betreten der Fahrzeug-Region teilweise schon nach dem ersten GPS-Fix wieder von iOS suspendiert, wenn der Empfang direkt danach kurz aussetzte – weitere Standort-Updates kamen dann nicht mehr an, und der 120s-Timeout lief oft erst viele Minuten später, sobald ein zufälliges anderes Beacon-Ereignis die App kurz aufweckte (Bugreport 2026-12-28: Fahrt nach 2 Versuchen über insgesamt 14 Minuten komplett verworfen, obwohl durchgehend gefahren wurde). Die App bleibt jetzt über das gesamte Bewegungsfenster als aktiver Hintergrundprozess angemeldet statt nur für die ersten Sekunden.

## Version 1.17.55 Build 190 (Dezember 2026)

- **Fix: Gerade erst gestartete iBeacon-Fahrt wurde manchmal nach wenigen Sekunden fälschlich als "verwaist" beendet.** Die mit Build 186 eingeführte aktive Zustandsabfrage nach Monitoring-Start kann deutlich verzögert antworten – kam die Antwort "außerhalb", nachdem im selben Prozess längst regulär eine Fahrt gestartet war, wurde diese fälschlich als Prozess-Neustart-Fall erkannt und sofort gestoppt (Bugreport 2026-12-27: Fahrt nach 37s mit nur 0.01 km beendet, Start = Ziel). Die Zustandsabfrage prüft jetzt vorher, ob der aktuelle Prozess die Fahrt selbst kennt, bevor sie sie als verwaist stoppt.

## Version 1.17.55 Build 189 (Dezember 2026)

- **Geändert: Automatische Fahrterkennung über iBeacon robuster gemacht.** GPS-Status wird jetzt gegen gleichzeitige Zugriffe aus mehreren Prozessen abgesichert, die Abstandsprüfung beim Verlassen des Fahrzeugs wiederholt sich bei fehlendem GPS-Empfang statt nur einmal zu prüfen, und mehr Vorgänge werden im Diagnoseprotokoll festgehalten. (Versionshinweise zu den inhaltlich bereits mit Build 186 ausgelieferten Änderungen, jetzt mit aktuellem Build auf TestFlight sichtbar.)

## Version 1.17.55 Build 187 (Dezember 2026)

- **Fix: Veraltete Angaben in der Verfahrensdokumentation für Steuerberater/Finanzbehörden korrigiert.** Der Export-Abschnitt stellte den Zugriff auf das Änderungsprotokoll pauschal als reine Pro-Funktion dar; tatsächlich erfordert der dedizierte Fahrtenbuch-Export mit Hashkette, Signatur und Zeitstempeln einen aktiven Fahrtenbuch-Plus-Zugang (Abo oder Bestandsschutz vor dem 21.12.2026), während der allgemeine Spesen-Export weiterhin zum Pro-Kauf gehört. Außerdem wurde die Backup-Beschreibung ergänzt (ZIP-Archiv statt reinem JSON, sobald Tachofotos enthalten sind) und der Datumskopf aktualisiert.

## Version 1.17.55 Build 186 (Dezember 2026)

- **Geändert: GPS-Status in der App Group jetzt gegen gleichzeitige Zugriffe aus mehreren Prozessen abgesichert.** Kurzbefehl-Automationen, CarPlay und die Haupt-App laufen in eigenen Prozessen, die denselben GPS-Status (läuft/Startzeit/Kilometer) lesen und schreiben. Diese Zugriffe liefen bisher ungesperrt und konnten sich in seltenen Fällen gegenseitig überschreiben. Alle betroffenen Lese-Ändern-Schreiben-Abläufe laufen jetzt wie schon beim Fahrten-Speichern unter einer eigenen Sperre.
- **Geändert: Abstandsprüfung nach Verlassen der iBeacon-Reichweite wiederholt sich jetzt.** Schlug die einmalige Prüfung nach 60 Sekunden mangels verlässlichem GPS-Fix (z. B. Tiefgarage, Funkloch) fehl, musste bisher bis zum harten Sicherheitsnetz nach 180 Sekunden gewartet werden. Die Prüfung wiederholt sich jetzt alle 60 Sekunden, bis entweder der Abstand bestätigt oder das Sicherheitsnetz erreicht wird.
- **Geändert: Lückenloseres Diagnose-Protokoll für GPS & iBeacon.** Jede Änderung der Standortberechtigung (z. B. eine stille Rückstufung von "Immer" auf "Nur bei Nutzung") sowie jede Zustandsabfrage nach einem Neustart des Region-Monitorings werden jetzt protokolliert, auch wenn dabei keine Aktion nötig war.
- **Fix: Veraltete polnische/tschechische Datenschutz-Hinweise zur GPS-Pause korrigiert.** Die polnische und tschechische Übersetzung der Datenschutzerklärung beschrieben noch eine längst entfernte automatische Pause-/Stopp-Logik (5/30 Minuten). Jetzt an den aktuellen, rein manuellen Pause-Mechanismus angeglichen (wie in der deutschen und englischen Fassung).

## Version 1.17.55 Build 184 (Dezember 2026)

- **Fix: iBeacon-Fahrten im langsamen Verkehr (z. B. hinter einem Vorausfahrer mit ~10 km/h) manchmal nicht erkannt.** Die Bewegungsbestätigung verließ sich bisher ausschließlich auf einen einzelnen GPS-Fix mit mindestens 9 km/h Momentangeschwindigkeit – bei Geschwindigkeiten knapp an dieser Schwelle liefert GPS stark verrauschte Momentanwerte, wodurch ein solcher Fix innerhalb der 2-Minuten-Wartezeit ausbleiben konnte, obwohl durchgehend gefahren wurde (Bugreport 2026-12-26). Zusätzlich zur Momentangeschwindigkeit zählt jetzt auch die über mehrere Fixe zurückgelegte Strecke (mindestens 60 m) als gleichwertiger Nachweis für echte Bewegung.

## Version 1.17.55 Build 183 (Dezember 2026)

- **Fix: Automatischer GPS-Stopp (iBeacon) blieb nach einem Prozess-Neustart während der Fahrt manchmal für immer aus, Fahrt wurde nie gespeichert.** Wurde der App-Prozess von iOS mitten in einer laufenden automatischen Fahrt beendet und danach neu gestartet, kannte die neue Prozessinstanz die laufende Aufzeichnung nicht mehr (nur ein rein internes Merkmal, das App-Group-Flag dagegen schon) – ein folgender Beacon-Austritt verpuffte dadurch spurlos, die Fahrt blieb innerlich für immer "aktiv" und wurde nie gespeichert (Bugreport 2026-12-26). Der aktuelle Beacon-Zustand wird jetzt bei jedem App-Start aktiv abgefragt statt nur auf ein künftiges Ereignis zu warten, und ein Beacon-Austritt ohne bekannte Aufzeichnung im Prozess stößt jetzt denselben Rettungs-Stopp an wie ein regulärer Kurzbefehl-Stopp.

## Version 1.17.55 Build 181 (Dezember 2026)

- **Fix: Automatischer GPS-Start (iBeacon/Kurzbefehl) blieb nach einer nie sauber beendeten Fahrt dauerhaft blockiert.** Wurde eine frühere automatische Fahrt nie über einen der bekannten Stopp-Wege beendet (z. B. weil iOS den Prozess mitten in einer sehr langen Fahrt beendet hat und danach kein Austritt/keine Trennung mehr erkannt wurde), blieb das interne "Fahrt läuft"-Flag für immer gesetzt – jeder künftige automatische Start wurde danach stillschweigend übersprungen, ohne jede Fehlermeldung. Ein solches Flag wird jetzt erkannt (keine reale Aufzeichnung mehr im Prozess und seit über 12 Stunden kein Lebenszeichen) und vor dem neuen Start automatisch zurückgesetzt, die noch vorhandenen Kilometer/Startzeit der alten Fahrt werden dabei als eigene Fahrt gerettet statt verworfen.

## Version 1.17.55 Build 179 (Dezember 2026)

- **Geändert: Tachofotos jetzt als ZIP-Backup statt eingebettetem Base64, Prüfsumme in der Hashkette.** Backup-JSON und Tachofotos bleiben als ein gemeinsames ZIP-Archiv zusammen, statt das Foto als Base64 direkt in der JSON einzubetten – verschiebst du die Sicherung, geht kein Foto verloren. Zusätzlich wird die SHA-256-Prüfsumme jedes Fotos zusammen mit Datum und Kilometerstand in die bestehende Hashkette des Fahrtenbuchmodus aufgenommen (dieselbe Signatur und dieselben externen Zeitstempel wie bei Fahrten) – ein nachträglich verändertes Foto wäre damit nachweisbar. Dafür muss der Fahrtenbuchmodus aktiv sein. Backups ohne Tachofotos bleiben unverändert reines JSON.

## Version 1.17.55 Build 178 (Dezember 2026)

- **Neu: Tachofoto-Dokumentation im Fahrtenbuchmodus (Fahrtenbuch Plus).** Zusätzlicher Nachweis des Kilometerstands für eine Betriebsprüfung: Foto direkt in der App aufnehmen, Kilometerstand und Datum werden mitgespeichert, eine monatliche Erinnerung kann aktiviert werden. Tachofotos werden im Backup mitgesichert (Einstellungen → Fahrtenbuchmodus → Tachofotos).

## Version 1.17.55 Build 176 (Dezember 2026)

- **Geändert: Toleranzfenster für die Rückkehr zum Fahrzeug von 10 auf 2 Minuten verkürzt.** 2 Minuten reichen für mehrere kurze Erledigungen dicht hintereinander (z. B. Briefe einwerfen: kurz aussteigen, Handy bleibt in der Hosentasche, gleich wieder einsteigen und weiterfahren), erkennen aber einen tatsächlichen Ausstieg mit Entfernen vom Fahrzeug zuverlässiger als eigenständiges Fahrtende.

## Version 1.17.55 Build 175 (Dezember 2026)

- **Fix: Zwei kurze iBeacon-Fahrten mit Pause dazwischen wurden zu einer Fahrt zusammengefasst.** Jeder kurze Bluetooth-Aussetzer setzte bisher den eigenen 60s/180s-Timer zurück, sobald das Telefon kurz zum Fahrzeug zurückkehrte, auch wenn dazwischen mehrere Minuten ohne Fahrzeugkontakt lagen (z. B. kurzer Kundentermin). Dadurch konnte eine echte Pause von bis zu mehreren Minuten komplett unbemerkt bleiben und beide Fahrten erschienen als eine einzige mit Start = Ziel. Liegt die Rückkehr jetzt mehr als 10 Minuten nach dem ersten Austritt einer Austritts-Serie, wird die vorherige Fahrt beendet und eine neue Fahrt startet separat.

## Version 1.17.55 Build 173 (Dezember 2026)

- **Fix: Erste iBeacon-Fahrt des Tages wurde nicht erkannt, wenn das Fahrzeug die kurze Bluetooth-Reichweite des Beacons schon verlassen hatte, bevor ein Standort-Fix mit ausreichender Geschwindigkeit vorlag.** Bisher brach das Verlassen der Beacon-Region die Nähe-Prüfung bzw. die Bewegungsbestätigung sofort ab, obwohl das Verlassen der Region beim tatsächlichen Losfahren eher für als gegen eine echte Fahrt spricht (GPS-Kaltstart in Tiefgarage/zwischen Gebäuden dauert oft länger als die kurze Beacon-Reichweite trägt). Die Bewegungsbestätigung läuft jetzt unabhängig vom Verlassen der Region weiter, bis entweder eine ausreichende Geschwindigkeit gemessen wird oder der 120-Sekunden-Timeout abläuft.

## Version 1.17.55 Build 172 (Dezember 2026)

- **Neu: Favoriten merken sich jetzt nur noch das Ziel, nicht mehr zwingend den Start** – wird ein Favorit von einer anderen Adresse aus angefahren als beim Speichern, bleibt das bereits eingetragene "von" jetzt erhalten, nur das Ziel wird übernommen, die km werden automatisch per Routenberechnung neu ermittelt (Kundenfeedback: derselbe Kunde wird oft von wechselnden Startorten aus angefahren).
- **Neu: "Als Favorit speichern" jetzt auch bei automatisch per GPS erkannten Fahrten verfügbar**, nicht mehr nur bei manuell angelegten.

## Version 1.17.55 Build 171 (Dezember 2026)

- **Fix: Automatische Backup-Löschung konnte zehnjährige Aufbewahrungspflicht unterlaufen** – die konfigurierbare Anzahl aufbewahrter Backups (3/5/10/20) löschte nach jedem neuen Backup ältere automatisch, als reines Rolling-Window ohne Rücksicht darauf, ob Fahrtenbuchmodus-Daten enthalten sind. Bei wöchentlichem Intervall wäre so schon nach wenigen Monaten jedes ältere Backup verschwunden, weit vor Ablauf der steuerlichen Aufbewahrungsfrist. Sobald Fahrtenbuchmodus-Daten existieren (aktuell aktiv oder jemals genutzt), wird jetzt überhaupt keine Backup-Datei mehr automatisch oder manuell gelöscht.

## Version 1.17.55 Build 170 (Dezember 2026)

- **Diagnose: Ausführliches Protokoll für das automatische Backup** – jeder Grund, warum ein automatisches Backup gerade nicht lief (Intervall deaktiviert, noch nicht fällig, Backup-Daten konnten nicht erstellt werden, Schreiben fehlgeschlagen), wird jetzt im Fehlerprotokoll vermerkt, statt lautlos zu verschwinden. Keine funktionale Änderung, nur für die Fehlersuche.

## Version 1.17.55 Build 169 (Dezember 2026)

- **Fix: Automatisches lokales Backup (Build 167) wurde beim Öffnen der App oft übersprungen** – der Pro-Status steht beim Start zunächst kurzzeitig auf "nicht Pro" und wird erst danach durch eine asynchrone Prüfung aktualisiert. Stand er beim eigentlichen Start-Check noch nicht fest, wurde das automatische Backup nicht nachgeholt, sobald der Pro-Status kurz darauf bestätigt war. Das automatische Backup wird jetzt auch in diesem Fall zuverlässig ausgelöst.

## Version 1.17.55 Build 167 (Dezember 2026)

- **Neu: Geänderte Feldwerte jetzt direkt im Prüferexport sichtbar** – das Änderungsprotokoll in den Fahrtenbuch-/CSV- und PDF-Exporten zeigte bisher nur Hash, Signatur, Zeitstempel und Änderungsgrund, nicht aber die eigentlichen alten/neuen Feldwerte. Diese werden jetzt wie in der App-internen Änderungsprotokoll-Ansicht als lesbarer Vergleich mit ausgegeben, sodass ein Prüfer sie ohne Wiederherstellung eines vollständigen Backups nachvollziehen kann.
- **Neu: Automatisches, wiederkehrendes lokales Backup (ohne iCloud)** – zusätzlich zum bisherigen manuellen Backup legt die App beim Öffnen automatisch ein lokales Backup an, falls das letzte (manuell oder automatisch) zu lange her ist. Enthält dieselben vollständigen Daten inklusive Änderungsprotokoll, Geräte-Signaturen und beiden TSA-Zeitstempeln, nicht in iCloud. Wie oft (täglich/wöchentlich/monatlich/aus) und wie viele Backups aufbewahrt werden (3/5/10/20), lässt sich in den Einstellungen festlegen; ein "Jetzt aufräumen"-Button löscht überzählige alte Backups auch sofort manuell.
- **Neu: Eigener Backup-Ordner wählbar** – standardmäßig landen Backups weiterhin im App-eigenen Ordner der Dateien-App, der bei einer Löschung der App mitgelöscht wird. Über "Eigener Backup-Ordner" in den Einstellungen lässt sich stattdessen ein beliebiger Ordner (z. B. in iCloud Drive oder einem anderen Cloud-Anbieter) festlegen, der eine Löschung der App übersteht.

## Version 1.17.55 Build 166 (Dezember 2026)

- **Fix: Reine iBeacon-Fahrt (ohne gleichzeitige Bluetooth-Verbindung) startete manchmal weiterhin gar nicht** – nach Bestätigung der Nähe wartete die App beim Beacon-Weckruf nur eine feste, kurze Pause, bevor sie das Hintergrund-Zeitfenster wieder freigab. Reichte das nicht aus, um CoreLocation rechtzeitig einen ersten Standort-Fix liefern zu lassen, wurde der Prozess direkt danach von iOS suspendiert – die anschließende Bewegungsbestätigung (inkl. ihres eigenen 2-Minuten-Zeitlimits) lief dann nie, ohne jede Rückmeldung. Die App wartet jetzt aktiv auf den ersten Fix (wie beim Kurzbefehl-Start), bevor sie das Zeitfenster freigibt.

## Version 1.17.55 Build 165 (Dezember 2026)

- **Fix: Automatisch gestartete iBeacon-Fahrten blieben bei aktivierter Nähe-Prüfung manchmal komplett unbemerkt** – die optionale "Nähe-Prüfung vor Bewegungscheck" (Einstellungen → iBeacon-Automatik) verwarf den Fahrtstart vollständig, wenn das iPhone innerhalb von 8 Sekunden nach dem Betreten der Fahrzeug-Region kein Bluetooth-Signal in unmittelbarer Nähe meldete – was im Hintergrund fast nie rechtzeitig gelingt, da iOS das Scannen dafür fast sofort wieder drosselt. Dadurch blieben reale Fahrten ohne jede Rückmeldung einfach ungestartet. Schlägt die Nähe-Prüfung jetzt fehl, zählt stattdessen ganz normal die Bewegungsbestätigung weiter, genau wie ohne die Option.

## Version 1.17.55 Build 164 (Dezember 2026)

- **Fix: Fahrt blieb bei 0 km/1 Punkt stehen, obwohl die iCloud-Verzögerung schon griff** – die Abstandsprüfung nach einem Bluetooth-Aussetzer forderte intern einen einzelnen, separaten Standort-Fix an. Dieser fing dabei kurzzeitig sämtliche eingehenden Standort-Updates ab, die eigentlich der laufenden Routenaufzeichnung zustanden, statt sie zusätzlich auch dieser ganz normal zu übergeben. Während einer bereits laufenden durchgehenden Aufzeichnung nutzt die Prüfung jetzt direkt die ohnehin fortlaufend aktualisierte eigene Position, statt einen zusätzlichen Fix anzufordern.
- **Fix: Automatisch ermittelte Adresse ging beim Bestätigen des Kontroll-Sheets wieder verloren** – das Kontroll-Sheet nach einer automatisch gestoppten GPS-Fahrt (Fahrtenbuchmodus) zeigte die Adresse mit dem Stand vom Öffnen des Sheets an. Wurde die richtige Adresse erst eine Winzigkeit später im Hintergrund nachgetragen, während das Sheet schon offen war, überschrieb ein einfaches Bestätigen sie wieder mit dem alten, noch leeren Platzhalter. Ein unverändertes Feld übernimmt beim Speichern jetzt automatisch den inzwischen aktuellen Stand.

## Version 1.17.55 Build 163 (Dezember 2026)

- **Fix: Via Kurzbefehl automatisch beim Losfahren gestartete Fahrten konnten weiterhin ganz ohne Aufzeichnung bleiben** – wurde die App dafür erst neu aus dem Hintergrund gestartet (z. B. direkt beim Verbinden mit dem Auto-Bluetooth), konkurrierte der sofort beim Start laufende iCloud-Abgleich um dieselbe knappe Zeit, die die GPS-Aufzeichnung braucht, um sich bei iOS als aktiver Hintergrund-Standort-Verbraucher zu registrieren. Der iCloud-Abgleich der App selbst läuft jetzt bei einem Start im Hintergrund gar nicht erst mit, sondern erst, wenn die App tatsächlich geöffnet wird – Automationen (Kurzbefehl, CarPlay) schreiben ihre eigenen Fahrten ohnehin unabhängig davon direkt nach iCloud.

## Version 1.17.55 Build 162 (Dezember 2026)

- **Fix: Zusammengeführte automatische Fahrten verloren die bereits ermittelte Zieladresse wieder** – wurde eine kurze Unterbrechung (z. B. Bluetooth-Aussetzer) automatisch zu einer vorherigen Fahrt zusammengeführt, konnte die schon erfolgreich ermittelte Zieladresse der vorherigen Fahrt durch den noch unbekannten Platzhalter der neuen Etappe überschrieben werden – und blieb dann dauerhaft auf "Zielort" stehen, auch wenn die neue Etappe später erfolgreich geocodiert wurde (die Ermittlung griff dann ins Leere). Jetzt wird die Zieladresse zuverlässig auf dem aktuellen Stand gehalten.
- **Fix: Automatik beendete eine Fahrt manchmal sofort wieder nach dem Start** – ein kurzer Bluetooth-Aussetzer kurz nach der Abfahrt konnte fälschlich als "Auto verlassen" gewertet werden, obwohl noch gefahren wurde, weil das Fahrzeug in der Prüfzeit selbst schon weit genug vom Startpunkt weg war. Die App erkennt jetzt zusätzlich an der Geschwindigkeit, ob noch gefahren wird, und bricht die Fahrt in diesem Fall nicht mehr vorzeitig ab.

## Version 1.17.55 Build 161 (Dezember 2026)

- **Fix: Automatisch gestartete Fahrten (Kurzbefehl, iBeacon) konnten ganz ohne Aufzeichnung bleiben** – nach dem Auslösen über Kurzbefehl/Bluetooth-Automatik bekam iOS teils keinen einzigen Standort-Fix rechtzeitig, bevor die App wieder in den Hintergrund-Ruhezustand fiel. Dadurch blieb die GPS-Aufzeichnung bei 0 km/1 Punkt stehen (Kurzbefehl) bzw. wurde eine bereits laufende Fahrt bei der Bewegungserkennung per iBeacon stundenlang gar nicht bemerkt. Die App gibt CoreLocation jetzt gezielt länger Zeit, sich als aktiver Hintergrund-Standort-Verbraucher zu registrieren, bevor das kurze Aufweck-Fenster endet.

## Version 1.17.55 Build 160 (Dezember 2026)

- **Fix: Automationen (Kurzbefehl/CarPlay/iBeacon) verlangten fälschlich Fahrtenbuch Plus statt Pro in TestFlight** – TestFlight-Tester bekommen jetzt automatisch vollen Zugriff auf alle Funktionen, ohne erst eine Sandbox-Transaktion durchführen zu müssen.
- **Neu: Begonnene, noch nicht gespeicherte Fahrten gehen nicht mehr verloren** – wird z. B. der Start-Standort erfasst und die App danach während der Fahrt beendet, lässt sich der Eintrag beim nächsten Öffnen (am selben Tag) fortsetzen, statt neu beginnen zu müssen.

## Version 1.17.55 Build 159 (Dezember 2026)

- **Fix: iCloud-Sync-Schleife verursachte Ruckeln und zu viele Protokolleinträge** – unter bestimmten Umständen sendete die App denselben Datenstand (Fahrten, Verpflegung, Änderungsprotokoll) immer wieder an iCloud, weil der eigene Versand fälschlich als neue externe Änderung erkannt wurde. Das blockierte spürbar den Haupt-Thread (Ruckeln bei der Eingabe) und erzeugte tausende Protokolleinträge in Sekunden. Jetzt behoben: Die App sendet einen Stand nur noch, wenn er sich lokal tatsächlich geändert hat.

## Version 1.17.55 Build 158 (Dezember 2026)

- **Fix: Verpflegungspauschale zeigte 0,00 € trotz korrekter Arbeitszeit** – beim Anlegen einer neuen Verpflegung ohne Fahrten am selben Tag wurde die eigene Abwesenheitszeit des gerade erfassten Eintrags bei der Stufen-Ermittlung (bis 8 h / ab 8 h / voller Tag) komplett übergangen, da sie noch nicht gespeichert war. Dadurch blieb die Stufe fälschlich bei "bis 8 h" hängen, selbst bei einer 15-Stunden-Abwesenheit. Jetzt behoben.

## Version 1.17.55 Build 157 (Dezember 2026)

- **Fix: Auto-Start per iBeacon (Kurzbefehl-Automatik fürs Auto) erkannte Bewegung praktisch nie** – nach Betreten der Fahrzeug-Beacon-Region wartete die App bis zu 2 Minuten auf eine erkannte Geschwindigkeit, bevor die Fahrt offiziell gestartet wurde. Dabei fehlte eine Berechtigung für Standort-Updates im Hintergrund, wodurch die Standortaktualisierung abbrach, sobald das Gerät (z. B. gesperrtes Handy in der Tasche) in den Hintergrund-Ruhezustand fiel – praktisch bei jeder Fahrt, unabhängig von der tatsächlichen Geschwindigkeit. Jetzt behoben.

## Version 1.17.55 Build 156 (Dezember 2026)

- **Fix: Fehlendes Symbol in den Einstellungen** – in der Fußzeile "Optimiert für iPhone, iPad & Mac" wurde ein nicht existierendes Icon verwendet und blieb leer.

## Version 1.17.55 Build 155 (Dezember 2026)

- **Fix: Fahrten mit 0 km ließen sich im Fahrtenbuchmodus nicht speichern** – stimmten Kilometerstand Start und Ende überein (z. B. bei einer sehr kurzen Fahrt, die der Tacho noch nicht als vollen Kilometer zeigt), blieb "Hinzufügen" dauerhaft ausgegraut. Jetzt lässt sich eine solche Fahrt speichern, solange Start- und Endstand bekannt sind. Außerhalb des Fahrtenbuchmodus bleibt 0 km weiterhin ungültig.

## Version 1.17.55 Build 154 (Dezember 2026)

- **Fix: Absturz beim Zusammenführen von iCloud-Daten im Hintergrund** – wechselte die App genau während eines iCloud-Abgleichs (z. B. nach einer Änderung auf einem anderen Gerät) in den Hintergrund, konnte iOS sie mit der Meldung "0xdead10cc" abschießen, weil der Haupt-Thread noch in einem System-Aufruf zur iCloud-Synchronisierung steckte. Unnötige, zusätzliche `synchronize()`-Aufrufe nach jedem einzelnen Speichern entfernt, dadurch ist die App beim Abgleich deutlich schneller fertig und das Zeitfenster für diesen Absturz viel kleiner.

## Version 1.17.55 Build 153 (Dezember 2026)

- **Fix: Automatisch erfasste Fahrten (Kurzbefehl, CarPlay, Apple Watch, GPS-light, iBeacon) bekamen nie einen Protokolleintrag** – diese Wege legen Fahrten oft in einem eigenen Hintergrundprozess ohne laufende App-Instanz direkt im geteilten Speicher an und übersprangen die Änderungsprotokoll-Kette dadurch komplett, obwohl die Kettenprüfung weiterhin "intakt" meldete. Diese Fahrten bekommen jetzt beim Anlegen sofort einen vollwertigen, signierten Protokolleintrag – genau wie manuell erfasste Fahrten.
- **Fix: Zeitnähe-Flag ließ sich durch nachträgliches Ändern des Fahrtdatums entfernen** – die Prüfung verglich bisher das aktuelle, frei editierbare Datum statt des unveränderlich protokollierten Ursprungsdatums.
- **Fix: Ein älteres eingespieltes Backup wurde erst beim nächsten Ändern einer Fahrt als Rollback erkannt** – jetzt sofort beim Wiederherstellen.
- **Geändert: Aufbewahrungsfrist in der Verfahrensdokumentation präzisiert** – 10 Jahre nach § 147 AO statt unklarer Formulierung; bekannte Einschränkung bei gleichzeitiger Mehrgeräte-Nutzung mit Fahrtenbuchmodus ergänzt.

## Version 1.17.55 Build 152 (Dezember 2026)

- **Fix: Fahrtenbuchmodus-Schutz griff nicht mehr, sobald der Modus ausgeschaltet wurde** – Eine bereits protokollierte Fahrt ließ sich nach Ausschalten des Fahrtenbuchmodus (z. B. durch ein abgelaufenes Abo) unprotokolliert verändern oder sogar endgültig statt nur storniert löschen, ohne dass die Hash-Kette das bemerkt hätte. Bereits protokollierte Fahrten bleiben jetzt dauerhaft geschützt, unabhängig vom aktuellen Zustand des Schalters. "Alle Einträge löschen" in den Einstellungen lief bisher komplett am Änderungsprotokoll vorbei und ist jetzt ebenfalls daran gebunden. Zusätzlich Warnhinweis beim Ausschalten des Fahrtenbuchmodus.

## Version 1.17.55 Build 151 (Dezember 2026)

- **Geändert: Mehr Diagnose-Protokoll bei GPS-Automationen** – Bluetooth- und iBeacon-Automationen protokollieren jetzt zusätzlich die aktuelle Standortberechtigung und die Anzahl erhaltener Standort-Punkte. Ein stillschweigend ignorierter iBeacon-Region-Eintritt (z. B. bei einer hängengebliebenen vorherigen Aufzeichnung) wird jetzt mit Begründung protokolliert statt spurlos zu verschwinden.

## Version 1.17.55 Build 150 (Dezember 2026)

- **Geändert: Protokoll-Aufbewahrung erhöht** – Die automatische Kürzung griff bisher schon ab 512 KB und behielt dann nur die letzten 500 Einträge, was bei reger Nutzung die Historie für Hintergrund-Bugs zu schnell wegkürzen konnte. Grenze jetzt bei 2 MB, gekürzt auf die letzten 2000 Einträge.
- **Fix: Teilen-Button beim Protokoll sendete nichts mit** – Dasselbe Problem wie beim Mail-Anhang (siehe Build 148): auch der "Teilen"-Dialog beim Protokoll und beim Backup-Export wurde über SwiftUI eingebettet und übergab den Inhalt nicht zuverlässig. Beide laufen jetzt über dieselbe klassische Präsentation; das Protokoll wird außerdem als echte benannte Datei statt als namenloser Datenblock geteilt.

## Version 1.17.55 Build 148 (Dezember 2026)

- **Fix: Protokoll-Anhang bei "Feedback + Protokoll senden" fehlte im Mail-Entwurf komplett** – Der Mail-Dialog wurde über SwiftUI eingebettet, wobei der Anhang trotz nachweislich korrekt vorbereiteter Daten nie im Entwurf ankam. Der Mail-Dialog wird jetzt klassisch direkt präsentiert statt über diese fehleranfällige Einbettung.

## Version 1.17.55 Build 146 (Dezember 2026)

- **Fix: Protokoll-Anhang bei "Feedback + Protokoll senden" kam teils nicht an** – Der Anhang wird jetzt zuverlässig im Moment des Tippens auf den Senden-Button erfasst statt erst beim Öffnen des Mail-Dialogs.

## Version 1.17.55 Build 144 (Dezember 2026)

- **Fix: Protokoll ging bei Hintergrund-Automationen verloren** – Kurzbefehl-, iBeacon- und CarPlay-Automationen können die App in einem eigenen, kurzlebigen Hintergrund-Prozess starten, der danach sofort wieder beendet wird. Das Protokoll war bisher rein im Arbeitsspeicher dieses Prozesses abgelegt und damit beim nächsten normalen App-Start bereits wieder weg – deshalb kam beim Senden von "Feedback + Protokoll" oder beim Teilen aus "Protokoll anzeigen" nie der relevante Teil an. Das Protokoll wird jetzt prozessübergreifend gespeichert und übersteht App-Neustarts.

## Version 1.17.55 Build 141 (Dezember 2026)

- **Fix: Hotelrechnung-Scan erkannte Nächte und mehrzeiligen Hotelnamen falsch** – Bei Rechnungen mit je einer separat bepreisten Zeile pro Nacht (Menge "1" statt "3x Übernachtung") wurde diese "1" fälschlich als Nächteanzahl übernommen statt der echten Anreise-/Abreise-Daten. Außerdem wurde ein Hotelname, der sich stilisiert über zwei kurze Zeilen erstreckt (z. B. ein Logo mit "Hotel" und dem Namen auf getrennten Zeilen), nur zur Hälfte erkannt. Beides jetzt korrekt erfasst.

## Version 1.17.55 Build 140 (Dezember 2026)

- **Geändert: Fahrtenbuch Plus statt Pro für GPS-light, Kurzbefehl- und iBeacon-Automatik** – GPS-light, die Kurzbefehl-Bluetooth-Automation, die iBeacon-Automatik sowie der eigenständige Fahrtenbuch-Export (CSV/PDF) benötigen jetzt Fahrtenbuch Plus statt Pro, passend zur Fahrtenbuchmodus-Monetarisierung. Der bisher komplett ungeprüfte automatische und manuelle GPS-Start über CarPlay ist jetzt wie der manuelle Start in der App an Pro gebunden.
- **Fix: Verpflegungspauschale ab 24 Std. ohne Hoteleintrag** – Ohne passenden Übernachtungseintrag hat die App bei einer Abwesenheit über 24 Stunden unabhängig von der Stundenzahl immer nur den einfachen Tagessatz angesetzt, statt volle Tage mit dem vollen Tagessatz zu berücksichtigen. Jetzt korrekt mit vollen Tagessätzen plus angebrochenem Rest gerechnet.
- **Fix: Über "Gesamtzeit manuell eingeben" erfasste Verpflegungseinträge verloren beim Bearbeiten ihre Dauer** – Öffnete man einen so erfassten Eintrag erneut, sprang die App in den normalen Beginn-Ende-Modus zurück, der nur mit Uhrzeiten ohne Datum rechnet – beim erneuten Speichern wurde die tatsächliche Dauer dadurch unbemerkt auf die reine Uhrzeitdifferenz zusammengestutzt. Der manuelle Modus wird jetzt beim Öffnen automatisch erkannt und wiederhergestellt.
- **Neu: Nachträgliche Bearbeitung von Verpflegungseinträgen sichtbar markiert** – Einträge lassen sich weiterhin jederzeit nachträglich bearbeiten, zeigen danach aber ein "bearbeitet am" mit Datum in der Liste an.
- **Neu: Adressermittlung für GPS-light-Fahrten** – GPS-light erfasst bei Start und Ziel bereits einen echten Standort-Fix, der bisher ungenutzt blieb – Fahrten standen deshalb immer bei "Startort"/"Zielort". Die Adresse wird jetzt nach dem Speichern als Kür nachgetragen, mit Zeitlimit und eigener Background-Task, damit eine stille Automation das nicht verhindert.
- **Fix: Kurzbefehl-Stopp ohne Adresse bei stiller Automation** – Der normale (nicht GPS-light) Kurzbefehl-Stopp hatte im Gegensatz zu den anderen Automation-Pfaden keine Background-Task-Absicherung für den nachträglichen Adress-Nachtrag. Bei einer stillen Automation ohne Bildschirm konnte iOS den Prozess beenden, bevor das Zeitlimit für das Geocoding erreicht wurde, sodass Start-/Zielort auf den Platzhaltern stehen blieben, obwohl die Fahrt selbst korrekt gespeichert war.

## Version 1.17.55 Build 137 (Dezember 2026)

- **Fix: GPS-Fahrt im Stau fälschlich unterbrochen** – Dauerte ein Stillstand (z. B. im Stau) länger als 5 Minuten, konnte eine automatische Automation (CarPlay/Kurzbefehl/iBeacon) die Fahrt zwischenzeitlich fälschlich beenden und neu starten, obwohl sich das Fahrzeug nicht bewegt hatte – es entstand eine zusätzliche 0-km-Fahrt mit Platzhaltern statt echter Adresse. Zwei getrennte Ursachen behoben: automatisch erfasste Fahrten werden jetzt auch über eine Lücke von bis zu einer Stunde hinweg zu einer Fahrt zusammengeführt, wenn Start- und Endposition eng beieinanderliegen; und bei Stillstand wird jetzt die tatsächlich ermittelte Adresse für Start und Ziel eingetragen, statt das Ziel als Platzhalter leer zu lassen.

## Version 1.17.54 Build 136 (Dezember 2026)

- **Neu: Fahrtenbuch Plus als eigenes Abo** – Der Fahrtenbuchmodus (Kilometerstand, Änderungsprotokoll, Hashkette) ist jetzt ein eigenes Abo "Fahrtenbuch Plus" (1,99 €/Monat oder 19,99 €/Jahr), unabhängig vom einmaligen Pro-Kauf. Pro deckt weiterhin GPS-Aufzeichnung, Export, Backup und CarPlay ab, aber nicht mehr den Fahrtenbuchmodus. Wer Pro bereits vor dem 21. Dezember 2026 gekauft hat, behält den Fahrtenbuchmodus unverändert und braucht kein zusätzliches Abo.

## Version 1.17.54 Build 134 (Dezember 2026)

- **Neu: Geschäftsfahrt mit privater Unterbrechung korrekt erfassen** – Eine Geschäftsfahrt, die durch einen privaten Abstecher unterbrochen wird, muss laut Rechtslage als drei getrennte Fahrtenbuch-Einträge mit jeweils eigenem Kilometerstand erfasst werden, nicht als eine Zeile mit geschätztem Privatanteil. Neuer geführter Dialog „Fahrt mit privater Unterbrechung" (über das Menü in der Fahrten-Liste) führt durch alle drei Etappen (Hinfahrt geschäftlich, private Unterbrechung, Weiterfahrt geschäftlich) und legt am Ende automatisch drei zusammenhängende Fahrten mit fortlaufendem Kilometerstand an. Die alte „Gemischt"-Auswahl im normalen Fahrt-Formular ist für neue Fahrten entfernt, bereits bestehende Gemischt-Fahrten bleiben unverändert sichtbar, bearbeitbar und im Export wie bisher.
- **Fix: Betragsanzeige in der Fahrten-Liste bei Privat-/Gemischt-Fahrten überhöht** – Zeilenbetrag und die Summe in der Kopfkarte rechneten mit der vollen Fahrtstrecke statt nur mit dem geschäftlichen Anteil. Export, Statistik und die eigentliche Erstattungssumme waren davon nicht betroffen, nur diese beiden Anzeigen.
- **Fix: Jahresstatistik zählte Privat-Kilometer bei stornierten Fahrten falsch** – Die Aufteilung in geschäftlich/privat in der Jahres-Übersicht bildete den Privatanteil als Rest aus der Gesamtstrecke, die stornierte Fahrten mitzählte, während der geschäftliche Anteil sie korrekt ausschloss. Dadurch landete bei einer stornierten Privat-/Gemischt-Fahrt deren volle Strecke fälschlich im Privatanteil.

## Version 1.17.54 Build 133 (Dezember 2026)

- **Fix: iBeacon-Automatik beendete Fahrt fälschlich an der Ampel** – Nach Verlassen der Beacon-Reichweite wurde bisher nach einer festen Gnadenfrist von 25 Sekunden gestoppt. iOS drosselt das Bluetooth-Scannen im Hintergrund aber gerade dann stärker, wenn das Gerät als stillstehend erkannt wird, also ausgerechnet im Stand an einer Ampel, nicht beim Fahren. Dadurch konnte der Beacon länger als 25 Sekunden nicht erkannt werden, obwohl man die ganze Zeit im Auto saß, und die Fahrt wurde fälschlich beendet. Jetzt wird nach Verlassen der Region zunächst anhand eines echten Standort-Fixes geprüft, ob tatsächlich schon mehr als 100 Meter Abstand zum Fahrzeug besteht, bevor gestoppt wird. Erst wenn auch nach 3 Minuten kein größerer Abstand festgestellt werden kann, wird als Sicherheitsnetz trotzdem gestoppt.

## Version 1.17.54 Build 132 (Dezember 2026)

- **Fix: Zeitnähe-Prüfung erkannte spät nachgetragenen Fahrtzweck nicht** – Bei automatisch erfassten Fahrten (CarPlay, Kurzbefehl, iBeacon, GPS-light, Apple Watch) wird der Datensatz selbst sofort bei Fahrtende angelegt, nur der Fahrtzweck darf laut Rechtslage bis zu 7 Tage nachträglich eingetragen werden. Die Zeitnähe-Prüfung verglich bisher nur den Anlage-Zeitpunkt des Datensatzes mit der Frist, nicht aber, wann der Zweck selbst nachgetragen wurde. Wird der Zweck einer automatisch erfassten Fahrt erst nach Ablauf der 7 Tage eingetragen, wird das jetzt ebenfalls als verspätet erkannt und in Anzeige und Export vermerkt.
- **Hinweis zu Verpflegungspauschale ergänzt** – Beim Schalter für Abfahrt-/Ankunftszeiten im Fahrtenbuchmodus (Einstellungen → Fahrtenbuchmodus) wird jetzt erklärt, dass diese Uhrzeiten zwar fürs Fahrtenbuch selbst nicht vorgeschrieben sind, aber für eine zusätzlich geltend gemachte Verpflegungspauschale gebraucht werden.

## Version 1.17.54 Build 131 (Dezember 2026)

- **Neu: Kurze Zwischenstopps werden automatisch zusammengeführt** – Bei automatisch erfassten Fahrten (CarPlay, Kurzbefehl, iBeacon, GPS-light, Apple Watch) wurde bisher für jede Unterbrechung eine eigene Mini-Fahrt gespeichert, etwa bei mehreren kurzen Halten hintereinander (z. B. Brief in verschiedene Briefkästen werfen). Beginnt eine neue automatische Fahrt innerhalb von 5 Minuten nach dem Ende der vorherigen, werden beide jetzt automatisch zu einer Fahrt zusammengeführt, solange die vorherige noch nicht überprüft (Zweck eingetragen) wurde.

## Version 1.17.54 Build 130 (Dezember 2026)

- **Neu: Nähe-Prüfung für iBeacon-Automatik** – Zusätzlicher, optionaler Schalter unter Einstellungen → iBeacon-Automatik für Fälle, in denen der Beacon auch bei minimaler Sendeleistung noch über die Autogrenzen hinaus erkannt wird (z. B. Auto direkt vor dem Haus). Ist die Nähe-Prüfung aktiviert, wird beim Betreten der Beacon-Reichweite zunächst kurz geprüft, ob sich das iPhone wirklich in unmittelbarer Nähe befindet, bevor überhaupt auf Bewegung gewartet wird.

## Version 1.17.54 Build 129 (Dezember 2026)

- **Neu: iBeacon-Automatik** – Für Autos ohne CarPlay kann jetzt zusätzlich zur Bluetooth-Kurzbefehl-Automation ein Batterie-iBeacon im Auto Fahrten automatisch starten/stoppen. Einrichtung unter Einstellungen → iBeacon-Automatik (UUID, optional Major/Minor). Gestartet wird erst, wenn nach dem Einsteigen auch tatsächlich Bewegung gemessen wird, bloßes Vorbeigehen oder Kofferraum beladen löst keine Fahrt aus. Nach dem Verlassen der Beacon-Reichweite wird mit kurzer Gnadenfrist gestoppt, damit ein kurzes Signal-Flackern keine laufende Fahrt vorzeitig beendet. Läuft parallel zu CarPlay und Bluetooth-Kurzbefehl, ohne sich gegenseitig zu stören.

## Version 1.17.54 Build 128 (Dezember 2026)

- **Fix: Stornierte/gelöschte Fahrten konnten durch eine Automation wieder auftauchen** – Kurzbefehle, CarPlay und die Apple-Watch-Verbindung speichern Fahrten direkt in die geteilten App-Daten, unabhängig von der Haupt-App. Lief kurz nach einem Stornieren/Löschen in der App noch eine weitere Automation (z. B. erneute Bluetooth-Verbindung), konnte deren Schreibvorgang den gerade erst aktualisierten Stand überschreiben und die eigentlich entfernte Fahrt wieder erscheinen lassen. Alle Schreibzugriffe auf die Fahrten sind jetzt über eine prozessübergreifende Sperre mit Zusammenführung abgesichert, sodass sich unabhängige Änderungen nicht mehr gegenseitig verlieren können.

## Version 1.17.54 Build 127 (Dezember 2026)

- **Fix: Phantom-Fahrten bei GPS-light durch reine Bluetooth-Blips** – Verband sich das Auto kurz mit dem Handy, ohne dass tatsächlich gefahren wurde (z. B. kurzzeitiger Verbindungsabbruch im Stand), speicherte GPS-light trotzdem eine Mini-Fahrt mit GPS-Rauschen als Strecke. Fahrten unter 100 Metern Luftlinie werden jetzt gar nicht erst gespeichert.
- **Fix: Änderungsgrund beim Nachtragen über mehrere Durchgänge** – Wurden Kilometerstand und Zweck einer automatisch erfassten Fahrt in getrennten Bearbeiten-Durchgängen nachgetragen (z. B. erst der Kilometerstand, später separat der Zweck), verlangte der zweite Durchgang fälschlich einen Änderungsgrund, obwohl noch kein bereits vollständiger Wert geändert wurde. Jetzt entfällt der Änderungsgrund, solange noch Pflichtfelder fehlten.

## Version 1.17.54 Build 126 (Dezember 2026)

- **Neu: Abfahrt-/Ankunftszeiten im Fahrtenbuchmodus optional** – Standardmäßig zählen im Fahrtenbuchmodus nur die Kilometer, keine Uhrzeiten (weder in der Liste noch im Formular). Wer die Uhrzeiten trotzdem erfassen möchte, kann das jetzt über einen neuen Schalter in Einstellungen → Fahrtenbuchmodus wieder einschalten.

## Version 1.17.54 Build 125 (Dezember 2026)

- **Fix: Gesamtstunden im Fahrtenbuchmodus stark überhöht** – Im Fahrtenbuchmodus wurde die Abwesenheitszeit bisher als durchgehende Spanne von der frühesten Fahrt bis zum spätesten Arbeitsende des ganzen Tages berechnet. Gab es am selben Tag mehrere, zeitlich nicht zusammenhängende Fahrten (z. B. eine Fahrt am Vormittag, unabhängig von einer Abendschicht), wurde die Lücke dazwischen fälschlich mitgezählt und die Gesamtstunden damit deutlich zu hoch angezeigt. Jetzt wird in beiden Modi einheitlich die Summe der einzelnen Arbeits- und Fahrzeiten gebildet, ohne automatische Lückenüberbrückung.
- **Fix: Uhrzeiten im Fahrtenbuchmodus-Formular** – Im Fahrtenbuchmodus zählen für diese Nutzer nur die Kilometer, keine Uhrzeiten (die Fahrten-Liste blendete Abfahrt/Ankunft schon bisher aus). Im Bearbeiten-/Neu-Formular standen die Uhrzeit-Felder „Abfahrt"/„Ankunft" aber weiterhin da. Sie sind jetzt im Fahrtenbuchmodus ebenfalls ausgeblendet; bereits vorhandene Uhrzeiten (z. B. von GPS-Fahrten) bleiben beim Bearbeiten unverändert erhalten, nur eben nicht mehr angezeigt oder neu abgefragt.

## Version 1.17.54 Build 123 (Dezember 2026)

- **Neu: GPS-light für automatische Fahrten** – Neue Einstellung unter GPS / CarPlay: Bei automatisch gestarteten Fahrten (CarPlay-Verbindung oder Kurzbefehl-Automation) wird nur noch ein Standort bei Start und einer bei Ziel erfasst, die Strecke ergibt sich als Luftlinie dazwischen, statt durchgehend aufgezeichnet zu werden. Das ist zuverlässiger und akkuschonender, besonders bei reiner Bluetooth-Automation ohne CarPlay, allerdings ohne aufgezeichnete Route. Manuelles Starten über die Fahrten-Liste bleibt wie bisher die volle, durchgehende Aufzeichnung.

## Version 1.17.54 Build 122 (Dezember 2026)

- **Neu: Gemischte Fahrten (geschäftlich und privat in einer Fahrt)** – Bei der Fahrtart steht jetzt neben „Geschäftlich" und „Privat" auch „Gemischt" zur Verfügung, etwa für einen Umweg mit privatem Zwischenstopp. Dabei wird der private Kilometeranteil eingegeben, der geschäftliche Anteil ergibt sich automatisch als Rest, zusammen mit einer Begründung der Aufteilung. Die Kilometerpauschale, die Verpflegungspauschale-Berechtigung, die Statistik sowie der PDF- und CSV-Export berücksichtigen den geschäftlichen Anteil korrekt und weisen die Aufteilung nachvollziehbar aus.

## Version 1.17.54 Build 121 (Dezember 2026)

- **Neu: Prüfexport des Änderungsprotokolls erweitert** – Der CSV-Export des Änderungsprotokolls (normal und Fahrtenbuch) enthält jetzt zusätzlich den vorangegangenen Hash jedes Eintrags sowie die vollständigen RFC-3161-Zeitstempel-Tokens beider Zeitstempeldienste (freetsa.org und DFN), statt nur „vorhanden/fehlt". Damit lässt sich die Hashkette und ihre Zeitstempel auch ohne die App selbst nachprüfen. Zusätzlich wird im normalen CSV-Export jetzt die vollständige Geräte-Signatur statt nur der ersten 16 Zeichen exportiert.
- **Neu: Verfahrensdokumentation für den Fahrtenbuchmodus** – Neues technisches Dokument für Steuerberater und Betriebsprüfer, das die Hashkette, die gerätegebundene Signatur, die externen Zeitstempel und die Prüfbarkeit des Änderungsprotokolls beschreibt (siehe Homepage/Hilfe).

## Version 1.17.54 Build 120 (Dezember 2026)

- **Geändert: CSV-Export zeigt jetzt zuerst eine Vorschau** – Genau wie beim PDF-Export öffnet sich nach der Zeitraumwahl zuerst eine Vorschau des CSV-Inhalts, aus der dann über „Teilen/Exportieren" geteilt oder gespeichert werden kann, statt direkt das Teilen-Menü zu öffnen.

## Version 1.17.54 Build 119 (Dezember 2026)

- **Fix: CSV-Export ohne Zeitraum-Auswahl, exportierte nur aktuellen Tag** – Anders als beim PDF-Export gab es beim CSV-Export (sowohl normal als auch Fahrtenbuch) keine Möglichkeit, einen Zeitraum auszuwählen – exportiert wurde immer nur, was der aktuell im Dashboard eingestellte Zeitfilter zeigt, der stets an „heute" verankert ist. Ein vergangener Monat ließ sich dadurch nicht exportieren, das Änderungsprotokoll war dabei trotzdem immer vollständig enthalten. CSV-Export öffnet jetzt genau wie PDF zuerst ein Sheet zur Auswahl von Tag/Monat/Jahr.

## Version 1.17.54 Build 118 (Dezember 2026)

- **Neu: Letzte zwischengespeicherte Position schließt die Startlücke bei automatischem GPS-Start** – Zwischen dem Auslösen von „GPS-Fahrt starten" (per Kurzbefehl oder CarPlay) und dem ersten frischen GPS-Fix können einige Sekunden vergehen, in denen das Auto bereits fährt – diese Strecke wurde bisher nicht mitgezählt. Jetzt wird die von CoreLocation zwischengespeicherte letzte Position als Startpunkt übernommen, sofern sie nicht älter als 2 Minuten und ausreichend genau ist; der erste echte Live-Fix zählt die Strecke dann von dort weiter, statt eine Lücke zu lassen. Ist der zwischengespeicherte Wert zu alt oder zu ungenau, wird er verworfen und wie bisher erst beim ersten Live-Fix gestartet.

## Version 1.17.54 Build 117 (Dezember 2026)

- **Neu: Start-/Zielort per Kurzbefehl wieder automatisch ermittelt (ohne Risiko fürs Speichern)** – Die Fahrt wird weiterhin zuerst sofort mit den Kilometern gespeichert, danach wird die Adresse mit einem kurzen Zeitlimit im Hintergrund nachträglich ergänzt. Klappt das nicht schnell genug (z. B. schlechter Empfang), bleiben Start-/Zielort als Platzhalter stehen und lassen sich im Bearbeiten-Sheet nachtragen – die Kilometer sind davon nie betroffen.

## Version 1.17.54 Build 116 (Dezember 2026)

- **Neu: Automatischen GPS-Start per Kurzbefehl umschalten** – Neue Kurzbefehle-Aktion „Automatischen GPS-Start umschalten" schaltet die Einstellung „GPS bei CarPlay-Verbindung automatisch starten" direkt per Kurzbefehl an/aus, z. B. für eine eigene Automation, die das nur werktags aktiviert.
- **Hinweis ergänzt: Auch andere Auslöser als Bluetooth möglich** – „GPS-Fahrt starten"/„stoppen" sind normale Kurzbefehle-Aktionen und funktionieren mit jedem Automations-Auslöser (WLAN, Ankunft/Verlassen eines Orts, NFC-Tag), nicht nur mit Bluetooth.

## Version 1.17.54 Build 115 (Dezember 2026)

- **Fix: Längere GPS-Fahrten per Kurzbefehl gingen komplett verloren** – Start und Stopp wurden laut Kurzbefehle-Protokoll beide ausgeführt, trotzdem wurde keine Fahrt gespeichert. Ursache: Bei einer längeren Fahrt beendet iOS den Hintergrundprozess irgendwann und startet ihn beim Stopp-Kurzbefehl neu – die neue Prozessinstanz kennt die zwischenzeitlich gefahrene Strecke nicht mehr und hatte das bisher als „keine aktive Aufzeichnung" gewertet und verworfen. Die laufend mitgeschriebenen Kilometer- und Startzeit-Werte werden jetzt in diesem Fall zur Wiederherstellung genutzt, statt die Fahrt stillschweigend zu verlieren (ohne Route/Adresse, aber mit korrekten Kilometern). Gleiche Absicherung jetzt auch für CarPlays automatischen Stopp beim Trennen.

## Version 1.17.54 Build 114 (Dezember 2026)

- **Fix: Kurzbefehl-Stopp per Automation blieb ohne Wirkung, Fahrt ging verloren** – Per Bluetooth-Automation (ohne Bildschirm, keine Bestätigung) ausgelöst, brach der Stopp häufig ab, ohne die Fahrt zu speichern – manuell ausgeführt funktionierte er dagegen zuverlässig. Ursache: Die Adressermittlung (Reverse-Geocoding, eine Netzwerk-Abfrage) brauchte vermutlich länger, als das sehr knappe Hintergrund-Zeitfenster einer stillen Automation erlaubt, wodurch der Prozess vorher beendet wurde. Der Kurzbefehl-Stopp speichert die Fahrt jetzt ohne Geocoding sofort (Start-/Zielort als Platzhalter, später im Bearbeiten-Sheet ergänzbar) – dadurch bleiben Kilometer jetzt zuverlässig erhalten.
- **Fix: CarPlay startete GPS nicht mehr automatisch** – Blieb durch den obigen Bug die interne „Aufzeichnung läuft"-Markierung fälschlich gesetzt, blockierte das anschließend auch den automatischen GPS-Start beim Verbinden von CarPlay (manueller Start über den CarPlay-Button funktionierte weiterhin). Eine veraltete Markierung ohne zugehörige echte Aufzeichnung wird jetzt beim Verbinden erkannt und zurückgesetzt.

## Version 1.17.54 Build 113 (Dezember 2026)

- **Geändert: Automatische Pause entfernt, Kilometer jetzt immer bewegungsbasiert** – Die GPS-Aufzeichnung pausierte bisher automatisch nach 5 Minuten Stillstand und setzte automatisch fort, sobald wieder Bewegung erkannt wurde. Das hat ohne Bildschirm (reine Bluetooth-/Kurzbefehl-Nutzung) wiederholt zu Problemen geführt – mal blieb die Fahrt dauerhaft pausiert, mal unbeendet. Pause/Fortsetzen ist jetzt ausschließlich eine manuelle Aktion über die Pause-Taste in App und CarPlay. Gleichzeitig zählen Kilometer jetzt grundsätzlich nur noch bei tatsächlich erkannter Bewegung – GPS-Rauschen im Stand (z. B. an der Ampel oder beim Tanken) wird dadurch nicht mehr versehentlich als Strecke erfasst, unabhängig von der Standdauer.

## Version 1.17.54 Build 112 (Dezember 2026)

- **Fix: CarPlay-Trennen beendete pausierte Fahrten nie automatisch** – War die Fahrt beim Trennen von CarPlay gerade automatisch pausiert (Stillstand), wurde der automatische Stopp absichtlich übersprungen, damit nach kurzem Wiederverbinden mit „Weiter" fortgesetzt werden kann. Verbindet sich CarPlay aber gar nicht wieder, blieb die Fahrt dadurch dauerhaft unbeendet. Die Fahrt wird jetzt auch im pausierten Zustand nach der Gnadenfrist automatisch gestoppt und gespeichert, außer CarPlay verbindet sich rechtzeitig wieder.
- **Fix: Kurzbefehl-Stopp erzeugte leere 0-km-Fahrten** – Lief der App-Prozess seit dem Start nicht mehr (z. B. vom System im Hintergrund beendet), konnte die „Aufzeichnung läuft"-Markierung veraltet sein, obwohl in diesem Prozess nie wirklich aufgezeichnet wurde. Der Kurzbefehl „GPS-Fahrt stoppen" hat das bisher nicht erkannt und eine leere 0-km-Fahrt gespeichert. Das wird jetzt erkannt und die veraltete Markierung ohne Fahrt-Erzeugung zurückgesetzt.

## Version 1.17.54 Build 111 (Dezember 2026)

- **Fix: Nach 15 Minuten Pause ging die Fahrt verloren statt gespeichert zu werden** – Blieb die GPS-Aufzeichnung 15 Minuten durchgehend pausiert, hat die App bisher versucht, die Fahrt über eine Benachrichtigung zu speichern, die nur ankommt, wenn die App-Oberfläche gerade aktiv lief. Bei reiner Bluetooth-/Kurzbefehl-Nutzung ohne je geöffnete App ging die Fahrt dadurch verloren. Sie wird jetzt direkt gespeichert, genau wie beim CarPlay- oder Kurzbefehl-Stopp.

## Version 1.17.54 Build 110 (Dezember 2026)

- **Fix: Automatische Pause blockierte automatisches Fortsetzen** – Pausierte die GPS-Aufzeichnung automatisch nach 5 Minuten Stillstand, wurde die anschließende Bewegung nie erkannt, weil der dafür nötige Code durch eine zu früh greifende Prüfung nie erreicht wurde. Ohne CarPlay (z. B. bei reiner Bluetooth-Automation ohne CarPlay) gibt es während der Fahrt keine Möglichkeit, manuell fortzusetzen – die Aufzeichnung blieb dadurch dauerhaft pausiert. Bewegung wird jetzt auch im pausierten Zustand erkannt und setzt automatisch fort.

## Version 1.17.54 Build 109 (Dezember 2026)

- **Fix/Diagnose: Keine Fahrt bei Kurzbefehl-Start ohne App-Öffnen** – Läuft „GPS-Fahrt starten" komplett im Hintergrund (App nicht geöffnet), verlängert ein kurzes Hintergrund-Zeitfenster jetzt die Zeit für den ersten GPS-Fix, bevor der Prozess beendet werden könnte. Zusätzlich protokollieren beide Kurzbefehle-Aktionen jetzt Start/Stopp/Kilometer im Protokoll (Einstellungen → Protokoll anzeigen) zur weiteren Fehlersuche, falls das Problem weiterhin auftritt.
- **Fix: Per CarPlay/Kurzbefehl gespeicherte Fahrt erschien erst nach Neustart** – War die App bereits geöffnet (im Vorder- oder Hintergrund), tauchte eine automatisch gestoppte und gespeicherte GPS-Fahrt in der Liste erst nach komplettem Neustart der App auf. Die Fahrtenliste wird jetzt bei jedem Wechsel in den Vordergrund automatisch neu geladen.

## Version 1.17.54 Build 108 (Dezember 2026)

- **Fix: Kurzbefehle-Aktionen öffneten die App** – „GPS-Fahrt starten" und „GPS-Fahrt stoppen" gaben einen Sprach-/Bestätigungshinweis zurück, den iOS beim automatischen Ausführen mit einer bestätigungspflichtigen Anzeige samt App-Öffnen quittierte. Beide Aktionen laufen jetzt vollständig stumm im Hintergrund, ohne App-Öffnen oder Bestätigung.

## Version 1.17.54 Build 107 (Dezember 2026)

- **Fix: Kontroll-Sheet erschien nicht bei laufender App** – Lief die App bereits (im Vorder- oder Hintergrund), als CarPlay oder ein Kurzbefehl eine GPS-Fahrt automatisch gestoppt hat, wurde die Fahrt zwar korrekt gespeichert, aber beim Suchen für das Kontroll-Sheet noch der veraltete Fahrten-Stand im Speicher verwendet – das Sheet blieb aus, die Fahrt erschien erst nach einem kompletten Neustart der App. Der Fahrten-Stand wird jetzt vor der Suche neu geladen.

## Version 1.17.54 Build 106 (Dezember 2026)

- **Neu: GPS-Fahrt per Kurzbefehl starten/stoppen** – Zwei neue Kurzbefehle-Aktionen „GPS-Fahrt starten" und „GPS-Fahrt stoppen" lösen die automatische GPS-Streckenaufzeichnung aus – auch in Fahrzeugen ohne CarPlay, z. B. per Automation beim Verbinden/Trennen der Bluetooth-Freisprecheinrichtung des Autos.
- **Fix: Kontrolle automatisch gestoppter GPS-Fahrten im Fahrtenbuchmodus** – Im Fahrtenbuchmodus öffnet sich jetzt auch nach einem automatischen GPS-Stopp (CarPlay-Trennen oder Kurzbefehl) zuverlässig das Bearbeiten-Sheet zur Kontrolle – auch dann, wenn die App beim automatischen Stopp komplett geschlossen war. Ohne Fahrtenbuchmodus wird die Fahrt weiterhin ohne Rückfrage direkt gespeichert.

---

## Version 1.17.53 Build 104 (Dezember 2026)

- **Neu: Eigenständiger Fahrtenbuch-Export (PDF & CSV)** – Im Fahrtenbuchmodus gibt es jetzt einen eigenen Export, der ausschließlich das Fahrtenbuch enthält (Datum, Von/Nach mit Adresse, Kunde, Anlass/Zweck, Kilometerstand Start/Ende, gefahrene km, geschäftlich/privat, Zeitstempel der Ersterfassung), inklusive Anhang mit dem vollständigen Änderungsprotokoll der Fahrten – getrennt von der kombinierten Reisekostenabrechnung, ohne Euro-Beträge.
- **Neu: Kunde / Geschäftspartner** – Im Fahrt-Formular lässt sich jetzt optional ein Kunde bzw. Geschäftspartner erfassen. Das Feld erscheint auch als eigene Spalte im Fahrtenbuch-Export.
- **Neu: CarPlay – automatisches Stoppen der GPS-Aufzeichnung** – Trennt sich CarPlay während einer laufenden GPS-Fahrt, wird nach einer kurzen Gnadenfrist (15 Sekunden, gegen kurze Verbindungsabbrüche) automatisch gestoppt, geocodiert und als Fahrt gespeichert – ganz ohne dass das Telefon dafür entsperrt oder die App geöffnet werden muss. Beim nächsten Öffnen der App öffnet sich wie bisher das Bearbeiten-Sheet zur Kontrolle.
- **Fehlerbehebung: Backup enthielt kein Änderungsprotokoll** – Das Backup (Einstellungen → Backup) sicherte bisher nur die Fahrten und übrigen Daten, nicht aber das Änderungsprotokoll des Fahrtenbuchmodus (Hash-Kette, Signaturen, Zeitstempel). Beim Wiederherstellen eines Backups auf einem anderen Gerät ging dadurch die komplette Nachvollziehbarkeits-Historie verloren. Backups ab sofort mit Änderungsprotokoll; ältere Backups lassen sich weiterhin einspielen, die bestehende Historie bleibt dabei erhalten.
- **Neu: Kettenprüfung des Änderungsprotokolls** – Die Hash-Kette des Fahrtenbuchmodus wird jetzt tatsächlich nachgerechnet, nicht nur beim Anlegen gebildet: Der Fahrtenbuch-Export (PDF & CSV) zeigt beim Erstellen eine automatische Prüfung „Kette und Signaturen unverändert" bzw. warnt, ab welchem Eintrag die Kette unterbrochen ist.
- **Neu: Signaturen sind jetzt überprüfbar** – Jeder Änderungseintrag speichert künftig den öffentlichen Schlüssel, mit dem er signiert wurde, mit. Die Signatur lässt sich damit erstmals tatsächlich verifizieren (vorher gab es nur die Signatur selbst, aber keine Möglichkeit, sie zu prüfen).
- **Neu: Zweiter, unabhängiger Zeitstempel-Anbieter** – Neben freetsa.org wird jetzt zusätzlich beim DFN-Verein (Deutsches Forschungsnetz) ein RFC-3161-Zeitstempel angefragt. Fällt ein Anbieter aus, bleibt die zeitliche Verankerung über den anderen bestehen.
- **Fehlerbehebung: Zeitstempel-Rundung im Backup** – Das Backup rundete Datumswerte beim Speichern auf volle Sekunden, wodurch die Kettenprüfung nach einer Wiederherstellung fälschlich eine Manipulation gemeldet hätte. Zeitstempel werden jetzt mit voller Genauigkeit gesichert.

---

## Version 1.17.53 Build 101 (Dezember 2026)

- **Verbesserung: CarPlay-Dashboard** – Zeigt jetzt echte Icons statt Emoji-Text (Auto, €-Zeichen, Geschwindigkeit, Standort, Uhr). GPS starten/Pause/Stoppen sitzen als kleine, farbige Zeilen unten in der Liste (grün/orange/rot) statt als Buttons oben in der Navigationsleiste.
- **Fehlerbehebung: Änderungsgrund beim Nachtragen des Kilometerstands** – Beim erstmaligen Nachtragen des Kilometerstands einer GPS-Fahrt (Fahrtenbuchmodus) wurde fälschlich ein Änderungsgrund verlangt, bevor die daraus berechneten km übernommen werden konnten. Das ist kein nachträgliches Ändern einer bestehenden Angabe, sondern das erstmalige Ausfüllen eines Pflichtfelds – der Änderungsgrund ist jetzt nur noch bei echten späteren Änderungen Pflicht.
- **Verbesserung: GPS-Schätzung erkennbar** – Solange der Kilometerstand beim Nachtragen einer GPS-Fahrt noch nicht vollständig eingetragen ist, zeigt das km-Feld jetzt den Hinweis „Aus GPS geschätzt – wird nach Eingabe des Kilometerstands korrigiert" an, statt wie ein bereits feststehender Wert zu wirken.

---

## Version 1.17.51 Build 97 (November 2026)

- **Fehlerbehebung: Kilometerstand bei GPS-Fahrten** – Der Tachostand-Vorschlag aus der letzten Fahrt wurde beim Nachtragen einer GPS-Fahrt (Fahrtenbuchmodus) bisher nicht übernommen, nur beim manuellen Anlegen. Jetzt auch dort.
- **Neu: Nur km zählen im Fahrtenbuchmodus** – Uhrzeiten von Fahrten werden im Fahrtenbuchmodus nicht mehr angezeigt (Fahrten-Liste, Arbeitszeit & Spesen) – für dieses Nutzerprofil zählt nur der Kilometerstand. Für alle anderen Nutzer bleibt die Zeitanzeige unverändert.
- **Neu: Kilometerstand ↔ km automatisch berechnen** – Sind Start- und Ende-Kilometerstand beide eingetragen, werden die km automatisch daraus berechnet. Ist nur der Start-Kilometerstand bekannt, wird umgekehrt der Ende-Kilometerstand aus den eingegebenen km berechnet.
- **Neu: Hardware-gesicherte Hash-Kette** – Jeder Änderungsprotokoll-Eintrag wird zusätzlich mit einem geräte­gebundenen Schlüssel (Secure Enclave) signiert. Ein Rollback-Schutz erkennt, wenn ein altes Backup eingespielt wurde.
- **Neu: Externe Zeitstempel** – Jeder neue Eintrag bekommt einen amtlichen Zeitstempel von einer unabhängigen externen Zeitstempelstelle, unabhängig von der Systemzeit des Geräts.
- **Neu: Tachostand-Kontinuität** – Beim Anlegen einer Fahrt wird der Start-Kilometerstand aus der letzten Fahrt vorgeschlagen; eine Abweichung muss begründet werden.
- **Neu: Pflicht-Änderungsgrund** – Das Bearbeiten einer Fahrt im Fahrtenbuchmodus verlangt jetzt einen Änderungsgrund.
- **Neu: Storno statt Löschen** – Eine Fahrt wird im Fahrtenbuchmodus beim Löschen nur noch storniert (durchgestrichen sichtbar in Liste, PDF, CSV), nicht mehr entfernt – zählt nicht mehr zur Erstattung.
- **Verbesserung: Export** – Der "Nachtrag > 7 Tage"-Hinweis ist jetzt auch im PDF-/CSV-Export sichtbar, nicht mehr nur in der App.
- **Fehlerbehebung: Arbeitszeit über Mitternacht** – Endete die Arbeitszeit erst nach 0 Uhr (z. B. 06:00–01:00), wurde die Dauer bisher auf 0 Stunden berechnet statt die tatsächliche (lange) Dauer zu erfassen. Jetzt korrekt.

---

## Version 1.17.49 Build 94 (November 2026)

- **Neu: Pflichtangaben im Fahrtenbuchmodus** – Kilometerstand und Fahrtzweck (bei geschäftlichen Fahrten) müssen jetzt ausgefüllt sein; fehlende Angaben werden in der Fahrtenliste als Hinweis markiert.
- **Neu: Arbeitsweg-Kennzeichnung** – Fahrten zwischen Wohnung und erster Tätigkeitsstätte lassen sich jetzt gesondert als „Wohnung – Arbeitsstätte" kennzeichnen statt als normale Privatfahrt.
- **Neu: GPS-Route im Fahrtenbuchmodus** – Bei GPS-Fahrten über iPhone und CarPlay wird jetzt die tatsächlich gefahrene Route aufgezeichnet und im Export ausgewiesen.
- **Neu: Änderungsprotokoll auch im CSV-Export** – Der CSV-Export enthält jetzt wie der PDF-Export den vollständigen Änderungsprotokoll-Anhang.
- **Neu: Zeitnähe-Hinweis** – Fahrten, die später als 7 Tage nach Fahrtende erfasst wurden, werden in der Liste markiert.
- **Änderung: Fahrtenbuchmodus ist PRO-Feature** – Der Fahrtenbuchmodus lässt sich jetzt nur mit Fahrtkosten Pro (Einmalkauf) aktivieren.
- **Neu: Fahrtenbuchmodus** – Neuer Schalter in den Einstellungen für die Fahrtenbuchmethode (Privatnutzung Betriebsfahrzeug): Kilometerstand-Felder bei Fahrten, unveränderliches, hash-verkettetes Änderungsprotokoll für alle Einträge (einsehbar in den Einstellungen, als Anhang im PDF-Export) und Abwesenheitszeit als durchgehende Spanne statt Summe der Einzelzeiten.
- **Neu: Km-Statistik Geschäftlich/Privat** – Die Statistik zeigt jährlich und monatlich jetzt zusätzlich die Aufteilung der gefahrenen Kilometer in geschäftlich/privat inklusive Prozentanteilen.
- **Neu: Manuelle Gesamt-Abwesenheitszeit** – Im Verpflegungs-Formular lässt sich die tägliche Abwesenheitszeit jetzt direkt als Gesamtstundenzahl eingeben (statt einzelner Fahrt-/Arbeitszeiten), die Verpflegungspauschale wird automatisch daraus berechnet.
- **Fehlerbehebung: Kilometerpauschale** – Übersicht, Statistik sowie PDF- und CSV-Export zählten private Fahrten bisher fälschlich zur Kilometererstattung. Jetzt zählen wie vorgesehen nur geschäftliche Fahrten (§ 9 EStG); private Fahrten bleiben zur Dokumentation sichtbar.
- **Fehlerbehebung: Kraftstoffkosten bei Apple-Watch-Fahrten** – Über die Apple Watch gestoppte Fahrten übernahmen die in den Einstellungen hinterlegten Standard-Werte für Kraftstoffpreis/-verbrauch nicht. Jetzt wie bei allen anderen Wegen (manuell, GPS am iPhone, Maps-Import) korrekt.
- **Fehlerbehebung: Spritdaten beim Bearbeiten** – Beim Bearbeiten einer Fahrt mit eigenen, von den aktuellen Einstellungen abweichenden Spritdaten (z. B. älterer Preis) wurden diese sofort durch die aktuellen Standard-Werte überschrieben. Jetzt bleiben die zur Fahrt gespeicherten Werte beim Öffnen erhalten; die Einstellungs-Standardwerte werden nur noch übernommen, wenn die Kraftstoffart aktiv im Formular gewechselt wird.
- **Fehlerbehebung: Spritdaten bei CarPlay und Siri** – GPS-Fahrten über CarPlay sowie per Siri-Kurzbefehl gestartete/gespeicherte Fahrten übernahmen die in den Einstellungen hinterlegten Standard-Werte für Kraftstoffpreis/-verbrauch nicht (CarPlay las zuvor aus der falschen Datenquelle). Jetzt wie bei allen anderen Wegen korrekt.

---

## Version 1.17.47 Build 87 (Oktober 2026)

- **Verbesserung: Tagesgruppierung** – Mehrere Arbeitszeit-Einträge am gleichen Tag werden jetzt als eine einzige Karte angezeigt. Aufgeklappt sind alle Einträge und alle Fahrten des Tages sichtbar.
- **Verbesserung: Abwesenheitszeit** – Die Abwesenheitszeit für die gesetzliche Verpflegungspauschale ist jetzt die Summe der einzelnen Zeiten (Arbeitszeit und Fahrten) und nicht mehr die Spanne zwischen frühester Abfahrt und spätester Rückkehr.
- **Neu: Toggle „Wochenendzulage berechnen"** – In den Einstellungen (Wochenend-/Feiertagszulage) lässt sich die Zulage per Schalter deaktivieren. Hinweis: Gesetzlich gibt es keine Wochenendzulage – nur wenn vertraglich vereinbart.
- **Neu: Toggle „Monteurszulage berechnen"** – In den Einstellungen (Monteurszulage) lässt sich die Zulage jetzt per Schalter komplett deaktivieren. Bei aktiver gesetzlicher Verpflegungspauschale können damit beide Berechnungen unabhängig gesteuert werden.
- **Neu: Toggle „Pauschale für Tage ohne Arbeitszeit"** – In den Einstellungen (Verpflegung → Gesetzlich) lässt sich einstellen, ob Fahrt-Tage ohne Arbeitszeiteintrag für die Verpflegungspauschale gewertet werden. Basis ist die Abwesenheitszeit (früheste Abfahrt bis späteste Rückkehr).
- **Verbesserung: Anzeige Fahrt-Tage** – Die „Gesamt"-Zeile in Fahrt-only-Einträgen zeigt jetzt „Abwesenheit X h" (die tatsächliche Basis für die Schwelle) statt der reinen Fahrtzeit.

---

## Version 1.17.46 Build 84 (Oktober 2026)

- **Fehlerbehebung: GPS-Fahrt nach Pause-Timeout nicht gespeichert** – Wird eine pausierte GPS-Fahrt nicht innerhalb von 15 Minuten fortgesetzt, beendet die App die Aufzeichnung automatisch. Die Fahrt wurde bisher verworfen und nicht in die Liste übernommen. Ab sofort wird sie automatisch gespeichert (mit Vermerk „GPS-Fahrt (auto)").

---

## Version 1.17.43 Build 80 (Oktober 2026)

- **Fehlerbehebung: Auslandspauschalen korrigiert** – Gegen das BMF-Schreiben vom 5. Dezember 2025 geprüft: Luxemburg (und damit der Satz für alle nicht gelisteten Länder) gilt jetzt 42 € / 63 € statt 31 € / 47 €, Schweiz – Genf 47 € / 70 € statt 44 € / 70 €, Weißrussland 14 € / 21 € statt 13 € / 20 €. Bereits gewählte Länder mit dem alten Satz werden einmalig angepasst; selbst geänderte Beträge bleiben unverändert.
- **Neu: Wiederkehrende Fahrten im Fahrtenlisten-Menü** – Wiederkehrende Fahrten sind jetzt direkt im ⋯-Menü der Fahrtenliste erreichbar.
- **Neu: Favoriten bearbeiten und entfernen** – In „Neue Fahrt" einen Favoriten nach rechts wischen oder lange drücken und „Bearbeiten" wählen (Von, Nach, Kilometer). Zum Entfernen nach links wischen oder lange drücken und „Entfernen" wählen.
- **Verbesserung: Favoriten** – Wird dieselbe Strecke erneut als Favorit gespeichert, aktualisiert die App nur den Kilometerwert, statt einen zweiten Favoriten anzulegen.
- **Fehlerbehebung: iCloud-Abgleich (Pro)** – Gelöschte Fahrten, Mahlzeiten/Arbeitszeiten, Übernachtungen, Fahrzeugkosten, Reisespesen und private Ausgaben kamen nach dem Abgleich mit einem anderen Gerät wieder zurück, und Änderungen an einem Eintrag (z. B. korrigierte Kilometer) kamen dort nicht an. Beides ist behoben: Löschungen und Änderungen gelten jetzt auf allen Geräten. Favoriten und Wiederkehrende Fahrten werden zusätzlich laufend abgeglichen (bisher nur einmalig hochgeladen); dieselbe Strecke auf mehreren Geräten wird zu einem Favoriten zusammengeführt. Beim Wiederherstellen eines Backups erhalten früher gelöschte Einträge neue IDs, damit sie erhalten bleiben.
- **Verbesserung: Backup** – Favoriten und Wiederkehrende Fahrten sind jetzt im Backup enthalten und werden beim Wiederherstellen zurückgespielt. Die Android-App übernimmt die Favoriten aus einem iPhone-Backup.
- **Neu: Android-Backup einspielen** – Eine Sicherung aus der Android-App lässt sich jetzt auch auf dem iPhone wiederherstellen (Gerätewechsel). Fahrten, Mahlzeiten, Übernachtungen, Kosten, Favoriten, Wiederkehrende Fahrten und Einstellungen werden übernommen.

---

## Version 1.17.43 Build 77 (Oktober 2026)

- **Neu: Hotel – Vom Arbeitgeber bezahlt** – Übernachtungen können als „AG bezahlt" markiert werden. Diese fließen nicht in die steuerliche Erstattung ein und werden im PDF entsprechend gekennzeichnet. Selbst bezahlte Kosten bleiben als Werbungskosten ansetzbar (Anlage N).
- **Fehlerbehebung: Gesetzliche Pauschale** – Arbeitszeit und Hin-/Rückfahrt werden jetzt korrekt für die 8h-Schwelle zusammengezählt. PDF zeigt Gesamtstunden und Tagtyp je Eintrag.
- **Fehlerbehebung: Zwischentage** – Tage zwischen An- und Abreise erhalten jetzt korrekt 28 € (voller Tag).
- **Fehlerbehebung: Wiederkehrende Fahrten** – Eintrag ist jetzt direkt im ⋯-Menü der Fahrtenliste erreichbar.

---

## Version 1.17.43 Build 75 (Oktober 2026)

- **Neu: Verpflegungspauschalen nach Steuerrecht (§ 9 Abs. 4a EStG)** – Neuer Modus „Gesetzlich" ergänzt den bisherigen Modus „Eigene Stufen". Inland 14 €/28 €, Schweiz 47/70 CHF, Ausland nach BMF-Tabelle.
- **Neu: Tagtypen** – Eintägig, Anreisetag, Abreisetag und Voller Tag (oder Automatisch nach Stunden). Hotel-Buchungen erkennen An-/Abreisetage automatisch.
- **Neu: Gestellte Mahlzeiten** – Frühstück (−20 %), Mittag und Abend (je −40 %) werden vom Tagessatz abgezogen.
- **Neu: Länderpicker Ausland** – 20 europäische Länder aus der BMF-Tabelle 2026 direkt im Formular und in den Einstellungen wählbar. Tages- und Volltag-Satz werden automatisch eingetragen. Nicht gelistete Länder → Luxemburg-Fallback (31 €/47 €).
- **Verbesserung: Nachtschicht** – Arbeitszeit über Mitternacht wird korrekt berechnet.

---

## Version 1.17.43 (7. Oktober 2026)

- **Neu: GPS-Pause** – Während der GPS-Aufzeichnung lässt sich die Fahrt jetzt manuell pausieren und fortsetzen – direkt über den neuen Pause-Button in der Aufzeichnungs-Ansicht. Die automatische Pause bei längerem Stillstand bleibt weiterhin aktiv.
- **Neu: Statistik – Wochentags-Verteilung** – Ein neues Balkendiagramm zeigt, an welchen Wochentagen am meisten gefahren wird.
- **Neu: Statistik – Jahresvergleich** – Der Monats-Chart zeigt jetzt aktuelles Jahr und Vorjahr als Doppelbalken nebeneinander.
- **Neu: Statistik – Ø km/Fahrt** – Viertes Kachel in der Jahres-Zusammenfassung mit der durchschnittlichen Fahrtlänge.
- **Neu: Suche – Bereichsfilter** – Fahrten und Einträge lassen sich jetzt nach km-Bereich und Betrag filtern.
- **Neu: Suche – Ortsvorschläge** – Im leeren Suchfeld erscheinen die häufigsten eigenen Orte als antippbare Chips.
- **Neu: Suche – Gefilterter Export** – Suchergebnisse lassen sich direkt als PDF exportieren, mit automatischer Zusammenfassung (Fahrten · km · €).
- **Neu: Lock Screen Widget** – Drei neue Widget-Größen für den Sperrbildschirm (Circular, Rectangular, Inline) zeigen die Monatserstattung auf einen Blick.
- **Neu: GPS-Probe** – Nicht-Pro-Nutzer können GPS einmalig kostenlos ausprobieren, bevor Pro freigeschaltet wird.
- **Verbesserung: Pro-Kaufscreen** – Neues Rendite-Argument direkt oben: Ø-Jahreserstattung vs. Einmalpreis.
- **Verbesserung: Backup** – Spritvorgaben (Kraftstoffart, Preise, Verbrauch) und Heimatadresse werden jetzt im Backup gesichert und beim Wiederherstellen automatisch eingetragen.

---

## Version 1.16.11 (18. Juni 2026)

- **Neu: Privat & Geschäftlich** – Jede Fahrt lässt sich jetzt als privat oder geschäftlich markieren. Die Übersicht trennt Zeiten für Arbeit und Privatfahrten sauber voneinander – die zugehörigen Berechnungen wurden überarbeitet und korrigiert.
- **Neu: Bedienungshilfen** – VoiceOver liest alle Karten, Fahrten, Buttons und Filter korrekt vor. Animationen respektieren die iOS-Einstellung „Bewegung reduzieren", Voice Control funktioniert für alle Elemente und Dynamic Type wird unterstützt. Neue Infoseite unter Einstellungen → Info → Bedienungshilfen.
- **Neu: Mac-Unterstützung** – Die App läuft als „Designed for iPad" auf Macs mit Apple Silicon (M1+, macOS 14+). Hinweise zu iPhone-spezifischen Funktionen (GPS, Live Activity, CarPlay) wurden in App und Hilfeseite ergänzt.
- **Verbesserung: CarPlay** – Stabilere Anzeige des Aufzeichnungsstatus im Fahrzeugdisplay.
- **Fehlerbehebung: GPS-Startzeit** – GPS-Fahrten starten jetzt mit der korrekten Uhrzeit.
- **Fehlerbehebung: Verpflegungspauschale** – Bei Heimfahrten gilt jetzt korrekt die halbe Pauschale statt der vollen – außer die Reise endet um 19:30 Uhr oder später, dann bleibt es bei der vollen Pauschale.
- **Fehlerbehebung: Arbeits- und Fahrzeit** – Berechnung der kombinierten Zeiten korrigiert.

---

## Version 1.15.1 (22. Mai 2026)

- **Neu: Watch – Durchschnittsgeschwindigkeit** – Die Watch zeigt während der GPS-Aufzeichnung jetzt zusätzlich zur aktuellen Geschwindigkeit auch die Durchschnittsgeschwindigkeit (⌀ km/h) in Echtzeit an.
- **Neu: Wiederkehrende Fahrten – Hauptmenü-Shortcut** – Wiederkehrende Fahrten sind jetzt direkt über das Menü (⋯) in der Fahrtenliste erreichbar — ohne eine neue Fahrt anlegen zu müssen.
- **Neu: iCloud-Sync für wiederkehrende Fahrten & Favoriten** – Beide Datentypen werden jetzt automatisch via iCloud zwischen Geräten synchronisiert und sicher gemergt.
- **Neu: Live Activity / Dynamic Island** – Die GPS-Aufzeichnung erscheint jetzt als Live Activity im Dynamic Island und auf dem Sperrbildschirm. Angezeigt werden: gefahrene Kilometer, vergangene Zeit und aktuelle Geschwindigkeit – in Echtzeit aktualisiert.
- **Neu: Wiederkehrende Fahrten** – Häufige Routen (Von/Nach/km) mit Wochentagen hinterlegen. Passende Routen erscheinen beim Anlegen einer neuen Fahrt automatisch als Vorschlag zum direkten Eintippen.
- **Neu: Watch – Hintergrund-GPS** – Die Apple Watch App zeichnet GPS-Strecken jetzt auch bei gesperrtem Display auf (WKExtendedRuntimeSession). Ein iPhone in der Nähe ist nicht mehr notwendig.
- **Neu: Watch – Live-Geschwindigkeit** – Die Watch zeigt während der GPS-Aufzeichnung die aktuelle Geschwindigkeit in km/h an.
- **Neu: Watch – Haptisches Feedback** – Start, Stopp und Fehler werden mit den nativen Watch-Vibrationen quittiert.
- **Neu: Watch – Heimatadresse als Schnellziel** – Die in den Einstellungen hinterlegte Heimatadresse erscheint als erstes Schnellziel auf der Watch.
- **Neu: Watch – Dynamische Favoriten** – Gespeicherte Favoriten aus der iPhone-App sind jetzt direkt als Schnellziele auf der Watch auswählbar.
- **Neu: Verpflegung Bilanz in Reisespesen** – Die Kategorie Verpflegung zeigt jetzt Ausgaben (rot) vs. Verpflegungspauschale (grün) und den Nettosaldo auf einen Blick.
- **Fehlerbehebung: Verpflegungsberechnung** – Die Vorschau der Verpflegungspauschale und der angezeigte Betrag basieren jetzt einheitlich auf den gleichen Zeiten (Abfahrtszeit der frühesten Fahrt des Tages).

---

## Version 1.14.5 (19. Mai 2026)

- **Fehlerbehebung: Google Maps Import** – Fahrten, die über das Teilen-Symbol in Google Maps importiert werden, werden jetzt korrekt gespeichert. Bisher ging die Route während des Startbildschirms verloren.
- **Verbesserung: Abwesenheitszeitberechnung** – Bei mehreren Fahrten am gleichen Tag wird die Gesamtabwesenheitszeit jetzt präziser ermittelt. Nur manuell eingetragene Fahrzeiten fließen in die Berechnung ein – keine automatischen Schätzungen mehr.
- **Kompatibilität: iOS 26** – Vollständige Unterstützung von iOS 26 (neue MapKit-API für GPS-Ortsbestimmung).
- **Intern** – Versionsnummern der App-Erweiterungen (Widget, Share Extension) korrigiert.

---

## Version 1.14.4

- **Neu: Apple Watch App** – Fahrten direkt vom Handgelenk starten und beenden, automatischer Import in die iPhone-App.
- **Neu: Home Screen Widget** – aktive Fahrt auf dem Home Screen im Blick.
- **Neu: CarPlay-Integration** – Fahrt-Status direkt im Fahrzeugdisplay.
- **Neu: GPS Stadt-Erkennung** – Ortsnamen statt vollständiger Adressen bei GPS-Fahrten.
- **Verbesserung** – Tankerkönig API-Anbindung aktualisiert und stabilisiert.
- **Verbesserung** – Backup- und Exportfunktion überarbeitet.

---

## Version 1.13.1

- **Neu: Integriertes Diagnoseprotokoll** – alle Nutzeraktionen werden lokal aufgezeichnet für einfachere Fehleranalyse.
- **Neu: Mehrsprachige Oberfläche** – App vollständig in DE/EN/PL/CZ verfügbar; Sprache unabhängig von der iPhone-Systemsprache wählbar.
- Fehlerbehebungen und Stabilitätsverbesserungen.

---

## Version 1.13.0

- **Neu: Elektro & Hybrid** – Neue Fahrzeugtypen mit kWh-basierter Verbrauchserfassung.
- **Neu: Collapsible Cards & Chip-Filter** – Übersicht mit aufklappbaren Karten und schnellen Kategorie-Filtern.
- **Neu: Wischgesten** – Frei konfigurierbar; Farbe und Aktion individuell wählbar.
- **Neu: Duplizieren** – Einträge per Wischen duplizieren für wiederkehrende Fahrten.
- **Neu: Lokales Backup** – Daten via Share Sheet exportieren und wiederherstellen, ohne Cloud.
- **Neu: Beleg-Import als PDF** – Zusätzlich zu Kamera und Fotobibliothek.
