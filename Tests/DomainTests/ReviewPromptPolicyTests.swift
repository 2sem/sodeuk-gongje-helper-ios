import XCTest
@testable import Domain

final class ReviewPromptPolicyTests: XCTestCase {
    let now = Date(timeIntervalSince1970: 1_800_000_000)

    private func policy(
        moments: Int = 2, launches: Int = 2, prompted: String? = nil, adAgo: TimeInterval? = nil
    ) -> ReviewPromptPolicy {
        ReviewPromptPolicy(
            valueMoments: moments,
            launches: launches,
            lastPromptedVersion: prompted,
            lastFullScreenAdAt: adAgo.map { now.addingTimeInterval(-$0) }
        )
    }

    func testRequestsWhenAllConditionsMet() {
        XCTAssertTrue(policy().shouldRequest(version: "1.0.0", refund: 100_000, now: now))
    }

    func testNotOnFirstLaunch() {
        XCTAssertFalse(policy(launches: 1).shouldRequest(version: "1.0.0", refund: 100_000, now: now))
    }

    func testNeedsTwoValueMoments() {
        XCTAssertFalse(policy(moments: 1).shouldRequest(version: "1.0.0", refund: 100_000, now: now))
    }

    func testOncePerVersion() {
        XCTAssertFalse(policy(prompted: "1.0.0").shouldRequest(version: "1.0.0", refund: 100_000, now: now))
        XCTAssertTrue(policy(prompted: "1.0.0").shouldRequest(version: "1.1.0", refund: 100_000, now: now))
    }

    func testNotWhenUserOwesTax() {
        XCTAssertFalse(policy().shouldRequest(version: "1.0.0", refund: 0, now: now))
        XCTAssertFalse(policy().shouldRequest(version: "1.0.0", refund: -50_000, now: now))
    }

    func testNotRightAfterFullScreenAd() {
        XCTAssertFalse(policy(adAgo: 10).shouldRequest(version: "1.0.0", refund: 100_000, now: now))
        XCTAssertTrue(policy(adAgo: 120).shouldRequest(version: "1.0.0", refund: 100_000, now: now))
    }
}
