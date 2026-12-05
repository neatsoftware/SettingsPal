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
            #if !APP_STORE
            CommandGroup(after: .appInfo) {
                Button(localize("check_for_updates")) {
                    appState.sparkle.checkForUpdates(nil)
                }
            }
            #endif
        }

        Settings {
            SettingsView().environmentObject(appState)
        }
        .windowResizability(.contentSize)
        .windowToolbarStyle(.expanded)
    }
}

/// Stops the toolbar search field from growing wider when it becomes active
@MainActor func lockSearchFieldWidth() {
    for window in NSApp.windows {
        for case let searchItem as NSSearchToolbarItem in window.toolbar?.items ?? [] {
            searchItem.preferredWidthForSearchField = searchItem.searchField.frame.width
        }
    }
}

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

private extension NSView {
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
