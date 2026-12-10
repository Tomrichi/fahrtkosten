import XCTest
@testable import Fahrtkosten

/// Deckt das Grandfathering für den Fahrtenbuchmodus ab: Pro-Käufer vor dem Stichtag
/// (21.12.2026) behalten ihn, alle anderen brauchen ein aktives Fahrtenbuch-Plus-Abo.
/// ProManager.fahrtenbuchAccessGranted(hasSubscription:proPurchaseDate:) ist bewusst eine
/// reine Funktion, damit sie ohne StoreKit testbar ist.
final class FahrtenbuchPlusAccessTests: XCTestCase {

    private let beforeCutoff = ISO8601DateFormatter().date(from: "2026-12-01T00:00:00Z")!
    private let afterCutoff  = ISO8601DateFormatter().date(from: "2026-12-22T00:00:00Z")!

    func testActiveSubscriptionGrantsAccessRegardlessOfProDate() {
        XCTAssertTrue(ProManager.fahrtenbuchAccessGranted(hasSubscription: true, proPurchaseDate: nil))
        XCTAssertTrue(ProManager.fahrtenbuchAccessGranted(hasSubscription: true, proPurchaseDate: afterCutoff))
    }

    func testProPurchasedBeforeCutoffGrantsAccessWithoutSubscription() {
        XCTAssertTrue(ProManager.fahrtenbuchAccessGranted(hasSubscription: false, proPurchaseDate: beforeCutoff))
    }

    func testProPurchasedAfterCutoffWithoutSubscriptionDeniesAccess() {
        XCTAssertFalse(ProManager.fahrtenbuchAccessGranted(hasSubscription: false, proPurchaseDate: afterCutoff))
    }

    func testNoProAndNoSubscriptionDeniesAccess() {
        XCTAssertFalse(ProManager.fahrtenbuchAccessGranted(hasSubscription: false, proPurchaseDate: nil))
    }
}
