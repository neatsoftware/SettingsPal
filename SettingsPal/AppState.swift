//
//  AppState.swift
//  Settings Pal
//
//  Created by @gpoitch on 6/3/24.
//

import SwiftUI
import Contacts
#if !APP_STORE
import Sparkle
#endif

@MainActor
final class AppState: ObservableObject {
    @AppStorage("theme") var theme: Theme = .default
    @Published var searchText: String = ""
    @Published var userName: String?
    @Published var userAvatar: Data?
    @Published var contactsStatus = CNContactStore.authorizationStatus(for: .contacts)

    #if !APP_STORE
    let sparkle = SPUStandardUpdaterController(startingUpdater: true, updaterDelegate: nil, userDriverDelegate: nil)
    #endif

    init() {
        if contactsStatus == .authorized {
            Task { await fetchMeContact() }
        }
    }

    private func fetchMeContact() async {
        let result = await Task.detached { () -> (name: String?, avatar: Data?)? in
            do {
                let contact = try CNContactStore().unifiedMeContactWithKeys(toFetch: [
                    CNContactFormatter.descriptorForRequiredKeys(for: .fullName),
                    CNContactThumbnailImageDataKey as CNKeyDescriptor
                ])
                return (CNContactFormatter.string(from: contact, style: .fullName), contact.thumbnailImageData)
            } catch {
                print("Failed to fetch contact: \(error)")
                return nil
            }
        }.value

        guard let result else { return }
        userName = result.name
        userAvatar = result.avatar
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
