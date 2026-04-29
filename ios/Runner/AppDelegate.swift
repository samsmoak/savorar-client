import Flutter
import UIKit
import GoogleMaps

@main
@objc class AppDelegate: FlutterAppDelegate {
  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    // Maps API key is supplied at build time via Info.plist key
    // SAVORAR_MAPS_API_KEY (set from xcconfig / build env). Empty string is
    // tolerated so debug builds boot without a key.
    let mapsKey = Bundle.main.object(forInfoDictionaryKey: "SAVORAR_MAPS_API_KEY") as? String ?? ""
    if !mapsKey.isEmpty {
      GMSServices.provideAPIKey(mapsKey)
    }

    GeneratedPluginRegistrant.register(with: self)
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }
}
