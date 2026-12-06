//
//  MainView.swift
//  Settings Pal
//
//  Created by @gpoitch on 5/28/24.
//

import SwiftUI

struct MainView: View {
    @EnvironmentObject private var appState: AppState

    var body: some View {
        VStack(spacing: 0) {
            UserPaneView(tiles: Tile.allCases.slice(from: 0, to: 2))
            Divider()
            PaneView(tiles: Tile.allCases.slice(from: 2, to: 17))
                .padding(.bottom, -appState.theme.alternatingPaneOffset)
                .background(appState.theme.alternatingPaneBgColor)

            Divider()
            PaneView(tiles: Tile.allCases.slice(from: 17))
                .padding(.top, appState.theme.alternatingPaneOffset)
        }
        .toolbar {
            // Hides the glass on macOS 26+
            if #available(macOS 26, *) {
                ToolbarItem(placement: .navigation) { TileMenu() }.sharedBackgroundVisibility(.hidden)
            } else {
                ToolbarItem(placement: .navigation) { TileMenu() }
            }
        }
        .navigationTitle("Settings")
        .fixedSize()
        .animation(.easeOut(duration: 0.12), value: appState.searchText)
        .searchable(text: $appState.searchText, placement: .toolbar)
        .onSubmit(of: .search) {
            TileSearch.bestMatch(for: appState.searchText, theme: appState.theme)?.open()
        }
        .background {
            ZStack {
                appState.theme.backgroundView
                if !appState.searchText.isEmpty && appState.theme.searchSpotlight {
                    Color.black.opacity(0.5)
                }
            }
        }
        .onAppear {
            appState.keyboardNavigator.start()
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                NSApp.keyWindow?.makeFirstResponder(nil) // Prevents a focus ring on the first tile on launch
                appState.selectedTile = nil
            }
        }
    }
}

private struct UserPaneView: View {
    let tiles: [Tile]
    @Environment(\.colorScheme) private var colorScheme
    @EnvironmentObject private var appState: AppState
    @FocusState private var isAvatarFocused: Bool

    private var showsAvatarRing: Bool {
        guard isAvatarFocused else { return false }
        if #available(macOS 14, *) { return true }
        return false // The system ring can't be hidden before macOS 14
    }

    var body: some View {
        HStack {
            HStack(spacing: 10) {
                let isSignedIn = appState.userName != nil

                let image = if let imageData = appState.userAvatar, let nsImage = NSImage(data: imageData) {
                    Image(nsImage: nsImage)
                } else {
                    Image(systemName: "person.crop.circle.fill")
                }

                Button {
                    Tile.appleId.open()
                } label: {
                    HStack(spacing: 10) {
                        image.resizable()
                            .frame(width: 64, height: 64).clipShape(Circle())
                            .foregroundStyle(.white, LinearGradient(colors: colorScheme == .dark ? [.init(white: 0.5), .init(white: 0.3)] : [.init(white: 0.7), .init(white: 0.5)], startPoint: .top, endPoint: .bottom))
                            .background {
                                if showsAvatarRing && appState.theme.useTileIcon {
                                    IconFocusRing(shape: .circle).padding(-IconFocusRing.inset)
                                }
                            }
                            .overlay {
                                if showsAvatarRing && !appState.theme.useTileIcon {
                                    Circle().stroke(Color.accentColor, lineWidth: 3).padding(-4)
                                }
                            }

                        VStack(alignment: .leading, spacing: 2) {
                            Text(appState.userName ?? localize("signIn"))
                                .font(isSignedIn ? .system(size: 18) : .system(size: 13, weight: .bold))

                            Text(isSignedIn ? localize("appleId_desc") : localize("appleIdSignedOut_desc")).font(.system(size: 11))
                        }
                        .padding(.bottom, 14)
                    }
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .focused($isAvatarFocused)
                .modifier(SystemFocusRingHidden())
                .onChange(of: isAvatarFocused) { focused in
                    if focused { appState.selectedTile = nil }
                }

                if appState.contactsStatus != .authorized {
                    Button {
                        if appState.contactsStatus == .notDetermined {
                            appState.fetchMeContactWithAccessRequest()
                        } else {
                            Tile.security.open("?Privacy_Contacts")
                        }
                    } label: {
                        if appState.contactsStatus == .notDetermined {
                            Text(localize("grant"))
                                .font(.system(size: 12, weight: .semibold))
                                .foregroundStyle(.white)
                                .padding(.horizontal, 10)
                                .padding(.vertical, 4)
                                .background(Color.green, in: Capsule())
                                .contentShape(Capsule())
                        } else {
                            Image(systemName: "arrow.up.right.circle.fill")
                                .foregroundStyle(.white, .orange)
                                .font(.system(size: 16, weight: .bold))
                                .clipShape(Circle())
                                .contentShape(Circle())
                        }
                    }
                    .buttonStyle(.plain)
                    .help("Grant access to Contacts to display your user info")
                }
            }
            .blendMode((appState.searchText.isEmpty || !appState.theme.searchSpotlight) ? .normal : colorScheme == .dark ? .overlay : .multiply)
            Spacer()
            PaneRowsView(tiles: tiles)
        }
        .padding(EdgeInsets(top: appState.theme.panePadding, leading: appState.theme.panePadding + 13, bottom: appState.theme.panePadding, trailing: appState.theme.panePadding))
        .background(appState.theme.userPaneBgView)
    }
}

private struct PaneView: View {
    let tiles: [Tile]
    @EnvironmentObject private var appState: AppState

    var body: some View {
        PaneRowsView(tiles: tiles)
            .padding(appState.theme.panePadding)
            .frame(maxWidth: .infinity)
    }
}

private struct PaneRowsView: View {
    let tiles: [Tile]
    @Environment(\.locale) private var locale
    @EnvironmentObject private var appState: AppState

    var body: some View {
        VStack(alignment: .leading, spacing: appState.theme.paneRowSpacing) {
            ForEach(tiles.split(into: 8), id: \.self) { group in
                HStack(spacing: appState.theme.tileColumnSpacing - (locale.isSpanish ? 1 : 0)) {
                    ForEach(group) { info in
                        TileButton(tile: info)
                    }
                }
            }
        }
    }
}

#Preview {
    MainView().environmentObject(AppState())
}
