//
//  TileButton.swift
//  Settings Pal
//
//  Created by @gpoitch on 6/3/24.
//

import SwiftUI

struct TileButton: View {
    let tile: Tile
    @Environment(\.locale) private var locale
    @Environment(\.colorScheme) private var colorScheme
    @EnvironmentObject private var appState: AppState
    @State private var isHoverEffectOn = false
    @FocusState private var isFocused: Bool

    private var width: CGFloat {
        if locale.isSpanish { return 90 }
        return 78
    }

    var body: some View {
        let matchesSearch = TileSearch.matches(tile, query: appState.searchText, theme: appState.theme)
        Button(action: { tile.open() }, label: {
            VStack(spacing: appState.theme.tileContentSpacing) {
                Group {
                    if appState.theme.useTileIcon {
                        Image(tile.icon).resizable().frame(width: 40, height: 40)
                    } else if appState.theme.glassTiles, #available(macOS 26, *) {
                        glassIcon
                    } else {
                        ZStack {
                            tile.color
                            LinearGradient(colors: [.white.opacity(0.35), .white.opacity(0)], startPoint: .top, endPoint: .bottom)
                            symbol()
                        }
                        .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
                        .shadow(color: .black.opacity(0.1), radius: isHoverEffectOn ? 4 : 1, y: 1)
                        .scaleEffect(isHoverEffectOn ? 1.05 : 1)
                        .offset(y: isHoverEffectOn ? -1 : 0)
                        .frame(width: 40, height: 40)
                    }
                }
                .background {
                    // Classic matches AppKit: the focus ring hugs the icon's outline
                    if appState.theme.useTileIcon && appState.selectedTile == tile && showsSelectionRing {
                        IconFocusRing(shape: .image(NSImage(named: tile.icon)))
                            .padding(-IconFocusRing.inset)
                    }
                }
                .overlay {
                    if !appState.theme.useTileIcon && appState.selectedTile == tile && showsSelectionRing {
                        RoundedRectangle(cornerRadius: 13, style: .continuous)
                            .stroke(Color.accentColor, lineWidth: 3)
                            .padding(-4)
                    }
                }
                .overlay(alignment: .topTrailing) {
                    if tile == .softwareUpdate && appState.softwareUpdateCount > 0 {
                        Text("\(appState.softwareUpdateCount)")
                            .font(.system(size: 11, weight: .semibold))
                            .foregroundStyle(.white)
                            .padding(.horizontal, 5)
                            .frame(minWidth: 18, minHeight: 18)
                            .background(Color.red, in: Capsule())
                            .offset(x: 7, y: -7)
                    }
                }

                Text(appState.theme.titleFor(tile: tile))
                    .font(.callout).multilineTextAlignment(.center)
                    .allowsTightening(true)
                    .minimumScaleFactor(0.75)
                    .lineLimit(2)
                    .frame(maxHeight: .infinity, alignment: .top)
            }
            .padding(EdgeInsets(top: 6, leading: 0, bottom: 0, trailing: 0))
            .frame(width: width, height: 87)
            .contentShape(RoundedRectangle(cornerRadius: 6))
            .background {
                if appState.theme.searchSpotlight && matchesSearch {
                    Circle().fill(
                        RadialGradient(colors: [.white.opacity(0.8), .white.opacity(0)], center: .center, startRadius: 1, endRadius: 48).opacity(colorScheme == .dark ? 0.3 : 1)
                    ).padding(-12).offset(y: -8)
                }
            }
        })
        // Keep system focus and keyboard selection in sync
        .focused($isFocused)
        .modifier(SystemFocusRingHidden())
        .onChange(of: isFocused) { focused in
            if focused && appState.selectedTile != tile { appState.selectedTile = tile }
        }
        .onChange(of: appState.selectedTile) { selected in
            if (selected == tile) != isFocused { isFocused = selected == tile }
        }
        .buttonStyle(TileButtonStyle(normalBlendMode: !appState.theme.searchSpotlight || appState.searchText.isEmpty || matchesSearch))
        .opacity(!appState.theme.searchSpotlight && !appState.searchText.isEmpty && !matchesSearch ? 0.1 : 1)
        .onHover { hovering in
            if !appState.theme.tileHoverEffect { return }
            withAnimation(.easeOut(duration: 0.1)) {
                isHoverEffectOn = hovering
            }
        }
    }
}

