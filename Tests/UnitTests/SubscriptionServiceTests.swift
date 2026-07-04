import XCTest
@testable import FitCoach

final class SubscriptionServiceTests: XCTestCase {
    func testMockPurchaseUnlocksPro() async throws {
        let service = MockSubscriptionService()

        let result = try await service.purchase(productID: "fitcoach.pro.monthly")
        let entitlement = await service.currentEntitlement()

        XCTAssertEqual(result, .success)
        XCTAssertTrue(entitlement.isPro)
    }
}
