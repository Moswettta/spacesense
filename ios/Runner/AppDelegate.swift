import UIKit
import Flutter

@main
@objc class AppDelegate: FlutterAppDelegate {
  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    GeneratedPluginRegistrant.register(with: self)

    if let controller = window?.rootViewController as? FlutterViewController {
      let channel = FlutterMethodChannel(
        name: "spacesense/storage",
        binaryMessenger: controller.binaryMessenger
      )

      channel.setMethodCallHandler { call, result in
        guard call.method == "getStorageInfo" else {
          result(FlutterMethodNotImplemented)
          return
        }

        do {
          let attributes = try FileManager.default.attributesOfFileSystem(
            forPath: NSHomeDirectory()
          )
          guard
            let total = attributes[.systemSize] as? NSNumber,
            let available = attributes[.systemFreeSize] as? NSNumber
          else {
            result(FlutterError(
              code: "STORAGE_READ_FAILED",
              message: "Storage information is unavailable.",
              details: nil
            ))
            return
          }

          result([
            "totalBytes": total.int64Value,
            "availableBytes": available.int64Value
          ])
        } catch {
          result(FlutterError(
            code: "STORAGE_READ_FAILED",
            message: error.localizedDescription,
            details: nil
          ))
        }
      }
    }

    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }
}
