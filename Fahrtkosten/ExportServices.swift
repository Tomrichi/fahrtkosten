import SwiftUI
import PDFKit

// MARK: - PDF Export Service
// Erzeugt ein vollständiges PDF mit Vorschau-Funktion
// Enthält: Kilometer, Spritpreis, Liter, Start- und Zielort (nur Ort, keine Straße)

struct PDFExportService {

    // MARK: - Hilfsfunktionen

    /// Kürzt eine Adresse auf nur den Ort (ohne Straße)
    static func cityOnly(from address: String) -> String {
        guard !address.isEmpty else { return address }
        // Format ist "Straße Hausnummer, Stadt" → wir nehmen nur den Teil nach dem Komma
        let parts = address.components(separatedBy: ", ")
        if parts.count >= 2 {
            return parts.last ?? address
        }
        return address
    }

    // MARK: - PDF generieren

    static func generatePDF(
        store: DataStore,
        trips: [Trip],
        meals: [MealEntry],
        hotels: [HotelEntry],
        vehicleCosts: [VehicleCost],
        reiseSpesen: [ReiseSpese],
        privateExpenses: [PrivateExpense],
        zeitraum: String
    ) -> Data {

        let pageWidth: CGFloat   = 595.2    // A4
        let pageHeight: CGFloat  = 841.8
        let margin: CGFloat      = 18
        let rowH: CGFloat        = 26       // höher für 2-zeilige Adressen
        let sectionH: CGFloat    = 24
        let tableW               = pageWidth - 2 * margin

        // Spalten: Datum | Von | Nach | Grund | Fahrt | €/km | Betrag
        let cDatum:    CGFloat = margin
        let cVon:      CGFloat = margin + 44
        let cNach:     CGFloat = margin + 150
        let cZweck:    CGFloat = margin + 256
        let cStrecke:  CGFloat = margin + 362
        let cKmSatz:   CGFloat = margin + 412
        let cBetrag:   CGFloat = margin + 456

        // Spaltenbreiten
        let wDatum:    CGFloat = 42
        let wVon:      CGFloat = 104
        let wNach:     CGFloat = 104
        let wZweck:    CGFloat = 78

        let accent   = UIColor(red: 0.24, green: 0.29, blue: 0.36, alpha: 1) // #3d4a5c
        let textPri  = UIColor(red: 0.10, green: 0.10, blue: 0.12, alpha: 1)
        let textSec  = UIColor(red: 0.38, green: 0.38, blue: 0.42, alpha: 1)
        let rowEven  = UIColor(red: 0.96, green: 0.96, blue: 0.97, alpha: 1)

        // Berechnungen
        // Nur geschäftliche Fahrten sind erstattungsfähig (§ 9 EStG); private Fahrten
        // erscheinen weiterhin in der Liste, aber ohne Erstattungsbetrag.
        let tripTotal    = tripReimbursement(trips, rate: store.kmRate)
        let mealTotal    = meals.reduce(0.0)  { $0 + store.effectiveAllowance(for: $1) }
        let hotelTotal   = hotels.reduce(0.0) { $0 + $1.amount(flat: store.hotelFlat) }
        let spesenTotal  = reiseSpesen.reduce(0.0) { $0 + $1.amount }
        let vehicleTotal = vehicleCosts.reduce(0.0) { $0 + $1.amount }
        let privateTotal = privateExpenses.reduce(0.0) { $0 + $1.amount }
        let grandTotal   = tripTotal + mealTotal + hotelTotal

        // Hilfsfunktionen
        func a(_ font: UIFont, _ color: UIColor = UIColor(red: 0.1, green: 0.1, blue: 0.12, alpha: 1), strikethrough: Bool = false) -> [NSAttributedString.Key: Any] {
            var attrs: [NSAttributedString.Key: Any] = [.font: font, .foregroundColor: color]
            if strikethrough { attrs[.strikethroughStyle] = NSUnderlineStyle.single.rawValue }
            return attrs
        }
        func euro(_ v: Double) -> String { String(format: "%.2f €", v) }
        func km(_ v: Double) -> String { String(format: "%.1f km", v) }

        let renderer = UIGraphicsPDFRenderer(bounds: CGRect(x: 0, y: 0, width: pageWidth, height: pageHeight))

        let data = renderer.pdfData { ctx in
            ctx.beginPage()
            var y: CGFloat = margin
            var rowIdx = 0
            var pageNum = 1

            func drawPageFooter() {
                let text = "Seite \(pageNum)"
                let sz = (text as NSString).size(withAttributes: a(.systemFont(ofSize: 8), textSec))
                text.draw(at: CGPoint(x: pageWidth - margin - sz.width, y: pageHeight - margin + 6),
                          withAttributes: a(.systemFont(ofSize: 8), textSec))
            }

            func newPage() {
                drawPageFooter()
                ctx.beginPage()
                pageNum += 1
                y = margin
                // Kopfzeile auf neuer Seite
                drawPageHeader()
                y += 36
                // Tabellenkopf wiederholen, damit Spalten auf jeder Seite erkennbar bleiben
                drawTableHeader()
            }

            func newPageIfNeeded(needed: CGFloat) {
                if y + needed > pageHeight - margin - 20 { newPage() }
            }

            func drawPageHeader() {
                // Subtiler Balken oben
                accent.withAlphaComponent(0.06).setFill()
                UIBezierPath(rect: CGRect(x: 0, y: 0, width: pageWidth, height: 32)).fill()
                "Reisekostenabrechnung"
                    .draw(at: CGPoint(x: margin, y: 9),
                          withAttributes: a(.boldSystemFont(ofSize: 11), accent))
                let dateStr = Date().formatted(date: .abbreviated, time: .omitted)
                let right = "Erstellt: \(dateStr)"
                let sz = (right as NSString).size(withAttributes: a(.systemFont(ofSize: 9), textSec))
                right.draw(at: CGPoint(x: pageWidth - margin - sz.width, y: 11),
                           withAttributes: a(.systemFont(ofSize: 9), textSec))
            }

            func drawSectionHeader(title: String, subtotal: Double) {
                newPageIfNeeded(needed: sectionH + 4)
                // Hintergrund
                accent.withAlphaComponent(0.10).setFill()
                UIBezierPath(roundedRect: CGRect(x: margin, y: y, width: tableW, height: sectionH),
                             cornerRadius: 4).fill()
                // Linker Akzentbalken
                accent.setFill()
                UIBezierPath(roundedRect: CGRect(x: margin, y: y, width: 4, height: sectionH),
                             cornerRadius: 2).fill()
                title.draw(at: CGPoint(x: margin + 10, y: y + 6),
                           withAttributes: a(.boldSystemFont(ofSize: 10), accent))
                let sub = euro(subtotal)
                let subW = (sub as NSString).size(withAttributes: a(.boldSystemFont(ofSize: 10))).width
                sub.draw(at: CGPoint(x: pageWidth - margin - subW - 4, y: y + 6),
                         withAttributes: a(.boldSystemFont(ofSize: 10), accent))
                y += sectionH + 4
                rowIdx = 0
            }

            func drawTableHeader() {
                accent.setFill()
                UIBezierPath(roundedRect: CGRect(x: margin, y: y, width: tableW, height: 18),
                             cornerRadius: 3).fill()
                let hA = a(.boldSystemFont(ofSize: 7.5), .white)
                "Datum".draw(at: CGPoint(x: cDatum + 2, y: y + 4), withAttributes: hA)
                "Von".draw(at: CGPoint(x: cVon + 2, y: y + 4), withAttributes: hA)
                "Nach".draw(at: CGPoint(x: cNach + 2, y: y + 4), withAttributes: hA)
                "Grund".draw(at: CGPoint(x: cZweck + 2, y: y + 4), withAttributes: hA)
                "Fahrt".draw(at: CGPoint(x: cStrecke + 2, y: y + 4), withAttributes: hA)
                "€/km".draw(at: CGPoint(x: cKmSatz + 2, y: y + 4), withAttributes: hA)
                "Betrag".draw(at: CGPoint(x: cBetrag + 2, y: y + 4), withAttributes: hA)
                y += 22
                rowIdx = 0
            }

            // Fahrt-Zeile: 7 Spalten
            func drawTripRow(trip: Trip) {
                let hasPurpose = !trip.purpose.isEmpty
                let addrFont = UIFont.systemFont(ofSize: 7.0)
                let addrAttrs: [NSAttributedString.Key: Any] = [.font: addrFont]
                let opts: NSStringDrawingOptions = [.usesLineFragmentOrigin, .usesFontLeading]
                let fromH = (trip.from as NSString).boundingRect(
                    with: CGSize(width: wVon - 4, height: .greatestFiniteMagnitude),
                    options: opts, attributes: addrAttrs, context: nil).height
                let toH = (trip.to as NSString).boundingRect(
                    with: CGSize(width: wNach - 4, height: .greatestFiniteMagnitude),
                    options: opts, attributes: addrAttrs, context: nil).height
                // Fahrtenbuchmodus: Kilometerstand Start/Ende als zusätzliche Zeile im Grund-Text
                let odometerLine: String? = {
                    guard store.fahrtenbuchModusEnabled,
                          let os = trip.odometerStart, let oe = trip.odometerEnd else { return nil }
                    return "Km-Stand: \(Int(os))–\(Int(oe))"
                }()
                let routeLine: String? = trip.routeCoordinatesEncoded.map {
                    "Route: \($0.split(separator: ";").count) GPS-Punkte aufgezeichnet"
                }
                let gapReasonLine: String? = trip.odometerGapReason.map { "Lücke: \($0)" }
                let lateLine: String? = store.wasCreatedLate(trip) ? "[Nachtrag > 7 Tage]" : nil
                let stornoLine: String? = trip.isStorno ? "[STORNIERT]" : nil
                let splitLine: String? = trip.art == .gemischt
                    ? "Aufgeteilt: \(km(trip.businessKm)) geschäftlich / \(km(trip.privateKm)) privat"
                        + (trip.mixedTripReason.map { " – \($0)" } ?? "")
                    : nil

                // Zeilenhöhe: max(Adresstexte, Grund-Texte)
                var grundParts = [trip.artLabel]
                if hasPurpose { grundParts.append(trip.purpose) }
                let filteredNoteH = trip.note.lowercased().contains("gps") ? "" : trip.note
                if !filteredNoteH.isEmpty { grundParts.append(filteredNoteH) }
                if let odometerLine { grundParts.append(odometerLine) }
                if let routeLine { grundParts.append(routeLine) }
                if let gapReasonLine { grundParts.append(gapReasonLine) }
                if let lateLine { grundParts.append(lateLine) }
                if let stornoLine { grundParts.append(stornoLine) }
                if let splitLine { grundParts.append(splitLine) }
                let grundStr = grundParts.joined(separator: "\n")
                let grundH = (grundStr as NSString).boundingRect(
                    with: CGSize(width: wZweck - 4, height: .greatestFiniteMagnitude),
                    options: [.usesLineFragmentOrigin, .usesFontLeading],
                    attributes: [.font: UIFont.systemFont(ofSize: 6.5)],
                    context: nil).height
                let effectiveRowH = max(max(fromH, toH) + 6, grundH + 6, 20)
                newPageIfNeeded(needed: effectiveRowH + 1)
                if rowIdx % 2 == 0 {
                    rowEven.setFill()
                    UIBezierPath(rect: CGRect(x: margin, y: y, width: tableW, height: effectiveRowH)).fill()
                }
                let rAs = a(.systemFont(ofSize: 7.0), textSec)

                let dateStr = {
                    let df = DateFormatter()
                    df.locale = Locale(identifier: "de_DE")
                    df.dateFormat = "d. MMM yyyy"
                    return df.string(from: trip.date)
                }()
                dateStr.draw(in: CGRect(x: cDatum + 2, y: y + 3, width: wDatum, height: effectiveRowH), withAttributes: rAs)
                trip.from.draw(in: CGRect(x: cVon + 2, y: y + 3, width: wVon - 4, height: effectiveRowH), withAttributes: a(.systemFont(ofSize: 7.0), textPri, strikethrough: trip.isStorno))
                trip.to.draw(in: CGRect(x: cNach + 2, y: y + 3, width: wNach - 4, height: effectiveRowH), withAttributes: a(.systemFont(ofSize: 7.0), textPri, strikethrough: trip.isStorno))

                // Grund: Art + Fahrtgrund + Notiz — reiner Text, auf Spaltenbreite begrenzt
                let grundRect = CGRect(x: cZweck + 2, y: y + 3, width: wZweck - 4, height: effectiveRowH - 4)
                var grundLines: [String] = [trip.artLabel]
                if hasPurpose { grundLines.append(trip.purpose) }
                let filteredNote = trip.note.lowercased().contains("gps") ? "" : trip.note
                if !filteredNote.isEmpty { grundLines.append(filteredNote) }
                if let odometerLine { grundLines.append(odometerLine) }
                if let routeLine { grundLines.append(routeLine) }
                if let gapReasonLine { grundLines.append(gapReasonLine) }
                if let lateLine { grundLines.append(lateLine) }
                if let stornoLine { grundLines.append(stornoLine) }
                if let splitLine { grundLines.append(splitLine) }
                let grundText = grundLines.joined(separator: "\n")
                grundText.draw(in: grundRect, withAttributes: a(.systemFont(ofSize: 6.5), textSec, strikethrough: trip.isStorno))

                km(trip.km).draw(at: CGPoint(x: cStrecke + 2, y: y + 3), withAttributes: a(.systemFont(ofSize: 7.0), textSec, strikethrough: trip.isStorno))
                String(format: "€%.2f", store.kmRate).draw(at: CGPoint(x: cKmSatz + 2, y: y + 3), withAttributes: rAs)
                // Private und stornierte Fahrten bleiben zur Dokumentation sichtbar, sind aber
                // nicht erstattungsfähig; bei gemischten Fahrten zählt nur der geschäftliche Anteil.
                let rowBetrag = (!trip.isStorno && trip.businessKm > 0) ? euro(trip.businessKm * store.kmRate) : "–"
                rowBetrag.draw(at: CGPoint(x: cBetrag + 2, y: y + 3), withAttributes: a(.systemFont(ofSize: 7.0, weight: .semibold), textPri, strikethrough: trip.isStorno))

                // Trennlinie
                UIColor(red: 0.85, green: 0.85, blue: 0.87, alpha: 1).setStroke()
                let line = UIBezierPath()
                line.move(to: CGPoint(x: margin, y: y + effectiveRowH))
                line.addLine(to: CGPoint(x: pageWidth - margin, y: y + effectiveRowH))
                line.lineWidth = 0.3; line.stroke()

                y += effectiveRowH
                rowIdx += 1
            }

            // Allgemeine Zeile für nicht-Fahrten-Einträge (Verpflegung etc.)
            func drawRow(date: String, desc: String, detail: String, betrag: Double,
                         highlight: Bool = false) {
                newPageIfNeeded(needed: rowH + 1)
                if rowIdx % 2 == 0 {
                    rowEven.setFill()
                    UIBezierPath(rect: CGRect(x: margin, y: y, width: tableW, height: rowH)).fill()
                }
                if highlight {
                    UIColor(red: 0.90, green: 0.95, blue: 1.0, alpha: 1).setFill()
                    UIBezierPath(rect: CGRect(x: margin, y: y, width: tableW, height: rowH)).fill()
                }
                let rA  = a(.systemFont(ofSize: 7.5), textPri)
                let rAs = a(.systemFont(ofSize: 7.5), textSec)
                date.draw(at: CGPoint(x: cDatum + 2, y: y + 3), withAttributes: rAs)
                desc.draw(in: CGRect(x: cVon + 2, y: y + 3, width: cZweck - cVon - 6, height: rowH), withAttributes: rA)
                detail.draw(in: CGRect(x: cZweck + 2, y: y + 3, width: cBetrag - cZweck - 4, height: rowH), withAttributes: rAs)
                euro(betrag).draw(at: CGPoint(x: cBetrag + 2, y: y + 3),
                                  withAttributes: a(.systemFont(ofSize: 7.5, weight: .semibold), textPri))
                y += rowH
                rowIdx += 1
            }

            // ── SEITE 1: Header ──────────────────────────────────────────────

            // Logo-Bereich / Titel
            accent.setFill()
            let headerHasProfile = !store.profilName.isEmpty || !store.profilKennzeichen.isEmpty
            let headerH: CGFloat = headerHasProfile ? 70 : 52
            UIBezierPath(roundedRect: CGRect(x: margin, y: y, width: tableW, height: headerH),
                         cornerRadius: 8).fill()
            "Reisekostenabrechnung"
                .draw(at: CGPoint(x: margin + 16, y: y + 10),
                      withAttributes: a(.boldSystemFont(ofSize: 18), .white))
            "Zeitraum: \(zeitraum)"
                .draw(at: CGPoint(x: margin + 16, y: y + 32),
                      withAttributes: a(.systemFont(ofSize: 10), UIColor.white.withAlphaComponent(0.8)))
            if headerHasProfile {
                var profilParts: [String] = []
                if !store.profilName.isEmpty       { profilParts.append(store.profilName) }
                if !store.profilAdresse.isEmpty    { profilParts.append(store.profilAdresse) }
                if !store.profilKennzeichen.isEmpty { profilParts.append("Kfz: \(store.profilKennzeichen)") }
                profilParts.joined(separator: "  ·  ")
                    .draw(at: CGPoint(x: margin + 16, y: y + 50),
                          withAttributes: a(.systemFont(ofSize: 9), UIColor.white.withAlphaComponent(0.85)))
            }
            y += headerH + 8

            // Zusammenfassung-Kacheln
            let tileW = (tableW - 12) / 3
            let tiles: [(String, Double, UIColor)] = [
                ("Fahrten", tripTotal, accent),
                ("Verpflegung + Hotel", mealTotal + hotelTotal, UIColor(red: 0.12, green: 0.6, blue: 0.4, alpha: 1)),
                ("Gesamt (Erstattung)", grandTotal, UIColor(red: 0.8, green: 0.3, blue: 0.1, alpha: 1))
            ]
            for (i, tile) in tiles.enumerated() {
                let tx = margin + CGFloat(i) * (tileW + 6)
                tile.2.withAlphaComponent(0.10).setFill()
                UIBezierPath(roundedRect: CGRect(x: tx, y: y, width: tileW, height: 44),
                             cornerRadius: 6).fill()
                tile.2.setFill()
                UIBezierPath(roundedRect: CGRect(x: tx, y: y, width: 4, height: 44),
                             cornerRadius: 2).fill()
                tile.0.draw(at: CGPoint(x: tx + 10, y: y + 8),
                            withAttributes: a(.systemFont(ofSize: 8), tile.2))
                euro(tile.1).draw(at: CGPoint(x: tx + 10, y: y + 22),
                                  withAttributes: a(.boldSystemFont(ofSize: 12), tile.2))
            }
            y += 56

            // Trennlinie
            accent.withAlphaComponent(0.2).setStroke()
            let sep = UIBezierPath()
            sep.move(to: CGPoint(x: margin, y: y))
            sep.addLine(to: CGPoint(x: pageWidth - margin, y: y))
            sep.lineWidth = 0.5; sep.stroke()
            y += 14

            drawTableHeader()

            // ── FAHRTEN ──────────────────────────────────────────────────────
            if !trips.isEmpty {
                drawSectionHeader(title: "Fahrten  (\(trips.count) Einträge)", subtotal: tripTotal)
                for trip in trips.sorted(by: { $0.date < $1.date }) {
                    drawTripRow(trip: trip)
                }
                y += 6
            }

            // ── VERPFLEGUNG ──────────────────────────────────────────────────
            if !meals.isEmpty {
                drawSectionHeader(title: "Verpflegung  (\(meals.count) Einträge)", subtotal: mealTotal)
                for meal in meals.sorted(by: { $0.date > $1.date }) {
                    let allowance = store.effectiveAllowance(for: meal)
                    let totalH = store.totalWorkHours(for: meal)
                    let h = String(format: "%.1f h", totalH)
                    let label = store.effectiveAllowanceLabel(for: meal)
                    let detail = "\(meal.region.localizedName)  ·  \(h)  ·  \(label)"
                    drawRow(
                        date: meal.date.formatted(date: .numeric, time: .omitted),
                        desc: "Verpflegungspauschale",
                        detail: detail,
                        betrag: allowance,
                        highlight: allowance == 0
                    )
                }
                y += 6
            }

            // ── ÜBERNACHTUNGEN ───────────────────────────────────────────────
            if !hotels.isEmpty {
                drawSectionHeader(title: "Übernachtungen  (\(hotels.count) Einträge)", subtotal: hotelTotal)
                for hotel in hotels.sorted(by: { $0.date > $1.date }) {
                    let amt = hotel.amount(flat: store.hotelFlat)
                    let desc = [hotel.hotelName, hotel.city].filter { !$0.isEmpty }.joined(separator: ", ")
                    let agHinweis = hotel.paidByEmployer ? "  ·  AG bezahlt – nicht absetzbar" : ""
                    let detail = "\(hotel.numberOfNights) Nacht/Nächte  ·  \(String(format: "%.2f €/N", hotel.amountPerNight(flat: store.hotelFlat)))\(agHinweis)"
                    drawRow(
                        date: hotel.date.formatted(date: .numeric, time: .omitted),
                        desc: desc.isEmpty ? "Hotel" : desc,
                        detail: detail,
                        betrag: amt,
                        highlight: hotel.paidByEmployer
                    )
                }
                y += 6
            }

            // ── REISESPESEN ──────────────────────────────────────────────────
            if !reiseSpesen.isEmpty {
                drawSectionHeader(title: "Reisespesen  (\(reiseSpesen.count) Einträge)", subtotal: spesenTotal)
                for spese in reiseSpesen.sorted(by: { $0.date > $1.date }) {
                    let desc = spese.title.isEmpty ? spese.kategorie.localizedName : spese.title
                    drawRow(
                        date: spese.date.formatted(date: .numeric, time: .omitted),
                        desc: desc,
                        detail: spese.kategorie.localizedName,
                        betrag: spese.amount
                    )
                }
                y += 6
            }

            // ── KFZ-KOSTEN ───────────────────────────────────────────────────
            if !vehicleCosts.isEmpty {
                drawSectionHeader(title: "KFZ-Kosten  (\(vehicleCosts.count) Einträge)", subtotal: vehicleTotal)
                for cost in vehicleCosts.sorted(by: { $0.date > $1.date }) {
                    drawRow(
                        date: cost.date.formatted(date: .numeric, time: .omitted),
                        desc: cost.title.isEmpty ? cost.category.localizedName : cost.title,
                        detail: cost.category.localizedName,
                        betrag: cost.amount
                    )
                }
                y += 6
            }

            // ── PRIVATE AUSGABEN ─────────────────────────────────────────────
            if !privateExpenses.isEmpty {
                drawSectionHeader(title: "Private Ausgaben  (\(privateExpenses.count) Einträge)", subtotal: privateTotal)
                for exp in privateExpenses.sorted(by: { $0.date > $1.date }) {
                    drawRow(
                        date: exp.date.formatted(date: .numeric, time: .omitted),
                        desc: exp.title.isEmpty ? "Ausgabe" : exp.title,
                        detail: exp.note,
                        betrag: exp.amount
                    )
                }
                y += 6
            }

            // ── GESAMTZEILE ──────────────────────────────────────────────────
            newPageIfNeeded(needed: 60)
            y += 8
            accent.withAlphaComponent(0.2).setStroke()
            let totalSep = UIBezierPath()
            totalSep.move(to: CGPoint(x: margin, y: y))
            totalSep.addLine(to: CGPoint(x: pageWidth - margin, y: y))
            totalSep.lineWidth = 0.5; totalSep.stroke()
            y += 10

            accent.setFill()
            UIBezierPath(roundedRect: CGRect(x: margin, y: y, width: tableW, height: 32),
                         cornerRadius: 5).fill()
            "Gesamterstattung (Fahrten + Verpflegung + Hotel)"
                .draw(at: CGPoint(x: margin + 12, y: y + 9),
                      withAttributes: a(.boldSystemFont(ofSize: 10), .white))
            let total = euro(grandTotal)
            let totalW = (total as NSString).size(withAttributes: a(.boldSystemFont(ofSize: 13))).width
            total.draw(at: CGPoint(x: pageWidth - margin - totalW - 12, y: y + 8),
                       withAttributes: a(.boldSystemFont(ofSize: 13), .white))
            y += 40

            // Hinweis
            let hinweis = "* KFZ-Kosten und private Ausgaben sind in der Gesamterstattung nicht enthalten."
            hinweis.draw(at: CGPoint(x: margin, y: y),
                         withAttributes: a(.systemFont(ofSize: 7.5), textSec))

            // ── ANHANG: Änderungsprotokoll (nur im Fahrtenbuchmodus) ────────────
            if store.fahrtenbuchModusEnabled && !store.changeLog.isEmpty {
                let sortedLog = store.changeLog.sorted { $0.timestamp < $1.timestamp }
                newPageIfNeeded(needed: 60)
                y += 20
                "Anhang: Änderungsprotokoll".draw(at: CGPoint(x: margin, y: y), withAttributes: a(.boldSystemFont(ofSize: 11), accent))
                y += 16
                ("Vollständiges, unveränderliches Protokoll aller nachträglichen Änderungen und Löschungen "
                 + "(\(sortedLog.count) Einträge seit \(sortedLog.first!.timestamp.formatted(date: .abbreviated, time: .omitted))). "
                 + "Jeder Eintrag ist per Hash mit dem vorherigen verkettet – eine nachträgliche Manipulation der "
                 + "gespeicherten Historie wäre dadurch an einer gebrochenen Kette erkennbar.")
                    .draw(in: CGRect(x: margin, y: y, width: tableW, height: 30), withAttributes: a(.systemFont(ofSize: 7.5), textSec))
                y += 34

                let df = DateFormatter()
                df.locale = Locale(identifier: "de_DE")
                df.dateFormat = "dd.MM.yyyy HH:mm"

                for entry in sortedLog {
                    newPageIfNeeded(needed: 12)
                    let changeLabel: String
                    switch entry.changeType {
                    case .created: changeLabel = "angelegt"
                    case .updated: changeLabel = "geändert"
                    case .deleted: changeLabel = "gelöscht"
                    case .rollbackDetected: changeLabel = "ROLLBACK ERKANNT"
                    }
                    var line = "#\(entry.seq) · \(df.string(from: entry.timestamp))  ·  \(entry.entityType.rawValue)  ·  \(changeLabel)  ·  ID \(entry.entityID.uuidString.prefix(8))…"
                    line += entry.tsaTokenBase64 != nil ? "  ·  TSA ✓" : "  ·  TSA –"
                    if let reason = entry.changeReason, !reason.isEmpty { line += "  ·  Grund: \(reason)" }
                    line.draw(at: CGPoint(x: margin, y: y), withAttributes: a(.systemFont(ofSize: 7), textSec))
                    y += 11
                    // Geänderte Feldwerte (vorher → nachher) direkt im Export sichtbar machen,
                    // statt dafür ein Backup wiederherstellen zu müssen (Kundenanfrage).
                    let diff = entry.fieldDiffLines
                    if !diff.isEmpty {
                        newPageIfNeeded(needed: 10)
                        "     ↳ \(diff.joined(separator: "  |  "))"
                            .draw(at: CGPoint(x: margin, y: y), withAttributes: a(.systemFont(ofSize: 6.5), textSec))
                        y += 10
                    }
                }

                y += 6
                "Letzter Ketten-Hash: \(sortedLog.last!.hash)"
                    .draw(at: CGPoint(x: margin, y: y), withAttributes: a(.systemFont(ofSize: 6.5), textSec))
                y += 10
            }

            drawPageFooter()
        }

        return data
    }

