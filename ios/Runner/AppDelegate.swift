import Flutter
import UIKit
import UserNotifications

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate {
  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    // flutter_local_notifications: reminderul lunar și finalul pauzei apar și cu aplicația deschisă.
    UNUserNotificationCenter.current().delegate = self as? UNUserNotificationCenterDelegate
    excludePhotosFromBackup()
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  /// Pozele private (`Application Support/photos`, criptate cu o cheie care rămâne pe acest telefon)
  /// nu intră în backup-ul iCloud: o copie restaurată pe alt telefon n-ar mai putea fi deschisă.
  /// Marcajul ține de folder; dacă „Șterge pozele” îl șterge, se pune din nou la pornirea următoare.
  private func excludePhotosFromBackup() {
    let fileManager = FileManager.default
    guard let support = fileManager.urls(for: .applicationSupportDirectory, in: .userDomainMask).first else {
      return
    }
    var photos = support.appendingPathComponent("photos", isDirectory: true)
    do {
      try fileManager.createDirectory(at: photos, withIntermediateDirectories: true)
      var values = URLResourceValues()
      values.isExcludedFromBackup = true
      try photos.setResourceValues(values)
    } catch {
      // Fără folder acum (de exemplu disc plin): se reîncearcă la pornirea următoare.
    }
  }

  func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
    GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)
  }
}
