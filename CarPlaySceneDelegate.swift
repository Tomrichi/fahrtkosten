import CarPlay
import UIKit

// MARK: - CarPlay Scene Delegate
// Zeigt: Monatssumme, aktive Siri-Fahrt, GPS-Status, Start/Stop-Buttons
final class CarPlaySceneDelegate: UIResponder, CPTemplateApplicationSceneDelegate {

    var interfaceController: CPInterfaceController?

    private var refreshTimer: Timer?
    /// Bestehendes Template wird bei jedem Refresh nur noch aktualisiert (title/sections/buttons),
    /// statt per setRootTemplate komplett ersetzt zu werden – sonst zappelt/blinkt der Bildschirm
    /// alle 5 Sekunden sichtbar, weil CarPlay das komplette Template neu einblendet.
    private var currentTemplate: CPListTemplate?
    private static let appGroup = "group.de.tommwagner.fahrtkosten"

    /// Echte SF-Symbol-Icons statt Emoji-Text für die Listenzeilen (immer getemplated,
    /// damit CarPlay sie in der jeweils passenden Vordergrundfarbe einfärbt).
    private func symbol(_ name: String) -> UIImage? {
        UIImage(systemName: name)?.withRenderingMode(.alwaysTemplate)
    }

    /// Farbige Icons für die Action-Zeilen (Start/Pause/Stop) – bewusst NICHT getemplated,
    /// damit CarPlay die hier gesetzte Farbe (grün/orange/rot) beibehält statt sie auf die
    /// einheitliche Vordergrundfarbe der Liste umzufärben.
    private func coloredSymbol(_ name: String, _ color: UIColor) -> UIImage? {
        UIImage(systemName: name)?.withTintColor(color, renderingMode: .alwaysOriginal)
    }

    // MARK: - Connect / Disconnect
    func templateApplicationScene(_ scene: CPTemplateApplicationScene,
                                  didConnect interfaceController: CPInterfaceController) {
        self.interfaceController = interfaceController

        // Reconnect innerhalb der Gnadenfrist (siehe didDisconnect) → geplanten Auto-Stopp verwerfen,
        // die Fahrt läuft einfach weiter.
        LocationTracker.shared.cancelPendingCarPlayAutoStop()

        // Alle 5 Sekunden Dashboard aktualisieren (GPS-Status + Siri-Fahrt + Monatsdaten)
        refreshTimer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { [weak self] _ in
            self?.renderDashboard()
        }
        RunLoop.main.add(refreshTimer!, forMode: .common)

        renderDashboard()

        // GPS automatisch starten wenn Einstellung aktiv und noch keine Aufzeichnung läuft
        let autoStart = UserDefaults.standard.bool(forKey: "carPlayAutoStartGPS")
        let gps = readGPSState()
        var isRecording = gps.recording
        // Veraltete "läuft"-Markierung (z. B. von einem abgebrochenen Kurzbefehl-Stopp in
        // einem anderen/toten Prozess) würde den Auto-Start sonst dauerhaft blockieren, obwohl
        // in diesem Prozess gar keine Aufzeichnung existiert.
        if isRecording && LocationTracker.shared.tripStartDate == nil {
            if let ud = UserDefaults(suiteName: Self.appGroup) {
                // Innerhalb der Sperre erneut bestätigen, statt dem äußeren, ungesperrten
                // Schnappschuss blind zu vertrauen – sonst könnte ein paralleler Prozess
                // zwischen dem Lesen oben und dem Zurücksetzen hier einen gerade erst
                // gültig gestarteten Stand überschreiben (Analyse 2026-12-26).
                AppGroupGPSStateLock.withLock {
                    if ud.bool(forKey: "gpsIsRecording") { ud.set(false, forKey: "gpsIsRecording") }
                }
            }
            isRecording = false
        }
        if autoStart && !isRecording && !LocationTracker.shared.isLightSessionActive {
            // Automatischer GPS-Start per CarPlay ist Teil von Pro, wie der manuelle Start über
            // die Fahrten-Liste. Lauscht asynchron, weil didConnect selbst nicht async ist.
            Task {
                guard await ProManager.proAccessGrantedStandalone() else {
                    AppLogger.shared.log("CarPlay: automatischer GPS-Start übersprungen, kein Pro", level: .gps)
                    return
                }
                if UserDefaults.standard.bool(forKey: "gpsLightModeEnabled") {
                    startLightGPSFromCarPlay()
                } else {
                    startGPSFromCarPlay()
                }
            }
        }
    }

