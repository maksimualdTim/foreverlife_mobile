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
      // A downloaded MITI material: the system share sheet (Quick Look, Files, other apps).
      if call.method == "openFile" {
        guard let path = call.arguments as? String, FileManager.default.fileExists(atPath: path),
              let root = UIApplication.shared.connectedScenes.compactMap({ $0 as? UIWindowScene })
                .flatMap({ $0.windows }).first(where: { $0.isKeyWindow })?.rootViewController else {
          result(FlutterError(code: "OPEN_FAILED", message: "Could not open the file.", details: nil)); return
        }
        var presenter = root
        while let presented = presenter.presentedViewController { presenter = presented }
        let sheet = UIActivityViewController(activityItems: [URL(fileURLWithPath: path)], applicationActivities: nil)
        sheet.popoverPresentationController?.sourceView = presenter.view
        sheet.popoverPresentationController?.sourceRect = CGRect(x: presenter.view.bounds.midX, y: presenter.view.bounds.midY, width: 0, height: 0)
        presenter.present(sheet, animated: true) { result(nil) }
        return
      }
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
