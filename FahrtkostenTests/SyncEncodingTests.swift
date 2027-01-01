import XCTest
@testable import Fahrtkosten

/// Bugreport 2027-01-01: Der Schutz gegen die iCloud-Sendeschleife vergleicht Bytes. Dieselbe
/// Liste muss deshalb immer gleich kodiert werden.
@MainActor
final class SyncEncodingTests: XCTestCase {
    func testSameListAlwaysEncodesToSameBytes() throws {
        let trips = (0..<50).map { Trip(from: "A\($0)", to: "B", date: Date(timeIntervalSince1970: 1_798_000_000), km: 5, note: "n") }
        let first = try DataStore.stableEncoder.encode(trips)
        for _ in 0..<20 { XCTAssertEqual(try DataStore.stableEncoder.encode(trips), first) }
    }
}
