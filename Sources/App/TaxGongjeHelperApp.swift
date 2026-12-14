import Ads
import Data
import Domain
import FirebaseCore
import FirebaseCrashlytics
import Presentation
import SwiftUI

@main
struct TaxGongjeHelperApp: App {
    @State private var model = AppContainer.makeAppViewModel()
    @State private var ads = GoogleAdService()
    @State private var wasInBackground = false
    @Environment(\.scenePhase) private var scenePhase

    #if DEBUG
    /// `-disableAds` keeps ads and the tracking prompt out of App Store screenshots and previews.
    private static let adsDisabled = ProcessInfo.processInfo.arguments.contains("-disableAds")
    #else
    private static let adsDisabled = false
    #endif

    init() {
        Self.configureFirebase()
    }

    private static func configureFirebase() {
        guard Bundle.main.path(forResource: "GoogleService-Info", ofType: "plist") != nil else { return }
        FirebaseApp.configure()
        #if DEBUG
        Crashlytics.crashlytics().setCrashlyticsCollectionEnabled(false)
        #endif
    }

    var body: some Scene {
        WindowGroup {
            RootView()
                .environment(model)
                .environment(\.ads, ads)
                .task(id: model.hasCompletedOnboarding) {
                    guard model.hasCompletedOnboarding, !Self.adsDisabled else { return }
                    try? await Task.sleep(for: .seconds(1))
                    await ads.start()
                }
        }
        .onChange(of: scenePhase) { _, phase in
            switch phase {
            case .background:
                wasInBackground = true
            case .active where wasInBackground:
                wasInBackground = false
                ads.showOpeningIfAvailable()
                ads.reloadFailedNativeAds()
            default:
                break
            }
        }
    }
}