    func templateApplicationScene(_ scene: CPTemplateApplicationScene,
                                  didDisconnectInterfaceController ic: CPInterfaceController) {
        interfaceController = nil
        currentTemplate = nil
        refreshTimer?.invalidate()
        refreshTimer = nil

        // GPS-light-Session aktiv → nach derselben Gnadenfrist wie unten den Zielfix nehmen
        // und die Fahrt mit Luftlinien-Kilometern speichern, statt weiter auf Standort-Updates
        // zu warten, die es in diesem Modus gar nicht gibt.
        if LocationTracker.shared.isLightSessionActive {
            LocationTracker.shared.scheduleCarPlayAutoStop(after: 15) {
                Task { await LocationTracker.stopLightSessionAndSave(note: "GPS-Fahrt (automatisch, GPS-light)") }
            }
            return
        }

        // GPS läuft aktiv → nach kurzer Gnadenfrist automatisch stoppen, geocodieren und als
        // Fahrt speichern – unabhängig davon, ob das Telefon-Display je geöffnet wird.
        // Auch wenn gerade pausiert: Verbindet sich CarPlay innerhalb der Gnadenfrist nicht
        // wieder (didConnect bricht den Auto-Stopp dann ab), war die Fahrt offenbar wirklich
        // zu Ende – sonst bliebe eine beim Trennen pausierte Fahrt für immer unbeendet, da es
        // ohne CarPlay-Bildschirm keine "Weiter"-Taste mehr gibt, um sie fortzusetzen.
        let gps = readGPSState()
        guard gps.recording else {
            AppLogger.shared.log("CarPlay: Verbindung getrennt, keine aktive GPS-Aufzeichnung", level: .gps)
            return
        }

        LocationTracker.shared.scheduleCarPlayAutoStop(after: 15) {
            // Erneut prüfen: falls der Nutzer zwischenzeitlich manuell über CarPlay gestoppt
            // hat (z. B. kurz vor dem endgültigen Trennen), hier nichts tun.
            guard let ud = UserDefaults(suiteName: Self.appGroup) else { return }
            let stillRecording = ud.bool(forKey: "gpsIsRecording")
            guard stillRecording else {
                AppLogger.shared.log("CarPlay: automatischer Stopp übersprungen (zwischenzeitlich bereits anderweitig gestoppt)", level: .gps)
                return
            }

            // Kein tripStartDate in diesem Prozess → wurde zwischen Verbinden und Trennen von
            // iOS neu gestartet (z. B. bei einer sehr langen Fahrt). Aus den laufend für
            // CarPlay mitgeschriebenen gpsKm/gpsStartedAt-Werten lässt sich die Fahrt trotzdem
            // retten, statt sie als leere 0-km-Fahrt zu speichern oder ganz zu verwerfen.
            if LocationTracker.shared.tripStartDate == nil {
                // Lesen, Fahrt retten und Flag zurücksetzen als ein Vorgang unter Sperre – sonst
                // könnte ein paralleler Prozess (z. B. ein gerade erst neu gestarteter
                // Kurzbefehl) dazwischen einen neuen, gültigen Stand schreiben, der hier sofort
                // wieder überschrieben würde (Analyse 2026-12-26).
                let savedTripID: String? = AppGroupGPSStateLock.withLock {
                    let recoveredKm = ud.double(forKey: "gpsKm")
                    guard let startedAt = ud.object(forKey: "gpsStartedAt") as? Double, recoveredKm > 0 else { return nil }
                    var trip = Trip(
                        from: "Startort", to: "Zielort",
                        date: Date(timeIntervalSince1970: startedAt), km: recoveredKm,
                        note: "GPS via CarPlay (nach Prozess-Neustart wiederhergestellt)",
                        startTime: Date(timeIntervalSince1970: startedAt), endTime: Date()
                    )
                    applyDefaultFuelData(to: &trip)
                    CarPlayDataAccess.saveTrip(trip)
                    ud.set(false, forKey: "gpsIsRecording")
                    ud.removeObject(forKey: "gpsStartedAt")
                    ud.set(trip.id.uuidString, forKey: "gpsReviewTripID")
                    ud.synchronize()
                    return trip.id.uuidString
                }
                if savedTripID != nil {
                    AppLogger.shared.log("CarPlay: automatischer Stopp nach Prozess-Neustart, Fahrt aus App-Group-Status wiederhergestellt", level: .gps)
                    NotificationCenter.default.post(name: NSNotification.Name("carPlayStopGPS"), object: nil)
                } else {
                    AppLogger.shared.log("CarPlay: automatischer Stopp nach Prozess-Neustart übersprungen, keine verwertbaren GPS-Daten", level: .gps)
                }
                return
            }

            let startDate = LocationTracker.shared.tripStartDate
            let endDate = LocationTracker.shared.arrivalDate
            LocationTracker.shared.stopAndGeocode { from, to, km in
                let start = startDate ?? Date()
                var trip = Trip(
                    from: from.isEmpty ? "Startort" : from,
                    to:   to.isEmpty   ? "Zielort"  : to,
                    date: start, km: km,
                    note: "GPS via CarPlay (automatisch gestoppt)",
                    startTime: start, endTime: endDate
                )
                applyDefaultFuelData(to: &trip)
                trip.routeCoordinatesEncoded = encodeRoute(LocationTracker.shared.routeCoordinates)
                CarPlayDataAccess.saveTrip(trip)

                // Marker erst setzen, wenn die Fahrt wirklich gespeichert ist – damit die
                // App sie beim nächsten Öffnen zur Kontrolle im Bearbeiten-Sheet anzeigen kann.
                ud.set(trip.id.uuidString, forKey: "gpsReviewTripID")
                ud.synchronize()
                AppLogger.shared.log("CarPlay: automatischer Stopp ausgeführt, Fahrt gespeichert, \(String(format: "%.2f", km)) km", level: .gps)
                NotificationCenter.default.post(
                    name: NSNotification.Name("carPlayStopGPS"), object: nil
                )
            }
        }
    }

