//
//  TileSearch.swift
//  Settings Pal
//

import Foundation

/// Keyword search modeled on the classic System Preferences search field:
/// each pane has hidden search terms, and every word typed must start a word in the term.
enum TileSearch {
    static func matches(_ tile: Tile, query: String, theme: Theme) -> Bool {
        let query = normalize(query)
        guard !query.isEmpty else { return false }
        if normalize(theme.titleFor(tile: tile)).contains(query) { return true }
        let words = query.split(separator: " ").map(String.init)
        return tile.searchTerms.contains { termMatches($0, queryWords: words) }
    }

    /// The best match for Return: a pane whose title matches first, then the first pane with a matching term
    static func bestMatch(for query: String, theme: Theme) -> Tile? {
        let normalized = normalize(query)
        guard !normalized.isEmpty else { return nil }
        let words = normalized.split(separator: " ").map(String.init)
        return Tile.allCases.first { tile in
            let title = theme.titleFor(tile: tile)
            return normalize(title).contains(normalized) || termMatches(title, queryWords: words)
        } ?? Tile.allCases.first { matches($0, query: query, theme: theme) }
    }

    private static func termMatches(_ term: String, queryWords: [String]) -> Bool {
        let termWords = normalize(term).split(whereSeparator: { !$0.isLetter && !$0.isNumber })
        guard !termWords.isEmpty else { return false }
        return queryWords.allSatisfy { word in
            let word = word.filter { $0.isLetter || $0.isNumber }
            return word.isEmpty || termWords.contains { $0.hasPrefix(word) }
        }
    }

    private static func normalize(_ string: String) -> String {
        string.folding(options: [.caseInsensitive, .diacriticInsensitive, .widthInsensitive], locale: .current)
            .trimmingCharacters(in: .whitespacesAndNewlines)
    }
}

extension Tile {
    /// English search terms, matched in every language alongside the localized pane title
    var searchTerms: [String] {
        switch self {
        case .appleId: ["Apple Account", "iCloud", "Sign In", "Apple ID", "Payment", "Devices", "Media & Purchases"]
        case .familySharing: ["Family", "Parental Controls", "Purchase Sharing", "Ask to Buy", "Child Account"]
        case .general: ["Appearance", "Dark Mode", "Light Mode", "Accent Color", "Highlight Color", "Sidebar Icon Size", "Scroll Bars", "About This Mac", "Storage", "AirDrop", "Handoff", "Login Items", "Device Management"]
        case .desktop: ["Wallpaper", "Desktop Picture", "Background", "Screen Saver"]
        case .dock: ["Dock Size", "Magnification", "Automatically Hide Dock", "Menu Bar", "Stage Manager", "Default Web Browser", "Minimize", "Recent Applications", "Widgets"]
        case .missionControl: ["Spaces", "Hot Corners", "Exposé", "App Exposé", "Show Desktop", "Group Windows"]
        case .siri: ["Hey Siri", "Voice", "Dictation", "Apple Intelligence", "Assistant"]
        case .spotlight: ["Search Results", "Search Privacy", "Siri Suggestions"]
        case .language: ["Region", "Language", "Calendar", "Temperature", "Number Format", "Measurement Units", "First Day of Week", "Live Text"]
        case .notifications: ["Alerts", "Banners", "Badges", "Focus", "Do Not Disturb", "Notification Center", "Preview"]
        case .internetAccounts: ["Mail Accounts", "Google", "Exchange", "Microsoft", "Yahoo", "Contacts Accounts", "Calendar Accounts"]
        case .passwords: ["Keychain", "Passkeys", "AutoFill", "Verification Codes", "Saved Passwords"]
        case .users: ["Accounts", "Users", "Groups", "Guest User", "Login Options", "Automatic Login", "Admin", "Change Password"]
        case .accessibility: ["VoiceOver", "Zoom", "Display Contrast", "Reduce Motion", "Reduce Transparency", "Cursor Size", "Pointer", "Hearing", "Captions", "Switch Control", "Voice Control", "Spoken Content", "Speech", "Sticky Keys", "Mouse Keys"]
        case .screenTime: ["App Limits", "Downtime", "Content & Privacy", "Communication Limits", "Usage"]
        case .extensions: ["Share Menu", "Finder Extensions", "Photos Editing", "Actions"]
        case .security: ["Privacy", "FileVault", "Location Services", "Camera", "Microphone", "Full Disk Access", "Accessibility Access", "Screen Recording", "Input Monitoring", "Automation", "Allow Apps", "Gatekeeper", "Lockdown Mode", "Contacts Access", "Photos Access"]
        case .softwareUpdate: ["Update", "Upgrade", "Automatic Updates", "Beta Updates", "macOS"]
        case .network: ["Wi-Fi", "WiFi", "Wireless", "Ethernet", "VPN", "Firewall", "Proxies", "DNS", "IP Address", "Thunderbolt Bridge", "Hotspot", "Internet"]
        case .bluetooth: ["Pair", "AirPods", "Headphones", "Wireless Devices", "Connect"]
        case .sound: ["Volume", "Output", "Input", "Speakers", "Microphone", "Alert Sound", "Sound Effects", "Startup Sound", "Balance", "Audio"]
        case .keyboard: ["Key Repeat", "Shortcuts", "Keyboard Shortcuts", "Input Sources", "Dictation", "Text Replacement", "Function Keys", "Fn Key", "Globe Key", "Modifier Keys", "Caps Lock", "Keyboard Brightness"]
        case .trackpad: ["Tap to Click", "Gestures", "Force Click", "Scroll Direction", "Natural Scrolling", "Tracking Speed", "Secondary Click", "Right Click", "Swipe", "Pinch"]
        case .mouse: ["Tracking Speed", "Scroll Direction", "Natural Scrolling", "Secondary Click", "Right Click", "Double-Click Speed", "Pointer"]
        case .displays: ["Resolution", "Brightness", "Night Shift", "True Tone", "Arrange Displays", "Mirror Displays", "External Display", "Refresh Rate", "Color Profile", "HDR", "AirPlay", "Sidecar", "Monitor", "Screen"]
        case .printers: ["Scanners", "Print", "Scan", "Add Printer", "Default Printer", "Paper Size"]
        case .battery: ["Energy", "Power", "Low Power Mode", "Battery Health", "Charging", "Sleep", "Energy Saver", "Power Adapter", "Wake for Network Access"]
        case .dateTime: ["Time Zone", "Clock", "24-Hour Time", "Set Time Automatically", "Date", "Time"]
        case .sharing: ["File Sharing", "Screen Sharing", "Remote Login", "SSH", "Remote Management", "Media Sharing", "Printer Sharing", "Internet Sharing", "Computer Name", "Hostname", "AirPlay Receiver", "Content Caching"]
        case .timeMachine: ["Backup", "Back Up", "Restore", "Backup Disk"]
        case .startupDisk: ["Boot", "Startup Volume", "Restart", "Target Disk Mode", "Share Disk"]
        }
    }
}