private extension TileButton {
    /// The system ring can't be hidden before macOS 14
    var showsSelectionRing: Bool {
        if #available(macOS 14, *) { return true }
        return !isFocused
    }

    func symbol(color: Color = .white) -> some View {
        Group {
            if tile.customSymbol {
                Image(tile.symbol).resizable().scaledToFit()
            } else {
                Image(systemName: tile.symbol)
            }
        }
        .frame(maxWidth: 28, maxHeight: 28)
        .font(.system(size: 20, weight: .regular))
        .foregroundStyle(color).shadow(color: .black.opacity(color == .white ? 0.2 : 0), radius: 0.5, y: 0.5)
    }

    /// Follows the system Icon & widget style
    @available(macOS 26, *)
    var glassIcon: some View {
        let shape = RoundedRectangle(cornerRadius: 11, style: .continuous)
        let style = appState.iconStyle
        let dark = style.isDark(in: colorScheme)
        let color = style.kind == .tinted ? Color.accentColor : tile.color

        // Glass drops its tint in inactive windows, so a plain fill carries the color
        let fill: Color = switch (style.kind, dark) {
        case (.clear, _): .clear
        case (_, true): Color(white: colorScheme == .dark ? 0.14 : 0.2)
        default: color.opacity(0.85)
        }
        let symbolColor: Color = switch (style.kind, dark) {
        case (.clear, false): Color.black.opacity(0.6)
        case (.clear, true): .white
        // Keep gray and black symbols visible on the dark fill
        case (_, true): color == .gray || color == .black ? Color(white: 0.78) : color
        default: .white
        }
        let glass: Glass = style.kind == .regular && !dark ? .regular.tint(tile.color.opacity(0.5)).interactive() : .regular.interactive()

        return symbol(color: symbolColor)
            .frame(width: 40, height: 40)
            .background(fill, in: shape)
            .glassEffect(glass, in: shape)
            // Bright dark-mode colors, even in a light window
            .environment(\.colorScheme, dark ? .dark : colorScheme)
    }
}

/// The system focus ring, traced around the shape of an image (or a circle) the way AppKit draws it for image buttons
struct IconFocusRing: NSViewRepresentable {
    enum Shape { case image(NSImage?), circle }

    let shape: Shape
    /// Room around the shape, so the ring isn't clipped by the view bounds
    static let inset: CGFloat = 6

    func makeNSView(context: Context) -> RingView { RingView() }

    func updateNSView(_ view: RingView, context: Context) {
        view.shape = shape
        view.needsDisplay = true
    }

    final class RingView: NSView {
        var shape: Shape = .circle

        override func draw(_ dirtyRect: NSRect) {
            let rect = bounds.insetBy(dx: IconFocusRing.inset, dy: IconFocusRing.inset)
            NSGraphicsContext.saveGraphicsState()
            NSFocusRingPlacement.only.set()
            switch shape {
            case .image(let image): image?.draw(in: rect)
            case .circle: NSBezierPath(ovalIn: rect).fill()
            }
            NSGraphicsContext.restoreGraphicsState()
        }
    }
}

struct SystemFocusRingHidden: ViewModifier {
    func body(content: Content) -> some View {
        if #available(macOS 14, *) {
            content.focusEffectDisabled()
        } else {
            content
        }
    }
}

private struct TileButtonStyle: ButtonStyle {
    let normalBlendMode: Bool
    @Environment(\.colorScheme) private var colorScheme
    @EnvironmentObject private var appState: AppState

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .blendMode(configuration.isPressed && appState.theme.tilePressedBlendMode ? (colorScheme == .dark ? .plusLighter : .plusDarker) : normalBlendMode ? .normal : (colorScheme == .dark ? .overlay : .multiply))
            .opacity(appState.theme.tilePressedBlendMode ? 1 : (configuration.isPressed ? 0.7 : 1))
            .foregroundStyle(configuration.isPressed ? appState.theme.tileTextColorPressed : appState.theme.tileTextColor)
    }
}

#Preview {
    TileButton(tile: .network).environmentObject(AppState())
}
