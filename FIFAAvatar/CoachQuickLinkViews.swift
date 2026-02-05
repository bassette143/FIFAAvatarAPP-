//
//  CoachQuickLinkViews.swift
//  FIFAAvatar
//
//  Created by Griselda Bassette on 1/14/26.
//
import SwiftUI

// ✅ Game Day Brief
struct CoachGamedayBriefView: View {
    @EnvironmentObject var adminStore: AdminGameCenterStore

    // ✅ DateFormatter must NOT be created inside the body builder
    private static let gameDateFormatter: DateFormatter = {
        let f = DateFormatter()
        f.dateStyle = .medium
        f.timeStyle = .short
        return f
    }()

    var body: some View {
        ZStack {
            LinearGradient(
                colors: [
                    Color("FIFA_PrimaryBlue").opacity(0.95),
                    Color("FIFA_Background"),
                    Color("FIFA_Red").opacity(0.85)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()

            ScrollView {
                VStack(alignment: .leading, spacing: 14) {

                    Text("Game Day Brief")
                        .font(.largeTitle.bold())
                        .foregroundColor(Color("FIFA_TextPrimary"))

                    card {
                        VStack(alignment: .leading, spacing: 10) {
                            infoRow("Location of Game", adminStore.stadiumName.isEmpty ? "TBD" : adminStore.stadiumName)
                            infoRow("Field", adminStore.fieldName.isEmpty ? "TBD" : adminStore.fieldName)

                            infoRow("Game Date & Time", Self.gameDateFormatter.string(from: adminStore.matchDate))

                            infoRow("Primary Gate / Entrance", adminStore.gateInfo.isEmpty ? "TBD" : adminStore.gateInfo)
                            infoRow("Team Side", adminStore.teamSide)

                            Divider().opacity(0.25)

                            infoRow("Time to Report to Field", adminStore.reportToFieldTime.isEmpty ? "TBD" : adminStore.reportToFieldTime)
                            infoRow("Depart Field After Game", adminStore.departFieldTime.isEmpty ? "TBD" : adminStore.departFieldTime)

                            Text("⚠️ Leave on time to avoid FIFA penalties unless staff instructs otherwise.")
                                .font(.caption)
                                .foregroundColor(Color("FIFA_Warning"))
                                .padding(.top, 2)

                            Divider().opacity(0.25)

                            infoRow("Athletic Trainer (Field)", adminStore.athleticTrainerName.isEmpty ? "TBD" : adminStore.athleticTrainerName)

                            Divider().opacity(0.25)

                            infoRow("Contact Person", contactLine)
                            Text("Use this contact in-app for questions, updates, and delays.")
                                .font(.caption)
                                .foregroundColor(Color("FIFA_TextSecondary"))
                        }
                    }

                    if adminStore.hasDelay {
                        card {
                            VStack(alignment: .leading, spacing: 8) {
                                Text("Delay Notice")
                                    .font(.headline)
                                    .foregroundColor(Color("FIFA_TextPrimary"))

                                Text("⚠️ Delay: \(adminStore.delayMinutes) minutes (\(adminStore.delayReason))")
                                    .foregroundColor(Color("FIFA_Warning"))
                                    .font(.body.weight(.semibold))
                            }
                        }
                    }

                    if !adminStore.weatherStatus.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                        card {
                            VStack(alignment: .leading, spacing: 8) {
                                Text("Weather")
                                    .font(.headline)
                                    .foregroundColor(Color("FIFA_TextPrimary"))
                                Text(adminStore.weatherStatus)
                                    .foregroundColor(Color("FIFA_TextSecondary"))
                            }
                        }
                    }

                    if !adminStore.dayOfScheduleNotes.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                        card {
                            VStack(alignment: .leading, spacing: 8) {
                                Text("Schedule Notes")
                                    .font(.headline)
                                    .foregroundColor(Color("FIFA_TextPrimary"))
                                Text(adminStore.dayOfScheduleNotes)
                                    .foregroundColor(Color("FIFA_TextSecondary"))
                            }
                        }
                    }

                    Spacer(minLength: 24)
                }
                .padding()
            }
        }
        .navigationTitle("Gameday Brief")
        .navigationBarTitleDisplayMode(.inline)
    }

    private var contactLine: String {
        let name = adminStore.contactName.isEmpty ? "TBD" : adminStore.contactName
        let role = adminStore.contactRole.isEmpty ? "" : " • \(adminStore.contactRole)"
        let phone = adminStore.contactPhone.isEmpty ? "" : " • \(adminStore.contactPhone)"
        let radio = adminStore.contactRadio.isEmpty ? "" : " • \(adminStore.contactRadio)"
        return "\(name)\(role)\(phone)\(radio)"
    }

