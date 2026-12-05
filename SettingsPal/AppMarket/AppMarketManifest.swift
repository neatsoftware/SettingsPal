//
//  AppMarketManifest.swift
//
//  Created by Garth on 11/1/21.
//  Copyright © 2022 Neat Software Co. All rights reserved.
//

import Foundation

public struct AppMarketManifest {
    static let all: [AppMarketApp] = [
        .init(
            appStoreId: "1449619230",
            bundleId: "neat.software.Tim",
            title: "Tim • Time Tracker & Invoices",
            subtitle: "Simple, Powerful Time Tracking",
            image: "tim-icon",
            websiteUrl: URL(string: "https://tim.neat.software"),
            platforms: [.macOS]
        ),
        .init(
            appStoreId: "1532271726",
            bundleId: "neat.software.Ping",
            title: "Ping • Uptime Monitor",
            subtitle: "Website & Network Uptime Monitor",
            image: "ping-icon",
            websiteUrl: URL(string: "https://ping.neat.software"),
            platforms: [.macOS]
        ),
        .init(
            appStoreId: "1538046066",
            bundleId: "neat.software.Jot",
            title: "Jot • Sticky Note Widgets",
            subtitle: "Draw Notes on your Home & Lock Screen",
            image: "jot-icon",
            websiteUrl: URL(string: "https://jot.neat.software"),
            platforms: [.iOS]
        ),
        .init(
            appStoreId: "6461776692",
            bundleId: "neat.software.RadTimer",
            title: "Rad Timer • Multiple Timers",
            subtitle: "Timer Widgets & History",
            image: "rad-icon",
            websiteUrl: URL(string: "https://rad.neat.software"),
            platforms: [.iOS, .macOS, .visionOS]
        ),
        .init(
            appStoreId: "6740147063",
            bundleId: "neat.software.ColorPal",
            title: "Color Pal • Coloring Page Maker",
            subtitle: "Printable Coloring Sheets for Kids",
            image: "colorpal-icon",
            websiteUrl: URL(string: "https://colorpal.neat.software"),
            platforms: [.iOS]
        ),
        .init(
            appStoreId: "6824764923",
            bundleId: "neat.software.Sleepy",
            title: "Sleepy • Sleep Sounds & Clock",
            subtitle: "White Noise, Bedside Clock & Alarm",
            image: "sleepy-icon",
            websiteUrl: URL(string: "https://sleepy.neat.software"),
            platforms: [.iOS]
        )
    ]
}

public extension AppMarketManifest {
    static let allButSelf: [AppMarketApp] = {
        let thisBundleId = Bundle.main.bundleIdentifier?.lowercased() ?? ""
        return all.filter({ $0.bundleId.lowercased() != thisBundleId })
    }()

    /// macOS apps first, then iOS apps that have no Mac version
    static let sections: [(title: String, apps: [AppMarketApp])] = [
        ("macOS", allButSelf.filter { $0.platforms.contains(.macOS) }),
        ("iOS", allButSelf.filter { $0.platforms.contains(.iOS) && !$0.isUniversal })
    ].filter { !$0.apps.isEmpty }
}
