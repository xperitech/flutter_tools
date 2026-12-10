import Flutter
import UIKit

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate {
  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
    GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)
    if let registrar = engineBridge.pluginRegistry.registrar(forPlugin: "NativeAlert") {
      NativeAlert.register(with: registrar)
    }
  }
}

/// Shows update prompts as native `UIAlertController` alerts, which iOS 26+
/// draws with Liquid Glass. Called from `showUpdatePrompt` in `lib/main.dart`.
///
/// Method `show` takes `title`, `message`, `actions` (button labels),
/// `preferredAction`, optionally `cancelAction` (indexes into `actions`) and
/// optionally `rightToLeft` (`true` for Arabic text; mirrors the alert on
/// iOS 17+), and returns the index of the tapped button.
final class NativeAlert: NSObject, FlutterPlugin {
  private weak var registrar: FlutterPluginRegistrar?

  private init(registrar: FlutterPluginRegistrar) {
    self.registrar = registrar
  }

  static func register(with registrar: FlutterPluginRegistrar) {
    let channel = FlutterMethodChannel(
      name: "update_service_example/native_alert",
      binaryMessenger: registrar.messenger())
    registrar.addMethodCallDelegate(NativeAlert(registrar: registrar), channel: channel)
  }

  func handle(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
    guard call.method == "show",
      let args = call.arguments as? [String: Any],
      let labels = args["actions"] as? [String], !labels.isEmpty
    else {
      result(FlutterMethodNotImplemented)
      return
    }
    guard let presenter = topViewController() else {
      result(
        FlutterError(
          code: "no_view_controller", message: "Nothing to present the alert from",
          details: nil))
      return
    }

    let alert = UIAlertController(
      title: args["title"] as? String,
      message: args["message"] as? String,
      preferredStyle: .alert)
    let cancelIndex = args["cancelAction"] as? Int
    for (index, label) in labels.enumerated() {
      let action = UIAlertAction(
        title: label, style: index == cancelIndex ? .cancel : .default
      ) { _ in result(index) }
      alert.addAction(action)
      if index == args["preferredAction"] as? Int {
        alert.preferredAction = action
      }
    }
    // The text can be in another language than the app (Arabic in an
    // English app), so lay the alert out in the text's direction: this
    // mirrors the buttons. It needs iOS 17+ (`traitOverrides`); older iOS
    // keeps the app's direction, and the text itself still reads correctly.
    // UIKit aligns the title and message by the app's own localization, so
    // an app localized in Arabic gets them right-aligned too.
    if args["rightToLeft"] as? Bool == true {
      if #available(iOS 17.0, *) {
        alert.traitOverrides.layoutDirection = .rightToLeft
      }
    }
    presenter.present(alert, animated: true)
  }

  private func topViewController() -> UIViewController? {
    var top =
      registrar?.viewController
      ?? UIApplication.shared.connectedScenes
      .compactMap { ($0 as? UIWindowScene)?.keyWindow }
      .first?.rootViewController
    while let presented = top?.presentedViewController {
      top = presented
    }
    return top
  }
}
