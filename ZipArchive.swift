import Foundation

/// Minimaler ZIP-Writer/-Reader (nur "store", also ohne Kompression – ausreichend, da die
/// JPEGs selbst schon komprimiert sind und die Backup-JSON klein bleibt). Kein Fremdcode/keine
/// SPM-Abhängigkeit, damit das Projekt wie bisher ohne externe Pakete auskommt. Das Format ist
/// Standard-ZIP (lokale Dateiheader + zentrales Verzeichnis + EOCD) und damit mit jedem
/// gängigen Entpacker (auch außerhalb der App) les- und kompatibel zur Android-Version, die
/// ebenfalls ohne Kompression ("store") schreibt.
enum ZipArchive {

    struct Entry {
        let name: String
        let data: Data
    }

    // MARK: - Schreiben

    static func create(entries: [Entry]) -> Data {
        var body = Data()
        var centralDirectory = Data()
        var offset: UInt32 = 0

        for entry in entries {
            let nameData = Data(entry.name.utf8)
            let crc = crc32(entry.data)
            let size = UInt32(entry.data.count)

            var localHeader = Data()
            localHeader.append(le32(0x04034b50))
            localHeader.append(le16(20))               // version needed
            localHeader.append(le16(0))                 // flags
            localHeader.append(le16(0))                 // method: store
            localHeader.append(le16(0))                 // mod time
            localHeader.append(le16(0x21))               // mod date (1980-01-01, gültiger DOS-Mindestwert)
            localHeader.append(le32(crc))
            localHeader.append(le32(size))               // compressed size
            localHeader.append(le32(size))               // uncompressed size
            localHeader.append(le16(UInt16(nameData.count)))
            localHeader.append(le16(0))                  // extra field length

            body.append(localHeader)
            body.append(nameData)
            body.append(entry.data)

            var centralEntry = Data()
            centralEntry.append(le32(0x02014b50))
            centralEntry.append(le16(20))                // version made by
            centralEntry.append(le16(20))                // version needed
            centralEntry.append(le16(0))                 // flags
            centralEntry.append(le16(0))                 // method: store
            centralEntry.append(le16(0))                 // mod time
            centralEntry.append(le16(0x21))
            centralEntry.append(le32(crc))
            centralEntry.append(le32(size))
            centralEntry.append(le32(size))
            centralEntry.append(le16(UInt16(nameData.count)))
            centralEntry.append(le16(0))                 // extra field length
            centralEntry.append(le16(0))                 // comment length
            centralEntry.append(le16(0))                 // disk number start
            centralEntry.append(le16(0))                 // internal attributes
            centralEntry.append(le32(0))                 // external attributes
            centralEntry.append(le32(offset))            // relative offset of local header
            centralEntry.append(nameData)

            centralDirectory.append(centralEntry)
            offset += UInt32(localHeader.count + nameData.count + entry.data.count)
        }

        var eocd = Data()
        eocd.append(le32(0x06054b50))
        eocd.append(le16(0))                             // disk number
        eocd.append(le16(0))                             // disk where CD starts
        eocd.append(le16(UInt16(entries.count)))          // records on this disk
        eocd.append(le16(UInt16(entries.count)))          // total records
        eocd.append(le32(UInt32(centralDirectory.count))) // size of CD
        eocd.append(le32(offset))                         // offset of CD
        eocd.append(le16(0))                              // comment length

        return body + centralDirectory + eocd
    }

    // MARK: - Lesen

    /// Liefert die enthaltenen Dateien als [Dateiname: Rohdaten]. Unterstützt nur "store"
    /// (Methode 0) – ausreichend, solange sowohl iOS als auch Android beim Erstellen
    /// ausschließlich ohne Kompression schreiben (siehe oben).
    static func read(_ data: Data) -> [String: Data]? {
        guard data.count >= 22 else { return nil }
        // EOCD-Signatur vom Ende her suchen (Kommentar-Feld ist bei uns immer leer, daher
        // steht sie exakt an fester Position – trotzdem defensiv rückwärts suchen).
        let eocdSig = le32(0x06054b50)
        var eocdStart: Int?
        var i = data.count - 22
        while i >= 0 {
            if data[data.startIndex + i ..< data.startIndex + i + 4] == eocdSig {
                eocdStart = i
                break
            }
            i -= 1
        }
        guard let eocdStart else { return nil }
        let eocd = data.subdata(in: data.startIndex + eocdStart ..< data.endIndex)
        let totalEntries = Int(readLE16(eocd, 10))
        let cdOffset = Int(readLE32(eocd, 16))

        var result: [String: Data] = [:]
        var cursor = data.startIndex + cdOffset
        for _ in 0..<totalEntries {
            guard cursor + 46 <= data.endIndex else { return nil }
            let header = data.subdata(in: cursor ..< cursor + 46)
            guard readLE32(header, 0) == 0x02014b50 else { return nil }
            let compSize = Int(readLE32(header, 20))
            let nameLen = Int(readLE16(header, 28))
            let extraLen = Int(readLE16(header, 30))
            let commentLen = Int(readLE16(header, 32))
            let localOffset = Int(readLE32(header, 42))
            let nameData = data.subdata(in: cursor + 46 ..< cursor + 46 + nameLen)
            guard let name = String(data: nameData, encoding: .utf8) else { return nil }

            // Lokalen Header überspringen, um an die eigentlichen Daten zu kommen.
            let localStart = data.startIndex + localOffset
            guard localStart + 30 <= data.endIndex else { return nil }
            let localHeader = data.subdata(in: localStart ..< localStart + 30)
            let localNameLen = Int(readLE16(localHeader, 26))
            let localExtraLen = Int(readLE16(localHeader, 28))
            let dataStart = localStart + 30 + localNameLen + localExtraLen
            guard dataStart + compSize <= data.endIndex else { return nil }
            result[name] = data.subdata(in: dataStart ..< dataStart + compSize)

            cursor += 46 + nameLen + extraLen + commentLen
        }
        return result
    }

    // MARK: - Hilfsfunktionen

    private static func le16(_ v: UInt16) -> Data {
        Data([UInt8(v & 0xff), UInt8((v >> 8) & 0xff)])
    }
    private static func le32(_ v: UInt32) -> Data {
        Data([UInt8(v & 0xff), UInt8((v >> 8) & 0xff), UInt8((v >> 16) & 0xff), UInt8((v >> 24) & 0xff)])
    }
    private static func readLE16(_ d: Data, _ offset: Int) -> UInt16 {
        let base = d.startIndex + offset
        return UInt16(d[base]) | (UInt16(d[base + 1]) << 8)
    }
    private static func readLE32(_ d: Data, _ offset: Int) -> UInt32 {
        let base = d.startIndex + offset
        return UInt32(d[base]) | (UInt32(d[base + 1]) << 8) | (UInt32(d[base + 2]) << 16) | (UInt32(d[base + 3]) << 24)
    }

    private static let crcTable: [UInt32] = {
        (0...255).map { i -> UInt32 in
            var c = UInt32(i)
            for _ in 0..<8 {
                c = (c & 1 != 0) ? (0xEDB88320 ^ (c >> 1)) : (c >> 1)
            }
            return c
        }
    }()

    private static func crc32(_ data: Data) -> UInt32 {
        var crc: UInt32 = 0xFFFFFFFF
        for byte in data {
            let index = Int((crc ^ UInt32(byte)) & 0xFF)
            crc = crcTable[index] ^ (crc >> 8)
        }
        return crc ^ 0xFFFFFFFF
    }
}