    // MARK: - Eigenständiger Fahrtenbuch-Export (nur Fahrten, ohne Euro-Beträge)
    // Für Nutzer im Fahrtenbuchmodus: ein eigenes, als "Fahrtenbuch" erkennbares Dokument mit
    // genau den Angaben, die ein Steuerberater/Finanzamt erwartet – ohne Verpflegung/Hotel/
    // Erstattungsbeträge, die für diesen Anwendungsfall (Privatnutzung Betriebsfahrzeug) nicht
    // die relevante Kennzahl sind.
    static func generateFahrtenbuchPDF(store: DataStore, trips: [Trip], zeitraum: String) -> Data {
        let pageWidth: CGFloat  = 841.8   // A4 quer
        let pageHeight: CGFloat = 595.2
        let margin: CGFloat     = 18
        let tableW              = pageWidth - 2 * margin

        let cDatum:    CGFloat = margin
        let cVon:      CGFloat = margin + 44
        let cNach:     CGFloat = margin + 152
        let cKunde:    CGFloat = margin + 260
        let cZweck:    CGFloat = margin + 346
        let cKmStart:  CGFloat = margin + 466
        let cKmEnde:   CGFloat = margin + 518
        let cKm:       CGFloat = margin + 570
        let cArt:      CGFloat = margin + 612
        let cErfasst:  CGFloat = margin + 694

        let wVon:     CGFloat = 104
        let wNach:    CGFloat = 104
        let wKunde:   CGFloat = 82
        let wZweck:   CGFloat = 116

        let accent  = UIColor(red: 0.24, green: 0.29, blue: 0.36, alpha: 1)
        let textPri = UIColor(red: 0.10, green: 0.10, blue: 0.12, alpha: 1)
        let textSec = UIColor(red: 0.38, green: 0.38, blue: 0.42, alpha: 1)
        let rowEven = UIColor(red: 0.96, green: 0.96, blue: 0.97, alpha: 1)

        func a(_ font: UIFont, _ color: UIColor = UIColor(red: 0.1, green: 0.1, blue: 0.12, alpha: 1), strikethrough: Bool = false) -> [NSAttributedString.Key: Any] {
            var attrs: [NSAttributedString.Key: Any] = [.font: font, .foregroundColor: color]
            if strikethrough { attrs[.strikethroughStyle] = NSUnderlineStyle.single.rawValue }
            return attrs
        }

        let sortedTrips = trips.sorted { $0.date < $1.date }
        let businessKm = sortedTrips.filter { !$0.isStorno }.reduce(0.0) { $0 + $1.businessKm }
        let privateKm  = sortedTrips.filter { !$0.isStorno }.reduce(0.0) { $0 + $1.privateKm }

        let dfDate = DateFormatter()
        dfDate.locale = Locale(identifier: "de_DE"); dfDate.dateFormat = "d. MMM yyyy"
        let dfStamp = DateFormatter()
        dfStamp.locale = Locale(identifier: "de_DE"); dfStamp.dateFormat = "dd.MM.yyyy HH:mm"

        let renderer = UIGraphicsPDFRenderer(bounds: CGRect(x: 0, y: 0, width: pageWidth, height: pageHeight))

        let data = renderer.pdfData { ctx in
            ctx.beginPage()
            var y: CGFloat = margin
            var rowIdx = 0
            var pageNum = 1

            func drawPageFooter() {
                let text = "Seite \(pageNum)"
                let sz = (text as NSString).size(withAttributes: a(.systemFont(ofSize: 8), textSec))
                text.draw(at: CGPoint(x: pageWidth - margin - sz.width, y: pageHeight - margin + 6),
                          withAttributes: a(.systemFont(ofSize: 8), textSec))
            }

            func drawTableHeader() {
                accent.setFill()
                UIBezierPath(roundedRect: CGRect(x: margin, y: y, width: tableW, height: 18), cornerRadius: 3).fill()
                let hA = a(.boldSystemFont(ofSize: 7.5), .white)
                "Datum".draw(at: CGPoint(x: cDatum + 2, y: y + 4), withAttributes: hA)
                "Von".draw(at: CGPoint(x: cVon + 2, y: y + 4), withAttributes: hA)
                "Nach".draw(at: CGPoint(x: cNach + 2, y: y + 4), withAttributes: hA)
                "Kunde".draw(at: CGPoint(x: cKunde + 2, y: y + 4), withAttributes: hA)
                "Anlass / Zweck".draw(at: CGPoint(x: cZweck + 2, y: y + 4), withAttributes: hA)
                "Km-Stand Start".draw(at: CGPoint(x: cKmStart + 2, y: y + 4), withAttributes: hA)
                "Km-Stand Ende".draw(at: CGPoint(x: cKmEnde + 2, y: y + 4), withAttributes: hA)
                "Km".draw(at: CGPoint(x: cKm + 2, y: y + 4), withAttributes: hA)
                "Art".draw(at: CGPoint(x: cArt + 2, y: y + 4), withAttributes: hA)
                "Erfasst am".draw(at: CGPoint(x: cErfasst + 2, y: y + 4), withAttributes: hA)
                y += 22
                rowIdx = 0
            }

            func drawPageHeader() {
                accent.withAlphaComponent(0.06).setFill()
                UIBezierPath(rect: CGRect(x: 0, y: 0, width: pageWidth, height: 32)).fill()
                "Elektronisches Fahrtenbuch".draw(at: CGPoint(x: margin, y: 9), withAttributes: a(.boldSystemFont(ofSize: 11), accent))
                let dateStr = Date().formatted(date: .abbreviated, time: .omitted)
                let right = "Erstellt: \(dateStr)"
                let sz = (right as NSString).size(withAttributes: a(.systemFont(ofSize: 9), textSec))
                right.draw(at: CGPoint(x: pageWidth - margin - sz.width, y: 11), withAttributes: a(.systemFont(ofSize: 9), textSec))
            }

            func newPage() {
                drawPageFooter()
                ctx.beginPage()
                pageNum += 1
                y = margin
                drawPageHeader()
                y += 36
                drawTableHeader()
            }

            func newPageIfNeeded(needed: CGFloat) {
                if y + needed > pageHeight - margin - 20 { newPage() }
            }

            func drawTripRow(_ trip: Trip) {
                let addrFont = UIFont.systemFont(ofSize: 7.0)
                let opts: NSStringDrawingOptions = [.usesLineFragmentOrigin, .usesFontLeading]
                let fromH = (trip.from as NSString).boundingRect(with: CGSize(width: wVon - 4, height: .greatestFiniteMagnitude), options: opts, attributes: [.font: addrFont], context: nil).height
                let toH   = (trip.to as NSString).boundingRect(with: CGSize(width: wNach - 4, height: .greatestFiniteMagnitude), options: opts, attributes: [.font: addrFont], context: nil).height
                let kundeH = (trip.kunde as NSString).boundingRect(with: CGSize(width: wKunde - 4, height: .greatestFiniteMagnitude), options: opts, attributes: [.font: addrFont], context: nil).height

                var zweckLines: [String] = trip.purpose.isEmpty ? [] : [trip.purpose]
                if let reason = trip.odometerGapReason { zweckLines.append("Lücke: \(reason)") }
                if store.wasCreatedLate(trip) { zweckLines.append("[Nachtrag > 7 Tage]") }
                if trip.isStorno { zweckLines.append("[STORNIERT]") }
                if trip.art == .gemischt {
                    let reasonSuffix = trip.mixedTripReason.map { ": \($0)" } ?? ""
                    zweckLines.append(String(format: "Aufgeteilt: %.1f km geschäftlich / %.1f km privat%@", trip.businessKm, trip.privateKm, reasonSuffix))
                }
                let zweckText = zweckLines.joined(separator: "\n")
                let zweckH = (zweckText as NSString).boundingRect(with: CGSize(width: wZweck - 4, height: .greatestFiniteMagnitude), options: opts, attributes: [.font: UIFont.systemFont(ofSize: 6.5)], context: nil).height

                let effectiveRowH = max(max(fromH, toH, kundeH) + 6, zweckH + 6, 20)
                newPageIfNeeded(needed: effectiveRowH + 1)
                if rowIdx % 2 == 0 {
                    rowEven.setFill()
                    UIBezierPath(rect: CGRect(x: margin, y: y, width: tableW, height: effectiveRowH)).fill()
                }

                let rAs = a(.systemFont(ofSize: 7.0), textSec, strikethrough: trip.isStorno)
                let rAp = a(.systemFont(ofSize: 7.0), textPri, strikethrough: trip.isStorno)

                dfDate.string(from: trip.date).draw(in: CGRect(x: cDatum + 2, y: y + 3, width: 44, height: effectiveRowH), withAttributes: rAs)
                trip.from.draw(in: CGRect(x: cVon + 2, y: y + 3, width: wVon - 4, height: effectiveRowH), withAttributes: rAp)
                trip.to.draw(in: CGRect(x: cNach + 2, y: y + 3, width: wNach - 4, height: effectiveRowH), withAttributes: rAp)
                trip.kunde.draw(in: CGRect(x: cKunde + 2, y: y + 3, width: wKunde - 4, height: effectiveRowH), withAttributes: rAs)
                zweckText.draw(in: CGRect(x: cZweck + 2, y: y + 3, width: wZweck - 4, height: effectiveRowH - 4), withAttributes: a(.systemFont(ofSize: 6.5), textSec, strikethrough: trip.isStorno))

                let kmStartStr = trip.odometerStart.map { String(Int($0)) } ?? "–"
                let kmEndeStr  = trip.odometerEnd.map { String(Int($0)) } ?? "–"
                kmStartStr.draw(at: CGPoint(x: cKmStart + 2, y: y + 3), withAttributes: rAs)
                kmEndeStr.draw(at: CGPoint(x: cKmEnde + 2, y: y + 3), withAttributes: rAs)
                String(format: "%.1f", trip.km).draw(at: CGPoint(x: cKm + 2, y: y + 3), withAttributes: rAp)
                trip.artLabel.draw(in: CGRect(x: cArt + 2, y: y + 3, width: 78, height: effectiveRowH), withAttributes: rAs)

                let erfasstStr = store.creationTimestamp(for: trip).map { dfStamp.string(from: $0) } ?? "–"
                erfasstStr.draw(in: CGRect(x: cErfasst + 2, y: y + 3, width: 104, height: effectiveRowH), withAttributes: rAs)

                UIColor(red: 0.85, green: 0.85, blue: 0.87, alpha: 1).setStroke()
                let line = UIBezierPath()
                line.move(to: CGPoint(x: margin, y: y + effectiveRowH))
                line.addLine(to: CGPoint(x: pageWidth - margin, y: y + effectiveRowH))
                line.lineWidth = 0.3; line.stroke()

                y += effectiveRowH
                rowIdx += 1
            }

            // ── Kopf ─────────────────────────────────────────────────────────
            accent.setFill()
            let headerHasProfile = !store.profilName.isEmpty || !store.profilKennzeichen.isEmpty
            let headerH: CGFloat = headerHasProfile ? 62 : 46
            UIBezierPath(roundedRect: CGRect(x: margin, y: y, width: tableW, height: headerH), cornerRadius: 8).fill()
            "Elektronisches Fahrtenbuch".draw(at: CGPoint(x: margin + 16, y: y + 10), withAttributes: a(.boldSystemFont(ofSize: 18), .white))
            "Zeitraum: \(zeitraum)  ·  \(sortedTrips.count) Fahrten  ·  \(String(format: "%.1f", businessKm)) km geschäftlich  ·  \(String(format: "%.1f", privateKm)) km privat"
                .draw(at: CGPoint(x: margin + 16, y: y + 32), withAttributes: a(.systemFont(ofSize: 9.5), UIColor.white.withAlphaComponent(0.85)))
            if headerHasProfile {
                var profilParts: [String] = []
                if !store.profilName.isEmpty        { profilParts.append(store.profilName) }
                if !store.profilKennzeichen.isEmpty { profilParts.append("Kfz: \(store.profilKennzeichen)") }
                profilParts.joined(separator: "  ·  ")
                    .draw(at: CGPoint(x: margin + 16, y: y + 46), withAttributes: a(.systemFont(ofSize: 9), UIColor.white.withAlphaComponent(0.8)))
            }
            y += headerH + 12

            drawTableHeader()
            for trip in sortedTrips { drawTripRow(trip) }

            // ── Anhang: Änderungsprotokoll (nur Fahrten-Einträge) ──────────────
            let tripLog = store.changeLog.filter { $0.entityType == .trip }.sorted { $0.timestamp < $1.timestamp }
            if store.fahrtenbuchModusEnabled && !tripLog.isEmpty {
                newPageIfNeeded(needed: 60)
                y += 20
                "Anhang: Änderungsprotokoll (Fahrten)".draw(at: CGPoint(x: margin, y: y), withAttributes: a(.boldSystemFont(ofSize: 11), accent))
                y += 16
                ("Vollständiges, unveränderliches Protokoll aller Anlagen, Änderungen und Stornierungen der oben "
                 + "aufgeführten Fahrten (\(tripLog.count) Einträge seit \(dfDate.string(from: tripLog.first!.timestamp))). "
                 + "Jeder Eintrag ist per Hash mit dem vorherigen verkettet und geräteseitig signiert – eine nachträgliche "
                 + "Manipulation der gespeicherten Historie wäre dadurch an einer gebrochenen Kette erkennbar.")
                    .draw(in: CGRect(x: margin, y: y, width: tableW, height: 26), withAttributes: a(.systemFont(ofSize: 7.5), textSec))
                y += 30

                let integrity = store.verifyChangeLogIntegrity()
                let integrityLine = integrity.isValid
                    ? "Automatische Prüfung bei Erstellung dieses Dokuments: ✓ Kette und Signaturen unverändert (\(integrity.totalEntries) Einträge gesamt)."
                    : "⚠️ Automatische Prüfung bei Erstellung dieses Dokuments: Kette unterbrochen ab Eintrag #\(integrity.brokenAtSeq ?? 0) – Historie ab hier nicht mehr lückenlos nachweisbar!"
                integrityLine.draw(
                    in: CGRect(x: margin, y: y, width: tableW, height: 16),
                    withAttributes: a(.boldSystemFont(ofSize: 7.5), integrity.isValid ? textSec : .systemRed)
                )
                y += 18

                for entry in tripLog {
                    newPageIfNeeded(needed: 12)
                    let changeLabel: String
                    switch entry.changeType {
                    case .created: changeLabel = "angelegt"
                    case .updated: changeLabel = "geändert"
                    case .deleted: changeLabel = "storniert/gelöscht"
                    case .rollbackDetected: changeLabel = "ROLLBACK ERKANNT"
                    }
                    var line = "#\(entry.seq) · \(dfStamp.string(from: entry.timestamp))  ·  Fahrt  ·  \(changeLabel)  ·  ID \(entry.entityID.uuidString.prefix(8))…"
                    let tsaCount = [entry.tsaTokenBase64, entry.tsaTokenBase64DFN].compactMap { $0 }.count
                    line += "  ·  TSA \(tsaCount)/2"
                    if let reason = entry.changeReason, !reason.isEmpty { line += "  ·  Grund: \(reason)" }
                    line.draw(at: CGPoint(x: margin, y: y), withAttributes: a(.systemFont(ofSize: 7), textSec))
                    y += 11
                    let diff = entry.fieldDiffLines
                    if !diff.isEmpty {
                        newPageIfNeeded(needed: 10)
                        "     ↳ \(diff.joined(separator: "  |  "))"
                            .draw(at: CGPoint(x: margin, y: y), withAttributes: a(.systemFont(ofSize: 6.5), textSec))
                        y += 10
                    }
                }
                y += 6
                "Letzter Ketten-Hash: \(tripLog.last!.hash)".draw(at: CGPoint(x: margin, y: y), withAttributes: a(.systemFont(ofSize: 6.5), textSec))
                y += 10
            }

            drawPageFooter()
        }

        return data
    }
}