    // GPS-Status direkt aus App Group UserDefaults lesen (prozessübergreifend zuverlässig)
    private func readGPSState() -> (recording: Bool, paused: Bool, km: Double, elapsed: Int, speedKmh: Double) {
        guard let ud = UserDefaults(suiteName: Self.appGroup) else {
            return (false, false, 0, 0, 0)
        }
        return (
            ud.bool(forKey: "gpsIsRecording"),
            ud.bool(forKey: "gpsIsPaused"),
            ud.double(forKey: "gpsKm"),
            ud.integer(forKey: "gpsElapsed"),
            ud.double(forKey: "gpsSpeedKmh")
        )
    }

    private func gpsDistanceFormatted(_ km: Double) -> String {
        if km < 1.0 {
            let m = (Int(km * 1000) / 100) * 100
            return "\(m) m"
        }
        let truncated = Double(Int(km * 10)) / 10.0
        return String(format: "%.1f km", truncated).replacingOccurrences(of: ".", with: ",")
    }

    // MARK: - Dashboard rendern
    private func renderDashboard() {
        let monthly  = CarPlayDataAccess.monthlyData()
        let active   = CarPlayDataAccess.activeTrip()
        let gps      = readGPSState()

        var listItems: [CPListItem] = []

        // ── Aktive Siri-Fahrt ──────────────────────────────────────
        if let trip = active {
            let elapsed = Int(Date().timeIntervalSince(trip.startTime ?? Date()))
            let h = elapsed / 3600
            let m = (elapsed % 3600) / 60
            let s = elapsed % 60
            let timeStr = h > 0
                ? String(format: "%d:%02d:%02d", h, m, s)
                : String(format: "%02d:%02d", m, s)

            listItems.append(CPListItem(text: "Fahrt läuft", detailText: "→ \(trip.to)", image: symbol("record.circle")))
            listItems.append(CPListItem(text: "Fahrzeit", detailText: timeStr, image: symbol("clock.fill")))

            let stopItem = CPListItem(text: "Fahrt stoppen", detailText: nil, image: coloredSymbol("stop.circle.fill", .systemRed))
            stopItem.handler = { [weak self] _, completion in
                self?.stopActiveTripFromCarPlay(trip: trip)
                completion()
            }
            listItems.append(stopItem)

        // ── GPS-Aufzeichnung läuft ─────────────────────────────────
        } else if gps.recording {
            let h = gps.elapsed / 3600
            let m = (gps.elapsed % 3600) / 60
            let s = gps.elapsed % 60
            let timeStr = h > 0
                ? String(format: "%d:%02d:%02d", h, m, s)
                : String(format: "%02d:%02d", m, s)

            let avgSpeed = gps.elapsed > 10 ? gps.km / (Double(gps.elapsed) / 3600.0) : 0.0
            let tripEuro = carPlayEuro(gps.km * CarPlayDataAccess.kmRate())

            listItems.append(CPListItem(text: "\(Int(gps.speedKmh)) km/h", detailText: "Ø \(Int(avgSpeed)) km/h", image: symbol("speedometer")))
            listItems.append(CPListItem(text: gpsDistanceFormatted(gps.km), detailText: "Dauer \(timeStr)", image: symbol("location.fill")))
            listItems.append(CPListItem(text: tripEuro, detailText: "Monat \(carPlayEuro(monthly.monthEuro))", image: symbol("eurosign.circle.fill")))

            let stopItem = CPListItem(text: "Stoppen", detailText: nil, image: coloredSymbol("stop.circle.fill", .systemRed))
            stopItem.handler = { [weak self] _, completion in
                self?.stopGPSFromCarPlay()
                completion()
            }
            listItems.append(stopItem)

            if gps.paused {
                let resumeItem = CPListItem(text: "Weiter", detailText: nil, image: coloredSymbol("play.circle.fill", .systemGreen))
                resumeItem.handler = { [weak self] _, completion in
                    LocationTracker.shared.resumeTracking()
                    self?.renderDashboard()
                    completion()
                }
                listItems.append(resumeItem)
            } else {
                let pauseItem = CPListItem(text: "Pause", detailText: nil, image: coloredSymbol("pause.circle.fill", .systemOrange))
                pauseItem.handler = { [weak self] _, completion in
                    LocationTracker.shared.pauseTracking()
                    self?.renderDashboard()
                    completion()
                }
                listItems.append(pauseItem)
            }

        // ── GPS-light-Session läuft (nur Start-/Zielfix, keine Live-Werte) ─────
        } else if LocationTracker.shared.isLightSessionActive {
            listItems.append(CPListItem(text: "Fahrt läuft (GPS-light)", detailText: "Start-/Zielpunkt werden erfasst", image: symbol("bolt.fill")))

            let stopItem = CPListItem(text: "Stoppen", detailText: nil, image: coloredSymbol("stop.circle.fill", .systemRed))
            stopItem.handler = { [weak self] _, completion in
                Task {
                    await LocationTracker.stopLightSessionAndSave(note: "GPS-Fahrt (GPS-light via CarPlay)")
                    await MainActor.run { self?.renderDashboard() }
                    completion()
                }
            }
            listItems.append(stopItem)

        // ── Bereit → GPS starten anbieten ─────────────────────────
        } else {
            listItems.append(CPListItem(text: "Heute", detailText: "\(Int(monthly.monthKm)) km · \(monthly.tripCount) Fahrten", image: symbol("car.fill")))
            listItems.append(CPListItem(text: "Erstattung", detailText: carPlayEuro(monthly.monthEuro), image: symbol("eurosign.circle.fill")))

            let startItem = CPListItem(text: "GPS starten", detailText: nil, image: coloredSymbol("play.circle.fill", .systemGreen))
            startItem.handler = { [weak self] _, completion in
                // Manueller Start am CarPlay-Display ist dieselbe Funktion wie die GPS-Kachel
                // in der App – gleiche Pro-Pflicht, sonst wäre der Schalter in der App umgehbar.
                Task {
                    guard await ProManager.proAccessGrantedStandalone() else {
                        AppLogger.shared.log("CarPlay: manueller GPS-Start übersprungen, kein Pro", level: .gps)
                        completion()
                        return
                    }
                    self?.startGPSFromCarPlay()
                    completion()
                }
            }
            listItems.append(startItem)
        }

        listItems.forEach { $0.accessoryType = .none }

        // ── Template ───────────────────────────────────────────────
        let title = active != nil
            ? "Fahrt läuft"
            : (gps.recording || LocationTracker.shared.isLightSessionActive)
                ? "Fahrtkosten GPS"
                : "Fahrtkosten"

        // Bestehendes Template nur aktualisieren statt komplett neu zu setzen – verhindert das
        // sichtbare Zappeln alle 5 Sekunden, das durch ein wiederholtes setRootTemplate entsteht.
        // CPListTemplate.title lässt sich anders als bei CPInformationTemplate nicht nachträglich
        // setzen – bei echtem Statuswechsel (z. B. "Fahrtkosten" → "Fahrtkosten GPS") muss das
        // Template neu gesetzt werden; innerhalb desselben Status (gleicher Titel) reicht ein
        // Update von Sections/Buttons, um das sichtbare Zappeln alle 5 Sekunden zu vermeiden.
        if let existing = currentTemplate, existing.title == title {
            existing.updateSections([CPListSection(items: listItems)])
        } else {
            let tpl = CPListTemplate(title: title, sections: [CPListSection(items: listItems)])
            currentTemplate = tpl
            interfaceController?.setRootTemplate(tpl, animated: false, completion: nil)
        }
    }

