//
//  Theme.swift
//  Settings Pal
//
//  Created by @gpoitch on 6/2/24.
//

import SwiftUI

enum Theme: Int, CaseIterable {
    // Raw values are persisted by @AppStorage: never renumber them
    case classic = 0, ventura = 1, glass = 2

    #if APP_STORE
    // App Store won't allow redistributing the classic icon images
    static let `default` = Theme.ventura
    private static let baseCases: [Theme] = [.ventura]
    #else
    static let `default` = Theme.classic
    private static let baseCases: [Theme] = [.classic, .ventura]
    #endif

    /// Glass needs the Liquid Glass APIs from macOS 26
    static var allCases: [Theme] {
        if #available(macOS 26, *) { return baseCases + [.glass] }
        return baseCases
    }

    var title: String {
        switch self {
        case .classic: "Classic"
        case .ventura: "Ventura"
        case .glass: "Glass"
        }
    }

    var useTileIcon: Bool {
        switch self {
        case .classic: true
        case .ventura: false
        case .glass: false
        }
    }

    @ViewBuilder
    var backgroundView: some View {
        switch self {
        case .classic: Color.clear
        case .ventura: MaterialView(material: .underWindowBackground)
        case .glass: MaterialView(material: .underWindowBackground)
        }
    }

    var tileTextColor: Color {
        switch self {
        case .classic: .secondary
        case .ventura: .primary
        case .glass: .primary
        }
    }

    var tileTextColorPressed: Color {
        switch self {
        case .classic: .primary
        case .ventura: .primary
        case .glass: .primary
        }
    }

    var tilePressedBlendMode: Bool {
        switch self {
        case .classic: true
        case .ventura: false
        case .glass: false
        }
    }

    var tileContentSpacing: CGFloat {
        switch self {
        case .classic: 4
        case .ventura: 6
        case .glass: 6
        }
    }

    var tileColumnSpacing: CGFloat {
        switch self {
        case .classic: 3
        case .ventura: 8
        case .glass: 8
        }
    }

    var tileHoverEffect: Bool {
        switch self {
        case .ventura: true
        default: false
        }
    }

    @ViewBuilder
    var userPaneBgView: some View {
        switch self {
        case .classic: Color.clear
        case .ventura: Color.gray.opacity(0.085)
        case .glass: Color.gray.opacity(0.085)
        }
    }

    var alternatingPaneBgColor: Color? {
        switch self {
        case .classic: .secondary.opacity(0.065)
        default: nil
        }
    }

    var alternatingPaneOffset: CGFloat {
        switch self {
        case .classic: 10
        default: 0
        }
    }

    var panePadding: CGFloat {
        switch self {
        case .classic: 12
        case .ventura: 20
        case .glass: 20
        }
    }

    var paneRowSpacing: CGFloat {
        switch self {
        case .classic: 4
        case .ventura: 6
        case .glass: 6
        }
    }

    var searchSpotlight: Bool {
        switch self {
        case .classic: true
        case .ventura: false
        case .glass: false
        }
    }

    /// Tiles drawn as tinted Liquid Glass buttons
    var glassTiles: Bool { self == .glass }

    func titleFor(tile: Tile) -> String {
        if self == .ventura || self == .glass {
            switch tile {
            case .general, .desktop, .dock: return localize("tile_\(tile.rawValue)_modern")
            default: return tile.title
            }
        }
        return tile.title
    }
}