// MARK: - PDF Vorschau View
struct PDFPreviewView: View {
    let pdfData: Data
    let filename: String
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            PDFKitView(data: pdfData)
                .ignoresSafeArea(edges: .bottom)
                .navigationTitle(filename)
                .navigationBarTitleDisplayMode(.inline)
                .toolbar {
                    ToolbarItem(placement: .cancellationAction) {
                        Button("Schließen") { dismiss() }
                    }
                    ToolbarItem(placement: .confirmationAction) {
                        ShareLink(
                            item: pdfFileURL(data: pdfData, name: filename),
                            preview: SharePreview(filename, image: Image(systemName: "doc.richtext"))
                        ) {
                            Label("Teilen / Exportieren", systemImage: "square.and.arrow.up")
                        }
                    }
                }
        }
    }

    private func pdfFileURL(data: Data, name: String) -> URL {
        let url = FileManager.default.temporaryDirectory.appendingPathComponent(name)
        try? data.write(to: url)
        return url
    }
}

// MARK: - PDFKit View Wrapper
struct PDFKitView: UIViewRepresentable {
    let data: Data

    func makeUIView(context: Context) -> PDFView {
        let pdfView = PDFView()
        pdfView.autoScales = true
        pdfView.displayMode = .singlePageContinuous
        pdfView.displayDirection = .vertical
        pdfView.backgroundColor = .white
        // Asynchron laden: Sheet ist beim makeUIView-Aufruf noch nicht vollständig
        // präsentiert → synchrones Setzen des Dokuments kann ein schwarzes Frame erzeugen
        DispatchQueue.main.async {
            pdfView.document = PDFDocument(data: data)
        }
        return pdfView
    }