    // MARK: - GPS über CarPlay starten
    // Startet direkt gegen den LocationTracker-Singleton – funktioniert auch, wenn die
    // Telefon-UI nie gerendert wurde (App nur über CarPlay gestartet).
    private func startGPSFromCarPlay() {
        guard let ud = UserDefaults(suiteName: Self.appGroup) else { return }
        ud.set(true, forKey: "carPlayStartGPS")
        ud.synchronize()
        AppLogger.shared.log("CarPlay: automatischer GPS-Start", level: .gps)
        LocationTracker.shared.requestAndStart()
        // Notification für den Fall, dass die App-UI parallel offen ist (no-op dank Guard in requestAndStart)
        NotificationCenter.default.post(name: NSNotification.Name("carPlayStartGPS"), object: nil)
        DispatchQueue.main.asyncAfter(deadline: .now() + 1) { [weak self] in
            self?.renderDashboard()
        }
    }

    // MARK: - GPS-light über CarPlay starten
    private func startLightGPSFromCarPlay() {
        guard let ud = UserDefaults(suiteName: Self.appGroup) else { return }
        ud.set(true, forKey: "carPlayStartGPS")
        ud.synchronize()
        AppLogger.shared.log("CarPlay: automatischer GPS-Start (GPS-light)", level: .gps)
        LocationTracker.shared.startLightSession()
        NotificationCenter.default.post(name: NSNotification.Name("carPlayStartGPS"), object: nil)
        DispatchQueue.main.asyncAfter(deadline: .now() + 1) { [weak self] in
            self?.renderDashboard()
        }
    }

