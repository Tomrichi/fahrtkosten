import Foundation

// MARK: - Embedded HTML

// ─────────────────────────────────────────────────────────────────────────────
// IMPRESSUM
// ─────────────────────────────────────────────────────────────────────────────
// ─────────────────────────────────────────────────────────────────────────────
// IMPRESSUM
// ─────────────────────────────────────────────────────────────────────────────
let impressumHTML = #"""
<!DOCTYPE html>
<html lang="de">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1.0">
<style>
  body { font-family: -apple-system, sans-serif; font-size: 15px; line-height: 1.6;
         color: #1c1c1e; padding: 16px; max-width: 100%; word-break: break-word; }
  h1 { font-size: 20px; font-weight: 700; margin-top: 0; color: #ffffff; }
  h2 { font-size: 17px; font-weight: 600; margin-top: 24px; color: #ffffff; }
  h3 { font-size: 15px; font-weight: 600; margin-top: 16px; color: #3a3a3c; }
  p  { margin: 8px 0; }
  .box { background: #f2f2f7; border-radius: 10px; padding: 14px 16px; margin: 12px 0; }
  .hint { background: #fff3e0; border-left: 3px solid #ff9500;
          border-radius: 0 8px 8px 0; padding: 10px 14px; margin: 12px 0; font-size: 14px; }
  .meta { color: #636366; font-size: 13px; }
  a { color: #ffffff; text-decoration: none; }
  hr { border: none; border-top: 1px solid #e0e0e0; margin: 20px 0; }
  html[data-scheme="dark"] body { color: #f2f2f7; background: #1c1c1e; }
  html[data-scheme="dark"] h1 { color: #ffffff; }
  html[data-scheme="dark"] h2 { color: #ffffff; }
  html[data-scheme="dark"] h3 { color: #ebebf5; }
  html[data-scheme="dark"] .box { background: #2c2c2e; }
  html[data-scheme="dark"] .hint { background: #2a1a00; border-left-color: #ff9f0a; }
  html[data-scheme="dark"] hr { border-top-color: #3a3a3c; }
</style>
</head>
<body>

<h1>Impressum</h1>
<p class="meta">Angaben gemäß § 5 TMG (Telemediengesetz)</p>

<h2>Anbieter</h2>
<div class="box">
  <strong>Thomas Wagner</strong><br>
  Nebelhornstraße 12 A<br>
  86420 Diedorf<br>
  Deutschland
</div>

<h2>Kontakt</h2>
<div class="box">
  E-Mail: <a href="mailto:info@wagner-fahrtkosten.de">info@wagner-fahrtkosten.de</a>
</div>

<h2>Plattform &amp; Vertrieb</h2>
<p>Die App <strong>Fahrtkosten</strong> wird ausschließlich über den Apple App Store vertrieben.</p>
<p>App Store-Seite: <a href="https://apps.apple.com">apps.apple.com</a></p>
<p>Entwickler-Konto: Thomas Wagner</p>

<hr>

<h2>Umsatzsteuer</h2>
<p>Gemäß § 19 UStG wird keine Umsatzsteuer berechnet (Kleinunternehmerregelung).</p>

<hr>

<h2>Urheberrecht</h2>
<p>Die durch den App-Entwickler erstellten Inhalte und Werke dieser App unterliegen dem deutschen Urheberrecht. Die Vervielfältigung, Bearbeitung, Verbreitung und jede Art der Verwertung außerhalb der Grenzen des Urheberrechts bedürfen der schriftlichen Zustimmung des jeweiligen Autors.</p>

<hr>

<h2>Haftungsausschluss</h2>

<h3>Haftung für Inhalte</h3>
<p>Die Inhalte dieser App wurden mit größtmöglicher Sorgfalt erstellt. Für die Richtigkeit, Vollständigkeit und Aktualität der bereitgestellten Pauschalsätze und steuerlichen Informationen wird keine Gewähr übernommen. Die App ersetzt keine steuerliche oder rechtliche Beratung. Für eine verbindliche Auskunft wende dich an einen Steuerberater oder das zuständige Finanzamt.</p>

<h3>Haftung für Links</h3>
<p>Diese App enthält Links zu externen Webseiten Dritter, auf deren Inhalte kein Einfluss besteht. Für die Inhalte der verlinkten Seiten ist stets der jeweilige Anbieter oder Betreiber der Seiten verantwortlich.</p>

<hr>

<h2>Streitschlichtung</h2>
<p>Die Europäische Kommission stellt eine Plattform zur Online-Streitbeilegung (OS) bereit: <a href="https://ec.europa.eu/consumers/odr">ec.europa.eu/consumers/odr</a></p>
<p>Zur Teilnahme an einem Streitbeilegungsverfahren vor einer Verbraucherschlichtungsstelle bin ich nicht verpflichtet und nicht bereit.</p>

<p class="meta" style="margin-top:32px;">Fahrtkosten · Version 1.16.11 · Thomas Wagner · 9. Juni 2026</p>

</body>
</html>
"""#

// ─────────────────────────────────────────────────────────────────────────────
// DATENSCHUTZERKLÄRUNG (DE · EN · PL · CS)
// ─────────────────────────────────────────────────────────────────────────────
func datenschutzHTML(for lang: AppLanguage) -> String {
    switch lang {
    case .german:  return datenschutzHTML_de
    case .english: return datenschutzHTML_en
    case .polish:  return datenschutzHTML_pl
    case .czech:   return datenschutzHTML_cs
    case .turkish: return datenschutzHTML_en  // Fallback auf Englisch
    }
}

let datenschutzHTML_de = #"""
<!DOCTYPE html>
<html lang="de">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1.0">
<style>
  body { font-family: -apple-system, sans-serif; font-size: 15px; line-height: 1.6;
         color: #1c1c1e; padding: 16px; max-width: 100%; word-break: break-word; }
  h1 { font-size: 20px; font-weight: 700; margin-top: 0; color: #000000; }
  h2 { font-size: 17px; font-weight: 600; margin-top: 24px; color: #000000;
       border-bottom: 1px solid #e0e0e0; padding-bottom: 4px; }
  h3 { font-size: 15px; font-weight: 600; margin-top: 14px; color: #3a3a3c; }
  p  { margin: 8px 0; }
  .badge { display: inline-block; background: #e8f4fd; border-radius: 6px;
           padding: 4px 10px; font-size: 13px; margin: 3px 0; }
  .badge.ok   { background: #e6f7ec; }
  .badge.warn { background: #fff3e0; }
  .box { background: #f2f2f7; border-radius: 10px; padding: 12px 15px; margin: 10px 0; font-size: 14px; }
  .right { background: #eaf4ff; border-left: 3px solid #000000;
           border-radius: 0 8px 8px 0; padding: 10px 14px; margin: 8px 0; font-size: 14px; }
  .note { background: #fff3e0; border-left: 3px solid #ff9500;
          border-radius: 0 6px 6px 0; padding: 8px 12px; margin: 6px 0; font-size: 14px; }
  ul { padding-left: 20px; margin: 8px 0; }
  li { margin: 5px 0; }
  table { border-collapse: collapse; width: 100%; margin: 12px 0; font-size: 13px; }
  th, td { border: 1px solid #c6c6c8; padding: 7px 9px; text-align: left; vertical-align: top; }
  th { background: #f2f2f7; font-weight: 600; }
  .meta { color: #636366; font-size: 13px; }
  .basis { color: #636366; font-size: 12px; font-style: italic; }
  a { color: #000000; }
  hr { border: none; border-top: 1px solid #e0e0e0; margin: 20px 0; }
  html[data-scheme="dark"] body { color: #f2f2f7; background: #1c1c1e; }
  html[data-scheme="dark"] h1 { color: #ffffff; }
  html[data-scheme="dark"] h2 { color: #ffffff; border-bottom-color: #3a3a3c; }
  html[data-scheme="dark"] h3 { color: #ebebf5; }
  html[data-scheme="dark"] .box { background: #2c2c2e; }
  html[data-scheme="dark"] .right { background: #1a2e40; border-left-color: #ffffff; }
  html[data-scheme="dark"] .note { background: #2a1a00; border-left-color: #ff9f0a; }
  html[data-scheme="dark"] .badge { background: #1c3a5a; }
  html[data-scheme="dark"] .badge.ok { background: #0d2e1a; }
  html[data-scheme="dark"] .badge.warn { background: #2a1a00; }
  html[data-scheme="dark"] th { background: #2c2c2e; }
  html[data-scheme="dark"] th, html[data-scheme="dark"] td { border-color: #3a3a3c; }
  html[data-scheme="dark"] hr { border-top-color: #3a3a3c; }
  html[data-scheme="dark"] a { color: #64acff; }
</style>
</head>
<body>

<h1>Datenschutzerklärung</h1>
<p class="meta">Fahrtkosten App · Version 1.17.55 · Stand 31. Dezember 2026<br>
Entwickler: Thomas Wagner · info@wagner-fahrtkosten.de</p>

<h2>Auf einen Blick</h2>
<p><span class="badge ok">✅ Keine Registrierung oder Benutzerkonto erforderlich</span></p>
<p><span class="badge ok">✅ Reise- und Kostendaten auf deinem Gerät, mit Pro zusätzlich in deiner eigenen iCloud</span></p>
<p><span class="badge ok">✅ Kein Tracking, keine Werbung, keine Analyse-SDKs</span></p>
<p><span class="badge ok">✅ GPS-Routen werden nur mit deinen Fahrten gespeichert, nicht beim Entwickler</span></p>
<p><span class="badge ok">✅ Keine Weitergabe deiner Daten an den Entwickler</span></p>
<p><span class="badge ok">✅ Belegscan (OCR) erfolgt vollständig lokal auf deinem Gerät – kein Cloud-Dienst</span></p>
<p><span class="badge ok">✅ Globale Suchfunktion arbeitet ausschließlich lokal – keine externen Abfragen</span></p>
<p><span class="badge warn">⚠️ Adressermittlung (Geocoding) über Apple MapKit</span></p>
<p><span class="badge warn">⚠️ Spritpreisabfrage sendet Standortkoordinaten an Tankerkönig API</span></p>

<hr>

<h2>1. Verantwortliche Stelle</h2>
<div class="box">
  Verantwortlich im Sinne der DSGVO (Art. 4 Nr. 7 DSGVO):<br><br>
  <strong>Thomas Wagner</strong><br>
  E-Mail: <a href="mailto:info@wagner-fahrtkosten.de">info@wagner-fahrtkosten.de</a>
</div>

<hr>

<h2>2. Grundsätze der Datenverarbeitung</h2>
<p>Die App verarbeitet personenbezogene Daten nach folgenden Grundsätzen (Art. 5 DSGVO):</p>
<ul>
  <li><strong>Zweckbindung:</strong> Daten werden ausschließlich für die Reisekostenabrechnung erhoben.</li>
  <li><strong>Datensparsamkeit:</strong> Es werden nur die für den jeweiligen Zweck notwendigen Daten verarbeitet.</li>
  <li><strong>Lokale Speicherung:</strong> Deine Einträge werden auf deinem Gerät gespeichert und nicht an Server des Entwicklers übertragen. Mit Fahrtkosten Pro werden sie zusätzlich über deine eigene iCloud abgeglichen.</li>
  <li><strong>Transparenz:</strong> Diese Erklärung beschreibt vollständig, welche Daten wie verarbeitet werden.</li>
</ul>

<hr>

<h2>3. Erhobene und verarbeitete Daten</h2>

<h3>3.1 Fahrten &amp; Reisedaten</h3>
<p>Die App speichert folgende Daten auf deinem Gerät. Mit Fahrtkosten Pro werden sie zusätzlich über deine eigene iCloud zwischen deinen Apple-Geräten abgeglichen. Der Entwickler hat darauf keinen Zugriff.</p>
<ul>
  <li><strong>Fahrten:</strong> Datum, Start- und Zielort, Kilometer, Abfahrts- und Ankunftszeit, berechnete Fahrzeit, Kraftstoffart, Spritpreis, Kraftstoffverbrauch, berechnete Erstattung, Notiz</li>
  <li><strong>Arbeitszeit &amp; Spesen:</strong> Datum, Region (Inland / Schweiz / Ausland), Arbeitszeit (Start/Ende), Pausenminuten, Verpflegungspauschalstufe, Abzüge für Drittmahlzeiten, eigenes Frühstück, „Am Werk gearbeitet"-Kennzeichen für die Monteurszulage, Notiz</li>
  <li><strong>Übernachtungen:</strong> Check-in- und Check-out-Datum, Anzahl Nächte, Stadt, Hotelname, Betrag (Pauschale oder tatsächlich)</li>
  <li><strong>KFZ-Kosten:</strong> Datum, Kategorie, Betrag, Notiz, optionaler Kilometerstand</li>
  <li><strong>Reisespesen:</strong> Datum, Kategorie, Betrag, Notiz</li>
  <li><strong>Private Ausgaben:</strong> Datum, Bezeichnung, Betrag – separat erfasst, nicht erstattungsfähig</li>
  <li><strong>Einstellungen:</strong> Pauschalsätze, Antriebsart mit Preis &amp; Verbrauch, Sprachauswahl, Wischgesten-Konfiguration</li>
</ul>
<p class="basis">Rechtsgrundlage: Art. 6 Abs. 1 lit. b DSGVO (Vertragserfüllung / Bereitstellung der App-Funktionalität)</p>

<h3>3.2 Standortdaten (GPS-Aufzeichnung)</h3>
<p>Die GPS-Funktion ist <strong>optional</strong>. Du startest die Aufzeichnung selbst oder schaltest eine Automatik ein (CarPlay, Kurzbefehle oder iBeacon). Dann beginnt und endet sie ohne weiteres Zutun, auch im Hintergrund.</p>
<ul>
  <li><strong>iBeacon-Automatik (optional):</strong> Solange sie eingeschaltet ist, fragt die App auch im Hintergrund laufend deinen Standort ab, damit iOS sie für die Fahrterkennung nicht anhält. Diese Positionen werden weder gespeichert noch übertragen. Ausschalten kannst du das unter Einstellungen → iBeacon-Automatik.</li>
  <li>Mit einer GPS-Fahrt werden gespeichert: <strong>Kilometer</strong>, <strong>Fahrzeit</strong>, <strong>Adressen</strong> und die gefahrene <strong>Route</strong> als vereinfachte Folge von GPS-Punkten.</li>
  <li>Die Route bleibt mit der Fahrt auf deinem Gerät gespeichert und wird mit Fahrtkosten Pro über deine eigene iCloud abgeglichen. Der Entwickler erhält sie nicht und wertet sie nicht aus.</li>
  <li>Pause ist eine manuelle Option während der Aufzeichnung (z.&nbsp;B. für einen Zwischenstopp); bleibt eine pausierte Aufzeichnung länger als 15 Minuten ohne Fortsetzung, stoppt sie automatisch.</li>
</ul>
<p><strong>Berechtigungen:</strong> Für die Hintergrundaufzeichnung ist „Standort immer erlauben" erforderlich. Du kannst den Standortzugriff jederzeit unter <em>iPhone-Einstellungen → Datenschutz &amp; Sicherheit → Ortungsdienste → Fahrtkosten</em> widerrufen.</p>
<p class="basis">Rechtsgrundlage: Art. 6 Abs. 1 lit. a DSGVO (ausdrückliche Einwilligung durch Aktivierung der GPS-Funktion)</p>

<h3>3.3 Belegscan &amp; Texterkennung (OCR)</h3>
<p>Die Texterkennung erfolgt ausschließlich mithilfe des <strong>Apple Vision Frameworks</strong> – vollständig lokal auf deinem Gerät. Belegfotos verlassen das Gerät zu keinem Zeitpunkt.</p>
<p class="basis">Rechtsgrundlage: Art. 6 Abs. 1 lit. a DSGVO (Einwilligung durch aktive Nutzung der Scan-Funktion)</p>

<h3>3.4 Spritpreisabfrage – Tankerkönig API</h3>
<p>Beim Anlegen einer neuen Fahrt ruft die App aktuelle Kraftstoffpreise in der Nähe ab, sofern der Standortzugriff erlaubt ist. Dafür werden deine aktuellen <strong>Standortkoordinaten</strong> und die gewählte Kraftstoffart an die <strong>Tankerkönig API</strong> übermittelt. Für Elektrofahrzeuge findet keine Abfrage statt.</p>
<div class="box">
  <strong>Dienstanbieter:</strong> Tankerkönig-World GmbH, Deutschland<br>
  <strong>Übermittelte Daten:</strong> Geografische Koordinaten, Kraftstoffart, Suchradius (50 km)<br>
  <strong>Übertragung:</strong> Verschlüsselt via HTTPS · Drittland-Übermittlung: Keine (Server DE/EU)
</div>
<p class="basis">Rechtsgrundlage: Art. 6 Abs. 1 lit. a DSGVO (Einwilligung durch aktive Nutzung der Funktion)</p>

<h3>3.5 Globale Suche</h3>
<p>Die Suchfunktion durchsucht ausschließlich die lokal gespeicherten Einträge aller Kategorien (Fahrten, Arbeitszeit, Übernachtungen, KFZ-Kosten, Reisespesen). Es findet keinerlei externe Übertragung oder Abfrage statt – die Suche läuft vollständig auf deinem Gerät.</p>
<p class="basis">Rechtsgrundlage: Art. 6 Abs. 1 lit. b DSGVO (Vertragserfüllung)</p>

<h3>3.6 Apple MapKit (Adressermittlung)</h3>
<p>Um Adressen zu ermitteln, werden Start- und Zielkoordinaten einer GPS-Fahrt an Apple übertragen. Für die Routenberechnung werden Start und Ziel ebenfalls an Apple übermittelt. Mehr Infos: <a href="https://www.apple.com/legal/privacy/de-ww/">apple.com/legal/privacy</a></p>
<p class="basis">Rechtsgrundlage: Art. 6 Abs. 1 lit. f DSGVO (berechtigtes Interesse an nutzerfreundlicher Adressanzeige)</p>

<h3>3.7 Käufe und Abonnement</h3>
<p>Fahrtkosten Pro (Einmalkauf) und Fahrtenbuch Plus (Abonnement) werden ausschließlich über Apple abgewickelt. Die App verarbeitet <strong>keine Zahlungsdaten</strong>.</p>
<p class="basis">Rechtsgrundlage: Art. 6 Abs. 1 lit. b DSGVO (Vertragserfüllung)</p>

<h3>3.8 Fehlerprotokolle</h3>
<p>Die App führt ein lokales Fehlerprotokoll, das ausschließlich auf deinem Gerät gespeichert wird. Du kannst es auf freiwilliger Basis per E-Mail an den Entwickler senden.</p>
<p class="basis">Rechtsgrundlage: Art. 6 Abs. 1 lit. a DSGVO (Einwilligung durch freiwilliges Versenden)</p>

<hr>

<h2>4. Übersicht der verarbeiteten Daten</h2>
<table>
  <tr>
    <th>Datenkategorie</th><th>Speicherort</th><th>Weitergabe</th><th>Rechtsgrundlage</th>
  </tr>
  <tr><td>Reise- und Kostendaten</td><td>Lokal, mit Pro auch eigene iCloud</td><td>Keine an den Entwickler</td><td>Art. 6 I b</td></tr>
  <tr><td>GPS-Route (Aufzeichnung)</td><td>Lokal, mit Pro auch eigene iCloud</td><td>Start und Ziel an Apple</td><td>Art. 6 I a</td></tr>
  <tr><td>Belegfotos (OCR-Scan)</td><td>Nur RAM (nicht dauerhaft)</td><td>Keine (lokal via Vision)</td><td>Art. 6 I a</td></tr>
  <tr><td>GPS-Koordinaten (Spritpreisabfrage)</td><td>Temporär (nur API-Abfrage)</td><td>Tankerkönig API (DE/EU)</td><td>Art. 6 I a</td></tr>
  <tr><td>Adressen (Geocoding)</td><td>Lokal (nach Fahrt als Text)</td><td>Kurzzeitig an Apple MapKit</td><td>Art. 6 I f</td></tr>
  <tr><td>Suchanfragen</td><td>Nur Arbeitsspeicher</td><td>Keine</td><td>Art. 6 I b</td></tr>
  <tr><td>Private Ausgaben</td><td>Lokal, mit Pro auch eigene iCloud</td><td>Keine an den Entwickler</td><td>Art. 6 I b</td></tr>
  <tr><td>Kaufstatus</td><td>Lokal</td><td>Keine</td><td>Art. 6 I b</td></tr>
  <tr><td>Fehlerprotokoll</td><td>Lokal (iOS)</td><td>Optional per E-Mail</td><td>Art. 6 I a</td></tr>
</table>

<hr>

<h2>5. Datensicherheit</h2>
<ul>
  <li><strong>iOS Data Protection:</strong> Alle lokal gespeicherten Daten sind durch hardwarebasierte Verschlüsselung (AES-256) geschützt.</li>
  <li><strong>Kein eigener Server:</strong> Deine Reisedaten werden nicht an Server des Entwicklers übertragen.</li>
  <li><strong>HTTPS-Übertragung:</strong> Alle externen API-Abfragen erfolgen ausschließlich verschlüsselt über HTTPS/TLS.</li>
  <li><strong>GPS-Route:</strong> Gespeichert wird eine vereinfachte Route mit der jeweiligen Fahrt. Die Positionen, mit denen sich die iBeacon-Automatik wach hält, werden nicht gespeichert.</li>
</ul>

<hr>

<h2>6. Speicherdauer</h2>
<p>Daten werden so lange gespeichert, wie du die App nutzt. Du kannst einzelne Einträge jederzeit per Wischen löschen oder alle Daten unter <em>Einstellungen → Daten löschen</em> entfernen. Vollständige Löschung aller Daten inkl. Einstellungen durch Deinstallation der App.</p>

<hr>

<h2>7. Deine Rechte (Art. 15–22 DSGVO)</h2>
<p>Da alle Daten lokal auf deinem Gerät gespeichert sind, hast du jederzeit die volle Kontrolle.</p>
<div class="right"><strong>Auskunft (Art. 15)</strong> – Alle Daten sind direkt in der App einsehbar. Anfragen an info@wagner-fahrtkosten.de.</div>
<div class="right"><strong>Berichtigung (Art. 16)</strong> – Alle Einträge können jederzeit in der App bearbeitet werden.</div>
<div class="right"><strong>Löschung (Art. 17)</strong> – Per Wischen einzeln, oder alle Einträge unter Einstellungen → Daten löschen.</div>
<div class="right"><strong>Datenübertragbarkeit (Art. 20)</strong> – Export als CSV oder PDF über Tab Übersicht → Teilen-Symbol.</div>
<div class="right"><strong>Widerruf der Einwilligung (Art. 7 Abs. 3)</strong> – GPS-Zugriff jederzeit unter iPhone-Einstellungen → Datenschutz → Ortungsdienste → Fahrtkosten widerrufen.</div>
<div class="right"><strong>Beschwerde (Art. 77)</strong> – Beim Bayerischen Landesamt für Datenschutzaufsicht (BayLDA): <a href="https://www.lda.bayern.de">lda.bayern.de</a></div>

<hr>

<h2>8. Änderungen dieser Datenschutzerklärung</h2>
<p>Diese Datenschutzerklärung kann bei App-Updates aktualisiert werden. Die aktuelle Version ist stets in der App unter <em>Einstellungen → Info &amp; Datenschutz → Datenschutzerklärung</em> einsehbar.</p>

<hr>

<h2>9. Kontakt</h2>
<div class="box">
  <strong>Thomas Wagner</strong><br>
  E-Mail: <a href="mailto:info@wagner-fahrtkosten.de">info@wagner-fahrtkosten.de</a><br>
  Anfragen werden innerhalb von 30 Tagen beantwortet.
</div>

<p class="meta" style="margin-top:32px;">Fahrtkosten · Version 1.17.55 · Thomas Wagner · 31. Dezember 2026</p>

</body>
</html>
"""#

// ── ENGLISH ──────────────────────────────────────────────────────────────────
let datenschutzHTML_en = #"""
<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1.0">
<style>
  body { font-family: -apple-system, sans-serif; font-size: 15px; line-height: 1.6;
         color: #1c1c1e; padding: 16px; max-width: 100%; word-break: break-word; }
  h1 { font-size: 20px; font-weight: 700; margin-top: 0; color: #000000; }
  h2 { font-size: 17px; font-weight: 600; margin-top: 24px; color: #000000;
       border-bottom: 1px solid #e0e0e0; padding-bottom: 4px; }
  h3 { font-size: 15px; font-weight: 600; margin-top: 14px; color: #3a3a3c; }
  p  { margin: 8px 0; }
  .badge { display: inline-block; background: #e8f4fd; border-radius: 6px;
           padding: 4px 10px; font-size: 13px; margin: 3px 0; }
  .badge.ok   { background: #e6f7ec; }
  .badge.warn { background: #fff3e0; }
  .box { background: #f2f2f7; border-radius: 10px; padding: 12px 15px; margin: 10px 0; font-size: 14px; }
  .right { background: #eaf4ff; border-left: 3px solid #000000;
           border-radius: 0 8px 8px 0; padding: 10px 14px; margin: 8px 0; font-size: 14px; }
  .note { background: #fff3e0; border-left: 3px solid #ff9500;
          border-radius: 0 6px 6px 0; padding: 8px 12px; margin: 6px 0; font-size: 14px; }
  ul { padding-left: 20px; margin: 8px 0; }
  li { margin: 5px 0; }
  table { border-collapse: collapse; width: 100%; margin: 12px 0; font-size: 13px; }
  th, td { border: 1px solid #c6c6c8; padding: 7px 9px; text-align: left; vertical-align: top; }
  th { background: #f2f2f7; font-weight: 600; }
  .meta { color: #636366; font-size: 13px; }
  .basis { color: #636366; font-size: 12px; font-style: italic; }
  a { color: #000000; }
  hr { border: none; border-top: 1px solid #e0e0e0; margin: 20px 0; }
  html[data-scheme="dark"] body { color: #f2f2f7; background: #1c1c1e; }
  html[data-scheme="dark"] h1 { color: #ffffff; }
  html[data-scheme="dark"] h2 { color: #ffffff; border-bottom-color: #3a3a3c; }
  html[data-scheme="dark"] h3 { color: #ebebf5; }
  html[data-scheme="dark"] .box { background: #2c2c2e; }
  html[data-scheme="dark"] .right { background: #1a2e40; border-left-color: #ffffff; }
  html[data-scheme="dark"] .note { background: #2a1a00; border-left-color: #ff9f0a; }
  html[data-scheme="dark"] .badge { background: #1c3a5a; }
  html[data-scheme="dark"] .badge.ok { background: #0d2e1a; }
  html[data-scheme="dark"] .badge.warn { background: #2a1a00; }
  html[data-scheme="dark"] th { background: #2c2c2e; }
  html[data-scheme="dark"] th, html[data-scheme="dark"] td { border-color: #3a3a3c; }
  html[data-scheme="dark"] hr { border-top-color: #3a3a3c; }
  html[data-scheme="dark"] a { color: #64acff; }
</style>
</head>
<body>

<h1>Privacy Policy</h1>
<p class="meta">Fahrtkosten App · Version 1.17.55 · December 31, 2026<br>
Developer: Thomas Wagner · info@wagner-fahrtkosten.de</p>

<h2>At a Glance</h2>
<p><span class="badge ok">✅ No registration or user account required</span></p>
<p><span class="badge ok">✅ Travel and cost data stored on your device, with Pro also in your own iCloud</span></p>
<p><span class="badge ok">✅ No tracking, no ads, no analytics SDKs</span></p>
<p><span class="badge ok">✅ GPS routes are stored only with your trips, not by the developer</span></p>
<p><span class="badge ok">✅ No data shared with the developer</span></p>
<p><span class="badge ok">✅ Receipt scan (OCR) runs entirely locally – no cloud service</span></p>
<p><span class="badge ok">✅ Global search works locally only – no external queries</span></p>
<p><span class="badge warn">⚠️ Address lookup (geocoding) via Apple MapKit</span></p>
<p><span class="badge warn">⚠️ Fuel price query sends location coordinates to Tankerkönig API</span></p>

<hr>

<h2>1. Data Controller</h2>
<div class="box">
  Responsible under GDPR (Art. 4 No. 7 GDPR):<br><br>
  <strong>Thomas Wagner</strong><br>
  E-Mail: <a href="mailto:info@wagner-fahrtkosten.de">info@wagner-fahrtkosten.de</a>
</div>

<hr>

<h2>2. Principles of Data Processing</h2>
<p>The app processes personal data according to the following principles (Art. 5 GDPR):</p>
<ul>
  <li><strong>Purpose limitation:</strong> Data is collected exclusively for travel expense accounting.</li>
  <li><strong>Data minimisation:</strong> Only data necessary for the respective purpose is processed.</li>
  <li><strong>Local storage:</strong> Your entries are stored on your device and are not transmitted to developer servers. With Fahrtkosten Pro, they are also synced through your own iCloud.</li>
  <li><strong>Transparency:</strong> This policy fully describes what data is processed and how.</li>
</ul>

<hr>

<h2>3. Data Collected and Processed</h2>

<h3>3.1 Trip &amp; Travel Data</h3>
<p>The app stores the following data on your device. With Fahrtkosten Pro, it is also synced between your Apple devices through your own iCloud. The developer has no access to it.</p>
<ul>
  <li><strong>Trips:</strong> Date, origin and destination, kilometres, departure and arrival time, calculated travel time, fuel type, fuel price, consumption, calculated reimbursement, note</li>
  <li><strong>Working hours &amp; subsistence:</strong> Date, region (domestic / Switzerland / abroad), working hours (start/end), break minutes, meal allowance level, deductions for employer-provided meals, note</li>
  <li><strong>Accommodation:</strong> Check-in and check-out date, number of nights, city, hotel name, amount (flat rate or actual)</li>
  <li><strong>Vehicle costs:</strong> Date, category, amount, note, optional mileage</li>
  <li><strong>Travel expenses:</strong> Date, category, amount, note</li>
  <li><strong>Private expenses:</strong> Date, description, amount – recorded separately, not reimbursable</li>
  <li><strong>Settings:</strong> Flat rates, drive type with price &amp; consumption, language selection, swipe gesture configuration</li>
</ul>
<p class="basis">Legal basis: Art. 6(1)(b) GDPR (performance of contract / provision of app functionality)</p>

<h3>3.2 Location Data (GPS Recording)</h3>
<p>The GPS feature is <strong>optional</strong>. You start recording yourself or switch on an automation (CarPlay, Shortcuts or iBeacon). Recording then starts and stops without further action, including in the background.</p>
<ul>
  <li><strong>iBeacon automation (optional):</strong> While it is switched on, the app continuously requests your location, including in the background, so that iOS does not suspend it and trips can be detected. These positions are neither stored nor transmitted. You can switch this off under Settings → iBeacon-Automatik.</li>
  <li>The following is stored with a GPS trip: <strong>kilometres</strong>, <strong>travel time</strong>, <strong>addresses</strong> and the <strong>route</strong> driven as a simplified series of GPS points.</li>
  <li>The route remains stored with the trip on your device and, with Fahrtkosten Pro, is synced through your own iCloud. The developer does not receive or analyse it.</li>
  <li>Pause is a manual option during recording (e.g. for a stopover); if a paused recording is not resumed within 15 minutes, it stops automatically.</li>
</ul>
<p><strong>Permissions:</strong> Background recording requires "Always allow" location. You can revoke access at any time under <em>iPhone Settings → Privacy &amp; Security → Location Services → Fahrtkosten</em>.</p>
<p class="basis">Legal basis: Art. 6(1)(a) GDPR (explicit consent through activation of the GPS feature)</p>

<h3>3.3 Receipt Scan &amp; OCR</h3>
<p>Text recognition is performed exclusively using the <strong>Apple Vision Framework</strong> – entirely locally on your device. Receipt photos never leave the device.</p>
<p class="basis">Legal basis: Art. 6(1)(a) GDPR (consent through active use of the scan feature)</p>

<h3>3.4 Fuel Price Query – Tankerkönig API</h3>
<p>When you create a new trip, the app retrieves current fuel prices nearby if location access is allowed. Your current <strong>location coordinates</strong> and the selected fuel type are transmitted to the <strong>Tankerkönig API</strong>. No query is made for electric vehicles.</p>
<div class="box">
  <strong>Service provider:</strong> Tankerkönig-World GmbH, Germany<br>
  <strong>Data transmitted:</strong> Geographic coordinates, fuel type, search radius (50 km)<br>
  <strong>Transfer:</strong> Encrypted via HTTPS · Third-country transfer: None (servers DE/EU)
</div>
<p class="basis">Legal basis: Art. 6(1)(a) GDPR (consent through active use of the feature)</p>

<h3>3.5 Global Search</h3>
<p>The search function searches only locally stored entries across all categories. No external transmission takes place – the search runs entirely on your device.</p>
<p class="basis">Legal basis: Art. 6(1)(b) GDPR (performance of contract)</p>

<h3>3.6 Apple MapKit (Address Lookup)</h3>
<p>To determine addresses, the start and end coordinates of a GPS trip are transmitted to Apple. The start and destination are also transmitted to Apple for route calculation. More info: <a href="https://www.apple.com/legal/privacy/en-ww/">apple.com/legal/privacy</a></p>
<p class="basis">Legal basis: Art. 6(1)(f) GDPR (legitimate interest in user-friendly address display)</p>

<h3>3.7 Purchases and Subscription</h3>
<p>Fahrtkosten Pro (one-time purchase) and Fahrtenbuch Plus (subscription) are handled exclusively by Apple. The app does <strong>not</strong> process any payment data.</p>
<p class="basis">Legal basis: Art. 6(1)(b) GDPR (performance of contract)</p>

<h3>3.8 Error Logs</h3>
<p>The app maintains a local error log stored exclusively on your device. You can optionally send it by e-mail to the developer.</p>
<p class="basis">Legal basis: Art. 6(1)(a) GDPR (consent through voluntary submission)</p>

<hr>

<h2>4. Data Overview</h2>
<table>
  <tr>
    <th>Data Category</th><th>Storage</th><th>Sharing</th><th>Legal Basis</th>
  </tr>
  <tr><td>Travel &amp; cost data</td><td>Local, with Pro also your own iCloud</td><td>None to the developer</td><td>Art. 6(1)(b)</td></tr>
  <tr><td>GPS route (recording)</td><td>Local, with Pro also your own iCloud</td><td>Start and end to Apple</td><td>Art. 6(1)(a)</td></tr>
  <tr><td>Receipt photos (OCR scan)</td><td>RAM only (not permanent)</td><td>None (local via Vision)</td><td>Art. 6(1)(a)</td></tr>
  <tr><td>GPS coordinates (fuel query)</td><td>Temporary (API call only)</td><td>Tankerkönig API (DE/EU)</td><td>Art. 6(1)(a)</td></tr>
  <tr><td>Addresses (geocoding)</td><td>Local (text after trip)</td><td>Briefly via Apple MapKit</td><td>Art. 6(1)(f)</td></tr>
  <tr><td>Search queries</td><td>RAM only</td><td>None</td><td>Art. 6(1)(b)</td></tr>
  <tr><td>Private expenses</td><td>Local, with Pro also your own iCloud</td><td>None to the developer</td><td>Art. 6(1)(b)</td></tr>
  <tr><td>Purchase status</td><td>Local</td><td>None</td><td>Art. 6(1)(b)</td></tr>
  <tr><td>Error log</td><td>Local (iOS)</td><td>Optional by e-mail</td><td>Art. 6(1)(a)</td></tr>
</table>

<hr>

<h2>5. Data Security</h2>
<ul>
  <li><strong>iOS Data Protection:</strong> All locally stored data is protected by hardware-based encryption (AES-256).</li>
  <li><strong>No own server:</strong> Your travel data is not transmitted to developer servers.</li>
  <li><strong>HTTPS transfer:</strong> All external API calls are exclusively encrypted via HTTPS/TLS.</li>
  <li><strong>GPS route:</strong> A simplified route is stored with each trip. The positions used to keep the iBeacon automation running are not stored.</li>
</ul>

<hr>

<h2>6. Retention</h2>
<p>Data is stored as long as you use the app. You can delete individual entries at any time by swiping, or remove all data under <em>Settings → Delete Data</em>. Complete deletion including settings is achieved by uninstalling the app.</p>

<hr>

<h2>7. Your Rights (Art. 15–22 GDPR)</h2>
<p>Since all data is stored locally on your device, you have full control at all times.</p>
<div class="right"><strong>Access (Art. 15)</strong> – All data is directly visible in the app. Enquiries to info@wagner-fahrtkosten.de.</div>
<div class="right"><strong>Rectification (Art. 16)</strong> – All entries can be edited at any time in the app.</div>
<div class="right"><strong>Erasure (Art. 17)</strong> – Delete individually by swiping, or all entries under Settings → Delete Data.</div>
<div class="right"><strong>Data Portability (Art. 20)</strong> – Export as CSV or PDF via Overview tab → Share icon.</div>
<div class="right"><strong>Withdrawal of Consent (Art. 7(3))</strong> – GPS access can be revoked at any time under iPhone Settings → Privacy → Location Services → Fahrtkosten.</div>
<div class="right"><strong>Complaint (Art. 77)</strong> – To the Bavarian Data Protection Authority (BayLDA): <a href="https://www.lda.bayern.de">lda.bayern.de</a></div>

<hr>

<h2>8. Changes to This Privacy Policy</h2>
<p>This privacy policy may be updated with app updates. The current version is always available in the app under <em>Settings → Info &amp; Legal → Privacy Policy</em>.</p>

<hr>

<h2>9. Contact</h2>
<div class="box">
  <strong>Thomas Wagner</strong><br>
  E-Mail: <a href="mailto:info@wagner-fahrtkosten.de">info@wagner-fahrtkosten.de</a><br>
  Enquiries will be answered within 30 days.
</div>

<p class="meta" style="margin-top:32px;">Fahrtkosten · Version 1.17.55 · Thomas Wagner · December 31, 2026</p>

</body>
</html>
"""#

// ── POLSKI ───────────────────────────────────────────────────────────────────
let datenschutzHTML_pl = #"""
<!DOCTYPE html>
<html lang="pl">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1.0">
<style>
  body { font-family: -apple-system, sans-serif; font-size: 15px; line-height: 1.6;
         color: #1c1c1e; padding: 16px; max-width: 100%; word-break: break-word; }
  h1 { font-size: 20px; font-weight: 700; margin-top: 0; color: #000000; }
  h2 { font-size: 17px; font-weight: 600; margin-top: 24px; color: #000000;
       border-bottom: 1px solid #e0e0e0; padding-bottom: 4px; }
  h3 { font-size: 15px; font-weight: 600; margin-top: 14px; color: #3a3a3c; }
  p  { margin: 8px 0; }
  .badge { display: inline-block; background: #e8f4fd; border-radius: 6px;
           padding: 4px 10px; font-size: 13px; margin: 3px 0; }
  .badge.ok   { background: #e6f7ec; }
  .badge.warn { background: #fff3e0; }
  .box { background: #f2f2f7; border-radius: 10px; padding: 12px 15px; margin: 10px 0; font-size: 14px; }
  .right { background: #eaf4ff; border-left: 3px solid #000000;
           border-radius: 0 8px 8px 0; padding: 10px 14px; margin: 8px 0; font-size: 14px; }
  ul { padding-left: 20px; margin: 8px 0; }
  li { margin: 5px 0; }
  table { border-collapse: collapse; width: 100%; margin: 12px 0; font-size: 13px; }
  th, td { border: 1px solid #c6c6c8; padding: 7px 9px; text-align: left; vertical-align: top; }
  th { background: #f2f2f7; font-weight: 600; }
  .meta { color: #636366; font-size: 13px; }
  .basis { color: #636366; font-size: 12px; font-style: italic; }
  a { color: #000000; }
  hr { border: none; border-top: 1px solid #e0e0e0; margin: 20px 0; }
  html[data-scheme="dark"] body { color: #f2f2f7; background: #1c1c1e; }
  html[data-scheme="dark"] h1 { color: #ffffff; }
  html[data-scheme="dark"] h2 { color: #ffffff; border-bottom-color: #3a3a3c; }
  html[data-scheme="dark"] h3 { color: #ebebf5; }
  html[data-scheme="dark"] .box { background: #2c2c2e; }
  html[data-scheme="dark"] .right { background: #1a2e40; border-left-color: #ffffff; }
  html[data-scheme="dark"] .badge { background: #1c3a5a; }
  html[data-scheme="dark"] .badge.ok { background: #0d2e1a; }
  html[data-scheme="dark"] .badge.warn { background: #2a1a00; }
  html[data-scheme="dark"] th { background: #2c2c2e; }
  html[data-scheme="dark"] th, html[data-scheme="dark"] td { border-color: #3a3a3c; }
  html[data-scheme="dark"] hr { border-top-color: #3a3a3c; }
  html[data-scheme="dark"] a { color: #64acff; }
</style>
</head>
<body>

<h1>Polityka prywatności</h1>
<p class="meta">Fahrtkosten App · Wersja 1.17.55 · 31 grudnia 2026<br>
Deweloper: Thomas Wagner · info@wagner-fahrtkosten.de</p>

<h2>W skrócie</h2>
<p><span class="badge ok">✅ Nie wymagana rejestracja ani konto użytkownika</span></p>
<p><span class="badge ok">✅ Dane podróży i kosztów na Twoim urządzeniu, w wersji Pro także w Twoim własnym iCloud</span></p>
<p><span class="badge ok">✅ Brak śledzenia, reklam i analitycznych SDK</span></p>
<p><span class="badge ok">✅ Trasy GPS są zapisywane tylko wraz z Twoimi podróżami, nie u dewelopera</span></p>
<p><span class="badge ok">✅ Żadne dane nie są przekazywane deweloperowi</span></p>
<p><span class="badge ok">✅ Skanowanie paragonów (OCR) odbywa się lokalnie – brak usługi chmurowej</span></p>
<p><span class="badge ok">✅ Globalne wyszukiwanie działa wyłącznie lokalnie</span></p>
<p><span class="badge warn">⚠️ Wyszukiwanie adresów (geokodowanie) przez Apple MapKit</span></p>
<p><span class="badge warn">⚠️ Zapytanie o ceny paliwa wysyła współrzędne lokalizacji do API Tankerkönig</span></p>

<hr>

<h2>1. Administrator danych</h2>
<div class="box">
  Administrator w rozumieniu RODO (art. 4 pkt 7 RODO):<br><br>
  <strong>Thomas Wagner</strong><br>
  E-Mail: <a href="mailto:info@wagner-fahrtkosten.de">info@wagner-fahrtkosten.de</a>
</div>

<hr>

<h2>2. Zasady przetwarzania danych</h2>
<p>Aplikacja przetwarza dane osobowe zgodnie z następującymi zasadami (art. 5 RODO):</p>
<ul>
  <li><strong>Ograniczenie celu:</strong> Dane są zbierane wyłącznie do rozliczania kosztów podróży.</li>
  <li><strong>Minimalizacja danych:</strong> Przetwarzane są tylko dane niezbędne dla danego celu.</li>
  <li><strong>Przechowywanie lokalne:</strong> Twoje wpisy są zapisywane na Twoim urządzeniu i nie są przesyłane na serwery dewelopera. W wersji Fahrtkosten Pro są dodatkowo synchronizowane przez Twoje własne konto iCloud.</li>
  <li><strong>Przejrzystość:</strong> Niniejsza polityka w pełni opisuje, jakie dane są przetwarzane i w jaki sposób.</li>
</ul>

<hr>

<h2>3. Zbierane i przetwarzane dane</h2>

<h3>3.1 Dane podróży i kosztów</h3>
<p>Aplikacja zapisuje poniższe dane na Twoim urządzeniu. W wersji Fahrtkosten Pro są one dodatkowo synchronizowane między Twoimi urządzeniami Apple przez Twoje własne konto iCloud. Deweloper nie ma do nich dostępu.</p>
<ul>
  <li><strong>Podróże:</strong> Data, miejsce wyjazdu i docelowe, kilometry, godzina wyjazdu i przyjazdu, czas podróży, rodzaj paliwa, cena paliwa, zużycie, obliczony zwrot, notatka</li>
  <li><strong>Czas pracy i diety:</strong> Data, region (kraj / Szwajcaria / zagranica), godziny pracy (start/koniec), minuty przerwy, poziom diety, potrącenia za posiłki służbowe, notatka</li>
  <li><strong>Noclegi:</strong> Data zameldowania i wymeldowania, liczba nocy, miasto, nazwa hotelu, kwota (ryczałt lub rzeczywista)</li>
  <li><strong>Koszty pojazdu:</strong> Data, kategoria, kwota, notatka, opcjonalny przebieg</li>
  <li><strong>Wydatki podróżne:</strong> Data, kategoria, kwota, notatka</li>
  <li><strong>Wydatki prywatne:</strong> Data, opis, kwota – rejestrowane oddzielnie, niepodlegające zwrotowi</li>
  <li><strong>Ustawienia:</strong> Stawki ryczałtowe, typ napędu z ceną i zużyciem, wybór języka, konfiguracja gestów</li>
</ul>
<p class="basis">Podstawa prawna: art. 6 ust. 1 lit. b RODO (wykonanie umowy / świadczenie funkcjonalności aplikacji)</p>

<h3>3.2 Dane lokalizacji (nagrywanie GPS)</h3>
<p>Funkcja GPS jest <strong>opcjonalna</strong>. Nagrywanie uruchamiasz samodzielnie lub włączasz automatykę (CarPlay, Skróty lub iBeacon). Wtedy nagrywanie rozpoczyna się i kończy bez dalszych działań, także w tle.</p>
<ul>
  <li><strong>Automatyka iBeacon (opcjonalna):</strong> Gdy jest włączona, aplikacja stale pobiera lokalizację, także w tle, aby system iOS jej nie wstrzymał i mogła wykrywać podróże. Te pozycje nie są zapisywane ani przesyłane. Funkcję można wyłączyć w Ustawieniach → iBeacon-Automatik.</li>
  <li>Wraz z podróżą GPS zapisywane są: <strong>kilometry</strong>, <strong>czas podróży</strong>, <strong>adresy</strong> oraz przejechana <strong>trasa</strong> jako uproszczony ciąg punktów GPS.</li>
  <li>Trasa pozostaje zapisana wraz z podróżą na Twoim urządzeniu, a w wersji Fahrtkosten Pro jest synchronizowana przez Twoje własne konto iCloud. Deweloper jej nie otrzymuje ani nie analizuje.</li>
  <li>Pauza jest opcją ręczną podczas nagrywania (np. na postój); jeśli wstrzymane nagrywanie nie zostanie wznowione w ciągu 15 minut, zatrzymuje się automatycznie.</li>
</ul>
<p><strong>Uprawnienia:</strong> Nagrywanie w tle wymaga „Zawsze zezwalaj" na lokalizację. Dostęp do lokalizacji możesz cofnąć w dowolnym momencie w <em>Ustawieniach iPhone → Prywatność → Usługi lokalizacji → Fahrtkosten</em>.</p>
<p class="basis">Podstawa prawna: art. 6 ust. 1 lit. a RODO (wyraźna zgoda przez aktywację funkcji GPS)</p>

<h3>3.3 Skanowanie paragonów i OCR</h3>
<p>Rozpoznawanie tekstu odbywa się wyłącznie przy użyciu <strong>Apple Vision Framework</strong> – całkowicie lokalnie na Twoim urządzeniu. Zdjęcia paragonów nigdy nie opuszczają urządzenia.</p>
<p class="basis">Podstawa prawna: art. 6 ust. 1 lit. a RODO (zgoda przez aktywne korzystanie z funkcji skanowania)</p>

<h3>3.4 Zapytanie o ceny paliwa – API Tankerkönig</h3>
<p>Przy tworzeniu nowej podróży aplikacja pobiera aktualne ceny paliwa w pobliżu, jeśli dostęp do lokalizacji jest dozwolony. W tym celu Twoje bieżące <strong>współrzędne lokalizacji</strong> i wybrany rodzaj paliwa są przesyłane do <strong>API Tankerkönig</strong>. W przypadku pojazdów elektrycznych zapytanie nie jest wysyłane.</p>
<div class="box">
  <strong>Usługodawca:</strong> Tankerkönig-World GmbH, Niemcy<br>
  <strong>Przesyłane dane:</strong> Współrzędne geograficzne, rodzaj paliwa, promień wyszukiwania (50 km)<br>
  <strong>Przesyłanie:</strong> Szyfrowane przez HTTPS · Transfer do państw trzecich: Brak (serwery DE/UE)
</div>
<p class="basis">Podstawa prawna: art. 6 ust. 1 lit. a RODO (zgoda przez aktywne korzystanie z funkcji)</p>

<h3>3.5 Globalne wyszukiwanie</h3>
<p>Funkcja wyszukiwania przeszukuje wyłącznie lokalne wpisy we wszystkich kategoriach. Żadna zewnętrzna transmisja danych nie ma miejsca – wyszukiwanie działa całkowicie na Twoim urządzeniu.</p>
<p class="basis">Podstawa prawna: art. 6 ust. 1 lit. b RODO (wykonanie umowy)</p>

<h3>3.6 Apple MapKit (wyszukiwanie adresów)</h3>
<p>W celu ustalenia adresów współrzędne początku i końca podróży GPS są przesyłane do Apple. Punkt początkowy i cel są również przesyłane do Apple w celu obliczenia trasy. Więcej informacji: <a href="https://www.apple.com/legal/privacy/pl-ww/">apple.com/legal/privacy</a></p>
<p class="basis">Podstawa prawna: art. 6 ust. 1 lit. f RODO (uzasadniony interes – przyjazne wyświetlanie adresów)</p>

<h3>3.7 Zakupy i subskrypcja</h3>
<p>Fahrtkosten Pro (zakup jednorazowy) i Fahrtenbuch Plus (subskrypcja) są obsługiwane wyłącznie przez Apple. Aplikacja <strong>nie</strong> przetwarza żadnych danych płatniczych.</p>
<p class="basis">Podstawa prawna: art. 6 ust. 1 lit. b RODO (wykonanie umowy)</p>

<h3>3.8 Dzienniki błędów</h3>
<p>Aplikacja prowadzi lokalny dziennik błędów przechowywany wyłącznie na Twoim urządzeniu. Możesz go opcjonalnie wysłać e-mailem do dewelopera.</p>
<p class="basis">Podstawa prawna: art. 6 ust. 1 lit. a RODO (zgoda przez dobrowolne przesłanie)</p>

<hr>

<h2>4. Przegląd przetwarzanych danych</h2>
<table>
  <tr>
    <th>Kategoria danych</th><th>Przechowywanie</th><th>Udostępnianie</th><th>Podstawa prawna</th>
  </tr>
  <tr><td>Dane podróży i kosztów</td><td>Lokalnie, w wersji Pro także własne iCloud</td><td>Brak przekazywania deweloperowi</td><td>Art. 6(1)(b)</td></tr>
  <tr><td>Trasa GPS (nagrywanie)</td><td>Lokalnie, w wersji Pro także własne iCloud</td><td>Początek i koniec do Apple</td><td>Art. 6(1)(a)</td></tr>
  <tr><td>Zdjęcia paragonów (OCR)</td><td>Tylko RAM (nietrwałe)</td><td>Brak (lokalnie przez Vision)</td><td>Art. 6(1)(a)</td></tr>
  <tr><td>Współrzędne GPS (ceny paliwa)</td><td>Tymczasowo (tylko zapytanie API)</td><td>Tankerkönig API (DE/UE)</td><td>Art. 6(1)(a)</td></tr>
  <tr><td>Adresy (geokodowanie)</td><td>Lokalnie (tekst po podróży)</td><td>Krótko przez Apple MapKit</td><td>Art. 6(1)(f)</td></tr>
  <tr><td>Zapytania wyszukiwania</td><td>Tylko RAM</td><td>Brak</td><td>Art. 6(1)(b)</td></tr>
  <tr><td>Wydatki prywatne</td><td>Lokalnie, w wersji Pro także własne iCloud</td><td>Brak przekazywania deweloperowi</td><td>Art. 6(1)(b)</td></tr>
  <tr><td>Status zakupu</td><td>Lokalnie</td><td>Brak</td><td>Art. 6(1)(b)</td></tr>
  <tr><td>Dziennik błędów</td><td>Lokalnie (iOS)</td><td>Opcjonalnie e-mailem</td><td>Art. 6(1)(a)</td></tr>
</table>

<hr>

<h2>5. Bezpieczeństwo danych</h2>
<ul>
  <li><strong>iOS Data Protection:</strong> Wszystkie lokalnie przechowywane dane są chronione sprzętowym szyfrowaniem (AES-256).</li>
  <li><strong>Brak własnego serwera:</strong> Dane podróży nie są przesyłane na serwery dewelopera.</li>
  <li><strong>Przesyłanie HTTPS:</strong> Wszystkie zewnętrzne wywołania API są szyfrowane przez HTTPS/TLS.</li>
  <li><strong>Trasa GPS:</strong> Wraz z podróżą zapisywana jest uproszczona trasa. Pozycje używane do podtrzymania działania automatyki iBeacon nie są zapisywane.</li>
</ul>

<hr>

<h2>6. Okres przechowywania</h2>
<p>Dane są przechowywane tak długo, jak korzystasz z aplikacji. Możesz usunąć pojedyncze wpisy w dowolnym momencie przez przesunięcie lub wszystkie dane w <em>Ustawienia → Usuń dane</em>. Pełne usunięcie danych i ustawień następuje przez odinstalowanie aplikacji.</p>

<hr>

<h2>7. Twoje prawa (art. 15–22 RODO)</h2>
<p>Ponieważ wszystkie dane są przechowywane lokalnie na Twoim urządzeniu, masz nad nimi pełną kontrolę.</p>
<div class="right"><strong>Dostęp (art. 15)</strong> – Wszystkie dane są bezpośrednio widoczne w aplikacji. Zapytania na adres info@wagner-fahrtkosten.de.</div>
<div class="right"><strong>Sprostowanie (art. 16)</strong> – Wszystkie wpisy można edytować w dowolnym momencie w aplikacji.</div>
<div class="right"><strong>Usunięcie (art. 17)</strong> – Usuń przez przesunięcie lub wszystkie wpisy w Ustawienia → Usuń dane.</div>
<div class="right"><strong>Przeniesienie danych (art. 20)</strong> – Eksport jako CSV lub PDF przez zakładkę Przegląd → ikona Udostępnij.</div>
<div class="right"><strong>Cofnięcie zgody (art. 7 ust. 3)</strong> – Dostęp GPS możesz cofnąć w Ustawieniach iPhone → Prywatność → Usługi lokalizacji → Fahrtkosten.</div>
<div class="right"><strong>Skarga (art. 77)</strong> – Do Bawarskiego Urzędu Ochrony Danych (BayLDA): <a href="https://www.lda.bayern.de">lda.bayern.de</a></div>

<hr>

<h2>8. Zmiany niniejszej polityki prywatności</h2>
<p>Niniejsza polityka prywatności może być aktualizowana wraz z aktualizacjami aplikacji. Aktualna wersja jest zawsze dostępna w aplikacji w <em>Ustawienia → Informacje i prawo → Polityka prywatności</em>.</p>

<hr>

<h2>9. Kontakt</h2>
<div class="box">
  <strong>Thomas Wagner</strong><br>
  E-Mail: <a href="mailto:info@wagner-fahrtkosten.de">info@wagner-fahrtkosten.de</a><br>
  Zapytania będą odpowiedzone w ciągu 30 dni.
</div>

<p class="meta" style="margin-top:32px;">Fahrtkosten · Wersja 1.17.55 · Thomas Wagner · 31 grudnia 2026</p>

</body>
</html>
"""#

// ── ČEŠTINA ──────────────────────────────────────────────────────────────────
let datenschutzHTML_cs = #"""
<!DOCTYPE html>
<html lang="cs">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1.0">
<style>
  body { font-family: -apple-system, sans-serif; font-size: 15px; line-height: 1.6;
         color: #1c1c1e; padding: 16px; max-width: 100%; word-break: break-word; }
  h1 { font-size: 20px; font-weight: 700; margin-top: 0; color: #000000; }
  h2 { font-size: 17px; font-weight: 600; margin-top: 24px; color: #000000;
       border-bottom: 1px solid #e0e0e0; padding-bottom: 4px; }
  h3 { font-size: 15px; font-weight: 600; margin-top: 14px; color: #3a3a3c; }
  p  { margin: 8px 0; }
  .badge { display: inline-block; background: #e8f4fd; border-radius: 6px;
           padding: 4px 10px; font-size: 13px; margin: 3px 0; }
  .badge.ok   { background: #e6f7ec; }
  .badge.warn { background: #fff3e0; }
  .box { background: #f2f2f7; border-radius: 10px; padding: 12px 15px; margin: 10px 0; font-size: 14px; }
  .right { background: #eaf4ff; border-left: 3px solid #000000;
           border-radius: 0 8px 8px 0; padding: 10px 14px; margin: 8px 0; font-size: 14px; }
  ul { padding-left: 20px; margin: 8px 0; }
  li { margin: 5px 0; }
  table { border-collapse: collapse; width: 100%; margin: 12px 0; font-size: 13px; }
  th, td { border: 1px solid #c6c6c8; padding: 7px 9px; text-align: left; vertical-align: top; }
  th { background: #f2f2f7; font-weight: 600; }
  .meta { color: #636366; font-size: 13px; }
  .basis { color: #636366; font-size: 12px; font-style: italic; }
  a { color: #000000; }
  hr { border: none; border-top: 1px solid #e0e0e0; margin: 20px 0; }
  html[data-scheme="dark"] body { color: #f2f2f7; background: #1c1c1e; }
  html[data-scheme="dark"] h1 { color: #ffffff; }
  html[data-scheme="dark"] h2 { color: #ffffff; border-bottom-color: #3a3a3c; }
  html[data-scheme="dark"] h3 { color: #ebebf5; }
  html[data-scheme="dark"] .box { background: #2c2c2e; }
  html[data-scheme="dark"] .right { background: #1a2e40; border-left-color: #ffffff; }
  html[data-scheme="dark"] .badge { background: #1c3a5a; }
  html[data-scheme="dark"] .badge.ok { background: #0d2e1a; }
  html[data-scheme="dark"] .badge.warn { background: #2a1a00; }
  html[data-scheme="dark"] th { background: #2c2c2e; }
  html[data-scheme="dark"] th, html[data-scheme="dark"] td { border-color: #3a3a3c; }
  html[data-scheme="dark"] hr { border-top-color: #3a3a3c; }
  html[data-scheme="dark"] a { color: #64acff; }
</style>
</head>
<body>

<h1>Zásady ochrany osobních údajů</h1>
<p class="meta">Fahrtkosten App · Verze 1.17.55 · 31. prosince 2026<br>
Vývojář: Thomas Wagner · info@wagner-fahrtkosten.de</p>

<h2>Stručný přehled</h2>
<p><span class="badge ok">✅ Není vyžadována registrace ani uživatelský účet</span></p>
<p><span class="badge ok">✅ Data cest a nákladů na Vašem zařízení, s Pro také ve Vašem vlastním iCloudu</span></p>
<p><span class="badge ok">✅ Žádné sledování, reklamy ani analytické SDK</span></p>
<p><span class="badge ok">✅ GPS trasy se ukládají pouze s Vašimi cestami, nikoli u vývojáře</span></p>
<p><span class="badge ok">✅ Žádná data nejsou sdílena s vývojářem</span></p>
<p><span class="badge ok">✅ Skenování účtenek (OCR) probíhá zcela lokálně – bez cloudové služby</span></p>
<p><span class="badge ok">✅ Globální vyhledávání pracuje výhradně lokálně</span></p>
<p><span class="badge warn">⚠️ Vyhledávání adres (geokódování) přes Apple MapKit</span></p>
<p><span class="badge warn">⚠️ Dotaz na ceny paliva odesílá souřadnice polohy do API Tankerkönig</span></p>

<hr>

<h2>1. Správce osobních údajů</h2>
<div class="box">
  Správce ve smyslu GDPR (čl. 4 odst. 7 GDPR):<br><br>
  <strong>Thomas Wagner</strong><br>
  E-Mail: <a href="mailto:info@wagner-fahrtkosten.de">info@wagner-fahrtkosten.de</a>
</div>

<hr>

<h2>2. Zásady zpracování údajů</h2>
<p>Aplikace zpracovává osobní údaje v souladu s následujícími zásadami (čl. 5 GDPR):</p>
<ul>
  <li><strong>Omezení účelu:</strong> Údaje jsou shromažďovány výhradně pro účtování cestovních nákladů.</li>
  <li><strong>Minimalizace údajů:</strong> Zpracovávají se pouze údaje nezbytné pro daný účel.</li>
  <li><strong>Místní ukládání:</strong> Vaše záznamy se ukládají na Vašem zařízení a nepřenášejí se na servery vývojáře. S Fahrtkosten Pro se navíc synchronizují přes Váš vlastní iCloud.</li>
  <li><strong>Transparentnost:</strong> Tyto zásady plně popisují, jaké údaje jsou zpracovávány a jakým způsobem.</li>
</ul>

<hr>

<h2>3. Shromažďované a zpracovávané údaje</h2>

<h3>3.1 Údaje o cestách a nákladech</h3>
<p>Aplikace ukládá následující data na Vašem zařízení. S Fahrtkosten Pro se navíc synchronizují mezi Vašimi zařízeními Apple přes Váš vlastní iCloud. Vývojář k nim nemá přístup.</p>
<ul>
  <li><strong>Cesty:</strong> Datum, místo odjezdu a cíl, kilometry, čas odjezdu a příjezdu, vypočítaná doba jízdy, druh paliva, cena paliva, spotřeba, vypočítaná náhrada, poznámka</li>
  <li><strong>Pracovní doba a diety:</strong> Datum, region (tuzemsko / Švýcarsko / zahraničí), pracovní doba (začátek/konec), minuty přestávky, úroveň stravného, srážky za jídla třetích stran, poznámka</li>
  <li><strong>Ubytování:</strong> Datum příjezdu a odjezdu, počet nocí, město, název hotelu, částka (paušál nebo skutečná)</li>
  <li><strong>Náklady na vozidlo:</strong> Datum, kategorie, částka, poznámka, volitelný stav km</li>
  <li><strong>Cestovní výdaje:</strong> Datum, kategorie, částka, poznámka</li>
  <li><strong>Soukromé výdaje:</strong> Datum, popis, částka – zaznamenány odděleně, nepodléhají náhradě</li>
  <li><strong>Nastavení:</strong> Paušální sazby, typ pohonu s cenou a spotřebou, výběr jazyka, konfigurace gest přejetí</li>
</ul>
<p class="basis">Právní základ: čl. 6 odst. 1 písm. b) GDPR (plnění smlouvy / poskytování funkcí aplikace)</p>

<h3>3.2 Údaje o poloze (nahrávání GPS)</h3>
<p>Funkce GPS je <strong>volitelná</strong>. Nahrávání spustíte sami, nebo zapnete automatiku (CarPlay, Zkratky nebo iBeacon). Nahrávání pak začíná a končí bez dalšího zásahu, a to i na pozadí.</p>
<ul>
  <li><strong>Automatika iBeacon (volitelná):</strong> Pokud je zapnutá, aplikace průběžně zjišťuje polohu, a to i na pozadí, aby ji systém iOS nepozastavil a mohla rozpoznávat jízdy. Tyto polohy se neukládají ani nepřenášejí. Funkci lze vypnout v Nastavení → iBeacon-Automatik.</li>
  <li>S GPS cestou se ukládají: <strong>kilometry</strong>, <strong>doba jízdy</strong>, <strong>adresy</strong> a ujetá <strong>trasa</strong> jako zjednodušená řada GPS bodů.</li>
  <li>Trasa zůstává uložena spolu s cestou na Vašem zařízení a s Fahrtkosten Pro se synchronizuje přes Váš vlastní iCloud. Vývojář ji nedostává ani nevyhodnocuje.</li>
  <li>Pauza je ruční volba během nahrávání (např. pro zastávku); pokud pozastavené nahrávání není do 15 minut obnoveno, automaticky se zastaví.</li>
</ul>
<p><strong>Oprávnění:</strong> Nahrávání na pozadí vyžaduje „Vždy povolit" polohu. Přístup k poloze můžete kdykoli zrušit v <em>Nastavení iPhone → Soukromí → Poloha → Fahrtkosten</em>.</p>
<p class="basis">Právní základ: čl. 6 odst. 1 písm. a) GDPR (výslovný souhlas aktivací funkce GPS)</p>

<h3>3.3 Skenování účtenek a OCR</h3>
<p>Rozpoznávání textu probíhá výhradně pomocí <strong>Apple Vision Framework</strong> – zcela lokálně na Vašem zařízení. Fotografie účtenek nikdy neopustí zařízení.</p>
<p class="basis">Právní základ: čl. 6 odst. 1 písm. a) GDPR (souhlas aktivním použitím funkce skenování)</p>

<h3>3.4 Dotaz na ceny paliva – API Tankerkönig</h3>
<p>Při vytváření nové cesty aplikace načte aktuální ceny paliva v okolí, pokud je povolen přístup k poloze. Vaše aktuální <strong>souřadnice polohy</strong> a vybraný druh paliva se přitom odesílají do <strong>API Tankerkönig</strong>. U elektromobilů se dotaz neodesílá.</p>
<div class="box">
  <strong>Poskytovatel služby:</strong> Tankerkönig-World GmbH, Německo<br>
  <strong>Přenášená data:</strong> Zeměpisné souřadnice, druh paliva, poloměr vyhledávání (50 km)<br>
  <strong>Přenos:</strong> Šifrovaně přes HTTPS · Přenos do třetích zemí: Žádný (servery DE/EU)
</div>
<p class="basis">Právní základ: čl. 6 odst. 1 písm. a) GDPR (souhlas aktivním použitím funkce)</p>

<h3>3.5 Globální vyhledávání</h3>
<p>Funkce vyhledávání prohledává pouze lokálně uložené záznamy ve všech kategoriích. Neprobíhá žádný externí přenos dat – vyhledávání běží zcela na Vašem zařízení.</p>
<p class="basis">Právní základ: čl. 6 odst. 1 písm. b) GDPR (plnění smlouvy)</p>

<h3>3.6 Apple MapKit (vyhledávání adres)</h3>
<p>Pro zjištění adres se souřadnice začátku a konce GPS cesty přenášejí společnosti Apple. Pro výpočet trasy se společnosti Apple předává také výchozí místo a cíl. Více informací: <a href="https://www.apple.com/legal/privacy/cs-ww/">apple.com/legal/privacy</a></p>
<p class="basis">Právní základ: čl. 6 odst. 1 písm. f) GDPR (oprávněný zájem – uživatelsky přívětivé zobrazení adresy)</p>

<h3>3.7 Nákupy a předplatné</h3>
<p>Fahrtkosten Pro (jednorázový nákup) a Fahrtenbuch Plus (předplatné) zajišťuje výhradně Apple. Aplikace <strong>nezpracovává</strong> žádné platební údaje.</p>
<p class="basis">Právní základ: čl. 6 odst. 1 písm. b) GDPR (plnění smlouvy)</p>

<h3>3.8 Protokoly chyb</h3>
<p>Aplikace vede lokální protokol chyb uložený výhradně na Vašem zařízení. Volitelně jej můžete zaslat e-mailem vývojáři.</p>
<p class="basis">Právní základ: čl. 6 odst. 1 písm. a) GDPR (souhlas dobrovolným zasláním)</p>

<hr>

<h2>4. Přehled zpracovávaných údajů</h2>
<table>
  <tr>
    <th>Kategorie údajů</th><th>Úložiště</th><th>Sdílení</th><th>Právní základ</th>
  </tr>
  <tr><td>Data cest a nákladů</td><td>Lokálně, s Pro také vlastní iCloud</td><td>Žádné vývojáři</td><td>Čl. 6(1)(b)</td></tr>
  <tr><td>GPS trasa (nahrávání)</td><td>Lokálně, s Pro také vlastní iCloud</td><td>Začátek a konec společnosti Apple</td><td>Čl. 6(1)(a)</td></tr>
  <tr><td>Fotografie účtenek (OCR)</td><td>Pouze RAM (netrvalé)</td><td>Žádné (lokálně přes Vision)</td><td>Čl. 6(1)(a)</td></tr>
  <tr><td>GPS souřadnice (ceny paliva)</td><td>Dočasně (pouze API dotaz)</td><td>Tankerkönig API (DE/EU)</td><td>Čl. 6(1)(a)</td></tr>
  <tr><td>Adresy (geokódování)</td><td>Lokálně (text po cestě)</td><td>Krátce přes Apple MapKit</td><td>Čl. 6(1)(f)</td></tr>
  <tr><td>Vyhledávací dotazy</td><td>Pouze RAM</td><td>Žádné</td><td>Čl. 6(1)(b)</td></tr>
  <tr><td>Soukromé výdaje</td><td>Lokálně, s Pro také vlastní iCloud</td><td>Žádné vývojáři</td><td>Čl. 6(1)(b)</td></tr>
  <tr><td>Stav nákupu</td><td>Lokálně</td><td>Žádné</td><td>Čl. 6(1)(b)</td></tr>
  <tr><td>Protokol chyb</td><td>Lokálně (iOS)</td><td>Volitelně e-mailem</td><td>Čl. 6(1)(a)</td></tr>
</table>

<hr>

<h2>5. Zabezpečení dat</h2>
<ul>
  <li><strong>iOS Data Protection:</strong> Veškerá lokálně uložená data jsou chráněna hardwarovým šifrováním (AES-256).</li>
  <li><strong>Žádný vlastní server:</strong> Vaše cestovní data nejsou přenášena na servery vývojáře.</li>
  <li><strong>Přenos HTTPS:</strong> Veškerá volání externích API jsou šifrována přes HTTPS/TLS.</li>
  <li><strong>GPS trasa:</strong> S každou cestou se ukládá zjednodušená trasa. Polohy používané k udržení automatiky iBeacon v chodu se neukládají.</li>
</ul>

<hr>

<h2>6. Doba uchovávání</h2>
<p>Data jsou uchovávána po dobu, kdy aplikaci používáte. Jednotlivé záznamy můžete kdykoli smazat přejetím nebo všechna data v <em>Nastavení → Smazat data</em>. Úplné smazání dat včetně nastavení provedete odinstalováním aplikace.</p>

<hr>

<h2>7. Vaše práva (čl. 15–22 GDPR)</h2>
<p>Protože veškerá data jsou uložena lokálně na Vašem zařízení, máte nad nimi plnou kontrolu.</p>
<div class="right"><strong>Přístup (čl. 15)</strong> – Veškerá data jsou přímo viditelná v aplikaci. Dotazy na info@wagner-fahrtkosten.de.</div>
<div class="right"><strong>Oprava (čl. 16)</strong> – Všechny záznamy lze kdykoli upravit v aplikaci.</div>
<div class="right"><strong>Výmaz (čl. 17)</strong> – Smazat přejetím nebo vše v Nastavení → Smazat data.</div>
<div class="right"><strong>Přenositelnost (čl. 20)</strong> – Export jako CSV nebo PDF přes záložku Přehled → ikona Sdílet.</div>
<div class="right"><strong>Odvolání souhlasu (čl. 7 odst. 3)</strong> – Přístup GPS lze kdykoli zrušit v Nastavení iPhone → Soukromí → Poloha → Fahrtkosten.</div>
<div class="right"><strong>Stížnost (čl. 77)</strong> – Bavorskému úřadu pro ochranu údajů (BayLDA): <a href="https://www.lda.bayern.de">lda.bayern.de</a></div>

<hr>

<h2>8. Změny těchto zásad</h2>
<p>Tyto zásady ochrany osobních údajů mohou být aktualizovány s aktualizacemi aplikace. Aktuální verze je vždy dostupná v aplikaci v <em>Nastavení → Info a právní → Zásady ochrany osobních údajů</em>.</p>

<hr>

<h2>9. Kontakt</h2>
<div class="box">
  <strong>Thomas Wagner</strong><br>
  E-Mail: <a href="mailto:info@wagner-fahrtkosten.de">info@wagner-fahrtkosten.de</a><br>
  Dotazy budou zodpovězeny do 30 dnů.
</div>

<p class="meta" style="margin-top:32px;">Fahrtkosten · Verze 1.17.55 · Thomas Wagner · 31. prosince 2026</p>

</body>
</html>
"""#

// ─────────────────────────────────────────────────────────────────────────────
// APP-FUNKTIONEN & ANLEITUNG
// ─────────────────────────────────────────────────────────────────────────────
let hilfeHTML = #"""
<!DOCTYPE html>
<html lang="de">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1.0">
<style>
  body { font-family: -apple-system, sans-serif; font-size: 15px; line-height: 1.6;
         color: #1c1c1e; padding: 16px; max-width: 100%; word-break: break-word; }
  h1 { font-size: 22px; font-weight: 700; margin-top: 0; }
  h2 { font-size: 17px; font-weight: 600; margin-top: 28px; border-bottom: 1px solid #e0e0e0; padding-bottom: 4px; }
  h3 { font-size: 15px; font-weight: 600; margin-top: 14px; }
  p  { margin: 8px 0; }
  .subtitle { font-size: 16px; color: #636366; margin-top: -4px; margin-bottom: 16px; }
  .version { display: inline-block; background: #e8f4fd; border-radius: 6px;
             padding: 3px 10px; font-size: 13px; font-weight: 600; color: #0055bb; }
  .feature { padding: 5px 0; margin: 3px 0; font-size: 14px; line-height: 1.5; }
  .note { background: #fff3e0; border-left: 3px solid #ff9500;
          border-radius: 0 6px 6px 0; padding: 8px 12px; margin: 8px 0; font-size: 14px; }
  .tip  { background: #eaf4ff; border-left: 3px solid #007aff;
          border-radius: 0 6px 6px 0; padding: 8px 12px; margin: 8px 0; font-size: 14px; }
  ul { padding-left: 20px; margin: 8px 0; }
  li { margin: 5px 0; }
  table { border-collapse: collapse; width: 100%; margin: 12px 0; font-size: 13px; }
  th, td { border: 1px solid #c6c6c8; padding: 7px 9px; text-align: left; }
  th { background: #f2f2f7; font-weight: 600; }
  .meta { color: #636366; font-size: 13px; }
  a { color: #007aff; }
  hr { border: none; border-top: 1px solid #e0e0e0; margin: 24px 0; }
  details.faq { background: #ffffff; border-radius: 12px; margin-bottom: 10px;
                overflow: hidden; box-shadow: 0 1px 3px rgba(0,0,0,0.07); }
  details.faq summary { list-style: none; cursor: pointer; padding: 13px 16px;
                         display: flex; align-items: center; justify-content: space-between;
                         gap: 10px; font-weight: 600; font-size: 14px; user-select: none; }
  details.faq summary::-webkit-details-marker { display: none; }
  details.faq summary:hover { background: #f8f8f8; }
  details.faq[open] summary { border-bottom: 1px solid #e5e5ea; }
  .faq-chevron { font-size: 12px; color: #8e8e93; transition: transform 0.2s; flex-shrink: 0; }
  details.faq[open] .faq-chevron { transform: rotate(90deg); }
  .faq-body { padding: 12px 16px 14px; font-size: 14px; line-height: 1.6; }
  html[data-scheme="dark"] body { color: #f2f2f7; background: #1c1c1e; }
  html[data-scheme="dark"] h1, html[data-scheme="dark"] h2 { color: #ffffff; }
  html[data-scheme="dark"] h2 { border-bottom-color: #3a3a3c; }
  html[data-scheme="dark"] .version { background: #1c3a5a; color: #4da3ff; }
  html[data-scheme="dark"] .note { background: #2a1a00; border-left-color: #ff9f0a; }
  html[data-scheme="dark"] .tip  { background: #0a1e38; border-left-color: #4da3ff; }
  html[data-scheme="dark"] th { background: #2c2c2e; }
  html[data-scheme="dark"] th, html[data-scheme="dark"] td { border-color: #3a3a3c; }
  html[data-scheme="dark"] hr { border-top-color: #3a3a3c; }
  html[data-scheme="dark"] a { color: #4da3ff; }
  html[data-scheme="dark"] details.faq { background: #2c2c2e; box-shadow: 0 1px 3px rgba(0,0,0,0.3); }
  html[data-scheme="dark"] details.faq summary:hover { background: #3a3a3c; }
  html[data-scheme="dark"] details.faq[open] summary { border-bottom-color: #3a3a3c; }
  html[data-scheme="dark"] .faq-body { color: #f2f2f7; }
</style>
</head>
<body>

<h1>Fahrtkosten</h1>
<p class="subtitle">Dienstreisen professionell, korrekt &amp; steuerkonform abrechnen.</p>
<p><span class="version">Version 1.17.55</span></p>

<p>Fahrtkosten ist dein digitaler Reisekostenassistent für iPhone, iPad und Mac. Die App erfasst alle erstattungsfähigen Kosten einer Dienstreise – Fahrten, Verpflegung, Übernachtungen und Fahrzeugkosten – an einem Ort, berechnet alles automatisch nach den aktuellen gesetzlichen Pauschalsätzen und erstellt auf Knopfdruck eine fertige Abrechnung.</p>

<h2>Verfügbare Plattformen</h2>
<div class="feature">📱 <strong>iPhone &amp; iPad</strong> – Vollständiger Funktionsumfang inkl. GPS-Aufzeichnung, Live Activity, CarPlay und Apple Watch-Verbindung. Erfordert iOS 17 oder neuer.</div>
<div class="feature">💻 <strong>Mac (Apple Silicon)</strong> – Fahrtkosten läuft als „Designed for iPad" nativ auf Macs mit M1 oder neuer (macOS 14+). Alle Datenverwaltungsfunktionen verfügbar. GPS-Aufzeichnung, Live Activity, Dynamic Island und CarPlay sind iPhone-spezifisch und auf dem Mac nicht verfügbar.</div>
<div class="feature">⌚ <strong>Apple Watch</strong> – GPS-Fahrten direkt vom Handgelenk starten und stoppen. Erfordert watchOS 10 oder neuer.</div>

<hr>

<h2>Alle Features auf einen Blick</h2>
<div class="feature">🚗 <strong>Fahrten &amp; Kilometerpauschale</strong> – automatisch berechnet nach § 9 EStG (0,38 €/km, anpassbar)</div>
<div class="feature">🕐 <strong>Abfahrts- &amp; Ankunftszeit</strong> – pro Fahrt erfassbar, fließt in Verpflegungspauschale ein</div>
<div class="feature">📍 <strong>GPS-Streckenaufzeichnung</strong> – Hintergrundtracking mit manueller Pause und automatischem Stopp (CarPlay/Kurzbefehl)</div>
<div class="feature">🗺️ <strong>Apple Maps Integration</strong> – Kilometerzahl per Adresseingabe automatisch berechnen</div>
<div class="feature">🚘 <strong>CarPlay-Integration</strong> – GPS starten/stoppen, laufende Fahrt und Monatsübersicht direkt am Fahrzeugdisplay</div>
<div class="feature">⛽ <strong>5 Antriebsarten</strong> – Super E5, E10, Diesel, Elektro, Hybrid; Preis &amp; Verbrauch je Antriebsart getrennt gespeichert</div>
<div class="feature">⚡ <strong>Elektro &amp; Hybrid</strong> – Verbrauch in kWh/100 km; Hybrid berechnet Strom- und Benzinkosten getrennt</div>
<div class="feature">🔋 <strong>Live-Spritpreise</strong> – günstigster Preis in der Nähe via Tankerkönig API (Benzin/Diesel)</div>
<div class="feature">🍽️ <strong>Verpflegungspauschale</strong> – Fahrzeit + Arbeitszeit kombiniert, 3 Regionen (Inland, Schweiz, Ausland)</div>
<div class="feature">🔧 <strong>Monteurszulage</strong> – Lohnbestandteil, separat von der Verpflegungspauschale erfasst: 12 € Inland/am Werk, 50 € Ausland/Schweiz außerhalb des Werks; Sätze und Werk-Standort frei einstellbar</div>
<div class="feature">⏸️ <strong>Pausenzeit</strong> – abziehbare Pause pro Arbeitszeiterfassung einstellbar (0–120 min, 15-min-Schritte)</div>
<div class="feature">☕ <strong>Frühstück-Abrechnung</strong> – Verpflegung von Dritten abziehbar; eigenes bezahltes Frühstück addierbar</div>
<div class="feature">🏨 <strong>Übernachtungen</strong> – Pauschale oder tatsächliche Kosten; Check-in/Check-out mit automatischer Nächteberechnung</div>
<div class="feature">🔧 <strong>KFZ-Kosten</strong> – 9 Kategorien: Werkstatt · Leasing · Versicherung · TÜV/HU · KFZ-Steuer · Reifen · Strom/Laden · Fahrzeugwäsche · Sonstiges</div>
<div class="feature">📋 <strong>Reisespesen</strong> – 8 Kategorien: Werkstatt · Leasing · Vignette/Maut · Benzin · Strom/Laden · KFZ-Steuer · KFZ-Versicherung · Sonstiges</div>
<div class="feature">🔒 <strong>Private Ausgaben</strong> – separat erfasst, nicht in Gesamterstattung eingerechnet</div>
<div class="feature">🔍 <strong>Globale Suche</strong> – Freitextsuche und Datumsfilter über alle Kategorien gleichzeitig; Treffer werden direkt hervorgehoben</div>
<div class="feature">⌚ <strong>Apple Watch</strong> – Fahrten direkt am Handgelenk starten/stoppen; GPS-Fahrten per Watch-GPS; Monatsübersicht auf der Watch</div>
<div class="feature">📷 <strong>Belegscan</strong> – OCR per Kamera, Foto oder PDF; Betrag, Datum und Name automatisch erkannt; bei KFZ-Belegen werden alle Einzelpositionen separat erfasst</div>
<div class="feature">📊 <strong>Gesamtübersicht</strong> – Zeitraum-Filter (Woche · Monat · Jahr), aufklappbare Kacheln je Kategorie</div>
<div class="feature">📤 <strong>Export als CSV und PDF</strong> – inkl. Kilometer, Start- und Zielort, alle Kategorien</div>
<div class="feature">💾 <strong>Backup &amp; Wiederherstellen</strong> – lokal in der Dateien-App speichern oder per AirDrop/E-Mail/Cloud teilen</div>
<div class="feature">📋 <strong>Einträge duplizieren</strong> – Fahrten, Arbeitszeit und Übernachtungen per Swipe oder Langdruck kopieren</div>
<div class="feature">👆 <strong>Konfigurierbare Wischgesten</strong> – Aktion und Farbe für Swipe links/rechts frei wählbar</div>
<div class="feature">🌐 <strong>Mehrsprachig</strong> – Deutsch 🇩🇪 · Englisch 🇬🇧 · Polnisch 🇵🇱 · Tschechisch 🇨🇿</div>
<div class="feature">⚙️ <strong>Alle Pauschalsätze anpassbar</strong> – oder per Knopfdruck auf gesetzliche Standardwerte zurücksetzen</div>
<div class="feature">🔒 <strong>Keine Registrierung, kein Konto</strong> – alle Daten bleiben ausschließlich auf deinem Gerät</div>

<hr>

<h2>Tab Fahrten</h2>
<p>Erfasse dienstliche Fahrten mit Datum, Start- und Zielort und Kilometerzahl. Die Erstattung berechnet sich sofort: <em>Kilometer × Kilometerpauschale</em>. Abfahrts- und Ankunftszeit werden per Uhrzeit-Picker erfasst und fließen automatisch in die Verpflegungspauschale des Tages ein.</p>
<p>Antriebsart, Preis und Verbrauch sind in den Einstellungen dauerhaft voreinstellbar – pro Kraftstoffart getrennt gespeichert. Start- und Zieladresse können direkt eingegeben werden, die Kilometer werden via Apple Maps automatisch berechnet.</p>
<div class="tip">💡 <strong>Elektro &amp; Hybrid:</strong> Bei Elektrofahrzeugen wird der Verbrauch in kWh/100 km und der Preis in €/kWh erfasst. Hybrid berechnet Strom- und Benzinkosten getrennt und summiert sie automatisch.</div>
<div class="tip">💡 Einträge per Swipe oder Langdruck duplizieren – praktisch für regelmäßige Strecken.</div>

<h2>GPS-Aufzeichnung</h2>
<p>Starte die Live-Aufzeichnung über die GPS-Kachel in der Fahrten-Ansicht. Die App zeichnet die Strecke präzise im Hintergrund auf – auch wenn du das iPhone weglegest oder der Bildschirm gesperrt ist. Nach dem Stopp werden Kilometer und Fahrzeit automatisch ins Fahrtformular übernommen.</p>
<div class="note">ℹ️ Für die Hintergrundaufzeichnung ist der Standortzugriff „Immer erlauben" erforderlich: Einstellungen → Datenschutz → Ortungsdienste → Fahrtkosten.</div>
<div class="note">ℹ️ GPS-Aufzeichnung, Live Activity und CarPlay sind iPhone-spezifische Funktionen und auf dem Mac nicht verfügbar.</div>
<div class="tip">💡 Pause ist eine manuelle Option während der Aufzeichnung (z.&nbsp;B. für einen Zwischenstopp). Automatisch beendet wird die Fahrt beim Trennen von CarPlay/Kurzbefehl – oder nach 15 Minuten, falls eine Pause mal nicht fortgesetzt wird.</div>
<div class="tip">🚘 CarPlay-Nutzer sehen den Aufzeichnungsstatus direkt im Fahrzeugdisplay.</div>

<h2>Spritpreisabfrage</h2>
<p>Beim Anlegen einer neuen Fahrt tippst du auf den orangenen Kreis neben dem Spritpreisfeld. Nach einer Bestätigung, dass dein aktueller Standort verwendet wird, fragt die App die <strong>Tankerkönig API</strong> ab und trägt automatisch den aktuellen Preis im Umkreis von 50 km ein – für Benzin (E5/E10) und Diesel. Bei Elektroantrieb wird der in den Einstellungen gespeicherte Strompreis verwendet.</p>

<h2>Tab Arbeitszeit &amp; Verpflegung</h2>
<p>Erfasse die Arbeitszeit eines Tages mit Start- und Endzeit. Die App erkennt automatisch alle Fahrten des gleichen Tages und addiert Fahrzeit + Arbeitszeit zur <strong>Gesamtarbeitszeit</strong>. Optional kannst du eine <strong>Pausenzeit</strong> in 15-Minuten-Schritten (bis zu 120 min) abziehen.</p>
<table>
  <tr><th>Region</th><th>unter 3h</th><th>3 – 6h</th><th>ab 6h</th></tr>
  <tr><td>Inland (Deutschland)</td><td>0 €</td><td>14 €</td><td>28 €</td></tr>
  <tr><td>Schweiz</td><td>0 €</td><td>20 €</td><td>35 €</td></tr>
  <tr><td>Ausland</td><td>0 €</td><td>20 €</td><td>35 €</td></tr>
</table>
<p>Zusätzlich kann eine <strong>Monteurszulage</strong> erfasst werden: 12 € bei Region Inland. Das Werk (Standort in den Einstellungen hinterlegt, z. B. Steffisburg) liegt selbst in der Schweiz – bei Region Schweiz gilt daher immer die Schweiz-Zulage (18 CHF, wird automatisch in € umgerechnet). Bei Region Ausland gilt die Auslands-Zulage (50 €), außer „Am Werk gearbeitet" ist angehakt – dann gilt ebenfalls die Schweiz-Zulage statt der Auslands-Zulage. Die Monteurszulage wird üblicherweise über den Lohn ausbezahlt (steuer- und sozialversicherungspflichtiger Arbeitslohn) und ist deshalb <strong>nicht</strong> Teil der steuerfreien Verpflegungspauschale/Erstattung – sie wird in Liste, Formular, PDF- und CSV-Export klar getrennt als eigene Position ausgewiesen.</p>
<p>Ebenfalls separat: die <strong>Wochenend-/Feiertagszulage</strong> – eine Tagespauschale für Einsätze an Samstagen, Sonntagen oder manuell markierten Feiertagen. Bei Region Inland/Schweiz gilt der „Europa"-Tarif (60 € bzw. 90 CHF, automatisch in € umgerechnet), bei Region Ausland der „Übrige Gebiete"-Tarif (72 €) – außer „Am Werk gearbeitet" ist angehakt, dann gilt ebenfalls der Schweiz-Satz. Bei Weiterbildung/Schulung entfällt die Zulage. Wie die Monteurszulage wird sie über den Lohn ausbezahlt und getrennt von der Verpflegungspauschale ausgewiesen.</p>
<p>Fällt das gewählte Datum auf einen Samstag oder Sonntag, muss vor dem Speichern gewählt werden: „Gearbeitet" (dann gilt zusätzlich die Wochenendzulage) oder „Unterwegs/nicht zuhause – nur Pauschale" (dann gilt nur die normale Verpflegungspauschale, keine Wochenendzulage) – so verhindern Tippfehler beim Datum versehentliche Wochenend-Einträge, ohne die berechtigte Pauschale für reine Abwesenheitstage zu blockieren.</p>

<h2>Tab Übernachtung</h2>
<p>Erfasse Hotelübernachtungen mit Check-in- und Check-out-Datum – die Anzahl der Nächte wird automatisch berechnet. Wähle zwischen <strong>Pauschale</strong> oder <strong>tatsächlichen Kosten</strong>. Belege per Kamera oder Foto-Import scannen – OCR erkennt Betrag, Datum und Hotelname automatisch.</p>

<h2>Apple Watch</h2>
<p>Die Fahrtkosten Watch-App läuft eigenständig auf der Apple Watch und bietet zwei Möglichkeiten:</p>
<ul>
  <li><strong>Manuelle Fahrt:</strong> Start- und Zielort direkt auf der Watch eingeben – die Fahrt wird ans iPhone übertragen.</li>
  <li><strong>GPS-Fahrt:</strong> Fahrt per Tippen starten – die Watch nutzt ihren eigenen GPS-Chip und zeichnet die Strecke auf. Nach dem Stopp werden Kilometer, Start- und Zielort automatisch ans iPhone übergeben und als Fahrt gespeichert.</li>
</ul>
<p>Zusätzlich zeigt die Watch die aktuelle Monatsübersicht mit Gesamterstattung. Ein Langdruck öffnet das Kontextmenü zum manuellen Aktualisieren.</p>
<div class="tip">💡 Die GPS-Fahrt funktioniert auch ohne iPhone in der Nähe – Daten werden übertragen, sobald die Verbindung wieder besteht.</div>

<h2>Tab KFZ-Kosten</h2>
<p>Erfasse alle fahrzeugbezogenen Ausgaben in <strong>9 Kategorien</strong>: Werkstatt, Leasing, Versicherung, TÜV/HU, KFZ-Steuer, Reifen, Strom/Laden, Fahrzeugwäsche, Sonstiges. Der <strong>Zeitfilter</strong> (Woche / Monat / Jahr) filtert alle Kategorien gleichzeitig.</p>
<p>Belege per Kamera oder Foto-Import scannen – bei Werkstattrechnungen mit mehreren Positionen erkennt die App alle Einzelposten automatisch. In einem Überprüfungs-Sheet kannst du Kategorie, Bezeichnung und Betrag vor dem Speichern anpassen.</p>
<div class="note">ℹ️ KFZ-Kosten fließen nicht in die Gesamterstattung ein. Sie dienen der persönlichen Fahrzeugkostenübersicht.</div>

<h2>Tab Übersicht</h2>
<p>Alle Posten auf einen Blick: <strong>Gesamterstattung</strong> oben als dunkle Kachel (Fahrten + Verpflegung + Übernachtung), darunter aufklappbare Detailkacheln. Zeitraum-Filter (Woche · Monat · Jahr) oben. Export als CSV oder PDF über das Menü oben rechts.</p>

<h2>Tab Suche (NEU in 1.14.1)</h2>
<p>Die neue globale Suchfunktion durchsucht <strong>alle Kategorien gleichzeitig</strong> – Fahrten, Arbeitszeit, Übernachtungen, KFZ-Kosten und Reisespesen. Du kannst nach beliebigem Text suchen (Orte, Notizen, Hotelnamen, Kategorien) oder ein bestimmtes Datum auswählen. Kombiniere Text und Datum für präzise Ergebnisse.</p>
<ul>
  <li>Suchergebnisse sind nach Kategorie gruppiert mit Trefferanzahl</li>
  <li>Gefundene Textpassagen werden orange hervorgehoben</li>
  <li>Antippen eines Treffers öffnet direkt das Bearbeitungsformular</li>
  <li>Datumsfilter per Kalender-Button oben rechts</li>
</ul>
<div class="tip">💡 Tipp: Suche nach einem Datum ohne Textbegriff – so findest du alle Einträge eines bestimmten Tages kategorienübergreifend.</div>

<h2>Einstellungen</h2>
<p>Alle Pauschalsätze individuell anpassbar: Kilometerpauschale (Standard: 0,38 €/km), Verpflegungssätze (3 Stufen für Inland, Schweiz, Ausland), Monteurszulage (12 € Inland / 50 € Ausland, Werk-Standort frei einstellbar), Übernachtung/Frühstück, Antriebsart &amp; Kraftstoffpreise. Wischgesten, Backup und Protokoll sind als aufklappbare Menüs zusammengefasst.</p>

<h2>Backup &amp; Wiederherstellen</h2>
<p>Alle Daten lassen sich als JSON-Backup sichern. Über <strong>Lokal speichern</strong> wird das Backup in der Dateien-App abgelegt. Über <strong>Teilen</strong> kannst du es per AirDrop, E-Mail oder in Cloud-Dienste exportieren. Es werden maximal 10 lokale Backups aufbewahrt.</p>
<p>Das Backup sichert seit Version 1.17.43 auch alle Einstellungen: Heimatadresse, Kraftstoffart, Kraftstoffpreise (E5, E10, Diesel, Elektro, Hybrid) und Verbrauchswerte. Diese werden beim Wiederherstellen automatisch eingetragen – du musst sie nicht mehr manuell nachtragen.</p>
<div class="tip">💡 Vor dem Löschen aller Daten immer ein Backup erstellen! Die Aktion kann nicht rückgängig gemacht werden.</div>

<hr>

<h2>Häufige Fragen (FAQ)</h2>

<details class="faq">
  <summary>Warum stimmt meine Verpflegungspauschale nicht?<span class="faq-chevron">›</span></summary>
  <div class="faq-body">
    Die Verpflegungspauschale ergibt sich aus der <strong>Gesamtarbeitszeit des Tages</strong> – also Fahrzeit aller Fahrten des gleichen Datums plus der eingetragenen Arbeitszeit. Prüfe ob Abfahrts- und Ankunftszeit bei deinen Fahrten korrekt eingetragen sind. Weniger als 3h Gesamtzeit ergibt 0 €.
  </div>
</details>

<details class="faq">
  <summary>Wie nutze ich die Suchfunktion?<span class="faq-chevron">›</span></summary>
  <div class="faq-body">
    Tippe auf den Tab <strong>Suche</strong> in der unteren Leiste. Gib einen Suchbegriff ein (z.B. Ortsname, Hotelname, Notiz) oder wähle über den Kalender-Button ein Datum. Treffer werden in allen Kategorien gleichzeitig gesucht und nach Kategorie gruppiert angezeigt. Tippe auf einen Eintrag um ihn direkt zu bearbeiten.<br><br>
    <strong>Bereichsfilter:</strong> Tippe auf das Filter-Symbol um Fahrten nach km-Bereich oder Eintraege nach Betrag einzugrenzen. Aktive Filter werden als Chips unter dem Suchfeld angezeigt und lassen sich einzeln entfernen.<br><br>
    <strong>Ortsvorschlaege:</strong> Im leeren Suchfeld erscheinen deine haeufigsten Orte als antippbare Chips – ideal zum schnellen Filtern.<br><br>
    <strong>Gefilterter Export:</strong> Sobald Ergebnisse angezeigt werden, erscheint unten eine Zusammenfassung (Fahrten · km · €) mit einem Export-Symbol. Darüber lassen sich die aktuell gefilterten Ergebnisse direkt als PDF exportieren.
  </div>
</details>

<details class="faq">
  <summary>Wie erfasse ich ein Elektro- oder Hybridfahrzeug?<span class="faq-chevron">›</span></summary>
  <div class="faq-body">
    Wähle beim Anlegen einer Fahrt unter „Antriebsart" den Typ <strong>Elektro</strong> oder <strong>Hybrid</strong>. Bei Elektro gibst du Verbrauch in kWh/100 km und Preis in €/kWh ein. Hybrid berechnet Strom- und Benzinkosten getrennt und summiert automatisch. Standardwerte dauerhaft in den Einstellungen vorbelegen.
  </div>
</details>

<details class="faq">
  <summary>Wie funktioniert die GPS-Aufzeichnung?<span class="faq-chevron">›</span></summary>
  <div class="faq-body">
    Starte die Aufzeichnung über die GPS-Kachel im Fahrten-Tab. Der Standortzugriff muss auf „Immer erlauben" gesetzt sein (Einstellungen → Datenschutz → Ortungsdienste → Fahrtkosten). Die Aufzeichnung endet automatisch beim Trennen von CarPlay oder der Kurzbefehle-Automation; ohne beides stoppst du manuell über die Stopp-Taste.<br><br>
    <strong>Manuelle Pause:</strong> Während der Aufzeichnung kannst du die Fahrt jederzeit manuell pausieren – z.B. für einen Zwischenstopp. Tippe auf <strong>Pause</strong>, um die Aufzeichnung anzuhalten, und auf <strong>Fortsetzen</strong>, um sie wieder zu starten. Wird eine pausierte Aufzeichnung 15 Minuten lang nicht fortgesetzt, speichert die App die Fahrt automatisch.<br><br>
    <strong>Start-/Zielort per Kurzbefehl:</strong> Der Kurzbefehl-Stopp speichert die Fahrt zuerst immer sofort mit den Kilometern, die Adresse wird danach im Hintergrund ergänzt. Klappt das nicht schnell genug (z.&nbsp;B. schlechter Empfang), stehen Start-/Zielort als „Startort"/„Zielort" und lassen sich im Bearbeiten-Sheet nachtragen.<br><br>
    <strong>Nicht nur Bluetooth:</strong> „GPS-Fahrt starten"/„stoppen" sind normale Kurzbefehle-Aktionen und funktionieren mit jedem Automations-Auslöser – auch WLAN-Verbindung, Ankunft/Verlassen eines Orts oder ein NFC-Tag im Auto.<br><br>
    <strong>Startlücke beim Auslösen:</strong> Zwischen dem Auslösen von „GPS-Fahrt starten" und dem ersten frischen Standort-Fix können einige Sekunden vergehen. Ist eine von CoreLocation zwischengespeicherte letzte Position vorhanden, aktuell genug (jünger als 2 Minuten) und ausreichend genau, wird sie als Startpunkt übernommen – die in dieser kurzen Zeit bereits gefahrene Strecke geht dadurch nicht verloren.<br><br>
    <strong>GPS-light:</strong> Unter Einstellungen → GPS / CarPlay lässt sich „GPS-light für automatische Fahrten" aktivieren. Dann wird bei automatisch gestarteten Fahrten (CarPlay/Kurzbefehl) nur ein Standort bei Start und einer bei Ziel erfasst statt einer durchgehenden Route, die Strecke ergibt sich als Luftlinie dazwischen – zuverlässiger und akkuschonender, besonders bei reiner Bluetooth-Automation ohne CarPlay, allerdings ohne aufgezeichnete Route. Manuelles Starten über die Fahrten-Liste ist davon nicht betroffen.<br><br>
    <strong>iBeacon-Automatik:</strong> Unter Einstellungen → iBeacon-Automatik lässt sich zusätzlich ein Batterie-iBeacon im Auto hinterlegen (UUID, optional Major/Minor). Das Auto wird dann über Bluetooth-Reichweite statt über die Fahrzeug-Freisprecheinrichtung erkannt, was für Autos ohne eigene Bluetooth-Automation eine Alternative ist. Läuft parallel zu CarPlay und Kurzbefehl-Automation, ohne sich gegenseitig zu stören, und startet erst nach einer kurzen Bewegungsbestätigung, damit bloßes Einsteigen ohne Losfahren keine Fahrt auslöst. Erkennt der Beacon auch bei minimaler Sendeleistung noch über die Autogrenzen hinaus (z. B. Auto direkt vor dem Haus), lässt sich zusätzlich eine Nähe-Prüfung aktivieren, die vor der Bewegungsbestätigung erst kurz prüft, ob sich das iPhone wirklich in unmittelbarer Nähe befindet.<br><br>
    <strong>GPS kostenlos testen:</strong> Nicht-Pro-Nutzer koennen GPS einmalig kostenlos ausprobieren, bevor Pro freigeschaltet werden muss.
  </div>
</details>

<details class="faq">
  <summary>Was ist der Unterschied zwischen KFZ-Kosten und Reisespesen?<span class="faq-chevron">›</span></summary>
  <div class="faq-body">
    <strong>KFZ-Kosten</strong> sind laufende Fahrzeugkosten (Werkstatt, Leasing, Versicherung, TÜV, Steuern, Reifen, Wäsche). Sie dienen der persönlichen Kostenübersicht und fließen nicht in die Erstattung ein.<br><br>
    <strong>Reisespesen</strong> sind reisebezogene Ausgaben (Benzin, Maut, Vignette etc.) die direkt mit einer Dienstreise zusammenhängen und in der Gesamtübersicht ausgewiesen werden.
  </div>
</details>

<details class="faq">
  <summary>Wie erstelle ich ein Backup und stelle es wieder her?<span class="faq-chevron">›</span></summary>
  <div class="faq-body">
    Gehe zu <strong>Einstellungen → Backup &amp; Wiederherstellen</strong>. Tippe auf „Backup lokal speichern" oder „Teilen" für Export per AirDrop/E-Mail/Cloud. Zum Wiederherstellen tippe auf „Backup wiederherstellen" und wähle die Datei. Achtung: Alle aktuellen Daten werden dabei ersetzt.<br><br>
    Ab Version 1.17.43 sichert das Backup auch <strong>alle Einstellungen</strong>: Heimatadresse, Kraftstoffart sowie alle Kraftstoffpreise und Verbrauchswerte. Diese werden beim Wiederherstellen automatisch eingetragen.
  </div>
</details>

<details class="faq">
  <summary>Wie exportiere ich meine Abrechnung als PDF oder CSV?<span class="faq-chevron">›</span></summary>
  <div class="faq-body">
    Im Tab <strong>Übersicht</strong> oben rechts auf das Teilen-Symbol tippen. Wähle „CSV exportieren" für eine tabellarische Auswertung oder „PDF Vorschau &amp; Export" für eine druckfertige Abrechnung. Der Export enthält alle Einträge des aktuell gewählten Zeitraums.
  </div>
</details>

<details class="faq">
  <summary>Werden meine Daten in die Cloud übertragen?<span class="faq-chevron">›</span></summary>
  <div class="faq-body">
    Nur mit Fahrtkosten Pro, und dann in deine eigene iCloud, damit deine Apple-Geräte abgeglichen werden. Der Entwickler hat darauf keinen Zugriff. Ohne Pro bleiben deine Einträge auf deinem Gerät. Externe Dienste nutzt die App für aktuelle Spritpreise (Tankerkönig) sowie für Adressen und Routen (Apple). Die Suchfunktion arbeitet vollständig lokal.
  </div>
</details>

<details class="faq">
  <summary>Kann ich die Wischgesten anpassen?<span class="faq-chevron">›</span></summary>
  <div class="faq-body">
    Ja. Unter <strong>Einstellungen → Wischgesten</strong> kannst du für Swipe links und Swipe rechts jeweils eine Aktion (Löschen, Bearbeiten, Duplizieren) und eine Farbe frei wählen. Die Einstellung gilt für Fahrten, Arbeitszeiten und Übernachtungen.
  </div>
</details>

<details class="faq">
  <summary>Wie ändere ich die Sprache der App?<span class="faq-chevron">›</span></summary>
  <div class="faq-body">
    Unter <strong>Einstellungen → Sprache</strong> kannst du zwischen Deutsch, Englisch, Polnisch und Tschechisch wählen. Die Änderung wird sofort ohne Neustart übernommen.
  </div>
</details>

<p class="meta" style="margin-top:32px;">Fahrtkosten · Version 1.17.55 · Thomas Wagner · Dezember 2026<br>
Kontakt: <a href="mailto:info@wagner-fahrtkosten.de">info@wagner-fahrtkosten.de</a></p>

</body>
</html>
"""#

// ─────────────────────────────────────────────────────────────────────────────
// VERSIONSHINWEISE
// ─────────────────────────────────────────────────────────────────────────────
func versionHistoryHTML(for lang: AppLanguage) -> String {
    switch lang {
    case .english: return versionHistoryHTML_en
    default:       return versionHistoryHTML_de
    }
}

let versionHistoryHTML_de = #"""
<!DOCTYPE html>
<html lang="de">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1.0">
<style>
  body {
    font-family: -apple-system, BlinkMacSystemFont, "SF Pro Text", sans-serif;
    font-size: 15px; line-height: 1.55; margin: 0;
    padding: 16px 18px 40px; background: #f2f2f7; color: #1c1c1e;
  }
  html[data-scheme="dark"] body { background: #1c1c1e; color: #f2f2f7; }
  html[data-scheme="dark"] details { background: #2c2c2e; box-shadow: 0 1px 3px rgba(0,0,0,0.3); }
  html[data-scheme="dark"] details summary { background: #2c2c2e; }
  html[data-scheme="dark"] details summary:hover { background: #3a3a3c; }
  html[data-scheme="dark"] details[open] summary { background: #2c2c2e; border-bottom: 1px solid #3a3a3c; }
  html[data-scheme="dark"] .detail-content { color: #f2f2f7; }
  html[data-scheme="dark"] .version-title { color: #f2f2f7; }
  html[data-scheme="dark"] .preview-text { color: #ebebf599; }
  html[data-scheme="dark"] .build-info { color: #8e8e93; }
  html[data-scheme="dark"] .chevron { color: #8e8e93; }
  html[data-scheme="dark"] li { color: #f2f2f7; }
  html[data-scheme="dark"] li strong { color: #ffffff; }
  html[data-scheme="dark"] .badge-new    { background: #0d2e1a; color: #30d158; }
  html[data-scheme="dark"] .badge-fix    { background: #2a1a00; color: #ff9f0a; }
  html[data-scheme="dark"] .badge-change { background: #1a1a2e; color: #64acff; }
  html[data-scheme="dark"] .current-badge { background: #0d2e1a; color: #30d158; }
  html[data-scheme="dark"] .meta { color: #8e8e93; }
  html[data-scheme="dark"] hr { border-top-color: #3a3a3c; }
  h1 { font-size: 22px; font-weight: 700; margin-bottom: 4px; }
  .meta { font-size: 13px; color: #6e6e73; margin-bottom: 20px; }
  details {
    background: #ffffff; border-radius: 14px; margin-bottom: 12px;
    overflow: hidden; box-shadow: 0 1px 3px rgba(0,0,0,0.07);
  }
  details summary {
    list-style: none; cursor: pointer; padding: 14px 16px;
    display: flex; align-items: center; gap: 10px;
    user-select: none; background: #ffffff;
  }
  details summary::-webkit-details-marker { display: none; }
  details summary:hover { background: #f8f8f8; }
  details[open] summary { border-bottom: 1px solid #e5e5ea; }
  .summary-inner { flex: 1; display: flex; flex-direction: column; gap: 2px; min-width: 0; }
  .version-title { font-size: 15px; font-weight: 600; display: flex; align-items: center; gap: 8px; flex-wrap: wrap; }
  .preview-text { font-size: 12px; color: #6e6e73; white-space: nowrap; overflow: hidden; text-overflow: ellipsis; }
  .build-info { font-size: 12px; color: #8e8e93; white-space: nowrap; }
  .chevron { font-size: 12px; color: #8e8e93; transition: transform 0.2s; flex-shrink: 0; }
  details[open] .chevron { transform: rotate(90deg); }
  .detail-content { padding: 12px 16px 16px; }
  ul { margin: 0; padding-left: 18px; }
  li { margin-bottom: 7px; }
  .badge-new, .badge-fix, .badge-change, .current-badge {
    display: inline-block; border-radius: 5px; padding: 1px 7px;
    font-size: 11px; font-weight: 700; vertical-align: middle;
    margin-right: 2px; white-space: nowrap;
  }
  .badge-new    { background: #e6f7ec; color: #1a7a3c; }
  .badge-fix    { background: #fff3e0; color: #c0620a; }
  .badge-change { background: #e8f0ff; color: #2251cc; }
  .current-badge { background: #e6f7ec; color: #1a7a3c; font-size: 11px; }
</style>
</head>
<body>

<h1>Versionshinweise</h1>
<p class="meta">Fahrtkosten · Thomas Wagner</p>

<!-- 1.17.56 Build 200 – aktuell -->
<details open>
  <summary>
    <div class="summary-inner">
      <div class="version-title">
        Version 1.17.56
        <span class="current-badge">● Aktuell</span>
      </div>
      <div class="preview-text">iBeacon: Fahrten starten, ohne dass du die App öffnen musst</div>
    </div>
    <span class="build-info">Januar 2027 · Build 200</span>
    <span class="chevron">›</span>
  </summary>
  <div class="detail-content">
    <ul>
      <li><span class="badge-fix">FIX</span> <strong>iBeacon-Fahrt startete erst nach dem Öffnen der App:</strong> Die Aufzeichnung läuft jetzt auch dann von selbst an, wenn iOS die App vorher beendet hat. Öffne die App nach diesem Update bitte einmal und wische sie nicht weg.</li>
      <li><span class="badge-change">GEÄNDERT</span> <strong>Mitteilung „Auto erkannt“:</strong> Sie erscheint nur noch, wenn iOS die App am Auto trotzdem anhält.</li>
      <li><span class="badge-change">GEÄNDERT</span> <strong>Standort bei der iBeacon-Automatik:</strong> Die App fragt dafür nicht mehr nur deinen ungefähren Standort ab. Das kann etwas mehr Akku kosten. Gespeichert oder übertragen werden diese Positionen weiterhin nicht.</li>
      <li><span class="badge-new">NEU</span> <strong>Fahrtenbuch Plus:</strong> Nutzungsbedingungen und Datenschutz sind jetzt direkt auf der Kaufseite verlinkt.</li>
    </ul>
  </div>
</details>

<!-- 1.17.55 Build 199 -->
<details>
  <summary>
    <div class="summary-inner">
      <div class="version-title">
        Version 1.17.55
      </div>
      <div class="preview-text">iBeacon: Aufzeichnung nur noch im eigenen Auto, iCloud-Abgleich ohne Hänger</div>
    </div>
    <span class="build-info">Januar 2027 · Build 199</span>
    <span class="chevron">›</span>
  </summary>
  <div class="detail-content">
    <ul>
      <li><span class="badge-fix">FIX</span> <strong>Aufzeichnung ohne Fahrt:</strong> Ein einzelner GPS-Messfehler startet keine Fahrt mehr.</li>
      <li><span class="badge-fix">FIX</span> <strong>Fahrt in einem anderen Auto aufgezeichnet:</strong> Die App prüft jetzt unterwegs, ob der iBeacon wirklich mitfährt. Ist er nicht dabei, wird die Aufzeichnung verworfen.</li>
      <li><span class="badge-change">GEÄNDERT</span> <strong>Keine Mini-Fahrten mehr:</strong> Vom iBeacon gestartete Fahrten unter 200 Metern werden nicht gespeichert.</li>
      <li><span class="badge-fix">FIX</span> <strong>App hing beim iCloud-Abgleich:</strong> War der iCloud-Speicher der App voll, schickte sie dieselben Daten in einer Schleife immer wieder. Das passiert jetzt nicht mehr.</li>
    </ul>
  </div>
</details>

<!-- 1.17.55 Build 198 -->
<details>
  <summary>
    <div class="summary-inner">
      <div class="version-title">
        Version 1.17.55
      </div>
      <div class="preview-text">Sicherer Speicher für das Änderungsprotokoll, unterbrochene Fahrten werden gerettet</div>
    </div>
    <span class="build-info">Dezember 2026 · Build 198</span>
    <span class="chevron">›</span>
  </summary>
  <div class="detail-content">
    <ul>
      <li><span class="badge-fix">FIX</span> <strong>Großes Änderungsprotokoll konnte neue Einträge gefährden:</strong> Ab etwa 200 Protokolleinträgen stieß die App an eine Speichergrenze von iOS. Das Protokoll liegt jetzt in einer eigenen Datei und zieht beim ersten Start unverändert um.</li>
      <li><span class="badge-fix">FIX</span> <strong>iCloud-Abgleich blockiert:</strong> Ein großes Änderungsprotokoll verhinderte, dass Fahrten und Spesen zwischen deinen Geräten abgeglichen wurden. Das Protokoll bleibt jetzt auf dem Gerät und ist weiterhin im Backup enthalten.</li>
      <li><span class="badge-new">NEU</span> <strong>Speicherhinweis:</strong> Die App warnt dich, wenn etwas nicht gespeichert werden kann oder der Speicher knapp wird.</li>
      <li><span class="badge-fix">FIX</span> <strong>Fahrt verloren, wenn iOS die App unterwegs beendet:</strong> Die App legt die Fahrt jetzt nach der Ankunft trotzdem an. Das fehlende Stück wird berechnet und die Fahrt in der Notiz als geschätzt markiert. Bitte prüfe dann die Kilometer.</li>
    </ul>
  </div>
</details>

<!-- 1.17.55 Build 197 -->
<details>
  <summary>
    <div class="summary-inner">
      <div class="version-title">
        Version 1.17.55
      </div>
      <div class="preview-text">iBeacon: Fahrten werden im Hintergrund durchgehend aufgezeichnet</div>
    </div>
    <span class="build-info">Dezember 2026 · Build 197</span>
    <span class="chevron">›</span>
  </summary>
  <div class="detail-content">
    <ul>
      <li><span class="badge-fix">FIX</span> <strong>iBeacon-Fahrten im Hintergrund nicht oder nur teilweise aufgezeichnet:</strong> iOS hielt die App kurz nach dem Erkennen des Beacons wieder an. Solange die iBeacon-Automatik eingeschaltet ist, fragt die App deshalb jetzt laufend deinen ungefähren Standort ab und bleibt so wach. Das kostet etwas Akku, gespeichert werden diese Positionen nicht. Öffne die App nach einem Neustart des iPhones und nach jedem Update einmal und wische sie nicht weg.</li>
      <li><span class="badge-new">NEU</span> <strong>Mitteilung „Auto erkannt“:</strong> Hat iOS die App beendet, erinnert dich am Auto eine Mitteilung daran, sie kurz zu öffnen. Dafür fragt die App einmalig, ob sie Mitteilungen senden darf.</li>
      <li><span class="badge-fix">FIX</span> <strong>Zu wenige Kilometer nach einer Aufzeichnungslücke:</strong> Fehlen unterwegs Standortpunkte, zählt für diesen Abschnitt jetzt mindestens die Luftlinie.</li>
      <li><span class="badge-change">GEÄNDERT</span> <strong>Datenschutzhinweise aktualisiert:</strong> Die Hinweise beschreiben jetzt richtig, dass die GPS-Route mit der Fahrt gespeichert wird, was über deine iCloud abgeglichen wird und welche Daten an Apple und Tankerkönig gehen.</li>
    </ul>
  </div>
</details>

<!-- 1.17.55 Build 196 -->
<details>
  <summary>
    <div class="summary-inner">
      <div class="version-title">
        Version 1.17.55
      </div>
      <div class="preview-text">iBeacon: Fahrten starten zuverlässiger und erscheinen nach dem Abstellen schneller</div>
    </div>
    <span class="build-info">Dezember 2026 · Build 196</span>
    <span class="chevron">›</span>
  </summary>
  <div class="detail-content">
    <ul>
      <li><span class="badge-fix">FIX</span> <strong>iBeacon-Fahrt im Hintergrund nicht erkannt:</strong> iOS konnte die App anhalten, während sie nach dem Einsteigen auf Bewegung wartete. Die Fahrt wurde dann nicht aufgezeichnet. GPS startet jetzt sofort, sobald das iPhone den Beacon erkennt, und die App bleibt dafür als Standort-App angemeldet. Der Standort-Hinweis von iOS kann deshalb auch kurz erscheinen, wenn du nur am Auto vorbeigehst.</li>
      <li><span class="badge-change">GEÄNDERT</span> <strong>Fahrt endet nach dem Abstellen schneller:</strong> Bisher dauerte es in der Nähe des Autos immer 3 Minuten, bis eine iBeacon-Fahrt gespeichert wurde. Sobald der Beacon außer Reichweite ist, reicht jetzt ein Abstand von 30 Metern oder ein Stillstand von 45 Sekunden. Öffnest du die App, genügen 10 Sekunden Stillstand.</li>
      <li><span class="badge-fix">FIX</span> <strong>Startort und Zielort statt Adressen:</strong> Die ermittelten Adressen erscheinen jetzt auch dann, wenn das Formular der Fahrt schon geöffnet ist. Deine eigenen Eingaben bleiben erhalten.</li>
      <li><span class="badge-fix">FIX</span> <strong>Manuell gestartete Fahrt konnte abbrechen:</strong> Wer eine Fahrt von Hand startete, während die iBeacon-Automatik noch auf Bewegung wartete, verlor unter Umständen die Aufzeichnung.</li>
    </ul>
  </div>
</details>

<!-- 1.17.55 Build 195 -->
<details>
  <summary>
    <div class="summary-inner">
      <div class="version-title">
        Version 1.17.55
      </div>
      <div class="preview-text">Fix: iBeacon-Fahrt-Start übersprungen, wenn beim Aktivieren schon in Reichweite</div>
    </div>
    <span class="build-info">Dezember 2026 · Build 195</span>
    <span class="chevron">›</span>
  </summary>
  <div class="detail-content">
    <ul>
      <li><span class="badge-change">GEÄNDERT</span> <strong>Automatischer Fahrt-Start über iBeacon wurde übersprungen, wenn man beim Aktivieren/Neustart des Monitorings schon in Reichweite des Beacons war:</strong> iOS meldet einen Regions-Eintritt nur bei einem frischen Übergang von außerhalb nach innerhalb – war man beim (Neu-)Start des iBeacon-Monitorings bereits in Reichweite, blieb die Bewegungsbestätigung bisher dauerhaft unausgelöst, obwohl kurz danach tatsächlich losgefahren wurde. Die aktive Zustandsabfrage nach Monitoring-Start löst jetzt auch bei "bereits innerhalb" dieselbe Bewegungsbestätigung wie ein echter Regions-Eintritt aus.</li>
    </ul>
  </div>
</details>

<!-- 1.17.55 Build 194 -->
<details>
  <summary>
    <div class="summary-inner">
      <div class="version-title">
        Version 1.17.55
      </div>
      <div class="preview-text">Fix: CarPlay-Fahrt blieb nach dem Trennen manchmal endlos aktiv</div>
    </div>
    <span class="build-info">Dezember 2026 · Build 194</span>
    <span class="chevron">›</span>
  </summary>
  <div class="detail-content">
    <ul>
      <li><span class="badge-change">GEÄNDERT</span> <strong>CarPlay-Fahrt konnte nach dem Trennen endlos als "aktiv" stehen bleiben:</strong> Der automatische Stopp nach Trennen von CarPlay (15 Sekunden Gnadenfrist) hatte bislang keinerlei Absicherung gegen eine App-Suspendierung während dieser Wartezeit – steht das Fahrzeug bereits, kamen mit dem sonst üblichen GPS-Distanzfilter keine weiteren Standort-Updates mehr rein, und iOS konnte die App suspendieren, bevor der automatische Stopp je feuerte. Jetzt bleibt die App über die gesamte Gnadenfrist als aktiver Hintergrundprozess angemeldet, mit durchgehenden GPS-Updates ohne Distanzschwelle.</li>
    </ul>
  </div>
</details>

<!-- 1.17.55 Build 192 -->
<details>
  <summary>
    <div class="summary-inner">
      <div class="version-title">
        Version 1.17.55
      </div>
      <div class="preview-text">Weitere Absicherung gegen App-Suspendierung bei iBeacon-Fahrten</div>
    </div>
    <span class="build-info">Dezember 2026 · Build 192</span>
    <span class="chevron">›</span>
  </summary>
  <div class="detail-content">
    <ul>
      <li><span class="badge-change">GEÄNDERT</span> <strong>Weitere Absicherung gegen App-Suspendierung während der iBeacon-Bewegungsbestätigung:</strong> Während der bis zu 2-minütigen Bewegungsbestätigung liefert GPS jetzt durchgehend Updates ohne Distanzschwelle statt erst wieder nach 10m Bewegung – stand das Fahrzeug noch, kam sonst nach dem ersten Fix kein weiteres Update mehr rein, und iOS konnte die App währenddessen suspendieren. Zusätzlich prüft jetzt jedes eingehende Standort-Update selbst, ob die 2 Minuten bereits überschritten sind, statt sich allein auf den separat geplanten Timer zu verlassen.</li>
    </ul>
  </div>
</details>

<!-- 1.17.55 Build 191 -->
<details>
  <summary>
    <div class="summary-inner">
      <div class="version-title">
        Version 1.17.55
      </div>
      <div class="preview-text">Fix: echte iBeacon-Fahrt während Bewegungsbestätigung manchmal verloren</div>
    </div>
    <span class="build-info">Dezember 2026 · Build 191</span>
    <span class="chevron">›</span>
  </summary>
  <div class="detail-content">
    <ul>
      <li><span class="badge-fix">FIX</span> <strong>Echte iBeacon-Fahrt während der Bewegungsbestätigung manchmal komplett verloren, ohne jeden Hinweis im Protokoll:</strong> Die App wurde während der bis zu 2-minütigen Bewegungsbestätigung nach Betreten der Fahrzeug-Region teilweise schon nach dem ersten GPS-Fix wieder von iOS suspendiert, wenn der Empfang direkt danach kurz aussetzte – weitere Standort-Updates kamen dann nicht mehr an, und der Timeout lief oft erst viele Minuten später, sobald ein zufälliges anderes Beacon-Ereignis die App kurz aufweckte. Die App bleibt jetzt über das gesamte Bewegungsfenster als aktiver Hintergrundprozess angemeldet statt nur für die ersten Sekunden.</li>
    </ul>
  </div>
</details>

<!-- 1.17.55 Build 190 -->
<details>
  <summary>
    <div class="summary-inner">
      <div class="version-title">
        Version 1.17.55
      </div>
      <div class="preview-text">Fix: gerade gestartete iBeacon-Fahrt manchmal fälschlich sofort beendet</div>
    </div>
    <span class="build-info">Dezember 2026 · Build 190</span>
    <span class="chevron">›</span>
  </summary>
  <div class="detail-content">
    <ul>
      <li><span class="badge-fix">FIX</span> <strong>Gerade erst gestartete iBeacon-Fahrt wurde manchmal nach wenigen Sekunden fälschlich als "verwaist" beendet:</strong> Die mit Build 186 eingeführte aktive Zustandsabfrage nach Monitoring-Start kann deutlich verzögert antworten – kam die Antwort "außerhalb", nachdem im selben Prozess längst regulär eine Fahrt gestartet war, wurde diese fälschlich als Prozess-Neustart-Fall erkannt und sofort gestoppt. Die Zustandsabfrage prüft jetzt vorher, ob der aktuelle Prozess die Fahrt selbst kennt, bevor sie sie als verwaist stoppt.</li>
    </ul>
  </div>
</details>

<!-- 1.17.55 Build 189 -->
<details>
  <summary>
    <div class="summary-inner">
      <div class="version-title">
        Version 1.17.55
      </div>
      <div class="preview-text">Automatische Fahrterkennung über iBeacon robuster gemacht</div>
    </div>
    <span class="build-info">Dezember 2026 · Build 189</span>
    <span class="chevron">›</span>
  </summary>
  <div class="detail-content">
    <ul>
      <li><span class="badge-change">GEÄNDERT</span> <strong>Automatische Fahrterkennung über iBeacon robuster gemacht:</strong> GPS-Status wird jetzt gegen gleichzeitige Zugriffe aus mehreren Prozessen abgesichert, die Abstandsprüfung beim Verlassen des Fahrzeugs wiederholt sich bei fehlendem GPS-Empfang statt nur einmal zu prüfen, und mehr Vorgänge werden im Diagnoseprotokoll festgehalten.</li>
    </ul>
  </div>
</details>

<!-- 1.17.55 Build 186 -->
<details>
  <summary>
    <div class="summary-inner">
      <div class="version-title">
        Version 1.17.55
      </div>
      <div class="preview-text">iBeacon/GPS-Automatik gehärtet: Absicherung, Abstandsprüfung, Protokoll</div>
    </div>
    <span class="build-info">Dezember 2026 · Build 186</span>
    <span class="chevron">›</span>
  </summary>
  <div class="detail-content">
    <ul>
      <li><span class="badge-change">GEÄNDERT</span> <strong>GPS-Status in der App Group jetzt gegen gleichzeitige Zugriffe aus mehreren Prozessen abgesichert:</strong> Kurzbefehl-Automationen, CarPlay und die Haupt-App laufen in eigenen Prozessen, die denselben GPS-Status (läuft/Startzeit/Kilometer) lesen und schreiben. Diese Zugriffe liefen bisher ungesperrt und konnten sich in seltenen Fällen gegenseitig überschreiben. Alle betroffenen Lese-Ändern-Schreiben-Abläufe laufen jetzt wie schon beim Fahrten-Speichern unter einer eigenen Sperre.</li>
      <li><span class="badge-change">GEÄNDERT</span> <strong>Abstandsprüfung nach Verlassen der iBeacon-Reichweite wiederholt sich jetzt:</strong> Schlug die einmalige Prüfung nach 60 Sekunden mangels verlässlichem GPS-Fix (z. B. Tiefgarage, Funkloch) fehl, musste bisher bis zum harten Sicherheitsnetz nach 180 Sekunden gewartet werden. Die Prüfung wiederholt sich jetzt alle 60 Sekunden, bis entweder der Abstand bestätigt oder das Sicherheitsnetz erreicht wird.</li>
      <li><span class="badge-change">GEÄNDERT</span> <strong>Lückenloseres Diagnose-Protokoll für GPS &amp; iBeacon:</strong> Jede Änderung der Standortberechtigung sowie jede Zustandsabfrage nach einem Neustart des Region-Monitorings werden jetzt protokolliert, auch wenn dabei keine Aktion nötig war.</li>
      <li><span class="badge-fix">FIX</span> <strong>Veraltete polnische/tschechische Datenschutz-Hinweise zur GPS-Pause korrigiert:</strong> Die polnische und tschechische Übersetzung der Datenschutzerklärung beschrieben noch eine längst entfernte automatische Pause-/Stopp-Logik (5/30 Minuten). Jetzt an den aktuellen, rein manuellen Pause-Mechanismus angeglichen.</li>
    </ul>
  </div>
</details>

<!-- 1.17.55 Build 184 -->
<details>
  <summary>
    <div class="summary-inner">
      <div class="version-title">
        Version 1.17.55
      </div>
      <div class="preview-text">Fix: iBeacon-Fahrten im langsamen Verkehr manchmal nicht erkannt</div>
    </div>
    <span class="build-info">Dezember 2026 · Build 184</span>
    <span class="chevron">›</span>
  </summary>
  <div class="detail-content">
    <ul>
      <li><span class="badge-fix">FIX</span> <strong>iBeacon-Fahrten im langsamen Verkehr (z. B. hinter einem Vorausfahrer mit ~10 km/h) manchmal nicht erkannt:</strong> Die Bewegungsbestätigung verließ sich bisher ausschließlich auf einen einzelnen GPS-Fix mit mindestens 9 km/h Momentangeschwindigkeit – bei Geschwindigkeiten knapp an dieser Schwelle liefert GPS stark verrauschte Momentanwerte, wodurch ein solcher Fix innerhalb der 2-Minuten-Wartezeit ausbleiben konnte, obwohl durchgehend gefahren wurde. Zusätzlich zur Momentangeschwindigkeit zählt jetzt auch die über mehrere Fixe zurückgelegte Strecke (mindestens 60 m) als gleichwertiger Nachweis für echte Bewegung.</li>
    </ul>
  </div>
</details>

<!-- 1.17.55 Build 183 -->
<details>
  <summary>
    <div class="summary-inner">
      <div class="version-title">
        Version 1.17.55
      </div>
      <div class="preview-text">Fix: Automatischer GPS-Stopp blieb nach Prozess-Neustart während der Fahrt manchmal aus</div>
    </div>
    <span class="build-info">Dezember 2026 · Build 183</span>
    <span class="chevron">›</span>
  </summary>
  <div class="detail-content">
    <ul>
      <li><span class="badge-fix">FIX</span> <strong>Automatischer GPS-Stopp (iBeacon) blieb nach einem Prozess-Neustart während der Fahrt manchmal für immer aus, Fahrt wurde nie gespeichert:</strong> Wurde der App-Prozess von iOS mitten in einer laufenden automatischen Fahrt beendet und danach neu gestartet, kannte die neue Prozessinstanz die laufende Aufzeichnung nicht mehr – ein folgender Beacon-Austritt verpuffte dadurch spurlos, die Fahrt blieb innerlich für immer "aktiv" und wurde nie gespeichert. Der aktuelle Beacon-Zustand wird jetzt bei jedem App-Start aktiv abgefragt statt nur auf ein künftiges Ereignis zu warten, und ein Beacon-Austritt ohne bekannte Aufzeichnung im Prozess stößt jetzt denselben Rettungs-Stopp an wie ein regulärer Kurzbefehl-Stopp.</li>
    </ul>
  </div>
</details>

<!-- 1.17.55 Build 181 -->
<details>
  <summary>
    <div class="summary-inner">
      <div class="version-title">
        Version 1.17.55
      </div>
      <div class="preview-text">Fix: Automatischer GPS-Start blieb nach nie beendeter Fahrt dauerhaft blockiert</div>
    </div>
    <span class="build-info">Dezember 2026 · Build 181</span>
    <span class="chevron">›</span>
  </summary>
  <div class="detail-content">
    <ul>
      <li><span class="badge-fix">FIX</span> <strong>Automatischer GPS-Start (iBeacon/Kurzbefehl) blieb nach einer nie sauber beendeten Fahrt dauerhaft blockiert:</strong> Wurde eine frühere automatische Fahrt nie über einen der bekannten Stopp-Wege beendet (z. B. weil iOS den Prozess mitten in einer sehr langen Fahrt beendet hat und danach kein Austritt/keine Trennung mehr erkannt wurde), blieb das interne "Fahrt läuft"-Flag für immer gesetzt – jeder künftige automatische Start wurde danach stillschweigend übersprungen, ohne jede Fehlermeldung. Ein solches Flag wird jetzt erkannt (keine reale Aufzeichnung mehr im Prozess und seit über 12 Stunden kein Lebenszeichen) und vor dem neuen Start automatisch zurückgesetzt, die noch vorhandenen Kilometer/Startzeit der alten Fahrt werden dabei als eigene Fahrt gerettet statt verworfen.</li>
    </ul>
  </div>
</details>

<!-- 1.17.55 Build 179 -->
<details>
  <summary>
    <div class="summary-inner">
      <div class="version-title">
        Version 1.17.55
      </div>
      <div class="preview-text">Geändert: Tachofotos als ZIP-Backup, Prüfsumme in der Hashkette</div>
    </div>
    <span class="build-info">Dezember 2026 · Build 179</span>
    <span class="chevron">›</span>
  </summary>
  <div class="detail-content">
    <ul>
      <li><span class="badge-change">GEÄNDERT</span> <strong>Tachofotos jetzt als ZIP-Backup statt eingebettetem Base64, Prüfsumme in der Hashkette:</strong> Backup-JSON und Tachofotos bleiben als ein gemeinsames ZIP-Archiv zusammen, statt das Foto als Base64 direkt in der JSON einzubetten – verschiebst du die Sicherung, geht kein Foto verloren. Zusätzlich wird die SHA-256-Prüfsumme jedes Fotos zusammen mit Datum und Kilometerstand in die bestehende Hashkette des Fahrtenbuchmodus aufgenommen, dieselbe Signatur und dieselben externen Zeitstempel wie bei Fahrten. Dafür muss der Fahrtenbuchmodus aktiv sein. Backups ohne Tachofotos bleiben unverändert reines JSON.</li>
    </ul>
  </div>
</details>

<!-- 1.17.55 Build 178 -->
<details>
  <summary>
    <div class="summary-inner">
      <div class="version-title">
        Version 1.17.55
      </div>
      <div class="preview-text">Neu: Tachofoto-Dokumentation im Fahrtenbuchmodus</div>
    </div>
    <span class="build-info">Dezember 2026 · Build 178</span>
    <span class="chevron">›</span>
  </summary>
  <div class="detail-content">
    <ul>
      <li><span class="badge-new">NEU</span> <strong>Tachofoto-Dokumentation im Fahrtenbuchmodus (Fahrtenbuch Plus):</strong> Zusätzlicher Nachweis des Kilometerstands für eine Betriebsprüfung. Foto direkt in der App aufnehmen, Kilometerstand und Datum werden mitgespeichert, eine monatliche Erinnerung kann aktiviert werden. Tachofotos werden im Backup mitgesichert (Einstellungen → Fahrtenbuchmodus → Tachofotos).</li>
    </ul>
  </div>
</details>

<!-- 1.17.55 Build 176 -->
<details>
  <summary>
    <div class="summary-inner">
      <div class="version-title">
        Version 1.17.55
      </div>
      <div class="preview-text">Geändert: Toleranzfenster auf 2 Minuten verkürzt</div>
    </div>
    <span class="build-info">Dezember 2026 · Build 176</span>
    <span class="chevron">›</span>
  </summary>
  <div class="detail-content">
    <ul>
      <li><span class="badge-change">GEÄNDERT</span> <strong>Toleranzfenster für die Rückkehr zum Fahrzeug von 10 auf 2 Minuten verkürzt:</strong> 2 Minuten reichen für mehrere kurze Erledigungen dicht hintereinander (z. B. Briefe einwerfen: kurz aussteigen, Handy bleibt in der Hosentasche, gleich wieder einsteigen und weiterfahren), erkennen aber einen tatsächlichen Ausstieg mit Entfernen vom Fahrzeug zuverlässiger als eigenständiges Fahrtende.</li>
    </ul>
  </div>
</details>

<!-- 1.17.55 Build 175 -->
<details>
  <summary>
    <div class="summary-inner">
      <div class="version-title">
        Version 1.17.55
      </div>
      <div class="preview-text">Fix: Zwei kurze iBeacon-Fahrten mit Pause zusammengefasst</div>
    </div>
    <span class="build-info">Dezember 2026 · Build 175</span>
    <span class="chevron">›</span>
  </summary>
  <div class="detail-content">
    <ul>
      <li><span class="badge-fix">FIX</span> <strong>Zwei kurze iBeacon-Fahrten mit Pause dazwischen wurden zu einer Fahrt zusammengefasst:</strong> Jeder kurze Bluetooth-Aussetzer setzte bisher den eigenen Timer zurück, sobald das Telefon kurz zum Fahrzeug zurückkehrte, auch wenn dazwischen mehrere Minuten ohne Fahrzeugkontakt lagen (z. B. kurzer Kundentermin). Liegt die Rückkehr jetzt mehr als 10 Minuten nach dem ersten Austritt, wird die vorherige Fahrt beendet und eine neue Fahrt startet separat.</li>
    </ul>
  </div>
</details>

<!-- 1.17.55 Build 173 -->
<details>
  <summary>
    <div class="summary-inner">
      <div class="version-title">
        Version 1.17.55
      </div>
      <div class="preview-text">Fix: Erste iBeacon-Fahrt des Tages manchmal nicht erkannt</div>
    </div>
    <span class="build-info">Dezember 2026 · Build 173</span>
    <span class="chevron">›</span>
  </summary>
  <div class="detail-content">
    <ul>
      <li><span class="badge-fix">FIX</span> <strong>Erste iBeacon-Fahrt des Tages wurde nicht erkannt, wenn das Fahrzeug die kurze Bluetooth-Reichweite des Beacons schon verlassen hatte, bevor ein Standort-Fix mit ausreichender Geschwindigkeit vorlag:</strong> Das Verlassen der Beacon-Region brach die Nähe-Prüfung bzw. die Bewegungsbestätigung bisher sofort ab, obwohl das beim tatsächlichen Losfahren eher für als gegen eine echte Fahrt spricht. Die Bewegungsbestätigung läuft jetzt unabhängig vom Verlassen der Region weiter, bis entweder ausreichende Geschwindigkeit gemessen wird oder der 120-Sekunden-Timeout abläuft.</li>
    </ul>
  </div>
</details>

<!-- 1.17.55 Build 172 -->
<details>
  <summary>
    <div class="summary-inner">
      <div class="version-title">
        Version 1.17.55
      </div>
      <div class="preview-text">Neu: Favoriten merken sich nur noch das Ziel</div>
    </div>
    <span class="build-info">Dezember 2026 · Build 172</span>
    <span class="chevron">›</span>
  </summary>
  <div class="detail-content">
    <ul>
      <li><span class="badge-new">NEU</span> <strong>Favoriten merken sich jetzt nur noch das Ziel, nicht mehr zwingend den Start:</strong> Wird ein Favorit von einer anderen Adresse aus angefahren als beim Speichern, bleibt das bereits eingetragene "von" jetzt erhalten, nur das Ziel wird übernommen, die km werden automatisch per Routenberechnung neu ermittelt.</li>
      <li><span class="badge-new">NEU</span> <strong>„Als Favorit speichern" jetzt auch bei automatisch per GPS erkannten Fahrten verfügbar</strong>, nicht mehr nur bei manuell angelegten.</li>
    </ul>
  </div>
</details>

<!-- 1.17.55 Build 171 -->
<details>
  <summary>
    <div class="summary-inner">
      <div class="version-title">
        Version 1.17.55
      </div>
      <div class="preview-text">Fix: Aufräumen konnte Aufbewahrungspflicht unterlaufen</div>
    </div>
    <span class="build-info">Dezember 2026 · Build 171</span>
    <span class="chevron">›</span>
  </summary>
  <div class="detail-content">
    <ul>
      <li><span class="badge-fix">FIX</span> <strong>Automatische Backup-Löschung konnte zehnjährige Aufbewahrungspflicht unterlaufen:</strong> Die konfigurierbare Anzahl aufbewahrter Backups (3/5/10/20) löschte nach jedem neuen Backup ältere automatisch, als reines Rolling-Window ohne Rücksicht darauf, ob Fahrtenbuchmodus-Daten enthalten sind. Bei wöchentlichem Intervall wäre so schon nach wenigen Monaten jedes ältere Backup verschwunden, weit vor Ablauf der steuerlichen Aufbewahrungsfrist. Sobald Fahrtenbuchmodus-Daten existieren (aktuell aktiv oder jemals genutzt), wird jetzt überhaupt keine Backup-Datei mehr automatisch oder manuell gelöscht.</li>
    </ul>
  </div>
</details>

<!-- 1.17.55 Build 170 -->
<details>
  <summary>
    <div class="summary-inner">
      <div class="version-title">
        Version 1.17.55
      </div>
      <div class="preview-text">Diagnose: ausführliches Protokoll fürs automatische Backup</div>
    </div>
    <span class="build-info">Dezember 2026 · Build 170</span>
    <span class="chevron">›</span>
  </summary>
  <div class="detail-content">
    <ul>
      <li><span class="badge-fix">FIX</span> <strong>Ausführliches Protokoll für das automatische Backup:</strong> Jeder Grund, warum ein automatisches Backup gerade nicht lief (Intervall deaktiviert, noch nicht fällig, Backup-Daten konnten nicht erstellt werden, Schreiben fehlgeschlagen), wird jetzt im Fehlerprotokoll vermerkt, statt lautlos zu verschwinden. Keine funktionale Änderung, nur für die Fehlersuche.</li>
    </ul>
  </div>
</details>

<!-- 1.17.55 Build 169 -->
<details>
  <summary>
    <div class="summary-inner">
      <div class="version-title">
        Version 1.17.55
      </div>
      <div class="preview-text">Fix: Automatisches Backup wurde beim Öffnen oft übersprungen</div>
    </div>
    <span class="build-info">Dezember 2026 · Build 169</span>
    <span class="chevron">›</span>
  </summary>
  <div class="detail-content">
    <ul>
      <li><span class="badge-fix">FIX</span> <strong>Automatisches lokales Backup (Build 167) wurde beim Öffnen der App oft übersprungen:</strong> Der Pro-Status steht beim Start zunächst kurzzeitig auf "nicht Pro" und wird erst danach durch eine asynchrone Prüfung aktualisiert. Stand er beim eigentlichen Start-Check noch nicht fest, wurde das automatische Backup nicht nachgeholt, sobald der Pro-Status kurz darauf bestätigt war. Das automatische Backup wird jetzt auch in diesem Fall zuverlässig ausgelöst.</li>
    </ul>
  </div>
</details>

<!-- 1.17.55 Build 167 -->
<details>
  <summary>
    <div class="summary-inner">
      <div class="version-title">
        Version 1.17.55
      </div>
      <div class="preview-text">Neu: Feldänderungen im Export, automatisches Backup</div>
    </div>
    <span class="build-info">Dezember 2026 · Build 167</span>
    <span class="chevron">›</span>
  </summary>
  <div class="detail-content">
    <ul>
      <li><span class="badge-new">NEU</span> <strong>Geänderte Feldwerte jetzt direkt im Prüferexport sichtbar:</strong> Das Änderungsprotokoll in den Fahrtenbuch-/CSV- und PDF-Exporten zeigte bisher nur Hash, Signatur, Zeitstempel und Änderungsgrund. Die alten/neuen Feldwerte werden jetzt wie in der App-internen Änderungsprotokoll-Ansicht als lesbarer Vergleich mit ausgegeben, ohne dass dafür ein vollständiges Backup wiederhergestellt werden muss.</li>
      <li><span class="badge-new">NEU</span> <strong>Automatisches, wiederkehrendes lokales Backup (ohne iCloud):</strong> Zusätzlich zum manuellen Backup legt die App beim Öffnen automatisch ein Backup an, falls das letzte zu lange her ist, inklusive Änderungsprotokoll, Geräte-Signaturen und beiden TSA-Zeitstempeln, nicht in iCloud. Wie oft (täglich/wöchentlich/monatlich/aus) und wie viele Backups aufbewahrt werden (3/5/10/20), lässt sich einstellen; ein "Jetzt aufräumen"-Button löscht überzählige alte Backups auch sofort manuell.</li>
      <li><span class="badge-new">NEU</span> <strong>Eigener Backup-Ordner wählbar:</strong> Standardmäßig landen Backups im App-eigenen Ordner, der bei einer Löschung der App mitgelöscht wird. Über "Eigener Backup-Ordner" lässt sich stattdessen ein beliebiger Ordner (z. B. in iCloud Drive oder einem anderen Cloud-Anbieter) festlegen, der eine Löschung der App übersteht.</li>
    </ul>
  </div>
</details>

<!-- 1.17.55 Build 166 -->
<details>
  <summary>
    <div class="summary-inner">
      <div class="version-title">
        Version 1.17.55
      </div>
      <div class="preview-text">Fix: Reine iBeacon-Fahrt startete manchmal weiterhin gar nicht</div>
    </div>
    <span class="build-info">Dezember 2026 · Build 166</span>
    <span class="chevron">›</span>
  </summary>
  <div class="detail-content">
    <ul>
      <li><span class="badge-fix">FIX</span> <strong>Reine iBeacon-Fahrt (ohne gleichzeitige Bluetooth-Verbindung) startete manchmal weiterhin gar nicht:</strong> Nach Bestätigung der Nähe wartete die App beim Beacon-Weckruf nur eine feste, kurze Pause, bevor sie das Hintergrund-Zeitfenster wieder freigab. Reichte das nicht aus, um CoreLocation rechtzeitig einen ersten Standort-Fix liefern zu lassen, wurde der Prozess direkt danach von iOS suspendiert, ohne jede Rückmeldung. Die App wartet jetzt aktiv auf den ersten Fix, bevor sie das Zeitfenster freigibt.</li>
    </ul>
  </div>
</details>

<!-- 1.17.55 Build 165 -->
<details>
  <summary>
    <div class="summary-inner">
      <div class="version-title">
        Version 1.17.55
      </div>
      <div class="preview-text">Fix: iBeacon-Fahrt startete bei Nähe-Prüfung manchmal gar nicht</div>
    </div>
    <span class="build-info">Dezember 2026 · Build 165</span>
    <span class="chevron">›</span>
  </summary>
  <div class="detail-content">
    <ul>
      <li><span class="badge-fix">FIX</span> <strong>Automatisch gestartete iBeacon-Fahrten blieben bei aktivierter Nähe-Prüfung manchmal komplett unbemerkt:</strong> Die optionale "Nähe-Prüfung vor Bewegungscheck" verwarf den Fahrtstart vollständig, wenn das iPhone innerhalb von 8 Sekunden kein Bluetooth-Signal in unmittelbarer Nähe meldete – was im Hintergrund fast nie rechtzeitig gelingt. Schlägt die Nähe-Prüfung jetzt fehl, zählt stattdessen ganz normal die Bewegungsbestätigung weiter, genau wie ohne die Option.</li>
    </ul>
  </div>
</details>

<!-- 1.17.55 Build 164 -->
<details>
  <summary>
    <div class="summary-inner">
      <div class="version-title">
        Version 1.17.55
      </div>
      <div class="preview-text">Fix: Fahrt blieb bei 0 km stehen trotz Aufzeichnung</div>
    </div>
    <span class="build-info">Dezember 2026 · Build 164</span>
    <span class="chevron">›</span>
  </summary>
  <div class="detail-content">
    <ul>
      <li><span class="badge-fix">FIX</span> <strong>Fahrt blieb bei 0 km/1 Punkt stehen, obwohl die iCloud-Verzögerung schon griff:</strong> Die Abstandsprüfung nach einem Bluetooth-Aussetzer forderte intern einen einzelnen, separaten Standort-Fix an. Dieser fing dabei kurzzeitig sämtliche eingehenden Standort-Updates ab, die eigentlich der laufenden Routenaufzeichnung zustanden. Während einer bereits laufenden durchgehenden Aufzeichnung nutzt die Prüfung jetzt direkt die ohnehin fortlaufend aktualisierte eigene Position.</li>
      <li><span class="badge-fix">FIX</span> <strong>Automatisch ermittelte Adresse ging beim Bestätigen des Kontroll-Sheets wieder verloren:</strong> Wurde die richtige Adresse erst eine Winzigkeit später im Hintergrund nachgetragen, während das Kontroll-Sheet schon offen war, überschrieb ein einfaches Bestätigen sie wieder mit dem alten, noch leeren Platzhalter. Ein unverändertes Feld übernimmt beim Speichern jetzt automatisch den inzwischen aktuellen Stand.</li>
    </ul>
  </div>
</details>

<!-- 1.17.55 Build 163 -->
<details>
  <summary>
    <div class="summary-inner">
      <div class="version-title">Version 1.17.55</div>
      <div class="preview-text">Fix: Kurzbefehl-Fahrt bei App-Kaltstart ohne Aufzeichnung</div>
    </div>
    <span class="build-info">Dezember 2026 · Build 163</span>
    <span class="chevron">›</span>
  </summary>
  <div class="detail-content">
    <ul>
      <li><span class="badge-fix">FIX</span> <strong>Via Kurzbefehl automatisch beim Losfahren gestartete Fahrten konnten weiterhin ganz ohne Aufzeichnung bleiben:</strong> Wurde die App dafür erst neu aus dem Hintergrund gestartet (z. B. direkt beim Verbinden mit dem Auto-Bluetooth), konkurrierte der sofort beim Start laufende iCloud-Abgleich um dieselbe knappe Zeit, die die GPS-Aufzeichnung braucht, um sich bei iOS als aktiver Hintergrund-Standort-Verbraucher zu registrieren. Der iCloud-Abgleich der App selbst läuft jetzt bei einem Start im Hintergrund gar nicht erst mit, sondern erst, wenn die App tatsächlich geöffnet wird – Automationen (Kurzbefehl, CarPlay) schreiben ihre eigenen Fahrten ohnehin unabhängig davon direkt nach iCloud.</li>
    </ul>
  </div>
</details>

<!-- 1.17.55 Build 162 -->
<details>
  <summary>
    <div class="summary-inner">
      <div class="version-title">Version 1.17.55</div>
      <div class="preview-text">Fix: Zusammengeführte Fahrten verloren Zieladresse</div>
    </div>
    <span class="build-info">Dezember 2026 · Build 162</span>
    <span class="chevron">›</span>
  </summary>
  <div class="detail-content">
    <ul>
      <li><span class="badge-fix">FIX</span> <strong>Zusammengeführte automatische Fahrten verloren die bereits ermittelte Zieladresse wieder:</strong> Wurde eine kurze Unterbrechung (z. B. Bluetooth-Aussetzer) automatisch zu einer vorherigen Fahrt zusammengeführt, konnte die schon erfolgreich ermittelte Zieladresse durch den noch unbekannten Platzhalter der neuen Etappe überschrieben werden und blieb dauerhaft auf "Zielort" stehen. Jetzt wird die Zieladresse zuverlässig auf dem aktuellen Stand gehalten.</li>
      <li><span class="badge-fix">FIX</span> <strong>Automatik beendete eine Fahrt manchmal sofort wieder nach dem Start:</strong> Ein kurzer Bluetooth-Aussetzer kurz nach der Abfahrt konnte fälschlich als "Auto verlassen" gewertet werden. Die App erkennt jetzt zusätzlich an der Geschwindigkeit, ob noch gefahren wird.</li>
    </ul>
  </div>
</details>

<!-- 1.17.55 Build 161 -->
<details>
  <summary>
    <div class="summary-inner">
      <div class="version-title">Version 1.17.55</div>
      <div class="preview-text">Fix: Automatisch gestartete Fahrten ohne Aufzeichnung</div>
    </div>
    <span class="build-info">Dezember 2026 · Build 161</span>
    <span class="chevron">›</span>
  </summary>
  <div class="detail-content">
    <ul>
      <li><span class="badge-fix">FIX</span> <strong>Automatisch gestartete Fahrten (Kurzbefehl, iBeacon) konnten ganz ohne Aufzeichnung bleiben:</strong> Nach dem Auslösen über Kurzbefehl/Bluetooth-Automatik bekam iOS teils keinen einzigen Standort-Fix rechtzeitig, bevor die App wieder in den Hintergrund-Ruhezustand fiel – die Fahrt blieb dann bei 0 km/1 Punkt stehen oder wurde bei der Bewegungserkennung per iBeacon stundenlang gar nicht bemerkt. Die App gibt CoreLocation jetzt gezielt länger Zeit, sich als aktiver Hintergrund-Standort-Verbraucher zu registrieren.</li>
    </ul>
  </div>
</details>

<!-- 1.17.55 Build 160 -->
<details>
  <summary>
    <div class="summary-inner">
      <div class="version-title">Version 1.17.55</div>
      <div class="preview-text">Fix: TestFlight-Zugriff; Neu: Entwürfe für Fahrten</div>
    </div>
    <span class="build-info">Dezember 2026 · Build 160</span>
    <span class="chevron">›</span>
  </summary>
  <div class="detail-content">
    <ul>
      <li><span class="badge-fix">FIX</span> <strong>Automationen (Kurzbefehl/CarPlay/iBeacon) verlangten fälschlich Fahrtenbuch Plus statt Pro in TestFlight:</strong> TestFlight-Tester bekommen jetzt automatisch vollen Zugriff auf alle Funktionen, ohne erst eine Sandbox-Transaktion durchführen zu müssen.</li>
      <li><span class="badge-new">NEU</span> <strong>Begonnene, noch nicht gespeicherte Fahrten gehen nicht mehr verloren:</strong> Wird z. B. der Start-Standort erfasst und die App danach während der Fahrt beendet, lässt sich der Eintrag beim nächsten Öffnen (am selben Tag) fortsetzen, statt neu beginnen zu müssen.</li>
    </ul>
  </div>
</details>

<!-- 1.17.55 Build 159 -->
<details>
  <summary>
    <div class="summary-inner">
      <div class="version-title">Version 1.17.55</div>
      <div class="preview-text">Fix: iCloud-Sync-Schleife verursachte Ruckeln</div>
    </div>
    <span class="build-info">Dezember 2026 · Build 159</span>
    <span class="chevron">›</span>
  </summary>
  <div class="detail-content">
    <ul>
      <li><span class="badge-fix">FIX</span> <strong>iCloud-Sync-Schleife verursachte Ruckeln und zu viele Protokolleinträge:</strong> Unter bestimmten Umständen sendete die App denselben Datenstand (Fahrten, Verpflegung, Änderungsprotokoll) immer wieder an iCloud, weil der eigene Versand fälschlich als neue externe Änderung erkannt wurde. Das blockierte spürbar den Haupt-Thread (Ruckeln bei der Eingabe). Jetzt behoben: Ein Stand wird nur noch gesendet, wenn er sich lokal tatsächlich geändert hat.</li>
    </ul>
  </div>
</details>

<!-- 1.17.55 Build 158 -->
<details>
  <summary>
    <div class="summary-inner">
      <div class="version-title">Version 1.17.55</div>
      <div class="preview-text">Fix: Verpflegungspauschale zeigte 0,00 € trotz korrekter Arbeitszeit</div>
    </div>
    <span class="build-info">Dezember 2026 · Build 158</span>
    <span class="chevron">›</span>
  </summary>
  <div class="detail-content">
    <ul>
      <li><span class="badge-fix">FIX</span> <strong>Verpflegungspauschale zeigte 0,00 € trotz korrekter Arbeitszeit:</strong> Beim Anlegen einer neuen Verpflegung ohne Fahrten am selben Tag wurde die eigene Abwesenheitszeit des gerade erfassten Eintrags bei der Stufen-Ermittlung übergangen, da sie noch nicht gespeichert war. Dadurch blieb die Stufe fälschlich bei "bis 8 h" hängen, selbst bei einer 15-Stunden-Abwesenheit. Jetzt behoben.</li>
    </ul>
  </div>
</details>

<!-- 1.17.55 Build 157 -->
<details>
  <summary>
    <div class="summary-inner">
      <div class="version-title">Version 1.17.55</div>
      <div class="preview-text">Fix: Auto-Start per Fahrzeug-Automatik erkannte Bewegung fast nie</div>
    </div>
    <span class="build-info">Dezember 2026 · Build 157</span>
    <span class="chevron">›</span>
  </summary>
  <div class="detail-content">
    <ul>
      <li><span class="badge-fix">FIX</span> <strong>Auto-Start per Fahrzeug-Automatik (iBeacon) erkannte Bewegung praktisch nie:</strong> Nach dem Verbinden mit dem Auto wartete die App bis zu 2 Minuten auf eine erkannte Geschwindigkeit, bevor die Fahrt offiziell startete. Dabei fehlte eine Berechtigung für Standortaktualisierungen im Hintergrund, wodurch die Standortermittlung abbrach, sobald das Handy (z. B. gesperrt in der Tasche) in den Ruhezustand fiel – praktisch bei jeder Fahrt. Jetzt behoben.</li>
    </ul>
  </div>
</details>

<!-- 1.17.55 Build 156 -->
<details>
  <summary>
    <div class="summary-inner">
      <div class="version-title">Version 1.17.55</div>
      <div class="preview-text">Fix: Fehlendes Symbol in den Einstellungen</div>
    </div>
    <span class="build-info">Dezember 2026 · Build 156</span>
    <span class="chevron">›</span>
  </summary>
  <div class="detail-content">
    <ul>
      <li><span class="badge-fix">FIX</span> <strong>Fehlendes Symbol in den Einstellungen:</strong> In der Fußzeile "Optimiert für iPhone, iPad & Mac" wurde ein nicht existierendes Icon verwendet und blieb leer.</li>
    </ul>
  </div>
</details>

<!-- 1.17.55 Build 155 -->
<details>
  <summary>
    <div class="summary-inner">
      <div class="version-title">Version 1.17.55</div>
      <div class="preview-text">Fix: Fahrten mit 0 km ließen sich im Fahrtenbuchmodus nicht speichern</div>
    </div>
    <span class="build-info">Dezember 2026 · Build 155</span>
    <span class="chevron">›</span>
  </summary>
  <div class="detail-content">
    <ul>
      <li><span class="badge-fix">FIX</span> <strong>Fahrten mit 0 km ließen sich im Fahrtenbuchmodus nicht speichern:</strong> Stimmten Kilometerstand Start und Ende überein (z. B. bei einer sehr kurzen Fahrt, die der Tacho noch nicht als vollen Kilometer zeigt), blieb "Hinzufügen" dauerhaft ausgegraut. Jetzt lässt sich eine solche Fahrt speichern, solange Start- und Endstand bekannt sind.</li>
    </ul>
  </div>
</details>

<!-- 1.17.55 Build 154 -->
<details>
  <summary>
    <div class="summary-inner">
      <div class="version-title">Version 1.17.55</div>
      <div class="preview-text">Fix: Absturz beim Zusammenführen von iCloud-Daten im Hintergrund</div>
    </div>
    <span class="build-info">Dezember 2026 · Build 154</span>
    <span class="chevron">›</span>
  </summary>
  <div class="detail-content">
    <ul>
      <li><span class="badge-fix">FIX</span> <strong>Absturz beim Zusammenführen von iCloud-Daten im Hintergrund:</strong> Wechselte die App genau während eines iCloud-Abgleichs (z. B. nach einer Änderung auf einem anderen Gerät) in den Hintergrund, konnte iOS sie abschießen, weil der Haupt-Thread noch in einem System-Aufruf zur iCloud-Synchronisierung steckte. Unnötige, zusätzliche Synchronisierungs-Aufrufe nach jedem einzelnen Speichern entfernt, dadurch ist der Abgleich deutlich schneller fertig.</li>
    </ul>
  </div>
</details>

<!-- 1.17.55 Build 153 -->
<details>
  <summary>
    <div class="summary-inner">
      <div class="version-title">Version 1.17.55</div>
      <div class="preview-text">Fix: Automatische Fahrten (Kurzbefehl/CarPlay/Watch) bekamen nie einen Protokolleintrag</div>
    </div>
    <span class="build-info">Dezember 2026 · Build 153</span>
    <span class="chevron">›</span>
  </summary>
  <div class="detail-content">
    <ul>
      <li><span class="badge-fix">FIX</span> <strong>Automatisch erfasste Fahrten bekamen nie einen Protokolleintrag:</strong> Kurzbefehl, CarPlay, Apple Watch, GPS-light und iBeacon legen Fahrten teils in einem eigenen Hintergrundprozess ohne laufende App-Instanz direkt im geteilten Speicher an und übersprangen dabei die Änderungsprotokoll-Kette komplett, obwohl die Kettenprüfung weiterhin "intakt" meldete. Diese Fahrten bekommen jetzt beim Anlegen sofort einen vollwertigen, signierten Protokolleintrag.</li>
      <li><span class="badge-fix">FIX</span> <strong>Zeitnähe-Flag ließ sich durch nachträgliches Ändern des Fahrtdatums entfernen:</strong> Die Prüfung verglich bisher das aktuelle, frei editierbare Datum statt des unveränderlich protokollierten Ursprungsdatums.</li>
      <li><span class="badge-fix">FIX</span> <strong>Ein älteres eingespieltes Backup wurde erst beim nächsten Ändern einer Fahrt als Rollback erkannt:</strong> jetzt sofort beim Wiederherstellen.</li>
      <li><span class="badge-change">GEÄNDERT</span> <strong>Aufbewahrungsfrist präzisiert:</strong> 10 Jahre nach § 147 AO in der Verfahrensdokumentation ergänzt, dazu ein Hinweis zur bekannten Einschränkung bei gleichzeitiger Mehrgeräte-Nutzung mit Fahrtenbuchmodus.</li>
    </ul>
  </div>
</details>

<!-- 1.17.55 Build 152 -->
<details>
  <summary>
    <div class="summary-inner">
      <div class="version-title">Version 1.17.55</div>
      <div class="preview-text">Fix: Fahrtenbuchmodus-Schutz griff nicht mehr nach Ausschalten des Modus</div>
    </div>
    <span class="build-info">Dezember 2026 · Build 152</span>
    <span class="chevron">›</span>
  </summary>
  <div class="detail-content">
    <ul>
      <li><span class="badge-fix">FIX</span> <strong>Fahrtenbuchmodus-Schutz griff nicht mehr, sobald der Modus ausgeschaltet wurde:</strong> Eine bereits protokollierte Fahrt ließ sich nach Ausschalten des Fahrtenbuchmodus (z. B. durch ein abgelaufenes Abo) unprotokolliert verändern oder sogar endgültig statt nur storniert löschen, ohne dass die Hash-Kette das bemerkt hätte. Bereits protokollierte Fahrten bleiben jetzt dauerhaft geschützt, unabhängig vom aktuellen Zustand des Schalters. "Alle Einträge löschen" in den Einstellungen lief bisher komplett am Änderungsprotokoll vorbei und ist jetzt ebenfalls daran gebunden. Zusätzlich Warnhinweis beim Ausschalten des Fahrtenbuchmodus.</li>
    </ul>
  </div>
</details>

<!-- 1.17.55 Build 151 -->
<details>
  <summary>
    <div class="summary-inner">
      <div class="version-title">Version 1.17.55</div>
      <div class="preview-text">Geändert: Mehr Diagnose-Protokoll bei GPS-Automationen</div>
    </div>
    <span class="build-info">Dezember 2026 · Build 151</span>
    <span class="chevron">›</span>
  </summary>
  <div class="detail-content">
    <ul>
      <li><span class="badge-change">GEÄNDERT</span> <strong>Mehr Diagnose-Protokoll bei GPS-Automationen:</strong> Bluetooth- und iBeacon-Automationen protokollieren jetzt zusätzlich die aktuelle Standortberechtigung und die Anzahl erhaltener Standort-Punkte. Ein stillschweigend ignorierter iBeacon-Region-Eintritt (z. B. bei einer hängengebliebenen vorherigen Aufzeichnung) wird jetzt mit Begründung protokolliert statt spurlos zu verschwinden.</li>
      <li><span class="badge-change">GEÄNDERT</span> <strong>Protokoll-Aufbewahrung erhöht:</strong> Die automatische Kürzung griff bisher schon ab 512 KB und behielt dann nur die letzten 500 Einträge, was bei reger Nutzung die Historie für Hintergrund-Bugs zu schnell wegkürzen konnte. Grenze jetzt bei 2 MB, gekürzt auf die letzten 2000 Einträge.</li>
      <li><span class="badge-fix">FIX</span> <strong>Teilen-Button beim Protokoll sendete nichts mit:</strong> Dasselbe Problem wie beim Mail-Anhang (siehe vorheriger Eintrag): auch der "Teilen"-Dialog beim Protokoll und beim Backup-Export wurde über SwiftUI eingebettet und übergab den Inhalt nicht zuverlässig. Beide laufen jetzt über dieselbe klassische Präsentation; das Protokoll wird außerdem als echte benannte Datei statt als namenloser Datenblock geteilt.</li>
      <li><span class="badge-fix">FIX</span> <strong>Protokoll-Anhang bei "Feedback + Protokoll senden" fehlte im Mail-Entwurf komplett:</strong> Der Mail-Dialog wurde über SwiftUI eingebettet, wobei der Anhang trotz nachweislich korrekt vorbereiteter Daten nie im Entwurf ankam. Der Mail-Dialog wird jetzt klassisch direkt präsentiert statt über diese fehleranfällige Einbettung.</li>
      <li><span class="badge-fix">FIX</span> <strong>Protokoll-Anhang bei "Feedback + Protokoll senden" kam teils nicht an:</strong> Der Anhang wird jetzt zuverlässig im Moment des Tippens auf den Senden-Button erfasst statt erst beim Öffnen des Mail-Dialogs.</li>
      <li><span class="badge-fix">FIX</span> <strong>Protokoll ging bei Hintergrund-Automationen verloren:</strong> Kurzbefehl-, iBeacon- und CarPlay-Automationen können die App in einem eigenen, kurzlebigen Hintergrund-Prozess starten, der danach sofort wieder beendet wird. Das Protokoll war bisher rein im Arbeitsspeicher dieses Prozesses abgelegt und damit beim nächsten normalen App-Start bereits wieder weg. Das Protokoll wird jetzt prozessübergreifend gespeichert und übersteht App-Neustarts.</li>
      <li><span class="badge-fix">FIX</span> <strong>Hotelrechnung-Scan erkannte Nächte und mehrzeiligen Hotelnamen falsch:</strong> Bei Rechnungen mit je einer separat bepreisten Zeile pro Nacht (Menge "1" statt "3x Übernachtung") wurde diese "1" fälschlich als Nächteanzahl übernommen statt der echten Anreise-/Abreise-Daten. Außerdem wurde ein Hotelname, der sich stilisiert über zwei kurze Zeilen erstreckt (z. B. ein Logo mit "Hotel" und dem Namen auf getrennten Zeilen), nur zur Hälfte erkannt. Beides jetzt korrekt erfasst.</li>
      <li><span class="badge-change">GEÄNDERT</span> <strong>Fahrtenbuch Plus statt Pro für GPS-light, Kurzbefehl- und iBeacon-Automatik:</strong> GPS-light, die Kurzbefehl-Bluetooth-Automation, die iBeacon-Automatik sowie der eigenständige Fahrtenbuch-Export (CSV/PDF) benötigen jetzt Fahrtenbuch Plus statt Pro. Der bisher ungeprüfte automatische und manuelle GPS-Start über CarPlay ist jetzt wie der manuelle Start in der App an Pro gebunden.</li>
      <li><span class="badge-fix">FIX</span> <strong>Verpflegungspauschale ab 24 Std. ohne Hoteleintrag:</strong> Ohne passenden Übernachtungseintrag wurde bei einer Abwesenheit über 24 Stunden unabhängig von der Stundenzahl immer nur der einfache Tagessatz angesetzt, statt volle Tage mit dem vollen Tagessatz zu berücksichtigen. Jetzt korrekt mit vollen Tagessätzen plus angebrochenem Rest gerechnet.</li>
      <li><span class="badge-fix">FIX</span> <strong>Manuell erfasste Verpflegungsdauer ging beim Bearbeiten verloren:</strong> Öffnete man einen über "Gesamtzeit manuell eingeben" erfassten Eintrag erneut, sprang die App in den normalen Beginn-Ende-Modus zurück, der nur mit Uhrzeiten ohne Datum rechnet – beim erneuten Speichern wurde die tatsächliche Dauer dadurch unbemerkt auf die reine Uhrzeitdifferenz zusammengestutzt. Der manuelle Modus wird jetzt beim Öffnen automatisch erkannt und wiederhergestellt.</li>
      <li><span class="badge-new">NEU</span> <strong>Nachträgliche Bearbeitung von Verpflegungseinträgen sichtbar markiert:</strong> Einträge lassen sich weiterhin jederzeit nachträglich bearbeiten, zeigen danach aber ein "bearbeitet am" mit Datum in der Liste an.</li>
      <li><span class="badge-new">NEU</span> <strong>Adressermittlung für GPS-light-Fahrten:</strong> GPS-light erfasst bei Start und Ziel bereits einen echten Standort-Fix, der bisher ungenutzt blieb – Fahrten standen deshalb immer bei "Startort"/"Zielort". Die Adresse wird jetzt nach dem Speichern als Kür nachgetragen, mit Zeitlimit und eigener Background-Task, damit eine stille Automation das nicht verhindert.</li>
      <li><span class="badge-fix">FIX</span> <strong>Kurzbefehl-Stopp ohne Adresse bei stiller Automation:</strong> Der normale (nicht GPS-light) Kurzbefehl-Stopp hatte im Gegensatz zu den anderen Automation-Pfaden keine Background-Task-Absicherung für den nachträglichen Adress-Nachtrag. Bei einer stillen Automation ohne Bildschirm konnte iOS den Prozess beenden, bevor das Zeitlimit für das Geocoding erreicht wurde, sodass Start-/Zielort auf den Platzhaltern stehen blieben, obwohl die Fahrt selbst korrekt gespeichert war.</li>
      <li><span class="badge-fix">FIX</span> <strong>GPS-Fahrt im Stau fälschlich unterbrochen:</strong> Dauerte ein Stillstand (z. B. im Stau) länger als 5 Minuten, konnte eine automatische Automation (CarPlay/Kurzbefehl/iBeacon) die Fahrt zwischenzeitlich fälschlich beenden und neu starten, obwohl sich das Fahrzeug nicht bewegt hatte – es entstand eine zusätzliche 0-km-Fahrt mit Platzhaltern statt echter Adresse. Automatisch erfasste Fahrten werden jetzt auch über eine Lücke von bis zu einer Stunde hinweg zusammengeführt, wenn Start- und Endposition eng beieinanderliegen, und bei Stillstand wird die tatsächlich ermittelte Adresse jetzt für Start und Ziel eingetragen statt als Platzhalter leer zu bleiben.</li>
      <li><span class="badge-new">NEU</span> <strong>Fahrtenbuch Plus als eigenes Abo:</strong> Der Fahrtenbuchmodus (Kilometerstand, Änderungsprotokoll, Hashkette) ist jetzt ein eigenes Abo "Fahrtenbuch Plus" (1,99 €/Monat oder 19,99 €/Jahr), unabhängig vom einmaligen Pro-Kauf. Pro deckt weiterhin GPS-Aufzeichnung, Export, Backup und CarPlay ab, aber nicht mehr den Fahrtenbuchmodus. Wer Pro bereits vor dem 21. Dezember 2026 gekauft hat, behält den Fahrtenbuchmodus unverändert und braucht kein zusätzliches Abo.</li>
      <li><span class="badge-new">NEU</span> <strong>Geschäftsfahrt mit privater Unterbrechung korrekt erfassen:</strong> Eine Geschäftsfahrt, die durch einen privaten Abstecher unterbrochen wird, muss laut Rechtslage als drei getrennte Fahrtenbuch-Einträge mit jeweils eigenem Kilometerstand erfasst werden, nicht als eine Zeile mit geschätztem Privatanteil. Neuer geführter Dialog „Fahrt mit privater Unterbrechung" (über das Menü in der Fahrten-Liste) führt durch alle drei Etappen und legt am Ende automatisch drei zusammenhängende Fahrten mit fortlaufendem Kilometerstand an. Die alte „Gemischt"-Auswahl im normalen Fahrt-Formular ist für neue Fahrten entfernt, bestehende Gemischt-Fahrten bleiben unverändert erhalten.</li>
      <li><span class="badge-fix">FIX</span> <strong>Betragsanzeige in der Fahrten-Liste bei Privat-/Gemischt-Fahrten überhöht:</strong> Zeilenbetrag und Kopfkarte rechneten mit der vollen Fahrtstrecke statt nur mit dem geschäftlichen Anteil. Export, Statistik und die eigentliche Erstattungssumme waren davon nicht betroffen.</li>
      <li><span class="badge-fix">FIX</span> <strong>Jahresstatistik zählte Privat-Kilometer bei stornierten Fahrten falsch:</strong> Der Privatanteil in der Jahres-Übersicht wurde als Rest aus einer Gesamtstrecke gebildet, die stornierte Fahrten noch mitzählte, während der geschäftliche Anteil sie korrekt ausschloss.</li>
      <li><span class="badge-fix">FIX</span> <strong>iBeacon-Automatik beendete Fahrt fälschlich an der Ampel:</strong> Nach Verlassen der Beacon-Reichweite wurde bisher nach einer festen Gnadenfrist von 25 Sekunden gestoppt. iOS drosselt das Bluetooth-Scannen im Hintergrund aber gerade dann stärker, wenn das Gerät als stillstehend erkannt wird, also ausgerechnet im Stand an einer Ampel. Jetzt wird nach Verlassen der Region zunächst anhand eines echten Standort-Fixes geprüft, ob tatsächlich mehr als 100 Meter Abstand zum Fahrzeug besteht, bevor gestoppt wird. Erst wenn auch nach 3 Minuten kein größerer Abstand festgestellt werden kann, wird als Sicherheitsnetz trotzdem gestoppt.</li>
      <li><span class="badge-fix">FIX</span> <strong>Zeitnähe-Prüfung erkannte spät nachgetragenen Fahrtzweck nicht:</strong> Bei automatisch erfassten Fahrten wird der Datensatz selbst sofort bei Fahrtende angelegt, nur der Fahrtzweck darf bis zu 7 Tage nachträglich eingetragen werden. Die Zeitnähe-Prüfung verglich bisher nur den Anlage-Zeitpunkt mit der Frist, nicht wann der Zweck selbst nachgetragen wurde. Das wird jetzt zusätzlich erkannt und vermerkt.</li>
      <li><span class="badge-change">ÄNDERUNG</span> <strong>Hinweis zu Verpflegungspauschale:</strong> Beim Schalter für Abfahrt-/Ankunftszeiten im Fahrtenbuchmodus wird jetzt erklärt, dass diese Uhrzeiten zwar fürs Fahrtenbuch nicht vorgeschrieben sind, aber für eine zusätzlich geltend gemachte Verpflegungspauschale gebraucht werden.</li>
      <li><span class="badge-new">NEU</span> <strong>Kurze Zwischenstopps werden automatisch zusammengeführt:</strong> Bei automatisch erfassten Fahrten (CarPlay, Kurzbefehl, iBeacon, GPS-light, Apple Watch) wurde bisher für jede Unterbrechung eine eigene Mini-Fahrt gespeichert, etwa bei mehreren kurzen Halten hintereinander. Beginnt eine neue automatische Fahrt innerhalb von 5 Minuten nach dem Ende der vorherigen, werden beide jetzt automatisch zu einer Fahrt zusammengeführt, solange die vorherige noch nicht überprüft wurde.</li>
      <li><span class="badge-new">NEU</span> <strong>Nähe-Prüfung für iBeacon-Automatik:</strong> Zusätzlicher, optionaler Schalter unter Einstellungen → iBeacon-Automatik für Fälle, in denen der Beacon auch bei minimaler Sendeleistung noch über die Autogrenzen hinaus erkannt wird (z. B. Auto direkt vor dem Haus). Ist er aktiviert, wird beim Betreten der Beacon-Reichweite zunächst kurz geprüft, ob sich das iPhone wirklich in unmittelbarer Nähe befindet, bevor überhaupt auf Bewegung gewartet wird.</li>
      <li><span class="badge-new">NEU</span> <strong>iBeacon-Automatik:</strong> Für Autos ohne CarPlay kann jetzt zusätzlich zur Bluetooth-Kurzbefehl-Automation ein Batterie-iBeacon im Auto Fahrten automatisch starten/stoppen. Einrichtung unter Einstellungen → iBeacon-Automatik (UUID, optional Major/Minor). Gestartet wird erst, wenn nach dem Einsteigen auch tatsächlich Bewegung gemessen wird, Verlassen stoppt mit kurzer Gnadenfrist gegen Signal-Flackern. Läuft parallel zu CarPlay und Bluetooth-Kurzbefehl.</li>
      <li><span class="badge-fix">FIX</span> <strong>Stornierte/gelöschte Fahrten konnten durch eine Automation wieder auftauchen:</strong> Kurzbefehle, CarPlay und die Apple-Watch-Verbindung speichern Fahrten direkt in die geteilten App-Daten, unabhängig von der Haupt-App. Lief kurz nach einem Stornieren/Löschen in der App noch eine weitere Automation, konnte deren Schreibvorgang den gerade aktualisierten Stand überschreiben und die Fahrt wieder erscheinen lassen. Alle Schreibzugriffe sind jetzt über eine prozessübergreifende Sperre mit Zusammenführung abgesichert.</li>
      <li><span class="badge-fix">FIX</span> <strong>Phantom-Fahrten bei GPS-light durch reine Bluetooth-Blips:</strong> Verband sich das Auto kurz mit dem Handy, ohne dass tatsächlich gefahren wurde, speicherte GPS-light trotzdem eine Mini-Fahrt mit GPS-Rauschen als Strecke. Fahrten unter 100 Metern Luftlinie werden jetzt gar nicht erst gespeichert.</li>
      <li><span class="badge-fix">FIX</span> <strong>Änderungsgrund beim Nachtragen über mehrere Durchgänge:</strong> Wurden Kilometerstand und Zweck einer automatisch erfassten Fahrt in getrennten Bearbeiten-Durchgängen nachgetragen, verlangte der zweite Durchgang fälschlich einen Änderungsgrund. Jetzt entfällt er, solange noch Pflichtfelder fehlten.</li>
      <li><span class="badge-new">NEU</span> <strong>Abfahrt-/Ankunftszeiten im Fahrtenbuchmodus optional:</strong> Standardmäßig zählen im Fahrtenbuchmodus nur die Kilometer, keine Uhrzeiten – weder in der Liste noch im Formular. Wer die Uhrzeiten trotzdem erfassen möchte, kann das über einen neuen Schalter in Einstellungen → Fahrtenbuchmodus wieder einschalten.</li>
      <li><span class="badge-fix">FIX</span> <strong>Gesamtstunden im Fahrtenbuchmodus stark überhöht:</strong> Die Abwesenheitszeit wurde bisher als durchgehende Spanne von der frühesten Fahrt bis zum spätesten Arbeitsende des Tages berechnet. Bei mehreren, zeitlich nicht zusammenhängenden Fahrten am selben Tag (z. B. eine Fahrt vormittags, unabhängig von einer Abendschicht) wurde die Lücke dazwischen fälschlich mitgezählt und die Gesamtstunden viel zu hoch angezeigt. Jetzt einheitlich Summe statt Spanne, in beiden Modi gleich.</li>
      <li><span class="badge-fix">FIX</span> <strong>Uhrzeiten im Fahrtenbuchmodus-Formular:</strong> Im Fahrtenbuchmodus zählen nur die Kilometer, keine Uhrzeiten – die Fahrten-Liste blendete Abfahrt/Ankunft bereits aus, im Bearbeiten-/Neu-Formular standen die Uhrzeit-Felder aber weiterhin da. Jetzt auch dort ausgeblendet; bereits vorhandene Uhrzeiten (z. B. von GPS-Fahrten) bleiben beim Bearbeiten erhalten, werden nur nicht mehr angezeigt oder neu abgefragt.</li>
      <li><span class="badge-new">NEU</span> <strong>GPS-light für automatische Fahrten:</strong> Neue Einstellung unter GPS / CarPlay: Bei automatisch gestarteten Fahrten (CarPlay-Verbindung oder Kurzbefehl-Automation) wird jetzt nur noch ein Standort bei Start und einer bei Ziel erfasst, die Strecke ergibt sich als Luftlinie dazwischen, statt durchgehend aufgezeichnet zu werden. Zuverlässiger und akkuschonender, besonders bei reiner Bluetooth-Automation ohne CarPlay, dafür ohne aufgezeichnete Route. Manuelles Starten über die Fahrten-Liste bleibt unverändert die volle, durchgehende Aufzeichnung.</li>
      <li><span class="badge-new">NEU</span> <strong>Gemischte Fahrten:</strong> Bei der Fahrtart steht jetzt neben „Geschäftlich" und „Privat" auch „Gemischt" zur Verfügung, etwa für einen Umweg mit privatem Zwischenstopp. Der private Kilometeranteil wird eingegeben, der geschäftliche Anteil ergibt sich automatisch als Rest, zusammen mit einer Begründung der Aufteilung. Kilometerpauschale, Verpflegungspauschale-Berechtigung, Statistik sowie PDF- und CSV-Export berücksichtigen den geschäftlichen Anteil korrekt und weisen die Aufteilung nachvollziehbar aus.</li>
      <li><span class="badge-new">NEU</span> <strong>Prüfexport des Änderungsprotokolls erweitert:</strong> Der CSV-Export (normal und Fahrtenbuch) enthält jetzt zusätzlich den vorangegangenen Hash jedes Eintrags sowie die vollständigen RFC-3161-Zeitstempel-Tokens beider Zeitstempeldienste, statt nur „vorhanden/fehlt" – damit lässt sich die Hashkette auch ohne die App selbst nachprüfen.</li>
      <li><span class="badge-new">NEU</span> <strong>Verfahrensdokumentation für den Fahrtenbuchmodus:</strong> Neues technisches Dokument für Steuerberater und Betriebsprüfer zu Hashkette, Signatur, externen Zeitstempeln und Prüfbarkeit des Änderungsprotokolls.</li>
      <li><span class="badge-change">GEÄNDERT</span> <strong>CSV-Export zeigt jetzt zuerst eine Vorschau:</strong> Genau wie beim PDF-Export öffnet sich nach der Zeitraumwahl zuerst eine Vorschau des CSV-Inhalts, aus der dann über „Teilen/Exportieren" geteilt oder gespeichert werden kann.</li>
      <li><span class="badge-fix">FIX</span> <strong>CSV-Export ohne Zeitraum-Auswahl:</strong> Der CSV-Export (normal und Fahrtenbuch) exportierte bisher immer nur den aktuell im Dashboard eingestellten Zeitraum, der stets an „heute" verankert ist – ein vergangener Monat ließ sich damit nicht exportieren. Jetzt öffnet sich vor dem CSV-Export genau wie beim PDF-Export ein Auswahl-Sheet für Tag/Monat/Jahr.</li>
      <li><span class="badge-new">NEU</span> <strong>Startlücke bei automatischem GPS-Start geschlossen:</strong> Zwischen dem Auslösen von „GPS-Fahrt starten" (Kurzbefehl/CarPlay) und dem ersten frischen Standort-Fix können einige Sekunden vergehen, in denen das Auto schon fährt – diese Strecke wurde bisher nicht mitgezählt. Die von CoreLocation zwischengespeicherte letzte Position wird jetzt als Startpunkt übernommen, sofern sie nicht älter als 2 Minuten und ausreichend genau ist; andernfalls wird sie verworfen und wie bisher erst beim ersten Live-Fix gestartet.</li>
      <li><span class="badge-new">NEU</span> <strong>GPS-Fahrt per Kurzbefehl starten/stoppen:</strong> Zwei neue Kurzbefehle-Aktionen „GPS-Fahrt starten" und „GPS-Fahrt stoppen" lösen die automatische GPS-Streckenaufzeichnung aus – auch in Fahrzeugen ohne CarPlay, z. B. per Automation beim Verbinden/Trennen der Bluetooth-Freisprecheinrichtung des Autos. Einrichtung unter Einstellungen → GPS / CarPlay beschrieben.</li>
      <li><span class="badge-fix">FIX</span> <strong>Kontrolle automatisch gestoppter GPS-Fahrten im Fahrtenbuchmodus:</strong> Im Fahrtenbuchmodus öffnet sich jetzt auch nach einem automatischen GPS-Stopp (CarPlay-Trennen oder Kurzbefehl) zuverlässig das Bearbeiten-Sheet zur Kontrolle – auch wenn die App beim Stopp komplett geschlossen war oder noch lief. Ohne Fahrtenbuchmodus wird weiterhin direkt ohne Rückfrage gespeichert.</li>
      <li><span class="badge-fix">FIX</span> <strong>Kurzbefehle-Aktionen öffneten die App:</strong> „GPS-Fahrt starten" und „GPS-Fahrt stoppen" laufen jetzt vollständig stumm im Hintergrund, ohne App-Öffnen oder bestätigungspflichtigen Hinweis.</li>
      <li><span class="badge-fix">FIX</span> <strong>Keine Fahrt bei Kurzbefehl-Start ohne App-Öffnen:</strong> Ein kurzes Hintergrund-Zeitfenster gibt CoreLocation jetzt mehr Zeit für den ersten Standort-Fix, bevor der Prozess beendet werden könnte. Beide Aktionen protokollieren zusätzlich Start/Stopp/Kilometer im Protokoll (Einstellungen → Protokoll anzeigen) zur weiteren Fehlersuche.</li>
      <li><span class="badge-fix">FIX</span> <strong>Per CarPlay/Kurzbefehl gespeicherte Fahrt erschien erst nach Neustart:</strong> War die App bereits geöffnet, tauchte eine automatisch gestoppte GPS-Fahrt in der Liste erst nach komplettem Neustart auf. Die Fahrtenliste wird jetzt bei jedem Wechsel in den Vordergrund automatisch neu geladen.</li>
      <li><span class="badge-fix">FIX</span> <strong>Automatische Pause blockierte automatisches Fortsetzen:</strong> Pausierte die GPS-Aufzeichnung automatisch nach 5 Minuten Stillstand, wurde anschließende Bewegung nie erkannt. Ohne CarPlay (z. B. reine Bluetooth-Automation) gibt es während der Fahrt keine Möglichkeit, manuell fortzusetzen – die Aufzeichnung blieb dauerhaft pausiert. Bewegung wird jetzt auch im pausierten Zustand erkannt und setzt automatisch fort.</li>
      <li><span class="badge-fix">FIX</span> <strong>Nach 15 Minuten Pause ging die Fahrt verloren statt gespeichert zu werden:</strong> Blieb die Aufzeichnung 15 Minuten durchgehend pausiert, wurde die Fahrt bisher nur gespeichert, wenn die App-Oberfläche gerade aktiv lief. Sie wird jetzt direkt gespeichert, genau wie beim CarPlay- oder Kurzbefehl-Stopp.</li>
      <li><span class="badge-fix">FIX</span> <strong>CarPlay-Trennen beendete pausierte Fahrten nie automatisch:</strong> War die Fahrt beim Trennen von CarPlay gerade pausiert, blieb sie dauerhaft unbeendet, falls sich CarPlay nicht wieder verbindet. Wird jetzt auch im pausierten Zustand nach kurzer Gnadenfrist automatisch gestoppt und gespeichert.</li>
      <li><span class="badge-fix">FIX</span> <strong>Kurzbefehl-Stopp erzeugte leere 0-km-Fahrten:</strong> War die „Aufzeichnung läuft"-Markierung veraltet (z. B. nach Beenden des Prozesses durch das System), wurde fälschlich eine leere 0-km-Fahrt gespeichert statt den Stopp zu überspringen.</li>
      <li><span class="badge-change">GEÄNDERT</span> <strong>Automatische Pause entfernt, Kilometer jetzt immer bewegungsbasiert:</strong> Pause/Fortsetzen ist jetzt ausschließlich eine manuelle Aktion über die Pause-Taste in App und CarPlay, statt automatisch nach Stillstand/Bewegung zu reagieren. Kilometer zählen jetzt grundsätzlich nur noch bei tatsächlich erkannter Bewegung – GPS-Rauschen im Stand (Ampel, Tanken) wird dadurch nicht mehr als Strecke erfasst.</li>
      <li><span class="badge-fix">FIX</span> <strong>Kurzbefehl-Stopp per Automation blieb ohne Wirkung, Fahrt ging verloren:</strong> Per stiller Bluetooth-Automation ausgelöst, brach der Stopp häufig ab, bevor die Fahrt gespeichert war (Adressermittlung brauchte vermutlich länger als das knappe Hintergrund-Zeitfenster erlaubt). Der Kurzbefehl-Stopp speichert jetzt ohne Geocoding sofort – Start-/Zielort bleiben als Platzhalter, Kilometer bleiben zuverlässig erhalten.</li>
      <li><span class="badge-fix">FIX</span> <strong>CarPlay startete GPS nicht mehr automatisch:</strong> Eine durch den obigen Bug fälschlich gesetzte „Aufzeichnung läuft"-Markierung blockierte anschließend auch den automatischen GPS-Start beim Verbinden von CarPlay. Wird jetzt erkannt und zurückgesetzt.</li>
      <li><span class="badge-fix">FIX</span> <strong>Längere GPS-Fahrten per Kurzbefehl gingen komplett verloren:</strong> Beendet iOS den Hintergrundprozess während einer längeren Fahrt und startet ihn beim Stopp-Kurzbefehl neu, kannte die neue Prozessinstanz die gefahrene Strecke nicht mehr und verwarf die Fahrt. Die laufend mitgeschriebenen Kilometer werden jetzt zur Wiederherstellung genutzt (ohne Route/Adresse, aber mit korrekten Kilometern) – gleiche Absicherung jetzt auch für CarPlays automatischen Stopp.</li>
      <li><span class="badge-new">NEU</span> <strong>Automatischen GPS-Start per Kurzbefehl umschalten:</strong> Neue Kurzbefehle-Aktion „Automatischen GPS-Start umschalten" schaltet die CarPlay-Einstellung direkt per Kurzbefehl an/aus, z. B. für eine eigene Automation, die das nur werktags aktiviert.</li>
      <li><span class="badge-new">NEU</span> <strong>Start-/Zielort per Kurzbefehl wieder automatisch ermittelt:</strong> Die Fahrt wird weiterhin zuerst sofort mit den Kilometern gespeichert, die Adresse wird danach mit kurzem Zeitlimit im Hintergrund ergänzt – ohne das zuverlässige Speichern selbst zu gefährden.</li>
    </ul>
  </div>
</details>

<hr>

<!-- 1.17.53 Build 104 -->
<details>
  <summary>
    <div class="summary-inner">
      <div class="version-title">Version 1.17.53</div>
      <div class="preview-text">Fahrtenbuch-Export, Kunde/Geschäftspartner, CarPlay-Auto-Stopp, Kettenprüfung</div>
    </div>
    <span class="build-info">Dezember 2026 · Build 104</span>
    <span class="chevron">›</span>
  </summary>
  <div class="detail-content">
    <ul>
      <li><span class="badge-new">NEU</span> <strong>Eigenständiger Fahrtenbuch-Export:</strong> Im Fahrtenbuchmodus gibt es jetzt einen eigenen Export (PDF &amp; CSV), der ausschließlich das Fahrtenbuch enthält – Datum, Von/Nach mit Adresse, Kunde, Anlass/Zweck, Kilometerstand Start/Ende, gefahrene km, geschäftlich/privat sowie Zeitstempel der Ersterfassung, inklusive Anhang mit dem vollständigen Änderungsprotokoll der Fahrten.</li>
      <li><span class="badge-new">NEU</span> <strong>Kunde / Geschäftspartner:</strong> Im Fahrt-Formular lässt sich jetzt optional ein Kunde bzw. Geschäftspartner erfassen – erscheint auch als eigene Spalte im Fahrtenbuch-Export.</li>
      <li><span class="badge-new">NEU</span> <strong>CarPlay: automatisches Stoppen:</strong> Trennt sich CarPlay während einer laufenden GPS-Fahrt, wird nach einer kurzen Gnadenfrist automatisch gestoppt, geocodiert und als Fahrt gespeichert – ganz ohne dass das Telefon dafür entsperrt oder die App geöffnet werden muss. Beim nächsten Öffnen der App öffnet sich wie bisher das Bearbeiten-Sheet zur Kontrolle.</li>
      <li><span class="badge-fix">FIX</span> <strong>Backup enthielt kein Änderungsprotokoll:</strong> Das Backup sicherte bisher nur die Fahrten und übrigen Daten, nicht aber das Änderungsprotokoll des Fahrtenbuchmodus (Hash-Kette, Signaturen, Zeitstempel). Beim Wiederherstellen auf einem anderen Gerät ging dadurch die komplette Nachvollziehbarkeits-Historie verloren. Backups enthalten das Änderungsprotokoll jetzt; ältere Backups lassen sich weiterhin einspielen, die bestehende Historie bleibt dabei erhalten.</li>
      <li><span class="badge-new">NEU</span> <strong>Kettenprüfung des Änderungsprotokolls:</strong> Die Hash-Kette des Fahrtenbuchmodus wird jetzt tatsächlich nachgerechnet, nicht nur beim Anlegen gebildet. Der Fahrtenbuch-Export (PDF &amp; CSV) zeigt beim Erstellen eine automatische Prüfung „Kette und Signaturen unverändert" bzw. warnt, ab welchem Eintrag die Kette unterbrochen ist.</li>
      <li><span class="badge-new">NEU</span> <strong>Signaturen sind jetzt überprüfbar:</strong> Jeder Änderungseintrag speichert den öffentlichen Schlüssel mit, mit dem er signiert wurde. Die Signatur lässt sich damit erstmals tatsächlich verifizieren.</li>
      <li><span class="badge-new">NEU</span> <strong>Zweiter, unabhängiger Zeitstempel-Anbieter:</strong> Neben freetsa.org wird zusätzlich beim DFN-Verein (Deutsches Forschungsnetz) ein RFC-3161-Zeitstempel angefragt. Fällt ein Anbieter aus, bleibt die zeitliche Verankerung über den anderen bestehen.</li>
      <li><span class="badge-fix">FIX</span> <strong>Zeitstempel-Rundung im Backup:</strong> Das Backup rundete Datumswerte beim Speichern auf volle Sekunden, wodurch die Kettenprüfung nach einer Wiederherstellung fälschlich eine Manipulation gemeldet hätte. Zeitstempel werden jetzt mit voller Genauigkeit gesichert.</li>
    </ul>
  </div>
</details>

<hr>

<!-- 1.17.53 Build 101 -->
<details>
  <summary>
    <div class="summary-inner">
      <div class="version-title">
        Version 1.17.53
      </div>
      <div class="preview-text">CarPlay-Dashboard mit echten Icons · Buttons unten, farbig</div>
    </div>
    <span class="build-info">Dezember 2026 · Build 101</span>
    <span class="chevron">›</span>
  </summary>
  <div class="detail-content">
    <ul>
      <li><span class="badge-change">ÄNDERUNG</span> <strong>CarPlay-Dashboard:</strong> Zeigt jetzt echte Icons statt Emoji-Text (Auto, €-Zeichen, Geschwindigkeit, Standort, Uhr). GPS starten/Pause/Stoppen sitzen als kleine, farbige Zeilen unten in der Liste (grün/orange/rot) statt als Buttons oben in der Navigationsleiste.</li>
      <li><span class="badge-fix">FIX</span> <strong>Änderungsgrund beim Nachtragen des Kilometerstands:</strong> Beim erstmaligen Nachtragen des Kilometerstands einer GPS-Fahrt (Fahrtenbuchmodus) wurde fälschlich ein Änderungsgrund verlangt, bevor die daraus berechneten km übernommen werden konnten. Der Änderungsgrund ist jetzt nur noch bei echten späteren Änderungen Pflicht.</li>
      <li><span class="badge-change">ÄNDERUNG</span> <strong>GPS-Schätzung erkennbar:</strong> Solange der Kilometerstand beim Nachtragen einer GPS-Fahrt noch nicht vollständig eingetragen ist, zeigt das km-Feld jetzt den Hinweis „Aus GPS geschätzt – wird nach Eingabe des Kilometerstands korrigiert" an, statt wie ein bereits feststehender Wert zu wirken.</li>
    </ul>
  </div>
</details>

<hr>

<!-- 1.17.51 Build 97 -->
<details>
  <summary>
    <div class="summary-inner">
      <div class="version-title">
        Version 1.17.51
      </div>
      <div class="preview-text">Nur km zählen im Fahrtenbuchmodus · Km-Stand-Automatik · Hardware-Hash-Kette</div>
    </div>
    <span class="build-info">November 2026 · Build 97</span>
    <span class="chevron">›</span>
  </summary>
  <div class="detail-content">
    <ul>
      <li><span class="badge-fix">FIX</span> <strong>Kilometerstand bei GPS-Fahrten:</strong> Der Tachostand-Vorschlag aus der letzten Fahrt wurde beim Nachtragen einer GPS-Fahrt (Fahrtenbuchmodus) bisher nicht übernommen, nur beim manuellen Anlegen. Jetzt auch dort.</li>
      <li><span class="badge-new">NEU</span> <strong>Nur km zählen im Fahrtenbuchmodus:</strong> Uhrzeiten von Fahrten werden im Fahrtenbuchmodus nicht mehr angezeigt (Fahrten-Liste, Arbeitszeit &amp; Spesen) – hier zählt nur der Kilometerstand. Für alle anderen Nutzer bleibt die Zeitanzeige unverändert.</li>
      <li><span class="badge-new">NEU</span> <strong>Kilometerstand ↔ km automatisch berechnen:</strong> Sind Start- und Ende-Kilometerstand beide eingetragen, werden die km automatisch daraus berechnet. Ist nur der Start-Kilometerstand bekannt, wird umgekehrt der Ende-Kilometerstand aus den eingegebenen km berechnet.</li>
      <li><span class="badge-fix">FIX</span> <strong>Arbeitszeit über Mitternacht:</strong> Endete die Arbeitszeit erst nach 0 Uhr (z. B. 06:00–01:00), wurde die Dauer bisher auf 0 Stunden berechnet statt die tatsächliche (lange) Dauer zu erfassen. Jetzt korrekt.</li>
      <li><span class="badge-new">NEU</span> <strong>Hardware-gesicherte Hash-Kette:</strong> Jeder Änderungsprotokoll-Eintrag wird zusätzlich mit einem geräte­gebundenen Schlüssel (Secure Enclave) signiert. Ein Rollback-Schutz erkennt, wenn ein altes Backup eingespielt wurde.</li>
      <li><span class="badge-new">NEU</span> <strong>Externe Zeitstempel:</strong> Jeder neue Eintrag bekommt einen amtlichen Zeitstempel von einer unabhängigen externen Zeitstempelstelle, unabhängig von der Systemzeit des Geräts.</li>
      <li><span class="badge-new">NEU</span> <strong>Tachostand-Kontinuität:</strong> Beim Anlegen einer Fahrt wird der Start-Kilometerstand aus der letzten Fahrt vorgeschlagen; eine Abweichung muss begründet werden.</li>
      <li><span class="badge-new">NEU</span> <strong>Pflicht-Änderungsgrund:</strong> Das Bearbeiten einer Fahrt im Fahrtenbuchmodus verlangt jetzt einen Änderungsgrund.</li>
      <li><span class="badge-new">NEU</span> <strong>Storno statt Löschen:</strong> Eine Fahrt wird im Fahrtenbuchmodus beim Löschen nur noch storniert (durchgestrichen sichtbar in Liste, PDF, CSV), nicht mehr entfernt – zählt nicht mehr zur Erstattung.</li>
      <li><span class="badge-change">ÄNDERUNG</span> <strong>Export:</strong> Der „Nachtrag &gt; 7 Tage"-Hinweis ist jetzt auch im PDF-/CSV-Export sichtbar, nicht mehr nur in der App.</li>
    </ul>
  </div>
</details>

<hr>

<!-- 1.17.49 -->
<details>
  <summary>
    <div class="summary-inner">
      <div class="version-title">
        Version 1.17.49
      </div>
      <div class="preview-text">Fahrtenbuchmodus · Km-Statistik Geschäftlich/Privat · Manuelle Abwesenheitszeit</div>
    </div>
    <span class="build-info">November 2026 · Build 94</span>
    <span class="chevron">›</span>
  </summary>
  <div class="detail-content">
    <ul>
      <li><span class="badge-new">NEU</span> <strong>Pflichtangaben im Fahrtenbuchmodus:</strong> Kilometerstand und Fahrtzweck (bei geschäftlichen Fahrten) müssen jetzt ausgefüllt sein; fehlende Angaben werden in der Fahrtenliste als Hinweis markiert.</li>
      <li><span class="badge-new">NEU</span> <strong>Arbeitsweg-Kennzeichnung:</strong> Fahrten zwischen Wohnung und erster Tätigkeitsstätte lassen sich jetzt gesondert als „Wohnung – Arbeitsstätte" kennzeichnen statt als normale Privatfahrt.</li>
      <li><span class="badge-new">NEU</span> <strong>GPS-Route im Fahrtenbuchmodus:</strong> Bei GPS-Fahrten über iPhone und CarPlay wird jetzt die tatsächlich gefahrene Route aufgezeichnet und im Export ausgewiesen.</li>
      <li><span class="badge-new">NEU</span> <strong>Änderungsprotokoll auch im CSV-Export:</strong> Der CSV-Export enthält jetzt wie der PDF-Export den vollständigen Änderungsprotokoll-Anhang.</li>
      <li><span class="badge-new">NEU</span> <strong>Zeitnähe-Hinweis:</strong> Fahrten, die später als 7 Tage nach Fahrtende erfasst wurden, werden in der Liste markiert.</li>
      <li><span class="badge-change">ÄNDERUNG</span> <strong>Fahrtenbuchmodus ist PRO-Feature:</strong> Der Fahrtenbuchmodus lässt sich jetzt nur mit Fahrtkosten Pro (Einmalkauf) aktivieren.</li>
      <li><span class="badge-new">NEU</span> <strong>Fahrtenbuchmodus:</strong> Neuer Schalter in den Einstellungen für die Fahrtenbuchmethode (Privatnutzung Betriebsfahrzeug) – Kilometerstand-Felder bei Fahrten, unveränderliches Änderungsprotokoll für alle Einträge (in den Einstellungen einsehbar, als Anhang im PDF-Export) und Abwesenheitszeit als durchgehende Spanne statt Summe der Einzelzeiten.</li>
      <li><span class="badge-new">NEU</span> <strong>Km-Statistik Geschäftlich/Privat:</strong> Jahres- und Monatsansicht zeigen jetzt die Aufteilung der gefahrenen Kilometer in geschäftlich/privat inklusive Prozentanteilen.</li>
      <li><span class="badge-new">NEU</span> <strong>Manuelle Gesamt-Abwesenheitszeit:</strong> Im Verpflegungs-Formular lässt sich die tägliche Abwesenheitszeit direkt als Gesamtstundenzahl eingeben, statt einzelner Fahrt-/Arbeitszeiten.</li>
      <li><span class="badge-fix">FIX</span> <strong>Kilometerpauschale:</strong> Übersicht, Statistik sowie PDF- und CSV-Export zählten private Fahrten bisher fälschlich zur Kilometererstattung. Jetzt zählen wie vorgesehen nur geschäftliche Fahrten.</li>
      <li><span class="badge-fix">FIX</span> <strong>Kraftstoffkosten bei Apple-Watch-Fahrten:</strong> Über die Apple Watch gestoppte Fahrten übernahmen die in den Einstellungen hinterlegten Standard-Werte für Kraftstoffpreis/-verbrauch nicht. Jetzt wie bei allen anderen Wegen korrekt.</li>
      <li><span class="badge-fix">FIX</span> <strong>Spritdaten beim Bearbeiten:</strong> Eigene, von den aktuellen Einstellungen abweichende Spritdaten einer Fahrt wurden beim Öffnen zum Bearbeiten sofort überschrieben. Jetzt bleiben sie erhalten.</li>
      <li><span class="badge-fix">FIX</span> <strong>Spritdaten bei CarPlay und Siri:</strong> GPS-Fahrten über CarPlay sowie per Siri-Kurzbefehl angelegte Fahrten übernahmen die Standard-Werte für Kraftstoffpreis/-verbrauch nicht. Jetzt korrekt.</li>
    </ul>
  </div>
</details>

<hr>

<!-- 1.17.47 -->
<details>
  <summary>
    <div class="summary-inner">
      <div class="version-title">
        Version 1.17.47
      </div>
      <div class="preview-text">Tagesgruppierung · Abwesenheitszeit · Zulagen-Schalter · GPS-Timeout</div>
    </div>
    <span class="build-info">Oktober 2026 · Build 87</span>
    <span class="chevron">›</span>
  </summary>
  <div class="detail-content">
    <ul>
      <li><span class="badge-change">VERBESSERUNG</span> <strong>Tagesgruppierung:</strong> Mehrere Arbeitszeit-Einträge am gleichen Tag werden als eine Karte angezeigt. Aufgeklappt sind alle Einträge und Fahrten des Tages sichtbar.</li>
      <li><span class="badge-change">VERBESSERUNG</span> <strong>Abwesenheitszeit:</strong> Für die gesetzliche Verpflegungspauschale zählt jetzt die Summe der einzelnen Zeiten, nicht mehr die Spanne zwischen frühester Abfahrt und spätester Rückkehr.</li>
      <li><span class="badge-new">NEU</span> <strong>Schalter „Monteurszulage berechnen":</strong> Die Monteurszulage lässt sich in den Einstellungen komplett deaktivieren.</li>
      <li><span class="badge-new">NEU</span> <strong>Schalter „Wochenendzulage berechnen":</strong> Die Wochenend-/Feiertagszulage lässt sich in den Einstellungen per Schalter deaktivieren (gesetzlich gibt es keine Wochenendzulage – nur wenn vertraglich vereinbart).</li>
      <li><span class="badge-new">NEU</span> <strong>Schalter „Pauschale für Tage ohne Arbeitszeit":</strong> Legt fest, ob Fahrt-Tage ohne Arbeitszeiteintrag für die Verpflegungspauschale gewertet werden.</li>
      <li><span class="badge-fix">FIX</span> <strong>GPS-Fahrt nach Pause-Timeout:</strong> Wird eine pausierte GPS-Fahrt nicht innerhalb von 15 Minuten fortgesetzt, beendet die App die Aufzeichnung und speichert die Fahrt jetzt automatisch (Vermerk „GPS-Fahrt (auto)").</li>
    </ul>
  </div>
</details>

<hr>

<!-- 1.17.43 -->
<details>
  <summary>
    <div class="summary-inner">
      <div class="version-title">
        Version 1.17.43
      </div>
      <div class="preview-text">GPS-Pause · Statistik · Suche · Lock Screen Widget · GPS-Probe · Backup</div>
    </div>
    <span class="build-info">7. Oktober 2026 · Build 70</span>
    <span class="chevron">›</span>
  </summary>
  <div class="detail-content">
    <ul>
      <li><span class="badge-new">NEU</span> <strong>GPS-Pause:</strong> Während der GPS-Aufzeichnung lässt sich die Fahrt manuell pausieren und fortsetzen – direkt über den neuen Pause-Button in der Aufzeichnungs-Ansicht.</li>
      <li><span class="badge-new">NEU</span> <strong>Statistik – Wochentags-Verteilung:</strong> Neues Balkendiagramm zeigt, an welchen Wochentagen am meisten gefahren wird.</li>
      <li><span class="badge-new">NEU</span> <strong>Statistik – Jahresvergleich:</strong> Der Monats-Chart zeigt jetzt aktuelles Jahr und Vorjahr als Doppelbalken nebeneinander.</li>
      <li><span class="badge-new">NEU</span> <strong>Statistik – Ø km/Fahrt:</strong> Viertes Kachel in der Jahres-Zusammenfassung mit der durchschnittlichen Fahrtlänge.</li>
      <li><span class="badge-new">NEU</span> <strong>Suche – Bereichsfilter:</strong> Fahrten und Einträge lassen sich nach km-Bereich und Betrag filtern.</li>
      <li><span class="badge-new">NEU</span> <strong>Suche – Ortsvorschläge:</strong> Im leeren Suchfeld erscheinen die häufigsten eigenen Orte als antippbare Chips.</li>
      <li><span class="badge-new">NEU</span> <strong>Suche – Gefilterter Export:</strong> Suchergebnisse lassen sich direkt als PDF exportieren, mit automatischer Zusammenfassung (Fahrten · km · €).</li>
      <li><span class="badge-new">NEU</span> <strong>Lock Screen Widget:</strong> Drei neue Widget-Größen für den Sperrbildschirm (Circular, Rectangular, Inline) zeigen die Monatserstattung auf einen Blick.</li>
      <li><span class="badge-new">NEU</span> <strong>GPS-Probe:</strong> Nicht-Pro-Nutzer können GPS einmalig kostenlos ausprobieren, bevor Pro freigeschaltet wird.</li>
      <li><span class="badge-change">VERBESSERUNG</span> <strong>Pro-Kaufscreen:</strong> Neues Rendite-Argument direkt oben – Ø-Jahreserstattung vs. Einmalpreis.</li>
      <li><span class="badge-change">VERBESSERUNG</span> <strong>Backup:</strong> Spritvorgaben (Kraftstoffart, Preise, Verbrauch) und Heimatadresse werden jetzt im Backup gesichert und beim Wiederherstellen automatisch eingetragen.</li>
    </ul>
  </div>
</details>

<hr>

<!-- 1.17.39 -->
<details>
  <summary>
    <div class="summary-inner">
      <div class="version-title">
        Version 1.17.39
      </div>
      <div class="preview-text">PDF-Export überarbeitet · Profil · Tag/Monat/Jahr-Auswahl</div>
    </div>
    <span class="build-info">1. Oktober 2026 · Build 65</span>
    <span class="chevron">›</span>
  </summary>
  <div class="detail-content">
    <ul>
      <li><span class="badge-new">NEU</span> <strong>PDF-Export – neues Layout:</strong> 7 Spalten (Datum, Von, Nach, Grund, Fahrt, €/km, Betrag) mit vollem Adresstext und dynamischer Zeilenhöhe.</li>
      <li><span class="badge-new">NEU</span> <strong>PDF-Export – Zeitraum-Art:</strong> Im Export-Dialog lässt sich jetzt Tag, Monat oder Jahr als Ausgabezeitraum wählen – unabhängig vom aktiven Filter in der Übersicht.</li>
      <li><span class="badge-new">NEU</span> <strong>PDF – Profil:</strong> Name, Adresse und Kennzeichen aus dem Profil erscheinen im PDF-Kopf.</li>
      <li><span class="badge-new">NEU</span> <strong>PDF – Zusammenfassung:</strong> Kompakte Übersichtstabelle mit Gesamtkilometern, Erstattungsbetrag und weiteren Kennzahlen am Ende des Dokuments.</li>
      <li><span class="badge-fix">FIX</span> <strong>PDF – Texte abgeschnitten:</strong> Spaltenbreiten wurden so angepasst, dass Adressen und Inhalte vollständig lesbar sind.</li>
      <li><span class="badge-fix">FIX</span> <strong>PDF – Spalten überlappend:</strong> Fahrt, €/km und Betrag haben sich mit dem Inhalt der Grund-Spalte überlagert – Abstände korrigiert.</li>
      <li><span class="badge-fix">FIX</span> <strong>PDF – Zeilenhöhe:</strong> Zeilen hatten eine fixe Höhe, sodass langer Text abgeschnitten wurde. Zeilenhöhe passt sich jetzt automatisch dem Inhalt an.</li>
      <li><span class="badge-fix">FIX</span> <strong>PDF – Grund-Spalte:</strong> Statt Fahrtgrund und Notiz wurde nur die Fahrtart (z. B. „GPS Fahrt") angezeigt. Inhalt zeigt jetzt korrekt Fahrtgrund und Notiz als Klartext.</li>
    </ul>
  </div>
</details>

<hr>

<!-- 1.17.37 -->
<details>
  <summary>
    <div class="summary-inner">
      <div class="version-title">
        Version 1.17.37
      </div>
      <div class="preview-text">Lokalisierung vervollständigt · Erscheinungsbild & Formulare</div>
    </div>
    <span class="build-info">17. September 2026 · Build 62</span>
    <span class="chevron">›</span>
  </summary>
  <div class="detail-content">
    <ul>
      <li><span class="badge-fix">FIX</span> <strong>Erscheinungsbild:</strong> System / Hell / Dunkel werden jetzt in der jeweiligen Systemsprache angezeigt.</li>
      <li><span class="badge-fix">FIX</span> <strong>Fahrzeugwäsche:</strong> Kategoriename, Navtitel und leere-Liste-Hinweise waren noch auf Deutsch.</li>
      <li><span class="badge-fix">FIX</span> <strong>Formulare:</strong> „Abbrechen", „Hinzufügen", „Speichern" und „Fertig" in KFZ-Kosten, Fahrzeugwäsche und private Ausgaben jetzt vollständig übersetzt.</li>
      <li><span class="badge-fix">FIX</span> <strong>Versionshinweise:</strong> Titel und Inhalt werden jetzt sprachabhängig angezeigt.</li>
    </ul>
  </div>
</details>

<hr>

<!-- 1.17.33 -->
<details>
  <summary>
    <div class="summary-inner">
      <div class="version-title">
        Version 1.17.33
      </div>
      <div class="preview-text">Vollständige Lokalisierung · Türkisch NEU</div>
    </div>
    <span class="build-info">17. September 2026 · Build 57</span>
    <span class="chevron">›</span>
  </summary>
  <div class="detail-content">
    <ul>
      <li><span class="badge-new">NEU</span> <strong>Türkisch:</strong> Die App ist jetzt vollständig auf Türkisch verfügbar.</li>
      <li><span class="badge-new">NEU</span> <strong>Vollständige Lokalisierung:</strong> Englisch, Polnisch und Tschechisch sind jetzt komplett übersetzt – Tab-Leiste, Navigation, Formulare und alle Ansichten.</li>
      <li><span class="badge-new">NEU</span> <strong>iOS-Systemsprache:</strong> Die App verwendet automatisch die eingestellte iPhone-Sprache. Änderung über Einstellungen → Allgemein → Sprache & Region.</li>
    </ul>
  </div>
</details>

<hr>

<!-- 1.17.32 -->
<details>
  <summary>
    <div class="summary-inner">
      <div class="version-title">
        Version 1.17.32
      </div>
      <div class="preview-text">iCloud-Sync · GPS-Spritdaten · Bugfixes</div>
    </div>
    <span class="build-info">16. September 2026 · Build 55</span>
    <span class="chevron">›</span>
  </summary>
  <div class="detail-content">
    <ul>
      <li><span class="badge-new">NEU</span> <strong>iCloud-Sync (Pro):</strong> Fahrten, Spesen, Übernachtungen und KFZ-Kosten werden automatisch zwischen iPhone, iPad und Mac synchronisiert – exklusiv für Pro-Nutzer.</li>
      <li><span class="badge-fix">FIX</span> <strong>GPS – Kraftstofftyp:</strong> Der in den Einstellungen hinterlegte Kraftstoff (z. B. Diesel oder Elektro) wird jetzt zuverlässig in jede GPS-Fahrt übernommen.</li>
      <li><span class="badge-fix">FIX</span> <strong>CarPlay – Spritdaten:</strong> Beim Beenden einer GPS-Fahrt über CarPlay werden Kraftstoffart, Preis und Verbrauch aus den Einstellungen korrekt gespeichert.</li>
      <li><span class="badge-fix">FIX</span> <strong>GPS – Pause:</strong> Das GPS-Sheet kann während einer Pause nicht mehr versehentlich weggewischt werden. Auch der Abbrechen-Button stoppt die Aufzeichnung jetzt korrekt.</li>
    </ul>
  </div>
</details>

<hr>

<!-- 1.17.29 -->
<details>
  <summary>
    <div class="summary-inner">
      <div class="version-title">
        Version 1.17.29
      </div>
      <div class="preview-text">Bugfix · CarPlay Pause/Weiter</div>
    </div>
    <span class="build-info">9. September 2026 · Build 53</span>
    <span class="chevron">›</span>
  </summary>
  <div class="detail-content">
    <ul>
      <li><span class="badge-fix">FIX</span> <strong>CarPlay – Pause/Weiter:</strong> Nach dem Pausieren einer GPS-Fahrt wird der Button in CarPlay jetzt korrekt auf „Weiter" umgeschaltet und die Aufzeichnung lässt sich wieder fortsetzen.</li>
    </ul>
  </div>
</details>

<hr>

<!-- 1.17.25 -->
<details>
  <summary>
    <div class="summary-inner">
      <div class="version-title">
        Version 1.17.25
      </div>
      <div class="preview-text">Freemium · GPS & Export & Backup als Pro-Feature</div>
    </div>
    <span class="build-info">1. September 2026 · Build 47</span>
    <span class="chevron">›</span>
  </summary>
  <div class="detail-content">
    <ul>
      <li><span class="badge-new">NEU</span> <strong>Freemium-Modell:</strong> Fahrtkosten ist jetzt kostenlos. GPS-Aufzeichnung, Export (PDF & CSV), Backup und CarPlay werden als einmalige Pro-Version (6,99 €) freigeschaltet.</li>
      <li><span class="badge-new">NEU</span> <strong>GPS-Ansicht überarbeitet:</strong> Größere Karte, Geschwindigkeit kompakt darüber – alles auf einen Blick, kein Scrollen nötig.</li>
    </ul>
  </div>
</details>

<hr>

<!-- 1.17.24 -->
<details>
  <summary>
    <div class="summary-inner">
      <div class="version-title">
        Version 1.17.24
      </div>
      <div class="preview-text">Frühstück im Hotel · GPS-Bugfixes · Neues Farbdesign</div>
    </div>
    <span class="build-info">31. August 2026 · Build 46</span>
    <span class="chevron">›</span>
  </summary>
  <div class="detail-content">
    <ul>
      <li><span class="badge-new">NEU</span> <strong>Frühstück im Hotel:</strong> Ist das Frühstück im Hotelpreis enthalten, reicht ein Haken – die App zieht 20 % der Verpflegungspauschale automatisch ab (§ 9 Abs. 4a EStG, gilt für in Deutschland angestellte Techniker).</li>
      <li><span class="badge-new">NEU</span> <strong>Frisches Farbdesign:</strong> Übernachtungen, Fahrten, Leasing und KFZ-Steuer erscheinen jetzt in einem klaren Blau.</li>
      <li><span class="badge-fix">FIX</span> <strong>GPS – Sekündliche Aktualisierung:</strong> CarPlay und iPhone aktualisierten sich nur alle 4–5 Sekunden statt sekündlich.</li>
      <li><span class="badge-fix">FIX</span> <strong>GPS – Kraftstoffdaten komplett:</strong> Nach Beenden einer GPS-Fahrt werden Kraftstofftyp, Preis und Verbrauch aus den Einstellungen vollständig übernommen.</li>
      <li><span class="badge-fix">FIX</span> <strong>GPS – Streckenanzeige:</strong> Unter 1 km wird die Strecke jetzt in 100-Meter-Schritten angezeigt (z. B. 300 m, 400 m).</li>
    </ul>
  </div>
</details>

<hr>

<!-- 1.17.23 -->
<details>
  <summary>
    <div class="summary-inner">
      <div class="version-title">
        Version 1.17.23
      </div>
      <div class="preview-text">CarPlay: Tempo zuerst, Pause-Button, Auto-Start · GPS-Meteranzeige</div>
    </div>
    <span class="build-info">11. August 2026 · Build 34</span>
    <span class="chevron">›</span>
  </summary>
  <div class="detail-content">
    <ul>
      <li><span class="badge-new">NEU</span> <strong>CarPlay – Tempo an erster Stelle:</strong> Die Geschwindigkeit steht jetzt ganz oben im CarPlay-Dashboard und aktualisiert sich sekündlich.</li>
      <li><span class="badge-new">NEU</span> <strong>CarPlay – Pause-Button:</strong> GPS-Fahrt direkt am Autodisplay pausieren und fortsetzen.</li>
      <li><span class="badge-new">NEU</span> <strong>CarPlay – Auto-Start:</strong> GPS-Aufzeichnung startet automatisch beim Verbinden mit CarPlay (Einstellungen → GPS / CarPlay).</li>
      <li><span class="badge-new">NEU</span> <strong>GPS – Große Geschwindigkeitsanzeige:</strong> Tempo wird während der Aufzeichnung prominent auf dem iPhone angezeigt.</li>
      <li><span class="badge-new">NEU</span> <strong>GPS – Meteranzeige:</strong> Strecken unter 1 km werden in Metern angezeigt, ab 1 km mit einer Nachkommastelle.</li>
      <li><span class="badge-fix">FIX</span> <strong>GPS – Kraftstofftyp:</strong> Eingestellter Kraftstofftyp wird nach GPS-Fahrt automatisch übernommen.</li>
    </ul>
  </div>
</details>

<hr>

<!-- 1.17.21 -->
<details>
  <summary>
    <div class="summary-inner">
      <div class="version-title">
        Version 1.17.21
      </div>
      <div class="preview-text">Monteurszulage Stundenregel · GPS-Geschwindigkeit · iOS 18 Fix</div>
    </div>
    <span class="build-info">August 2026 · Build 33</span>
    <span class="chevron">›</span>
  </summary>
  <div class="detail-content">
    <ul>
      <li><span class="badge-new">NEU</span> <strong>Monteurszulage – Stundenregel:</strong> Die Zulage richtet sich jetzt nach der tatsächlichen Einsatzdauer – unter 3 Stunden keine Zulage, 3–6 Stunden 50 % der Pauschale, ab 6 Stunden volle Zulage.</li>
      <li><span class="badge-new">NEU</span> <strong>GPS – Geschwindigkeitsanzeige:</strong> Aktuelle Geschwindigkeit wird während der Aufzeichnung auf dem iPhone angezeigt.</li>
      <li><span class="badge-fix">FIX</span> <strong>iOS 18 – Tab-Leiste:</strong> Karteninhalt schimmerte durch den Hintergrund der schwebenden Tab-Leiste.</li>
    </ul>
  </div>
</details>


<p class="meta" style="margin-top:24px;">Fahrtkosten · Thomas Wagner · info@wagner-fahrtkosten.de</p>

</body>
</html>
"""#

let versionHistoryHTML_en = #"""
<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1.0">
<style>
  body {
    font-family: -apple-system, BlinkMacSystemFont, "SF Pro Text", sans-serif;
    font-size: 15px; line-height: 1.55; margin: 0;
    padding: 16px 18px 40px; background: #f2f2f7; color: #1c1c1e;
  }
  html[data-scheme="dark"] body { background: #1c1c1e; color: #f2f2f7; }
  html[data-scheme="dark"] details { background: #2c2c2e; box-shadow: 0 1px 3px rgba(0,0,0,0.3); }
  html[data-scheme="dark"] details summary { background: #2c2c2e; }
  html[data-scheme="dark"] details summary:hover { background: #3a3a3c; }
  html[data-scheme="dark"] details[open] summary { background: #2c2c2e; border-bottom: 1px solid #3a3a3c; }
  html[data-scheme="dark"] .detail-content { color: #f2f2f7; }
  html[data-scheme="dark"] .version-title { color: #f2f2f7; }
  html[data-scheme="dark"] .preview-text { color: #ebebf599; }
  html[data-scheme="dark"] .build-info { color: #8e8e93; }
  html[data-scheme="dark"] .chevron { color: #8e8e93; }
  html[data-scheme="dark"] li { color: #f2f2f7; }
  html[data-scheme="dark"] li strong { color: #ffffff; }
  html[data-scheme="dark"] .badge-new    { background: #0d2e1a; color: #30d158; }
  html[data-scheme="dark"] .badge-fix    { background: #2a1a00; color: #ff9f0a; }
  html[data-scheme="dark"] .badge-change { background: #1a1a2e; color: #64acff; }
  html[data-scheme="dark"] .current-badge { background: #0d2e1a; color: #30d158; }
  html[data-scheme="dark"] .meta { color: #8e8e93; }
  html[data-scheme="dark"] hr { border-top-color: #3a3a3c; }
  h1 { font-size: 22px; font-weight: 700; margin-bottom: 4px; }
  .meta { font-size: 13px; color: #6e6e73; margin-bottom: 20px; }
  details {
    background: #ffffff; border-radius: 14px; margin-bottom: 12px;
    overflow: hidden; box-shadow: 0 1px 3px rgba(0,0,0,0.07);
  }
  details summary {
    list-style: none; cursor: pointer; padding: 14px 16px;
    display: flex; align-items: center; gap: 10px;
    user-select: none; background: #ffffff;
  }
  details summary::-webkit-details-marker { display: none; }
  details summary:hover { background: #f8f8f8; }
  details[open] summary { border-bottom: 1px solid #e5e5ea; }
  .summary-inner { flex: 1; display: flex; flex-direction: column; gap: 2px; min-width: 0; }
  .version-title { font-size: 15px; font-weight: 600; display: flex; align-items: center; gap: 8px; flex-wrap: wrap; }
  .preview-text { font-size: 12px; color: #6e6e73; white-space: nowrap; overflow: hidden; text-overflow: ellipsis; }
  .build-info { font-size: 12px; color: #8e8e93; white-space: nowrap; }
  .chevron { font-size: 12px; color: #8e8e93; transition: transform 0.2s; flex-shrink: 0; }
  details[open] .chevron { transform: rotate(90deg); }
  .detail-content { padding: 12px 16px 16px; }
  ul { margin: 0; padding-left: 18px; }
  li { margin-bottom: 7px; }
  .badge-new, .badge-fix, .badge-change, .current-badge {
    display: inline-block; border-radius: 5px; padding: 1px 7px;
    font-size: 11px; font-weight: 700; vertical-align: middle;
    margin-right: 2px; white-space: nowrap;
  }
  .badge-new    { background: #e6f7ec; color: #1a7a3c; }
  .badge-fix    { background: #fff3e0; color: #c0620a; }
  .badge-change { background: #e8f0ff; color: #2251cc; }
  .current-badge { background: #e6f7ec; color: #1a7a3c; font-size: 11px; }
</style>
</head>
<body>

<h1>Release Notes</h1>
<p class="meta">Fahrtkosten · Thomas Wagner</p>

<!-- 1.17.39 – current -->
<details open>
  <summary>
    <div class="summary-inner">
      <div class="version-title">
        Version 1.17.39
        <span class="current-badge">● Current</span>
      </div>
      <div class="preview-text">PDF export redesigned · Profile · Day/Month/Year selection</div>
    </div>
    <span class="build-info">October 1, 2026 · Build 65</span>
    <span class="chevron">›</span>
  </summary>
  <div class="detail-content">
    <ul>
      <li><span class="badge-new">NEW</span> <strong>PDF Export – new layout:</strong> 7 columns (Date, From, To, Purpose, Trip, €/km, Amount) with full address text and dynamic row height.</li>
      <li><span class="badge-new">NEW</span> <strong>PDF Export – period type:</strong> The export dialog now lets you choose Day, Month or Year as the output period – independent of the active filter in the overview.</li>
      <li><span class="badge-new">NEW</span> <strong>PDF – Profile:</strong> Name, address and licence plate from your profile appear in the PDF header.</li>
      <li><span class="badge-new">NEW</span> <strong>PDF – Summary:</strong> Compact overview table with total kilometres, reimbursement amount and further key figures at the end of the document.</li>
      <li><span class="badge-fix">FIX</span> <strong>PDF – text clipped:</strong> Column widths adjusted so that addresses and content are fully readable.</li>
      <li><span class="badge-fix">FIX</span> <strong>PDF – overlapping columns:</strong> Trip, €/km and Amount were overlapping the Purpose column content – spacing corrected.</li>
      <li><span class="badge-fix">FIX</span> <strong>PDF – row height:</strong> Rows had a fixed height causing long text to be cut off. Row height now adjusts automatically to the content.</li>
      <li><span class="badge-fix">FIX</span> <strong>PDF – Purpose column:</strong> Instead of the trip reason and notes, only the trip type (e.g. "GPS Trip") was shown. Content now correctly displays trip reason and notes as plain text.</li>
    </ul>
  </div>
</details>

<hr>

<!-- 1.17.37 -->
<details>
  <summary>
    <div class="summary-inner">
      <div class="version-title">
        Version 1.17.37
      </div>
      <div class="preview-text">Localization completed · Appearance &amp; forms</div>
    </div>
    <span class="build-info">September 17, 2026 · Build 62</span>
    <span class="chevron">›</span>
  </summary>
  <div class="detail-content">
    <ul>
      <li><span class="badge-fix">FIX</span> <strong>Appearance:</strong> System / Light / Dark labels now shown in the device language.</li>
      <li><span class="badge-fix">FIX</span> <strong>Car Wash:</strong> Category name, navigation title and empty-state hints were still in German.</li>
      <li><span class="badge-fix">FIX</span> <strong>Forms:</strong> "Cancel", "Add", "Save" and "Done" in Vehicle Costs, Car Wash and Private Expenses are now fully translated.</li>
      <li><span class="badge-fix">FIX</span> <strong>Release Notes:</strong> Title and content now shown in the device language.</li>
    </ul>
  </div>
</details>

<hr>

<!-- 1.17.33 -->
<details>
  <summary>
    <div class="summary-inner">
      <div class="version-title">
        Version 1.17.33
      </div>
      <div class="preview-text">Full localization · Turkish NEW</div>
    </div>
    <span class="build-info">September 17, 2026 · Build 57</span>
    <span class="chevron">›</span>
  </summary>
  <div class="detail-content">
    <ul>
      <li><span class="badge-new">NEW</span> <strong>Turkish:</strong> The app is now fully available in Turkish.</li>
      <li><span class="badge-new">NEW</span> <strong>Full localization:</strong> English, Polish and Czech are now completely translated – tab bar, navigation, forms and all views.</li>
      <li><span class="badge-new">NEW</span> <strong>iOS system language:</strong> The app automatically uses the iPhone's language. Change via Settings → General → Language &amp; Region.</li>
    </ul>
  </div>
</details>

<hr>

<!-- 1.17.32 -->
<details>
  <summary>
    <div class="summary-inner">
      <div class="version-title">
        Version 1.17.32
      </div>
      <div class="preview-text">iCloud Sync · GPS fuel data · Bug fixes</div>
    </div>
    <span class="build-info">September 16, 2026 · Build 55</span>
    <span class="chevron">›</span>
  </summary>
  <div class="detail-content">
    <ul>
      <li><span class="badge-new">NEW</span> <strong>iCloud Sync (Pro):</strong> Trips, expenses, overnight stays and vehicle costs are automatically synced between iPhone, iPad and Mac – exclusively for Pro users.</li>
      <li><span class="badge-fix">FIX</span> <strong>GPS – Fuel type:</strong> The fuel type configured in Settings (e.g. Diesel or Electric) is now reliably applied to every GPS trip.</li>
      <li><span class="badge-fix">FIX</span> <strong>CarPlay – Fuel data:</strong> When ending a GPS trip via CarPlay, fuel type, price and consumption from Settings are now saved correctly.</li>
      <li><span class="badge-fix">FIX</span> <strong>GPS – Pause:</strong> The GPS sheet can no longer be accidentally dismissed during a pause. The Cancel button now also stops recording correctly.</li>
    </ul>
  </div>
</details>

<hr>

<!-- 1.17.29 -->
<details>
  <summary>
    <div class="summary-inner">
      <div class="version-title">
        Version 1.17.29
      </div>
      <div class="preview-text">Bug fix · CarPlay Pause/Resume</div>
    </div>
    <span class="build-info">September 9, 2026 · Build 53</span>
    <span class="chevron">›</span>
  </summary>
  <div class="detail-content">
    <ul>
      <li><span class="badge-fix">FIX</span> <strong>CarPlay – Pause/Resume:</strong> After pausing a GPS trip the button in CarPlay now correctly switches to "Resume" and recording can be continued.</li>
    </ul>
  </div>
</details>

<hr>

<!-- 1.17.25 -->
<details>
  <summary>
    <div class="summary-inner">
      <div class="version-title">
        Version 1.17.25
      </div>
      <div class="preview-text">Freemium · GPS &amp; Export &amp; Backup as Pro features</div>
    </div>
    <span class="build-info">September 1, 2026 · Build 47</span>
    <span class="chevron">›</span>
  </summary>
  <div class="detail-content">
    <ul>
      <li><span class="badge-new">NEW</span> <strong>Freemium model:</strong> Fahrtkosten is now free. GPS recording, export (PDF &amp; CSV), backup and CarPlay are unlocked as a one-time Pro upgrade (€6.99).</li>
      <li><span class="badge-new">NEW</span> <strong>Redesigned GPS view:</strong> Larger map, speed displayed compactly above – everything at a glance, no scrolling needed.</li>
    </ul>
  </div>
</details>

<hr>

<!-- 1.17.24 -->
<details>
  <summary>
    <div class="summary-inner">
      <div class="version-title">
        Version 1.17.24
      </div>
      <div class="preview-text">Hotel breakfast · GPS fixes · New color design</div>
    </div>
    <span class="build-info">August 31, 2026 · Build 46</span>
    <span class="chevron">›</span>
  </summary>
  <div class="detail-content">
    <ul>
      <li><span class="badge-new">NEW</span> <strong>Hotel breakfast:</strong> If breakfast is included in the hotel price, one tap is enough – the app automatically deducts 20 % of the meal allowance (§ 9 para. 4a EStG, applies to technicians employed in Germany).</li>
      <li><span class="badge-new">NEW</span> <strong>Fresh color design:</strong> Overnight stays, trips, leasing and vehicle tax now appear in a clear blue.</li>
      <li><span class="badge-fix">FIX</span> <strong>GPS – Per-second update:</strong> CarPlay and iPhone were only updating every 4–5 seconds instead of every second.</li>
      <li><span class="badge-fix">FIX</span> <strong>GPS – Complete fuel data:</strong> After ending a GPS trip, fuel type, price and consumption from Settings are now fully applied.</li>
      <li><span class="badge-fix">FIX</span> <strong>GPS – Distance display:</strong> Below 1 km, distance is now shown in 100-meter steps (e.g. 300 m, 400 m).</li>
    </ul>
  </div>
</details>

<hr>

<!-- 1.17.23 -->
<details>
  <summary>
    <div class="summary-inner">
      <div class="version-title">
        Version 1.17.23
      </div>
      <div class="preview-text">CarPlay: speed first, pause button, auto-start · GPS meter display</div>
    </div>
    <span class="build-info">August 11, 2026 · Build 34</span>
    <span class="chevron">›</span>
  </summary>
  <div class="detail-content">
    <ul>
      <li><span class="badge-new">NEW</span> <strong>CarPlay – Speed first:</strong> Speed is now shown as the primary value during a GPS trip.</li>
      <li><span class="badge-new">NEW</span> <strong>CarPlay – Pause button:</strong> GPS recording can be paused and resumed directly from CarPlay.</li>
      <li><span class="badge-new">NEW</span> <strong>CarPlay – Auto-start:</strong> GPS recording starts automatically when CarPlay is connected (optional, configurable in Settings).</li>
      <li><span class="badge-new">NEW</span> <strong>GPS – Meter display:</strong> Distances under 1 km are now shown in meters.</li>
    </ul>
  </div>
</details>

<hr>

<!-- 1.17.21 -->
<details>
  <summary>
    <div class="summary-inner">
      <div class="version-title">
        Version 1.17.21
      </div>
      <div class="preview-text">Mechanic allowance hour rule · GPS speed · iOS 18 fix</div>
    </div>
    <span class="build-info">August 2026 · Build 33</span>
    <span class="chevron">›</span>
  </summary>
  <div class="detail-content">
    <ul>
      <li><span class="badge-new">NEW</span> <strong>Mechanic allowance – Hour rule:</strong> The allowance now depends on actual deployment duration – under 3 hours no allowance, 3–6 hours 50 % of the flat rate, 6 hours and above full allowance.</li>
      <li><span class="badge-new">NEW</span> <strong>GPS – Speed display:</strong> Current speed is shown on iPhone during recording.</li>
      <li><span class="badge-fix">FIX</span> <strong>iOS 18 – Tab bar:</strong> Map content was showing through the background of the floating tab bar.</li>
    </ul>
  </div>
</details>

<p class="meta" style="margin-top:24px;">Fahrtkosten · Thomas Wagner · info@wagner-fahrtkosten.de</p>

</body>
</html>
"""#

// MARK: - Bedienungshilfen HTML
let bedienungshilfenHTML = #"""
<!DOCTYPE html>
<html lang="de">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1.0">
<style>
  *, *::before, *::after { box-sizing: border-box; margin: 0; padding: 0; }
  body {
    font-family: -apple-system, BlinkMacSystemFont, "Segoe UI", Helvetica, Arial, sans-serif;
    background: #f5f5f7; color: #1d1d1f; line-height: 1.6; font-size: 16px;
  }
  .container { max-width: 820px; margin: 0 auto; padding: 24px 18px 60px; }
  .intro-card {
    background: linear-gradient(135deg, #4a7fa5 0%, #3d6e8f 100%);
    border-radius: 16px; padding: 22px 24px; margin-bottom: 16px;
    color: white; box-shadow: 0 4px 20px rgba(74,127,165,0.3);
  }
  .intro-card h2 { font-size: 1.1rem; font-weight: 700; margin-bottom: 6px; }
  .intro-card p { color: rgba(255,255,255,0.85); font-size: 0.9rem; margin: 0; }
  .section {
    background: #fff; border-radius: 16px; padding: 22px 18px;
    margin-bottom: 14px; box-shadow: 0 2px 10px rgba(0,0,0,0.07);
  }
  .section-header {
    display: flex; align-items: center; gap: 12px;
    margin-bottom: 16px; padding-bottom: 14px; border-bottom: 1px solid #f0f0f0;
  }
  .section-icon {
    background: #ddeaf4; color: #4a7fa5; width: 34px; height: 34px;
    border-radius: 10px; display: flex; align-items: center;
    justify-content: center; font-size: 1rem; flex-shrink: 0;
  }
  .section-header h2 { font-size: 1.1rem; font-weight: 700; }
  p { margin: 8px 0; color: #3a3a3c; font-size: 0.93rem; }
  p:first-child { margin-top: 0; }
  strong { color: #1d1d1f; }
  a { color: #4a7fa5; text-decoration: none; }
  .tip {
    background: #edf4f9; border-left: 3px solid #4a7fa5;
    border-radius: 0 10px 10px 0; padding: 11px 14px; margin: 12px 0;
    font-size: 0.88rem; color: #1d3557;
  }
  .tip strong { color: #4a7fa5; }
  .note {
    background: #f5f5f7; border-radius: 10px; padding: 12px 14px;
    margin: 12px 0; font-size: 0.88rem; color: #3a3a3c; border: 1px solid #e5e5e7;
  }
  .note-label {
    font-weight: 700; font-size: 0.7rem; letter-spacing: 0.07em;
    text-transform: uppercase; color: #6e6e73; margin-bottom: 4px;
  }
  .subsection { margin-top: 20px; }
  .subsection h3 { font-size: 0.9rem; font-weight: 600; color: #1d1d1f; margin-bottom: 8px; }
  .feature-list { list-style: none; display: flex; flex-direction: column; gap: 9px; margin-top: 8px; }
  .feature-list li { display: flex; align-items: flex-start; gap: 10px; font-size: 0.9rem; color: #3a3a3c; }
  .feature-list li .check { color: #4a7fa5; font-size: 0.95rem; flex-shrink: 0; margin-top: 1px; }
  .steps { display: flex; flex-direction: column; gap: 8px; margin-top: 8px; }
  .step {
    display: flex; align-items: flex-start; gap: 12px;
    background: #f9f9fb; border-radius: 10px; padding: 10px 14px;
  }
  .step-num {
    background: #4a7fa5; color: white; width: 22px; height: 22px; border-radius: 50%;
    display: flex; align-items: center; justify-content: center;
    font-size: 0.72rem; font-weight: 700; flex-shrink: 0; margin-top: 1px;
  }
  .step-text { font-size: 0.88rem; color: #3a3a3c; line-height: 1.5; }
  .step-text strong { color: #1d1d1f; }
  .badge-row { display: flex; flex-wrap: wrap; gap: 7px; margin-top: 12px; }
  .badge {
    background: #edf4f9; color: #1d3557; border-radius: 20px;
    padding: 4px 12px; font-size: 0.8rem; font-weight: 500; border: 1px solid #c8dcea;
  }
  .footer-meta {
    text-align: center; color: #6e6e73; font-size: 0.82rem;
    margin-top: 24px; padding-bottom: 16px; line-height: 1.8;
  }
</style>
</head>
<body>
<div class="container">

  <div class="intro-card">
    <h2>Fahrtkosten ist für alle zugänglich</h2>
    <p>Die App unterstützt die Bedienungshilfen von iOS vollständig –
    damit jeder Nutzer die App sicher und bequem verwenden kann,
    unabhängig von körperlichen Einschränkungen oder persönlichen Vorlieben.</p>
  </div>

  <!-- VoiceOver -->
  <div class="section">
    <div class="section-header">
      <div class="section-icon">🔊</div>
      <h2>VoiceOver</h2>
    </div>
    <p>Fahrtkosten unterstützt <strong>VoiceOver</strong> vollständig –
    Apples eingebauten Screenreader für blinde und sehbehinderte Nutzer.</p>
    <ul class="feature-list" style="margin-top:12px;">
      <li><span class="check">✓</span> Alle Schaltflächen und Symbole haben aussagekräftige Beschriftungen</li>
      <li><span class="check">✓</span> Datenkacheln werden vollständig vorgelesen</li>
      <li><span class="check">✓</span> Listeneinträge enthalten Datum, Strecke, Kilometer und Erstattungsbetrag</li>
      <li><span class="check">✓</span> Der aktive Fahrt-Banner nennt Ziel und vergangene Fahrzeit</li>
      <li><span class="check">✓</span> Filter und Tabs zeigen den ausgewählten Zustand an</li>
      <li><span class="check">✓</span> Dekorative Grafiken sind für Screenreader ausgeblendet</li>
    </ul>
    <div class="subsection">
      <h3>VoiceOver aktivieren</h3>
      <div class="steps">
        <div class="step"><div class="step-num">1</div><div class="step-text"><strong>Einstellungen</strong> öffnen</div></div>
        <div class="step"><div class="step-num">2</div><div class="step-text"><strong>Bedienungshilfen</strong> antippen</div></div>
        <div class="step"><div class="step-num">3</div><div class="step-text"><strong>VoiceOver</strong> antippen und einschalten</div></div>
      </div>
    </div>
    <div class="tip" style="margin-top:14px;">
      <strong>Tipp:</strong> VoiceOver lässt sich auch per dreifachem Drücken der Seitentaste
      ein- und ausschalten – sobald es unter <em>Einstellungen → Bedienungshilfen → Kurzbefehl</em>
      eingerichtet wurde.
    </div>
  </div>

  <!-- Reduzierte Bewegung -->
  <div class="section">
    <div class="section-header">
      <div class="section-icon">✋</div>
      <h2>Reduzierte Bewegung</h2>
    </div>
    <p>Alle Animationen der App respektieren die iOS-Einstellung
    <strong>„Bewegung reduzieren"</strong>. Wer auf Bewegungseffekte sensibel reagiert,
    kann sie vollständig deaktivieren.</p>
    <div class="steps" style="margin-top:12px;">
      <div class="step"><div class="step-num">1</div><div class="step-text"><strong>Einstellungen</strong> öffnen</div></div>
      <div class="step"><div class="step-num">2</div><div class="step-text"><strong>Bedienungshilfen → Bewegung</strong> antippen</div></div>
      <div class="step"><div class="step-num">3</div><div class="step-text"><strong>Bewegung reduzieren</strong> einschalten</div></div>
    </div>
  </div>

  <!-- Dynamic Type -->
  <div class="section">
    <div class="section-header">
      <div class="section-icon">🔤</div>
      <h2>Dynamic Type – Schriftgröße</h2>
    </div>
    <p>Fahrtkosten passt sich automatisch der Schriftgröße an,
    die du in den iOS-Einstellungen festgelegt hast – von sehr klein bis extra-groß.</p>
    <div class="steps" style="margin-top:12px;">
      <div class="step"><div class="step-num">1</div><div class="step-text"><strong>Einstellungen</strong> öffnen</div></div>
      <div class="step"><div class="step-num">2</div><div class="step-text"><strong>Bedienungshilfen → Anzeige &amp; Textgröße</strong> antippen</div></div>
      <div class="step"><div class="step-num">3</div><div class="step-text"><strong>Größerer Text</strong> aktivieren und Schieberegler anpassen</div></div>
    </div>
  </div>

  <!-- Weitere Bedienungshilfen -->
  <div class="section">
    <div class="section-header">
      <div class="section-icon">⚙️</div>
      <h2>Weitere unterstützte Bedienungshilfen</h2>
    </div>
    <div class="subsection">
      <h3>Kontrast &amp; Darstellung</h3>
      <ul class="feature-list">
        <li><span class="check">✓</span> <strong>Erhöhter Kontrast:</strong> Die App respektiert die iOS-Einstellung für mehr Kontrast</li>
        <li><span class="check">✓</span> <strong>Dunkler Modus:</strong> Vollständige Unterstützung von Light Mode und Dark Mode</li>
        <li><span class="check">✓</span> <strong>Transparenz reduzieren:</strong> Hintergründe werden bei Bedarf weniger transparent dargestellt</li>
      </ul>
    </div>
    <div class="subsection">
      <h3>Bedienung</h3>
      <ul class="feature-list">
        <li><span class="check">✓</span> <strong>Sprachsteuerung:</strong> Alle Elemente sind korrekt benannt und per Voice Control bedienbar</li>
        <li><span class="check">✓</span> <strong>Wischgesten:</strong> Alle Listeneinträge unterstützen Wischgesten zum Bearbeiten und Löschen</li>
        <li><span class="check">✓</span> <strong>Kontextmenü:</strong> Langes Drücken öffnet ein Kontextmenü mit allen Aktionen</li>
      </ul>
    </div>
    <div class="subsection">
      <h3>Apple Watch</h3>
      <ul class="feature-list">
        <li><span class="check">✓</span> Die Watch-App unterstützt die Schriftgröße aus den Watch-Einstellungen</li>
        <li><span class="check">✓</span> Haptisches Feedback beim Starten und Stoppen einer Fahrt</li>
      </ul>
    </div>
    <div class="badge-row">
      <span class="badge">VoiceOver</span>
      <span class="badge">Dynamic Type</span>
      <span class="badge">Dark Mode</span>
      <span class="badge">Erhöhter Kontrast</span>
      <span class="badge">Reduzierte Bewegung</span>
      <span class="badge">Sprachsteuerung</span>
      <span class="badge">Haptik (Watch)</span>
    </div>
  </div>

  <!-- Feedback -->
  <div class="section">
    <div class="section-header">
      <div class="section-icon">💬</div>
      <h2>Feedback &amp; Verbesserungen</h2>
    </div>
    <p>Wenn eine Funktion mit VoiceOver oder einer anderen Bedienungshilfe
    nicht korrekt funktioniert, freue ich mich über dein Feedback.</p>
    <div class="tip" style="margin-top:12px;">
      <strong>Kontakt:</strong> <a href="mailto:info@wagner-fahrtkosten.de">info@wagner-fahrtkosten.de</a> –
      Rückmeldungen zu Bedienungshilfen werden bevorzugt bearbeitet.
    </div>
    <div class="note" style="margin-top:8px;">
      <div class="note-label">Feedback direkt in der App</div>
      Unter <strong>Einstellungen → Feedback &amp; Support</strong> kannst du
      ein Protokoll der App-Aktivität mitschicken – das hilft bei der schnellen Fehlersuche.
    </div>
  </div>

  <div class="footer-meta">
    Fahrtkosten App &nbsp;·&nbsp; Version 1.16.11 &nbsp;·&nbsp; Thomas Wagner<br>
    <a href="mailto:info@wagner-fahrtkosten.de">info@wagner-fahrtkosten.de</a>
  </div>

</div>
</body>
</html>
"""#