    func updateUIView(_ pdfView: PDFView, context: Context) {
        // Nur neu setzen wenn sich das Dokument wirklich geändert hat
        if pdfView.document == nil {
            pdfView.document = PDFDocument(data: data)
        }
    }
}

// MARK: - CSV Vorschau View
struct CSVPreviewView: View {
    let content: String
    let filename: String
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            ScrollView([.horizontal, .vertical]) {
                Text(content)
                    .font(.system(.footnote, design: .monospaced))
                    .padding()
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
            .navigationTitle(filename)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Schließen") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    ShareLink(
                        item: csvFileURL(content: content, name: filename),
                        preview: SharePreview(filename, image: Image(systemName: "tablecells"))
                    ) {
                        Label("Teilen / Exportieren", systemImage: "square.and.arrow.up")
                    }
                }
            }
        }
    }

    private func csvFileURL(content: String, name: String) -> URL {
        let url = FileManager.default.temporaryDirectory.appendingPathComponent(name)
        try? content.write(to: url, atomically: true, encoding: .utf8)
        return url
    }
}

// MARK: - CSV Export
struct CSVExportService {
    static func generate(
        store: DataStore,
        trips: [Trip],
        meals: [MealEntry],
        hotels: [HotelEntry],
        vehicleCosts: [VehicleCost],
        reiseSpesen: [ReiseSpese],
        privateExpenses: [PrivateExpense]
    ) -> String {
        var csv = "Datum;Kategorie;Von;Nach;Kilometer;Spritpreis €/L;Verbrauch L/100km;Verbrauchte Liter;Erstattung €;Notiz\n"

        // Fahrten
        for trip in trips.sorted(by: { $0.date > $1.date }) {
            let from = PDFExportService.cityOnly(from: trip.from)
            let to   = PDFExportService.cityOnly(from: trip.to)
            // Nur der geschäftliche Kilometeranteil ist erstattungsfähig (§ 9 EStG) – bei
            // gemischten Fahrten also nicht die volle Strecke, siehe Trip.businessKm.
            let erstattung = trip.isStorno ? 0 : trip.businessKm * store.kmRate
            let spritpreis = trip.fuelPricePerLiter.map { String(format: "%.3f", $0) } ?? ""
            let verbrauch  = trip.fuelConsumption.map { String(format: "%.1f", $0) } ?? ""
            let liter: String
            if let cons = trip.fuelConsumption, let preis = trip.fuelPricePerLiter, cons > 0, preis > 0 {
                liter = String(format: "%.2f", (trip.km / 100.0) * cons)
            } else { liter = "" }
            let date = trip.date.formatted(date: .numeric, time: .omitted)
            var notiz = trip.art == .geschaeftlich ? trip.note : "\(trip.artLabel)"
            if trip.art != .geschaeftlich && !trip.note.isEmpty { notiz += " – \(trip.note)" }
            if trip.art == .gemischt {
                let reasonSuffix = trip.mixedTripReason.map { ": \($0)" } ?? ""
                notiz += String(format: " [%.1f km geschäftlich / %.1f km privat%@]", trip.businessKm, trip.privateKm, reasonSuffix)
            }
            if let route = trip.routeCoordinatesEncoded {
                notiz += " [Route: \(route.split(separator: ";").count) GPS-Punkte]"
            }
            if let reason = trip.odometerGapReason { notiz += " [Lücke: \(reason)]" }
            if store.wasCreatedLate(trip) { notiz += " [Nachtrag > 7 Tage]" }
            if trip.isStorno { notiz += " [STORNIERT]" }
            csv += "\(date);Fahrt;\(from);\(to);\(String(format: "%.1f", trip.km));\(spritpreis);\(verbrauch);\(liter);\(String(format: "%.2f", erstattung));\(notiz)\n"
        }

        // Verpflegung
        for meal in meals.sorted(by: { $0.date > $1.date }) {
            let amt = store.effectiveAllowance(for: meal)
            let date = meal.date.formatted(date: .numeric, time: .omitted)
            csv += "\(date);Verpflegung;\(meal.region.localizedName);;;;;;;;\(String(format: "%.2f", amt));\(meal.note)\n"
        }

        // Hotels
        for hotel in hotels.sorted(by: { $0.date > $1.date }) {
            let amt = hotel.amount(flat: store.hotelFlat)
            let date = hotel.date.formatted(date: .numeric, time: .omitted)
            csv += "\(date);Hotel;\(hotel.city);\(hotel.hotelName);;;;;;;\(String(format: "%.2f", amt));\n"
        }

        // KFZ-Kosten
        for cost in vehicleCosts.sorted(by: { $0.date > $1.date }) {
            let date = cost.date.formatted(date: .numeric, time: .omitted)
            csv += "\(date);KFZ-Kosten;\(cost.category.localizedName);\(cost.title);;;;;;;\(String(format: "%.2f", cost.amount));\(cost.note)\n"
        }

        // Reisespesen
        for spese in reiseSpesen.sorted(by: { $0.date > $1.date }) {
            let date = spese.date.formatted(date: .numeric, time: .omitted)
            csv += "\(date);Reisespesen;\(spese.kategorie.localizedName);\(spese.title);;;;;;;\(String(format: "%.2f", spese.amount));\(spese.note)\n"
        }

        // Private Ausgaben
        for exp in privateExpenses.sorted(by: { $0.date > $1.date }) {
            let date = exp.date.formatted(date: .numeric, time: .omitted)
            csv += "\(date);Privat;;\(exp.title);;;;;;;\(String(format: "%.2f", exp.amount));\(exp.note)\n"
        }

        // Änderungsprotokoll (Fahrtenbuchmodus) – analog zum Anhang im PDF-Export, damit das
        // CSV-Format ebenfalls als geschlossene, vollständige Datei gültig ist. Enthält alle
        // Felder, die für eine von der App unabhängige Prüfung der Hashkette nötig sind:
        // vorheriger Hash (nicht nur aus der Zeilenreihenfolge ableitbar), volle Signatur,
        // öffentlicher Schlüssel und die vollständigen TSA-Zeitstempel-Tokens statt nur eines
        // „vorhanden/fehlt"-Vermerks.
        if store.fahrtenbuchModusEnabled && !store.changeLog.isEmpty {
            let sortedLog = store.changeLog.sorted { $0.timestamp < $1.timestamp }
            let columns = [
                "Seq", "Zeitstempel", "Typ", "Entität-ID", "Änderungsart", "Geänderte Felder (vorher → nachher)",
                "Vorheriger Hash", "Hash", "Geräte-Signatur", "Öffentlicher Schlüssel",
                "TSA-Zeitstempel (freetsa.org)", "TSA-Zeitstempel (DFN)", "Grund"
            ]
            csv += "\n\nÄnderungsprotokoll (Fahrtenbuchmodus)\n"
            csv += columns.joined(separator: ";") + "\n"
            let df = DateFormatter()
            df.locale = Locale(identifier: "de_DE"); df.dateFormat = "dd.MM.yyyy HH:mm"
            for entry in sortedLog {
                let changeLabel: String
                switch entry.changeType {
                case .created: changeLabel = "angelegt"
                case .updated: changeLabel = "geändert"
                case .deleted: changeLabel = "gelöscht"
                case .rollbackDetected: changeLabel = "ROLLBACK ERKANNT"
                }
                let row = [
                    "\(entry.seq)", df.string(from: entry.timestamp), entry.entityType.rawValue,
                    String(entry.entityID.uuidString.prefix(8)), changeLabel,
                    entry.fieldDiffLines.joined(separator: " | "), entry.previousHash,
                    entry.hash, entry.deviceSignature, entry.devicePublicKey,
                    entry.tsaTokenBase64 ?? "", entry.tsaTokenBase64DFN ?? "",
                    entry.changeReason ?? ""
                ]
                csv += row.joined(separator: ";") + "\n"
            }
            var footer = Array(repeating: "", count: columns.count)
            footer[0] = "Letzter Ketten-Hash"
            footer[7] = sortedLog.last!.hash
            csv += footer.joined(separator: ";") + "\n"
        }

        return csv
    }