    // MARK: - GPS über CarPlay stoppen
    // Stoppt und speichert direkt über den Singleton – unabhängig davon, ob je eine
    // FahrtenView existiert hat, die die Notification hätte empfangen können.
    private func stopGPSFromCarPlay() {
        guard let ud = UserDefaults(suiteName: Self.appGroup) else { return }
        ud.set(true, forKey: "carPlayStopGPS")
        ud.synchronize()
        NotificationCenter.default.post(name: NSNotification.Name("carPlayStopGPS"), object: nil)

        let startDate = LocationTracker.shared.tripStartDate

        LocationTracker.shared.stopAndGeocode { [weak self] from, to, km in
            let start = startDate ?? Date()
            var trip = Trip(
                from: from.isEmpty ? "Startort" : from,
                to:   to.isEmpty   ? "Zielort"  : to,
                date: start, km: km,
                note: "GPS via CarPlay",
                startTime: start, endTime: Date()
            )
            // Standard-Spritdaten aus den Einstellungen übernehmen (UserDefaults.standard –
            // dort liegen sie tatsächlich, nicht in der App Group; die vorherige Version las
            // aus der falschen Quelle und fand die Werte deshalb nie).
            applyDefaultFuelData(to: &trip)
            trip.routeCoordinatesEncoded = encodeRoute(LocationTracker.shared.routeCoordinates)
            CarPlayDataAccess.saveTrip(trip)
            AppLogger.shared.log("CarPlay: Fahrt manuell über CarPlay gestoppt, gespeichert, \(String(format: "%.2f", km)) km", level: .gps)
            self?.renderDashboard()
        }

        let items = [
            CPInformationItem(title: "✓ GPS wird gestoppt", detail: "Fahrt wird gespeichert…"),
            CPInformationItem(title: "Hinweis", detail: "Details in der App prüfen")
        ]
        let tpl = CPInformationTemplate(title: "Fahrt beendet", layout: .leading, items: items, actions: [])
        currentTemplate = nil // Zwischenbildschirm ist jetzt aktiv – nächstes renderDashboard() muss neu setzen
        interfaceController?.setRootTemplate(tpl, animated: true, completion: nil)

        DispatchQueue.main.asyncAfter(deadline: .now() + 3) { [weak self] in
            self?.renderDashboard()
        }
    }