    private func infoRow(_ label: String, _ value: String) -> some View {
        HStack(alignment: .top) {
            Text("\(label):")
                .foregroundColor(Color("FIFA_TextPrimary"))
                .font(.subheadline.weight(.semibold))
            Spacer()
            Text(value)
                .foregroundColor(Color("FIFA_TextSecondary"))
                .multilineTextAlignment(.trailing)
        }
    }

    private func card(@ViewBuilder content: () -> some View) -> some View {
        content()
            .padding()
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Color("FIFA_Card"))
            .clipShape(RoundedRectangle(cornerRadius: 18))
            .overlay(
                RoundedRectangle(cornerRadius: 18)
                    .stroke(Color("FIFA_PrimaryBlue").opacity(0.15), lineWidth: 1)
            )
    }
}

// ✅ Live Game Status
struct CoachLiveGameStatusView: View {
    @EnvironmentObject var adminStore: AdminGameCenterStore

    var body: some View {
        ZStack {
            Color("FIFA_Background").ignoresSafeArea()

            ScrollView {
                VStack(alignment: .leading, spacing: 14) {
                    Text("Live Game Status")
                        .font(.largeTitle.bold())
                        .foregroundColor(Color("FIFA_TextPrimary"))

                    if adminStore.hasDelay {
                        Text("⚠️ Delay: \(adminStore.delayMinutes) min (\(adminStore.delayReason))")
                            .foregroundColor(Color("FIFA_Warning"))
                            .font(.headline)
                    } else {
                        Text("✅ No active delays reported.")
                            .foregroundColor(Color("FIFA_Success"))
                            .font(.headline)
                    }

                    if !adminStore.closedGatesInfo.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                        Text("Gate Closures / Reroutes:")
                            .font(.headline)
                            .foregroundColor(Color("FIFA_TextPrimary"))
                        Text(adminStore.closedGatesInfo)
                            .foregroundColor(Color("FIFA_TextSecondary"))
                    }

                    if !adminStore.accessRouteNotes.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                        Text("Access Route Notes:")
                            .font(.headline)
                            .foregroundColor(Color("FIFA_TextPrimary"))
                        Text(adminStore.accessRouteNotes)
                            .foregroundColor(Color("FIFA_TextSecondary"))
                    }
                }
                .padding()
            }
        }
        .navigationTitle("Live Status")
        .navigationBarTitleDisplayMode(.inline)
    }
}

// ✅ Team Management
struct CoachTeamManagementView: View {
    var body: some View {
        ZStack {
            Color("FIFA_Background").ignoresSafeArea()

            VStack(spacing: 12) {
                Text("Team Management")
                    .font(.largeTitle.bold())
                    .foregroundColor(Color("FIFA_TextPrimary"))

                Text("Hook this to your roster + player profiles later.")
                    .foregroundColor(Color("FIFA_TextSecondary"))

                Spacer()
            }
            .padding()
        }
        .navigationTitle("Team Management")
        .navigationBarTitleDisplayMode(.inline)
    }
}

// ✅ FIFA Compliance
struct CoachComplianceView: View {
    var body: some View {
        List {
            NavigationLink("FIFA Legal Handbook") { LegalHandbookView() }
            NavigationLink("Rules & Penalties Overview") { CoachRulesView() }
        }
        .navigationTitle("FIFA Compliance")
        .navigationBarTitleDisplayMode(.inline)
    }
}

// ✅ Communication Tools
struct CoachCommunicationToolsView: View {
    var body: some View {
        List {
            NavigationLink("Message Staff & Players") { CoachMessagingView() }
            NavigationLink("Ask Administrators") { CoachAskAdminView() }
        }
        .navigationTitle("Communication")
        .navigationBarTitleDisplayMode(.inline)
    }
}

// ✅ Facilities & Emergency (FIXED: Stadium Map opens StadiumHubView)
struct CoachFacilitiesEmergencyView: View {
    var body: some View {
        List {
            // ✅ THIS is the key fix
            NavigationLink("Stadium Map") { StadiumHubView() }

            NavigationLink("Amenities (Water, Training Room)") { AmenitiesView() }
            NavigationLink("Emergency Protocols") { EmergencyProtocolView() }
            NavigationLink("Nearest Hospital") { HospitalLocatorView() }
        }
        .navigationTitle("Facilities & Emergency")
        .navigationBarTitleDisplayMode(.inline)
    }
}