    // MARK: - Eigenständiger Fahrtenbuch-Export (nur Fahrten, ohne Euro-Beträge)
    static func generateFahrtenbuch(store: DataStore, trips: [Trip]) -> String {
        var csv = "Datum;Von;Nach;Kunde;Anlass/Zweck;Km-Stand Start;Km-Stand Ende;Km;Art;Erfasst am\n"
        let dfStamp = DateFormatter()
        dfStamp.locale = Locale(identifier: "de_DE"); dfStamp.dateFormat = "dd.MM.yyyy HH:mm"

        for trip in trips.sorted(by: { $0.date < $1.date }) {
            let date = trip.date.formatted(date: .numeric, time: .omitted)
            let kmStart = trip.odometerStart.map { String(Int($0)) } ?? ""
            let kmEnde  = trip.odometerEnd.map { String(Int($0)) } ?? ""
            var zweck = trip.purpose
            if let reason = trip.odometerGapReason { zweck += " [Lücke: \(reason)]" }
            if store.wasCreatedLate(trip) { zweck += " [Nachtrag > 7 Tage]" }
            if trip.isStorno { zweck += " [STORNIERT]" }
            if trip.art == .gemischt {
                let reasonSuffix = trip.mixedTripReason.map { ": \($0)" } ?? ""
                zweck += String(format: " [%.1f km geschäftlich / %.1f km privat%@]", trip.businessKm, trip.privateKm, reasonSuffix)
            }
            let erfasst = store.creationTimestamp(for: trip).map { dfStamp.string(from: $0) } ?? ""
            csv += "\(date);\(trip.from);\(trip.to);\(trip.kunde);\(zweck);\(kmStart);\(kmEnde);\(String(format: "%.1f", trip.km));\(trip.artLabel);\(erfasst)\n"
        }

        let tripLog = store.changeLog.filter { $0.entityType == .trip }.sorted { $0.timestamp < $1.timestamp }
        if store.fahrtenbuchModusEnabled && !tripLog.isEmpty {
            let integrity = store.verifyChangeLogIntegrity()
            csv += "\n\nÄnderungsprotokoll (Fahrten)\n"
            csv += integrity.isValid
                ? "Automatische Prüfung bei Erstellung dieses Dokuments: Kette und Signaturen unverändert (\(integrity.totalEntries) Einträge gesamt)\n"
                : "ACHTUNG – Automatische Prüfung bei Erstellung dieses Dokuments: Kette unterbrochen ab Eintrag #\(integrity.brokenAtSeq ?? 0)\n"
            // Vorheriger Hash und die vollständigen TSA-Tokens (statt nur „vorhanden/fehlt")
            // sind enthalten, damit sich die Kette auch ohne die App selbst prüfen lässt.
            let columns = [
                "Seq", "Zeitstempel", "Änderungsart", "Entität-ID", "Geänderte Felder (vorher → nachher)",
                "Vorheriger Hash", "Hash", "Geräte-Signatur", "Öffentlicher Schlüssel",
                "TSA-Zeitstempel (freetsa.org)", "TSA-Zeitstempel (DFN)", "Grund"
            ]
            csv += columns.joined(separator: ";") + "\n"
            for entry in tripLog {
                let changeLabel: String
                switch entry.changeType {
                case .created: changeLabel = "angelegt"
                case .updated: changeLabel = "geändert"
                case .deleted: changeLabel = "storniert/gelöscht"
                case .rollbackDetected: changeLabel = "ROLLBACK ERKANNT"
                }
                let row = [
                    "\(entry.seq)", dfStamp.string(from: entry.timestamp), changeLabel,
                    String(entry.entityID.uuidString.prefix(8)), entry.fieldDiffLines.joined(separator: " | "),
                    entry.previousHash, entry.hash, entry.deviceSignature, entry.devicePublicKey,
                    entry.tsaTokenBase64 ?? "", entry.tsaTokenBase64DFN ?? "",
                    entry.changeReason ?? ""
                ]
                csv += row.joined(separator: ";") + "\n"
            }
            var footer = Array(repeating: "", count: columns.count)
            footer[0] = "Letzter Ketten-Hash"
            footer[6] = tripLog.last!.hash
            csv += footer.joined(separator: ";") + "\n"
        }

        return csv
    }

    static func fileURL(content: String, zeitraum: String) -> URL {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd"
        let name = "Fahrtkosten_\(zeitraum)_\(formatter.string(from: Date())).csv"
        let url = FileManager.default.temporaryDirectory.appendingPathComponent(name)
        try? content.write(to: url, atomically: true, encoding: .utf8)
        return url
    }

    static func fahrtenbuchFileURL(content: String, zeitraum: String) -> URL {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd"
        let name = "Fahrtenbuch_\(zeitraum)_\(formatter.string(from: Date())).csv"
        let url = FileManager.default.temporaryDirectory.appendingPathComponent(name)
        try? content.write(to: url, atomically: true, encoding: .utf8)
        return url
    }
}
