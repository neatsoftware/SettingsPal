//
//  SystemStatus.swift
//  Settings Pal
//

import SwiftUI

enum SystemStatus {
    /// `LastRecommendedUpdatesAvailable` can be stale, so count the listed updates.
    /// Needs the read-only sandbox exception in the entitlements.
    static func softwareUpdateCount() -> Int {
        let prefs = NSDictionary(contentsOfFile: "/Library/Preferences/com.apple.SoftwareUpdate.plist")
        return (prefs?["RecommendedUpdates"] as? [Any])?.count ?? 0
    }
}

/// The "Icon & widget style" from System Settings > Appearance (macOS 26+)
struct IconStyle: Equatable {
    enum Kind { case regular, clear, tinted }
    enum Mode { case light, dark, automatic }

    let kind: Kind
    let mode: Mode

    static var current: IconStyle {
        // Values look like "RegularDark", "RegularAutomatic" (Dark + Auto) or "ClearLight". Missing means Default.
        // Launch arguments allow previews. Sync first, since UserDefaults can return a stale global value.
        let key = "AppleIconAppearanceTheme"
        let value: String
        if let argument = UserDefaults.standard.volatileDomain(forName: UserDefaults.argumentDomain)[key] as? String {
            value = argument
        } else {
            CFPreferencesAppSynchronize(kCFPreferencesAnyApplication)
            value = CFPreferencesCopyAppValue(key as CFString, kCFPreferencesAnyApplication) as? String ?? ""
        }
        guard !value.isEmpty else { return IconStyle(kind: .regular, mode: .light) }
        let kind: Kind = value.hasPrefix("Clear") ? .clear : value.hasPrefix("Tinted") ? .tinted : .regular
        let mode: Mode = value.hasSuffix("Dark") ? .dark : value.hasSuffix("Light") ? .light : .automatic
        return IconStyle(kind: kind, mode: mode)
    }

    /// Automatic follows the system appearance
    func isDark(in colorScheme: ColorScheme) -> Bool {
        switch mode {
        case .dark: true
        case .light: false
        case .automatic: colorScheme == .dark
        }
    }
}
