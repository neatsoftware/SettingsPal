//
//  AppMarketListView.swift
//
//  Created by garth on 8/15/24.
//  Copyright © 2024 Neat Software Co. All rights reserved.
//

import SwiftUI

public struct AppMarketListView: View {
    public init() {}

    public var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            ForEach(AppMarketManifest.sections, id: \.title) { section in
                GroupBox {
                    VStack(alignment: .leading, spacing: 8) {
                        ForEach(section.apps) { app in
                            if app.id != section.apps.first?.id {
                                Divider()
                            }
                            ItemView(app: app)
                        }
                    }
                    .padding(4)
                } label: {
                    Text(section.title).font(.headline).padding(.bottom, 4)
                }
            }
        }
    }
}

private struct ItemView: View {
    let app: AppMarketApp

    var body: some View {
        Button(action: {
            app.appStoreUrl(placement: "list")?.open()
        }, label: {
            AppMarketAppView(app: app)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(6)
                .contentShape(Rectangle())
        })
        .buttonStyle(.plain)
    }
}
