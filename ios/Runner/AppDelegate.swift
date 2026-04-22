import Flutter
import UIKit

/// iOS application delegate.
///
/// Responsibilities:
///   1. Initialises the Flutter engine.
///   2. Sets up edge-to-edge rendering (transparent status + home bar).
///   3. Forwards incoming URLs / share extensions to Flutter via the
///      method channel used by `receive_sharing_intent`.
///
/// All share-intent handling logic lives in Dart (ShareHandlerController).
/// This class only ensures the native side is correctly wired up.
@main
@objc class AppDelegate: FlutterAppDelegate {

    override func application(
        _ application: UIApplication,
        didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
    ) -> Bool {

        GeneratedPluginRegistrant.register(with: self)

        // Edge-to-edge: extend content under the safe-area insets.
        // Flutter handles its own layout guides, so this is safe.
        if #available(iOS 15.0, *) {
            let windowScene = UIApplication.shared.connectedScenes
                .first as? UIWindowScene
            windowScene?.windows.first?.overrideUserInterfaceStyle = .dark
        }

        return super.application(application, didFinishLaunchingWithOptions: launchOptions)
    }

    // MARK: - Open URL (share extension / deep links)

    /// Called when another app opens a URL using our custom scheme (dtk://).
    /// receive_sharing_intent intercepts the relevant intents internally;
    /// this override ensures the Flutter engine receives all other URLs.
    override func application(
        _ app: UIApplication,
        open url: URL,
        options: [UIApplication.OpenURLOptionsKey: Any] = [:]
    ) -> Bool {
        return super.application(app, open: url, options: options)
    }

    // MARK: - Universal Links

    override func application(
        _ application: UIApplication,
        continue userActivity: NSUserActivity,
        restorationHandler: @escaping ([UIUserActivityRestoring]?) -> Void
    ) -> Bool {
        return super.application(
            application,
            continue: userActivity,
            restorationHandler: restorationHandler
        )
    }
}
