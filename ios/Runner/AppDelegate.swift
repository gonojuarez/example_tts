import Flutter
import UIKit
import AVFoundation

@main
@objc class AppDelegate: FlutterAppDelegate{

  // --- FIX: Add these two property declarations here ---
    private var audioConverter = AudioConverter()
  // ----------------------------------------------------

  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {

     do {
            try AVAudioSession.sharedInstance().setCategory(.playback, mode: .default)
            try AVAudioSession.sharedInstance().setActive(true)
        } catch {
            print("Failed to set up audio session: \(error.localizedDescription)")
        }

        let controller : FlutterViewController = window?.rootViewController as! FlutterViewController
        let audioChannel = FlutterMethodChannel(name: "com.package/example/export_audio",
                                                  binaryMessenger: controller.binaryMessenger)

        audioChannel.setMethodCallHandler({
          (call: FlutterMethodCall, result: @escaping FlutterResult) -> Void in

          guard call.method == "exportAudio" else {
            result(FlutterMethodNotImplemented)
            return
          }

          if let args = call.arguments as? [String: Any],
             let textToSynthesize = args["text"] as? String {
              self.audioConverter.synthesizeAndExport(text: textToSynthesize,result: result)
          } else {
              result(FlutterError(code: "INVALID_ARGUMENTS", message: "The 'text' argument is missing or invalid", details: nil))
          }
        })

        GeneratedPluginRegistrant.register(with: self)
        return super.application(application, didFinishLaunchingWithOptions: launchOptions)
      }


  }