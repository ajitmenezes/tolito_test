import Flutter
import UIKit
import GoogleMaps

@main
@objc class AppDelegate: FlutterAppDelegate {
  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    GeneratedPluginRegistrant.register(with: self)
    GMSServices.provideAPIKey("AIzaSyAdB17Rdkm0ARJ2N4U_XQ8Tg6AZsoqccLA")
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }
}
