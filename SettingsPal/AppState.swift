//
//  AppState.swift
//  Settings Pal
//
//  Created by @gpoitch on 6/3/24.
//

import SwiftUI
import Contacts
import Sparkle

@MainActor
final class AppState: ObservableObject {
    @AppStorage("theme") var theme: Theme = .default
    @Published var searchText: String = ""
    @Published var userName: String?
    @Published var userAvatar: Data?
    @Published var contactsStatus = CNContactStore.authorizationStatus(for: .contacts)
    @Published var selectedTile: Tile?
    @Published var iconStyle = IconStyle.current
    @Published var softwareUpdateCount = SystemStatus.softwareUpdateCount()

    let sparkle = SPUStandardUpdaterController(startingUpdater: true, updaterDelegate: nil, userDriverDelegate: nil)

    lazy var keyboardNavigator = TileKeyboardNavigator(appState: self)

    /// Kept alive so Contacts posts change notifications to this app
    private let contactStore = CNContactStore()
    private var observers: [Task<Void, Never>] = []

    init() {
        if contactsStatus == .authorized {
            Task { await fetchMeContact() }
        }

        observers.append(Task { [weak self] in
            for await _ in NotificationCenter.default.notifications(named: NSApplication.didBecomeActiveNotification).map({ _ in () }) {
                guard let self else { return }
                self.refreshSystemStatus()
            }
        })

        // Reload the Me card when it changes in Contacts, or when the app comes back to the front
        for name in [Notification.Name.CNContactStoreDidChange, NSApplication.didBecomeActiveNotification] {
            observers.append(Task { [weak self] in
                for await _ in NotificationCenter.default.notifications(named: name).map({ _ in () }) {
                    guard let self else { return }
                    let status = CNContactStore.authorizationStatus(for: .contacts)
                    if status != self.contactsStatus { self.contactsStatus = status }
                    guard status == .authorized else { continue }
                    await self.fetchMeContact()
                }
            })
        }
    }

    private func refreshSystemStatus() {
        let style = IconStyle.current
        if style != iconStyle { iconStyle = style }
        let count = SystemStatus.softwareUpdateCount()
        if count != softwareUpdateCount { softwareUpdateCount = count }
    }

    private func fetchMeContact() async {
        let result = await Task.detached { () -> MeContact? in
            do {
                let contact = try CNContactStore().unifiedMeContactWithKeys(toFetch: [
                    CNContactFormatter.descriptorForRequiredKeys(for: .fullName),
                    CNContactThumbnailImageDataKey as CNKeyDescriptor,
                    CNContactImageDataAvailableKey as CNKeyDescriptor
                ])
                return MeContact(name: CNContactFormatter.string(from: contact, style: .fullName), avatar: contact.thumbnailImageData, hasImage: contact.imageDataAvailable)
            } catch {
                print("Failed to fetch contact: \(error)")
                return nil
            }
        }.value

        guard let result else { return }
        if result.name != userName {
            userName = result.name
        }
        // While Contacts syncs, the thumbnail can be missing even though the card has a photo:
        // keep the current one instead of flashing the default avatar
        let avatar = result.avatar ?? (result.hasImage ? userAvatar : nil)
        if avatar != userAvatar {
            userAvatar = avatar
        }
    }

    func fetchMeContactWithAccessRequest() {
        // To reset permissions for testing: `tccutil reset AddressBook`
        Task {
            let granted = (try? await CNContactStore().requestAccess(for: .contacts)) ?? false
            contactsStatus = CNContactStore.authorizationStatus(for: .contacts)
            if granted {
                await fetchMeContact()
            }
        }
    }
}

private struct MeContact: Sendable {
    let name: String?
    let avatar: Data?
    let hasImage: Bool
}
