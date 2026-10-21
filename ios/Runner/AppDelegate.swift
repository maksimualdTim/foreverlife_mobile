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
    let messenger = engineBridge.applicationRegistrar.messenger()
    let links = FlutterMethodChannel(name: "foreverlife/links", binaryMessenger: messenger)
    links.setMethodCallHandler { call, result in
      guard call.method == "open", let value = call.arguments as? String,
            let url = URL(string: value), ["https", "http"].contains(url.scheme?.lowercased() ?? "") else {
        result(FlutterError(code: "INVALID_URL", message: "Invalid link.", details: nil)); return
      }
      UIApplication.shared.open(url, options: [:]) { opened in
        if opened { result(nil) } else { result(FlutterError(code: "OPEN_FAILED", message: "Could not open the link.", details: nil)) }
      }
    }
  }
}
