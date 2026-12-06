//
//  TileMenu.swift
//  Settings Pal
//
//  Created by @gpoitch on 6/5/24.
//

import SwiftUI

struct TileMenu: View {
    var body: some View {
        Menu(localize("show_all"), systemImage: "square.grid.4x3.fill") {
            TileMenuItems()
        }.menuIndicator(.hidden).help(localize("show_all"))
    }
}

struct TileMenuItems: View {
    @EnvironmentObject private var appState: AppState

    var body: some View {
        ForEach(Tile.allCasesSorted) { tile in
            Button(action: { tile.open() }, label: {
                // Menus only show an icon that comes from a Label
                Label {
                    Text(appState.theme.titleFor(tile: tile))
                } icon: {
                    if appState.theme.useTileIcon {
                        Image(nsImage: NSImage(named: tile.icon)?.resized(to: NSSize(width: 18, height: 18)) ?? NSImage())
                    } else {
                        Image(nsImage: tile.menuIcon(highlight: !appState.theme.glassTiles))
                    }
                }
                .labelStyle(.titleAndIcon) // The toolbar otherwise passes down a title-only style
            })
        }
    }
}

extension Tile {
    private static var menuIconCache: [String: NSImage] = [:]

    /// A small copy of the colored tile, for menus. `highlight` adds the white top gradient of the Ventura tiles
    @MainActor func menuIcon(highlight: Bool) -> NSImage {
        let key = "\(rawValue)-\(highlight)"
        if let cached = Self.menuIconCache[key] { return cached }
        let renderer = ImageRenderer(content: MenuTileIcon(tile: self, highlight: highlight))
        renderer.scale = 2
        let image = renderer.nsImage ?? NSImage()
        Self.menuIconCache[key] = image
        return image
    }
}

private struct MenuTileIcon: View {
    let tile: Tile
    let highlight: Bool

    var body: some View {
        ZStack {
            tile.color
            if highlight {
                LinearGradient(colors: [.white.opacity(0.35), .white.opacity(0)], startPoint: .top, endPoint: .bottom)
            }
            Group {
                if tile.customSymbol {
                    Image(tile.symbol).resizable().scaledToFit()
                } else {
                    Image(systemName: tile.symbol).resizable().scaledToFit()
                }
            }
            .foregroundStyle(.white)
            .padding(3.5)
        }
        .frame(width: 18, height: 18)
        .clipShape(RoundedRectangle(cornerRadius: 4.5, style: .continuous))
    }
}

extension TileMenu {
    static func asNSMenu(action: Selector) -> NSMenu {
        let menu = NSMenu()
        menu.items = Tile.allCasesSorted.map({
            let item = NSMenuItem(title: $0.title, action: action, keyEquivalent: "")
            item.representedObject = $0
            return item
        })
        return menu
    }
}
