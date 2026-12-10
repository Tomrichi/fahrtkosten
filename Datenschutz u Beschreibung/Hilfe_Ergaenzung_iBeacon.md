# Ergänzung für die Homepage-Hilfe: GPS-Fahrt automatisch per iBeacon starten/stoppen

Zum Einfügen in Hilfe_vX.md als eigener Abschnitt (z. B. direkt nach „GPS-Fahrt automatisch
starten/stoppen ohne CarPlay"), sowie als Ergänzung der FAQ. Stand: 2026-12-10, Build 136.

---

## GPS-Fahrt automatisch per iBeacon starten/stoppen

Für Fahrzeuge ohne CarPlay gibt es neben der Kurzbefehle-Automation über Bluetooth noch eine
zweite Möglichkeit: ein kleiner, batteriebetriebener **iBeacon-Sender** im Auto. Fahrtkosten
erkennt, wenn das iPhone in die Reichweite dieses Senders kommt bzw. sie wieder verlässt, und
startet bzw. stoppt die GPS-Aufzeichnung automatisch, zusätzlich zu einer eventuell schon
vorhandenen Bluetooth-Kurzbefehl-Automation. Beide Auslöser lassen sich parallel nutzen.

### Welchen iBeacon brauche ich?

Ein handelsüblicher, batteriebetriebener Bluetooth-iBeacon-Tag reicht aus, wie er unter
diesem Namen bei den gängigen Elektronikhändlern erhältlich ist. Worauf du beim Kauf achten
solltest:

- Der Sender muss im **Apple-iBeacon-Format** senden (nicht nur Eddystone oder ein
  herstellereigenes Format). Viele günstige Bluetooth-Tags senden ab Werk in einem anderen
  Format und lassen sich erst über die zugehörige Hersteller-App in den iBeacon-Modus
  umschalten, manche gar nicht. Am besten vorher in der Produktbeschreibung oder beim
  Hersteller nachfragen, ob „iBeacon-Modus" unterstützt wird.
- Die zugehörige Hersteller-App zeigt die **UUID** und meist auch **Major/Minor** des
  Beacons an, diese Werte brauchst du für die Einrichtung in Fahrtkosten.
- Eine Batterielaufzeit von mehreren Monaten bis Jahren ist üblich, ein Batteriewechsel ist
  bei den meisten Modellen selbst möglich.

Fahrtkosten selbst verkauft keine Hardware und übernimmt dafür auch keine Garantie, das bleibt
ein ganz normaler Elektronik-Kauf bei einem Händler deiner Wahl.

**Getestete Empfehlung:** Der **LinTech Bluetooth Smart Beacon** funktioniert nachweislich mit
Fahrtkosten, erhältlich als Batterie-Variante (kompakt, kein Kabel, Batterielaufzeit mehrere
Monate bis Jahre) oder als USB-Variante (dauerhaft über einen USB-Anschluss im Auto versorgt,
kein Batteriewechsel nötig). Beide Varianten senden ab Werk zunächst in einem
herstellereigenen Format und müssen einmalig über die zugehörige LinTech-App in den
„iBeacon"-Modus umgeschaltet werden, eine kurze Anleitung dazu liegt dem Beacon bei.

<!-- Amazon-Partnerlinks einfügen, sobald im Partnerprogramm angelegt: -->
- LinTech Bluetooth Smart Beacon, Batterie-Variante: [Partnerlink einfügen]
- LinTech Bluetooth Smart Beacon, USB-Variante: [Partnerlink einfügen]

*(Partnerlinks, kein eigener Verkauf: Fahrtkosten erhält bei einem Kauf über diese Links eine
kleine Provision, der Kauf selbst läuft über den Händler, nicht über Fahrtkosten.)*

### Einmalige Einrichtung

1. Beacon an einer festen, für den Innenraum des Autos gut erreichbaren Stelle anbringen (z. B.
   unter dem Sitz oder im Handschuhfach).
2. Mit der Hersteller-App des Beacons die **UUID** (und falls vorhanden Major/Minor) ablesen.
   Falls der Beacon nicht von sich aus im iBeacon-Format sendet, in der Hersteller-App auf
   „iBeacon-Modus" umstellen.
3. In Fahrtkosten unter **Einstellungen → iBeacon-Automatik** den Schalter **„iBeacon-Automatik
   aktivieren"** einschalten.
4. Die abgelesene **Beacon-UUID** eintragen, optional auch **Major** und **Minor**, falls dein
   Beacon mehrere Geräte unterscheidet.

<div class="note">Die iBeacon-Automatik benötigt den Standortzugriff „Immer erlauben"
(Einstellungen → Datenschutz → Ortungsdienste → Fahrtkosten), damit das Auto auch bei
beendeter App erkannt wird – das ist dieselbe Berechtigung, die auch für CarPlay und die
Kurzbefehle-Automation nötig ist.</div>

Gestartet wird nicht sofort beim Einsteigen, sondern erst, wenn nach dem Erkennen des Beacons
auch tatsächlich Bewegung gemessen wird, bloßes Vorbeigehen oder Kofferraum beladen löst also
keine Fahrt aus. Beim Verlassen der Beacon-Reichweite wartet die App vor dem Stoppen erst ab,
ob sich das iPhone wirklich vom Fahrzeug entfernt, ein kurzer Stopp an der Ampel oder im Stau
beendet die Fahrt also nicht vorzeitig.

### Nähe-Prüfung (optional)

Wird der Beacon auch deutlich außerhalb des Autos erkannt, zum Beispiel wenn er schon vom
Gehweg vor dem Haus aus sichtbar ist, lässt sich unter **Einstellungen → iBeacon-Automatik**
zusätzlich die **Nähe-Prüfung** aktivieren. Sie prüft vor der Bewegungsmessung kurz, ob sich
das iPhone wirklich in unmittelbarer Nähe des Beacons befindet, nicht nur irgendwo in
Reichweite. Hilft das nicht ausreichend, lässt sich bei den meisten Beacon-Modellen auch die
Sendeleistung (TX-Power) in der Hersteller-App reduzieren, damit die Reichweite von vornherein
enger auf den Innenraum des Autos begrenzt bleibt.

---

## Ergänzung für die FAQ

### Mein Auto hat kein CarPlay und keine Bluetooth-Freisprecheinrichtung – geht die automatische GPS-Aufzeichnung trotzdem?

**Antwort:** Ja, über einen kleinen batteriebetriebenen iBeacon-Sender im Auto. Einmal unter
Einstellungen → iBeacon-Automatik mit der UUID des Beacons eingerichtet, startet und stoppt
die GPS-Aufzeichnung automatisch, sobald das iPhone in Reichweite kommt bzw. sie verlässt und
dabei tatsächlich Bewegung erkannt wird.

### Woher bekomme ich einen passenden iBeacon?

**Antwort:** Ein handelsüblicher, batteriebetriebener Bluetooth-iBeacon-Tag reicht, wie er bei
den gängigen Elektronikhändlern erhältlich ist. Wichtig ist nur, dass er im Apple-iBeacon-
Format senden kann (notfalls über die Hersteller-App umstellbar) und seine UUID in dieser App
ablesbar ist. Fahrtkosten verkauft selbst keine Hardware dazu. Mit dem **LinTech Bluetooth
Smart Beacon** (Batterie- oder USB-Variante) wurde die Automatik erfolgreich getestet, Links
dazu weiter oben im Abschnitt „Welchen iBeacon brauche ich?".
