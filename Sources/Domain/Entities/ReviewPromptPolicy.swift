import Foundation

/// 앱 평가 요청 조건: 환급액을 여러 번 본 뒤, 첫 실행이 아니고, 전면 광고 직후가 아니며, 버전당 한 번.
public struct ReviewPromptPolicy: Equatable, Sendable {
    public static let requiredValueMoments = 2
    public static let requiredLaunches = 2
    public static let adCooldown: TimeInterval = 60

    public var valueMoments: Int
    public var launches: Int
    public var lastPromptedVersion: String?
    public var lastFullScreenAdAt: Date?

    public init(valueMoments: Int, launches: Int, lastPromptedVersion: String?, lastFullScreenAdAt: Date?) {
        self.valueMoments = valueMoments
        self.launches = launches
        self.lastPromptedVersion = lastPromptedVersion
        self.lastFullScreenAdAt = lastFullScreenAdAt
    }

    /// 돌려받는 돈이 있을 때만 물어봐요. 더 낼 돈이 나온 순간엔 좋은 평가를 기대하기 어려워요.
    public func shouldRequest(version: String, refund: Int, now: Date) -> Bool {
        guard lastPromptedVersion != version,
              launches >= Self.requiredLaunches,
              valueMoments >= Self.requiredValueMoments,
              refund > 0 else { return false }
        guard let ad = lastFullScreenAdAt else { return true }
        return now.timeIntervalSince(ad) >= Self.adCooldown
    }
}
