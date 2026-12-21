import Flutter
import UIKit
import FirebaseCore
import FirebaseMessaging
import UserNotifications
import GoogleMaps

@main
@objc class AppDelegate: FlutterAppDelegate {
  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
      
    // Initialize Firebase
    GMSServices.provideAPIKey("AIzaSyBB-E4SS2q3HG5Mx7zhx0Y-ky7TF1bwOBA")
    FirebaseApp.configure()

    // Set notification delegate
    UNUserNotificationCenter.current().delegate = self
    application.registerForRemoteNotifications()
      
    GeneratedPluginRegistrant.register(with: self)
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }
}