    // MARK: - Siri-Fahrt über CarPlay stoppen
    // Speichert die Fahrt ohne km (0) – Nutzer kann km später in der App nachtragen
    private func stopActiveTripFromCarPlay(trip: Trip) {
        var finished = trip
        finished.endTime = Date()
        // km = 0 da wir in CarPlay keine Tastatur haben
        // Nutzer wird über Alert informiert
        CarPlayDataAccess.finishActiveTrip(finished)
        AppLogger.shared.log("CarPlay: Siri-Fahrt über CarPlay gestoppt, gespeichert (0 km, Nachtrag nötig)", level: .gps)
        renderDashboard()

        // Kurze Bestätigung als neues Template
        let items = [
            CPInformationItem(title: "✓ Fahrt gespeichert", detail: "→ \(trip.to)"),
            CPInformationItem(title: "Hinweis", detail: "Kilometer bitte in der App nachtragen")
        ]
        let tpl = CPInformationTemplate(
            title: "Fahrt beendet",
            layout: .leading,
            items: items,
            actions: []
        )
        currentTemplate = nil // Zwischenbildschirm ist jetzt aktiv – nächstes renderDashboard() muss neu setzen
        interfaceController?.setRootTemplate(tpl, animated: true, completion: nil)

        // Nach 3 Sekunden zurück zum Dashboard
        DispatchQueue.main.asyncAfter(deadline: .now() + 3) { [weak self] in
            self?.renderDashboard()
        }
    }
}

// MARK: - CarPlay Data Access
// Liest aus App Group UserDefaults (gleicher Speicher wie Intents + DataStore)
private struct CarPlayDataAccess {

    static let defaults: UserDefaults = {
        UserDefaults(suiteName: "group.de.tommwagner.fahrtkosten") ?? .standard
    }()

    static func loadTrips() -> [Trip] {
        guard let data = defaults.data(forKey: "trips") else { return [] }
        return (try? JSONDecoder().decode([Trip].self, from: data)) ?? []
    }

    static func kmRate() -> Double {
        let r = defaults.double(forKey: "kmRate")
        return r == 0 ? 0.38 : r
    }

    static func activeTrip() -> Trip? {
        guard let data = defaults.data(forKey: "activeTrip") else { return nil }
        return try? JSONDecoder().decode(Trip.self, from: data)
    }

    static func finishActiveTrip(_ trip: Trip) {
        saveTrip(trip)
        // Aktive Fahrt löschen
        defaults.removeObject(forKey: "activeTrip")
    }

    // Fahrt direkt in App Group + iCloud persistieren – unabhängig von einer
    // laufenden DataStore-Instanz (die evtl. nie erzeugt wurde, s. o.)
    static func saveTrip(_ trip: Trip) {
        // Gesperrt, da parallel auch die Haupt-App oder andere Automationen (GPS-light,
        // Kurzbefehle, Watch) denselben App-Group-Datensatz lesen und schreiben können.
        AppGroupTripsLock.withLock {
            var trips = loadTrips()
            switch AutoTripMerge.appendOrMerge(trip, into: &trips) {
            case .appended(let newTrip):
                FahrtenbuchChainAppender.logTripCreated(newTrip)
            case .merged(let before, let after):
                FahrtenbuchChainAppender.logTripUpdated(before: before, after: after)
            }
            if let data = try? JSONEncoder().encode(trips) {
                defaults.set(data, forKey: "trips")
                NSUbiquitousKeyValueStore.default.set(data, forKey: "trips")
                NSUbiquitousKeyValueStore.default.synchronize()
            }
        }
    }

    static func monthlyData() -> (monthLabel: String, monthEuro: Double, monthKm: Double, tripCount: Int) {
        let trips = loadTrips()
        let rate  = kmRate()
        let cal   = Calendar.current
        let now   = Date()

        let monthTrips = trips.filter {
            cal.isDate($0.date, equalTo: now, toGranularity: .month)
        }
        let euro = monthTrips.reduce(0.0) { $0 + $1.km * rate }
        let km   = monthTrips.reduce(0.0) { $0 + $1.km }

        let fmt = DateFormatter()
        fmt.locale = Locale(identifier: "de_DE")
        fmt.dateFormat = "MMMM yyyy"

        return (fmt.string(from: now), euro, km, monthTrips.count)
    }
}

// MARK: - Euro Formatter (kein Zugriff auf App-Helpers in CarPlay)
private func carPlayEuro(_ value: Double) -> String {
    let f = NumberFormatter()
    f.numberStyle = .decimal
    f.minimumFractionDigits = 2
    f.maximumFractionDigits = 2
    f.decimalSeparator = ","
    f.groupingSeparator = "."
    return (f.string(from: NSNumber(value: value)) ?? "0,00") + " €"
}
