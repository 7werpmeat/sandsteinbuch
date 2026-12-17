import Flutter
import UIKit

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate {
  private static let iconIds = ["wald", "elbe", "sand", "abend", "moos", "nacht", "beere", "granit"]

  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
    GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)

    let channel = FlutterMethodChannel(
      name: "de.sandsteinbuch.app/app_icon",
      binaryMessenger: engineBridge.pluginRegistry.registrar(forPlugin: "AppIconChannel")!.messenger())
    channel.setMethodCallHandler { call, result in
      guard call.method == "setIcon" else {
        result(FlutterMethodNotImplemented)
        return
      }
      guard let id = call.arguments as? String, AppDelegate.iconIds.contains(id) else {
        result(FlutterError(code: "bad_id", message: "Unknown icon id", details: nil))
        return
      }
      // "wald" is the primary icon, so it maps to nil.
      let name: String? = id == "wald" ? nil : "AppIcon-\(id)"
      let app = UIApplication.shared
      guard app.supportsAlternateIcons, app.alternateIconName != name else {
        result(nil)
        return
      }
      app.setAlternateIconName(name) { error in
        if let error = error {
          result(FlutterError(code: "set_failed", message: error.localizedDescription, details: nil))
        } else {
          result(nil)
        }
      }
    }
  }
}
