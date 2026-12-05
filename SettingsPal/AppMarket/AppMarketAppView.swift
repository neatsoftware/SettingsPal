//
//  AppMarketAppView.swift
//
//  Created by garth on 8/15/24.
//  Copyright © 2024 Neat Software Co. All rights reserved.
//

import SwiftUI

public struct AppMarketAppView: View {
    public let app: AppMarketApp
    public init(app: AppMarketApp) {
        self.app = app
    }

    public var body: some View {
        HStack(spacing: 10) {
            Image(app.image).resizable()
                .frame(width: 38, height: 38)
                .shadow(color: .black.opacity(0.1), radius: 1, x: 0, y: 1)

            VStack(alignment: .leading, spacing: 2) {
                Text(app.title).font(.system(size: 14, weight: .semibold)).foregroundColor(.primary).lineLimit(1).minimumScaleFactor(0.75)
                Text(app.subtitle).font(.system(size: 12)).foregroundColor(.secondary).lineLimit(1).minimumScaleFactor(0.75)
            }
        }
    }
}
