# Ergänzung für die Homepage-Hilfe: Automatische Pause entfernt

Zum Einfügen in Hilfe_vX.md im Abschnitt „GPS-Aufzeichnung" (ersetzt die bisherige Formulierung
zur automatischen Pause/Stopp-Automatik), sowie als Ergänzung der FAQ. Stand: 2026-12-05.

---

## GPS-Aufzeichnung: Pause ist jetzt manuell

Die GPS-Aufzeichnung pausierte bisher automatisch nach 5 Minuten Stillstand und stoppte nach
einer Weile von selbst. Das hat sich geändert:

- **Pause ist jetzt ausschließlich eine manuelle Aktion.** Tippe während der Aufzeichnung auf
  **Pause**, um sie anzuhalten – z. B. für einen privaten Zwischenstopp –, und auf
  **Fortsetzen**, um weiterzufahren. Das funktioniert sowohl in der App als auch über CarPlay.
- **Kilometer zählen nur noch bei echter Bewegung.** Dadurch verfälscht GPS-Rauschen im Stand
  (an der Ampel, beim Tanken) die Strecke nicht mehr – unabhängig davon, wie kurz oder lang
  der Stopp ist.
- **Beendet wird die Fahrt automatisch beim Trennen** – von CarPlay oder, ohne CarPlay, über
  die Kurzbefehle-Automation beim Trennen der Bluetooth-Verbindung zum Auto. Eine vergessene
  manuelle Pause wird nach 15 Minuten automatisch als beendet gespeichert.

<div class="note">Hintergrund: Die automatische Pause-/Fortsetzen-Erkennung funktionierte
zuverlässig nur, solange die App sichtbar lief (z. B. über CarPlay). Ohne CarPlay-Bildschirm
konnte eine automatisch pausierte Fahrt dauerhaft hängen bleiben oder nie richtig enden.
Deshalb ist Pause jetzt eine bewusste, manuelle Aktion.</div>

---

## Ergänzung für die FAQ

### Warum pausiert die GPS-Aufzeichnung nicht mehr automatisch, wenn ich stehe?

**Antwort:** Das war früher so (nach 5 Minuten Stillstand), ist aber entfernt worden, weil es
ohne CarPlay-Bildschirm zu Problemen führen konnte (die Aufzeichnung blieb manchmal hängen).
Pause ist jetzt eine manuelle Aktion über die Pause-Taste in App oder CarPlay. Kilometer
zählen trotzdem nur bei echter Bewegung – ein kurzer Stopp an der Ampel verfälscht die Strecke
also weiterhin nicht.
