//
//  SettingsView.swift
//  Settings Pal
//
//  Created by @gpoitch on 6/3/24.
//

import SwiftUI

struct SettingsView: View {
    @EnvironmentObject private var appState: AppState

    var body: some View {
        TabView {
            VStack {
                GroupBox {
                    HStack {
                        Text("Theme").fontWeight(.medium)
                        Spacer()
                        Picker("Theme", selection: $appState.theme.animation(.easeOut(duration: 0.2))) {
                            ForEach(Theme.allCases, id: \.self) {
                                Text($0.title)
                            }
                        }.labelsHidden().fixedSize()
                    }.padding(12)
                }

                Text(Self.versionText)
                    .font(.footnote)
                    .foregroundStyle(.secondary)
                    .textSelection(.enabled)
                    .padding(.top, 16)
            }
            .padding(30)
            .tabItem {
                Label("General", systemImage: "gearshape")
            }

            VStack(alignment: .leading, spacing: 16) {
                VStack(alignment: .leading, spacing: 2) {
                    Text("Made by Neat Software").font(.title3.weight(.semibold))
                    Text("Check out our other apps:").foregroundStyle(.secondary)
                }
                AppMarketListView()
            }
            .padding(30)
            .tabItem {
                Label("About", systemImage: "info.circle")
            }
        }
        .navigationTitle("Settings")
        .frame(width: 430)
    }
}

private extension SettingsView {
    static var versionText: String {
        let info = Bundle.main.infoDictionary
        let version = info?["CFBundleShortVersionString"] as? String ?? ""
        return "\(localize("version")) \(version)"
    }
}

#Preview {
    SettingsView().environmentObject(AppState())
}
