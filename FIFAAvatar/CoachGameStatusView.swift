//
//  CoachGameStatusView.swift
//  FIFAAvatar
//
//  Created by Griselda Bassette on 12/4/25.
//

import SwiftUI

// MARK: - Today’s Match Status

struct CoachGameStatusView: View {
    var body: some View {
        ZStack {
            LinearGradient(
                colors: [.red, .white, .blue],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()

            VStack(alignment: .leading, spacing: 16) {
                Text("Today’s Match Status")
                    .font(.title.bold())
                    .foregroundColor(.white)

                VStack(alignment: .leading, spacing: 10) {
                    Label("Kickoff Time", systemImage: "clock")
                    Text("Will display current kickoff time, any delays, and match window from Admin Updates.")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                }
                .padding()
                .background(.ultraThinMaterial)
                .cornerRadius(16)

                VStack(alignment: .leading, spacing: 10) {
                    Label("Field & Gate", systemImage: "soccerball")
                    Text("Will show which field, gate, and bench side your team is assigned to.")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                }
                .padding()
                .background(.ultraThinMaterial)
                .cornerRadius(16)

                Spacer()
            }
            .padding()
        }
        .navigationTitle("Match Status")
        .navigationBarTitleDisplayMode(.inline)
    }
}
// MARK: - Warm-Up & Report Times

struct CoachTimelineView: View {
    var body: some View {
        ZStack {
            LinearGradient(
                colors: [.red, .white, .blue],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()

            VStack(alignment: .leading, spacing: 16) {
                Text("Warm-Up & Report Times")
                    .font(.title.bold())
                    .foregroundColor(.white)

                timelineRow(title: "Report to Stadium", detail: "Time from Admin Updates (e.g., 3:15 PM)")
                timelineRow(title: "Warm-Up Start", detail: "Warm-up window (e.g., 3:30–3:55 PM)")
                timelineRow(title: "Kickoff", detail: "Official kickoff time.")
                timelineRow(title: "Post-Game Field Time", detail: "Minutes allowed on field before penalty.")

                Spacer()
            }
            .padding()
        }
        .navigationTitle("Warm-Up Times")
        .navigationBarTitleDisplayMode(.inline)
    }

    private func timelineRow(title: String, detail: String) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(title)
                .font(.headline)
                .foregroundColor(.white)
            Text(detail)
                .font(.subheadline)
                .foregroundColor(.secondary)
        }
        .padding()
        .background(.ultraThinMaterial)
        .cornerRadius(14)
    }
}
// MARK: - Rules & Penalties Overview

struct CoachRulesView: View {
    var body: some View {
        ZStack {
            LinearGradient(
                colors: [.red, .white, .blue],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()

            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    Text("FIFA Rules & Penalties Overview")
                        .font(.title.bold())
                        .foregroundColor(.white)

                    rulesCard(
                        title: "Yellow Cards",
                        text: "Examples: dissent, delaying restart, persistent infringement, entering field without permission."
                    )

                    rulesCard(
                        title: "Red Cards",
                        text: "Examples: serious foul play, violent conduct, denying obvious goal-scoring opportunity, offensive or abusive language."
                    )

                    rulesCard(
                        title: "Technical Area & Field Access",
                        text: "Coaches must clear the field within the defined window after full-time to avoid penalties or competition sanctions."
                    )

                    Text("For full details, open the FIFA Legal Handbook.")
                        .font(.footnote)
                        .foregroundColor(.white.opacity(0.9))

                    NavigationLink {
                        LegalHandbookView()
                    } label: {
                        Label("Open FIFA Legal Handbook", systemImage: "book.closed.fill")
                            .font(.subheadline.bold())
                            .padding()
                            .frame(maxWidth: .infinity)
                            .background(Color.white.opacity(0.95))
                            .foregroundColor(.blue)
                            .cornerRadius(16)
                    }
                }
                .padding()
            }
        }
        .navigationTitle("Rules & Penalties")
        .navigationBarTitleDisplayMode(.inline)
    }

    private func rulesCard(title: String, text: String) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .font(.headline)
            Text(text)
                .font(.subheadline)
                .foregroundColor(.secondary)
        }
        .padding()
        .background(.ultraThinMaterial)
        .cornerRadius(16)
    }
}
// MARK: - Emergency Protocols

struct EmergencyProtocolView: View {
    var body: some View {
        ZStack {
            LinearGradient(
                colors: [.red, .white, .blue],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()

            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    Text("Emergency Protocols")
                        .font(.title.bold())
                        .foregroundColor(.white)

                    emergencyCard(
                        title: "On-Field Injury",
                        text: "1. Stop play if directed by referee.\n2. Athletic trainers / medical team enter when signaled.\n3. Follow FIFA concussion and serious injury guidelines.\n4. If player cannot safely exit, request stretcher and EMS."
                    )

                    emergencyCard(
                        title: "Concussion / Head Injury",
                        text: "Follow the competition’s concussion protocol. When in doubt, sit them out. Do not return to play unless cleared by qualified medical staff."
                    )

                    emergencyCard(
                        title: "Severe Emergency",
                        text: "Contact on-site medical / EMS immediately. Know the emergency exit route from your bench to the ambulance access point."
                    )

                    NavigationLink {
                        StadiumInfoView()
                    } label: {
                        Label("Full Stadium Emergency Info", systemImage: "info.circle.fill")
                            .font(.subheadline.bold())
                            .padding()
                            .frame(maxWidth: .infinity)
                            .background(Color.white.opacity(0.95))
                            .foregroundColor(.blue)
                            .cornerRadius(16)
                    }
                }
                .padding()
            }
        }
        .navigationTitle("Emergency Protocols")
        .navigationBarTitleDisplayMode(.inline)
    }

    private func emergencyCard(title: String, text: String) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .font(.headline)
            Text(text)
                .font(.subheadline)
                .foregroundColor(.secondary)
        }
        .padding()
        .background(.ultraThinMaterial)
        .cornerRadius(16)
    }
}
// MARK: - Nearest Hospital

struct HospitalLocatorView: View {
    var body: some View {
        ZStack {
            LinearGradient(
                colors: [.red, .white, .blue],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()

            VStack(alignment: .leading, spacing: 16) {
                Text("Nearest Hospital")
                    .font(.title.bold())
                    .foregroundColor(.white)

                VStack(alignment: .leading, spacing: 8) {
                    Label("Primary Emergency Hospital", systemImage: "cross.case.fill")
                        .font(.headline)

                    Text("This area will list the designated hospital for the venue, address, and estimated drive time.")
                        .font(.subheadline)
                        .foregroundColor(.secondary)

                    Text("Coaches should confirm transport plan with medical staff before kickoff.")
                        .font(.footnote)
                        .foregroundColor(.secondary)
                }
                .padding()
                .background(.ultraThinMaterial)
                .cornerRadius(16)

                Spacer()
            }
            .padding()
        }
        .navigationTitle("Nearest Hospital")
        .navigationBarTitleDisplayMode(.inline)
    }
}
