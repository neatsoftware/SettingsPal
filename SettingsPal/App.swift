//
//  SettingsPalApp.swift
//  Settings Pal
//
//  Created by @gpoitch on 5/28/24.
//

import SwiftUI

@main
struct SettingsPalApp: App {
    @NSApplicationDelegateAdaptor(SettingsPalAppDelegate.self) private var appDelegate

    var body: some Scene {
        SettingsPalMainScene()
    }
}

struct SettingsPalMainScene: Scene {
    @StateObject private var appState = AppState()

    var body: some Scene {
        WindowGroup {
            MainView().environmentObject(appState)
        }
        .windowResizability(.contentSize)
        .windowToolbarStyle(.unified)
        .commands {
            CommandGroup(replacing: .newItem) {}
            CommandGroup(after: .textEditing) {
                Button(localize("find")) {
                    focusSearchField()
                }
                .keyboardShortcut("f")
            }
            CommandGroup(after: .toolbar) {
                TileMenuItems().environmentObject(appState)
            }
            CommandGroup(after: .appInfo) {
                Button(localize("check_for_updates")) {
                    appState.sparkle.checkForUpdates(nil)
                }
            }
        }

        Settings {
            SettingsView().environmentObject(appState)
        }
        .windowResizability(.contentSize)
        .windowToolbarStyle(.expanded)
    }
}

/// One fixed width for the toolbar search field in every theme, so it never grows when it becomes active
@MainActor func lockSearchFieldWidth(_ searchItem: NSSearchToolbarItem) {
    searchItem.preferredWidthForSearchField = searchFieldWidth
    let field = searchItem.searchField
    if !field.constraints.contains(where: { $0.identifier == searchFieldWidthID }) {
        let constraint = field.widthAnchor.constraint(equalToConstant: searchFieldWidth)
        constraint.identifier = searchFieldWidthID
        constraint.isActive = true
    }
}

private let searchFieldWidth: CGFloat = 180
private let searchFieldWidthID = "SearchFieldWidth"

/// Focuses the toolbar search field of the main window, bringing that window forward if needed
@MainActor private func focusSearchField() {
    for window in NSApp.orderedWindows {
        for item in window.toolbar?.items ?? [] {
            if let searchItem = item as? NSSearchToolbarItem {
                window.makeKeyAndOrderFront(nil)
                searchItem.beginSearchInteraction()
                return
            }
            if let field = item.view?.firstDescendant(ofType: NSSearchField.self) {
                window.makeKeyAndOrderFront(nil)
                window.makeFirstResponder(field)
                return
            }
        }
    }
}

extension NSView {
    func firstDescendant<T: NSView>(ofType type: T.Type) -> T? {
        if let match = self as? T { return match }
        for subview in subviews {
            if let match = subview.firstDescendant(ofType: type) { return match }
        }
        return nil
    }
}

class SettingsPalAppDelegate: NSObject, NSApplicationDelegate {
    override init() {
        super.init()
        UserDefaults.standard.set(false, forKey: "NSFullScreenMenuItemEverywhere")
    }

    func applicationWillFinishLaunching(_ notification: Notification) {
        // Size the search field as soon as SwiftUI adds it, before the window draws, so it doesn't snap
        NotificationCenter.default.addObserver(forName: NSToolbar.willAddItemNotification, object: nil, queue: nil) { note in
            guard let item = note.userInfo?["item"] as? NSSearchToolbarItem else { return }
            MainActor.assumeIsolated { lockSearchFieldWidth(item) }
        }
    }

    func applicationDidFinishLaunching(_ notification: Notification) {
        NSWindow.allowsAutomaticWindowTabbing = false
    }

    func applicationShouldTerminateAfterLastWindowClosed(_ sender: NSApplication) -> Bool {
        return true
    }

    func applicationDockMenu(_ sender: NSApplication) -> NSMenu? {
        return TileMenu.asNSMenu(action: #selector(openSettings))
    }

    @objc private func openSettings(_ sender: NSMenuItem) {
        (sender.representedObject as? Tile)?.open()
    }
}
