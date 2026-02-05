//
//  FIFAAvatarApp.swift
//  FIFAAvatar
//
//  Created by Griselda Bassette on 11/3/25.
//
import SwiftUI

@main
struct FIFAAvatarApp: App {

    @StateObject private var coachAdminStore = CoachAdminMessageStore()
    @StateObject private var adminStore = AdminGameCenterStore()   // ✅ ADD THIS

    var body: some Scene {
        WindowGroup {
            NavigationStack {
                LoginView()
            }
            .environmentObject(coachAdminStore)
            .environmentObject(adminStore) // ✅ REQUIRED FOR AdminUpdatesView
        }
    }
}
