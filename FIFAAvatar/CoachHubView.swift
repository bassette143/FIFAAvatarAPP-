//
//  CoachHubView.swift
//  FIFAAvatar
//
//  Created by Griselda Bassette on 11/19/25.
//
import SwiftUI

struct CoachHubView: View {
    @State private var titleWave = false

    // ✅ GAME INFO (Admin-filled later)
    @State private var gameLocation: String = "Hard Rock Stadium – Miami Gardens, FL"
    @State private var gameDate: String = "Sep 15, 2026"
    @State private var gameTime: String = "7:30 PM"
    @State private var reportToFieldTime: String = "5:45 PM"
    @State private var departFieldTime: String = "No later than 10 min after final whistle"

    // ✅ REQUIRED NAMES
    @State private var athleticTrainerName: String = "Grace Bassette, ATC"
    @State private var contactName: String = "Alicia Nelson"
    @State private var contactRole: String = "Game Operations"
    @State private var contactNote: String = "Use this contact in-app for questions, updates, and delays."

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

            VStack(spacing: 0) {

                // HEADER
                VStack(spacing: 10) {
                    Text("WELCOME TO FIFA 2026")
                        .font(.system(size: 30, weight: .heavy, design: .rounded))
                        .foregroundColor(Color("FIFA_Background"))
                        .shadow(radius: 6)
                        .offset(y: titleWave ? -3 : 3)
                        .animation(.easeInOut(duration: 1.4).repeatForever(autoreverses: true), value: titleWave)

                    Text("International Coaches Hub")
                        .font(.title2.weight(.semibold))
                        .foregroundColor(Color("FIFA_Background").opacity(0.95))
                }
                .padding(.top, 40)
                .padding(.bottom, 10)

                // CONTENT (no inner NavigationStack)
                List {

                    fifaSection(title: "Game Day Brief") {
                        VStack(alignment: .leading, spacing: 10) {

                            briefRow(label: "Location of Game", value: gameLocation)
                            briefRow(label: "Game Date", value: gameDate)
                            briefRow(label: "Game Time", value: gameTime)

                            Divider().opacity(0.3)

                            briefRow(label: "Time to Report to Field", value: reportToFieldTime)
                            briefRow(label: "Depart Field After Game", value: departFieldTime)

                            Text("⚠️ Leaving late may trigger penalties.")
                                .font(.caption)
                                .foregroundColor(Color("FIFA_Warning"))

                            Divider().opacity(0.3)

                            briefRow(label: "Athletic Trainer (Field)", value: athleticTrainerName)

                            Divider().opacity(0.3)

                            briefRow(label: "Contact Person", value: "\(contactName) • \(contactRole)")
                            Text(contactNote)
                                .font(.caption)
                                .foregroundColor(Color("FIFA_TextSecondary"))

                            VStack(spacing: 8) {
                                NavigationLink("Rules & Regulations (Handbook)") { LegalHandbookView() }
                                NavigationLink("Rules & Penalties Overview") { CoachRulesView() }
                            }
                            .padding(.top, 6)
                        }
                        .padding(.vertical, 6)
                    }

                    fifaSection(title: "Live Game Status") {
                        NavigationLink("Today’s Match Status") { CoachGameStatusView() }
                        NavigationLink("Warm-Up & Report Times") { CoachTimelineView() }
                        NavigationLink("Delays & Weather Alerts") { WeatherAlertView() }
                    }

                    fifaSection(title: "Team Management") {
                        NavigationLink("Team Roster") { RosterView() }
                        NavigationLink("Player Profiles") { PlayerProfilesView() }
                        NavigationLink("Medical & Concussion Docs") { MedicalDocsView() }
                    }

                    fifaSection(title: "FIFA Compliance") {
                        NavigationLink("FIFA Legal Handbook") { LegalHandbookView() }
                        NavigationLink("Rules & Penalties Overview") { CoachRulesView() }
                    }

                    fifaSection(title: "Communication Tools") {
                        NavigationLink("Message Coaches") { CoachMessagingView() }
                        NavigationLink("Message Players") { PlayerMessagingView() }
                        NavigationLink("Ask Administrators") { CoachAskAdminView() }
                    }

                    fifaSection(title: "Facilities & Emergency") {
                        // ✅ FIX: go to StadiumHubView (interactive map)
                        NavigationLink("Stadium Map", destination: StadiumHubView())

                        NavigationLink("Amenities (Water, Training Room)", destination: AmenitiesView())
                        NavigationLink("Emergency Protocols", destination: EmergencyProtocolView())
                        NavigationLink("Nearest Hospital", destination: HospitalLocatorView())
                    
                    }

                    fifaSection(title: "Smart Assistant") {
                        NavigationLink("Coach AI Assistant") { AICoachAssistantView() }
                    }
                }
                .scrollContentBackground(.hidden)
                .background(Color.clear)

                Spacer()
            }
        }
        .onAppear { titleWave = true }
    }

    private func briefRow(label: String, value: String) -> some View {
        HStack {
            Text("\(label):")
                .font(.subheadline.weight(.semibold))
                .foregroundColor(Color("FIFA_TextPrimary"))
            Spacer()
            Text(value)
                .font(.subheadline)
                .foregroundColor(Color("FIFA_TextSecondary"))
                .multilineTextAlignment(.trailing)
        }
    }

    private func fifaSection<Content: View>(
        title: String,
        @ViewBuilder content: () -> Content
    ) -> some View {
        Section {
            content()
                .listRowBackground(Color("FIFA_Card").opacity(0.92))
        } header: {
            Text(title)
                .foregroundColor(Color("FIFA_PrimaryBlue"))
                .font(.headline)
        }
    }
}

#Preview {
    NavigationStack {
        CoachHubView()
            .environmentObject(AdminGameCenterStore())
            .environmentObject(CoachAdminMessageStore())
    }
}
