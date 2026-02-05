//
//  AdminUpdatesView.swift
//  FIFAAvatar
//
//  Created by Griselda Bassette on 11/25/25.
//


import SwiftUI

struct AdminUpdatesView: View {

    @EnvironmentObject var adminStore: AdminGameCenterStore
    @State private var sendConfirmation: Bool = false

    private let sideOptions = [
        "Home Bench", "Away Bench", "North Sideline", "South Sideline", "East Stand", "West Stand"
    ]

    private let delayReasons = ["Weather", "Security", "Transport", "Field Issue", "Other"]

    var body: some View {
        ZStack {
            LinearGradient(
                colors: [Color.red, Color.white, Color.blue],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()

            // subtle sparkle overlay
            RadialGradient(
                colors: [Color.white.opacity(0.25), Color.clear],
                center: .topTrailing,
                startRadius: 10,
                endRadius: 300
            )
            .ignoresSafeArea()
            .blendMode(.screen)

            ScrollView {
                VStack(alignment: .leading, spacing: 24) {

                    // HEADER
                    VStack(alignment: .leading, spacing: 10) {
                        Text("FIFA 2026\nAdmin Game Center")
                            .font(.system(.largeTitle, design: .rounded, weight: .bold))
                            .foregroundColor(.white)

                        Text("Publish match info for coaches: date/time, location, report/depart times, trainer, contact, delays, and weather.")
                            .foregroundColor(.white.opacity(0.9))
                            .font(.subheadline)

                        HStack(spacing: 8) {
                            Image(systemName: "globe.europe.africa.fill")
                                .foregroundColor(.yellow)
                            Text("Official Game Updates • Coaches see this in their hub")
                                .font(.caption)
                                .foregroundColor(.white.opacity(0.9))
                        }
                        .padding(.horizontal, 10)
                        .padding(.vertical, 6)
                        .background(Color.black.opacity(0.25))
                        .clipShape(Capsule())
                    }
                    .padding(.top, 12)

                    // MATCH DETAILS
                    sectionCard(title: "Match Details", systemImage: "soccerball") {
                        VStack(alignment: .leading, spacing: 12) {
                            styledTextField("Match / Teams (e.g. USA vs Mexico)", text: $adminStore.matchName)

                            DatePicker("Match Date & Time", selection: $adminStore.matchDate)
                                .labelsHidden()
                                .datePickerStyle(.compact)
                                .tint(.blue)

                            styledTextField("Stadium Name (e.g. Hard Rock Stadium)", text: $adminStore.stadiumName)
                            styledTextField("Field Name/Number (e.g. Field 2)", text: $adminStore.fieldName)
                        }
                    }

                    // COACH TIMING (NEW)
                    sectionCard(title: "Coach Timing (Penalties)", systemImage: "clock.fill") {
                        VStack(alignment: .leading, spacing: 12) {
                            styledTextField("Time to Report to Field (e.g. 5:45 PM)", text: $adminStore.reportToFieldTime)
                            styledTextField("Depart Field After Game (e.g. within 10 min)", text: $adminStore.departFieldTime)

                            Text("⚠️ Coaches should follow depart time to avoid FIFA penalties unless staff instructs otherwise.")
                                .font(.footnote)
                                .foregroundColor(.white.opacity(0.85))
                        }
                    }

                    // ATHLETIC TRAINER (NEW)
                    sectionCard(title: "Athletic Trainer (On Field)", systemImage: "cross.case.fill") {
                        styledTextField("Athletic Trainer Name", text: $adminStore.athleticTrainerName)
                    }

                    // ACCESS & FIELD SIDE
                    sectionCard(title: "Access & Field Location", systemImage: "map") {
                        VStack(alignment: .leading, spacing: 12) {
                            styledTextField("Primary Gate / Entrance (e.g. Gate D)", text: $adminStore.gateInfo)

                            Picker("Team Side / Location", selection: $adminStore.teamSide) {
                                ForEach(sideOptions, id: \.self) { side in
                                    Text(side).tag(side)
                                }
                            }
                            .pickerStyle(.menu)

                            Text("Team Access Route (how to reach locker rooms / field)")
                                .font(.subheadline)
                                .foregroundColor(.white.opacity(0.9))

                            styledEditor(text: $adminStore.accessRouteNotes, minHeight: 80)
                        }
                    }

                    // DELAYS & WEATHER
                    sectionCard(title: "Delays & Weather", systemImage: "clock.badge.exclamationmark") {
                        VStack(alignment: .leading, spacing: 12) {

                            Toggle(isOn: $adminStore.hasDelay) {
                                Text("There is a game delay")
                                    .foregroundColor(.white)
                            }

                            if adminStore.hasDelay {
                                Picker("Delay Reason", selection: $adminStore.delayReason) {
                                    ForEach(delayReasons, id: \.self) { reason in
                                        Text(reason).tag(reason)
                                    }
                                }
                                .pickerStyle(.menu)

                                HStack {
                                    Text("Delay (minutes):")
                                        .foregroundColor(.white)
                                    styledNumberField("0", value: $adminStore.delayMinutes)
                                        .frame(width: 90)
                                }
                            }

                            Text("Weather Status / Alerts")
                                .font(.subheadline)
                                .foregroundColor(.white.opacity(0.9))
                            styledEditor(text: $adminStore.weatherStatus, minHeight: 80)

                            Text("Day-of-Game Schedule Notes")
                                .font(.subheadline)
                                .foregroundColor(.white.opacity(0.9))
                            styledEditor(text: $adminStore.dayOfScheduleNotes, minHeight: 80)
                        }
                    }

                    // GATE CLOSURES
                    sectionCard(title: "Gate Closures", systemImage: "xmark.octagon") {
                        Text("Closed Gates & Alternate Routes")
                            .font(.subheadline)
                            .foregroundColor(.white.opacity(0.9))

                        styledEditor(text: $adminStore.closedGatesInfo, minHeight: 80)
                    }

                    // CONTACT PERSON
                    sectionCard(title: "Contact for Questions", systemImage: "person.crop.circle.badge.questionmark") {
                        VStack(alignment: .leading, spacing: 12) {
                            styledTextField("Contact Name", text: $adminStore.contactName)
                            styledTextField("Role (e.g. Venue Coordinator)", text: $adminStore.contactRole)

                            styledTextField("Phone / WhatsApp", text: $adminStore.contactPhone)
                                .keyboardType(.phonePad)

                            styledTextField("Radio Channel / Other (optional)", text: $adminStore.contactRadio)
                        }
                    }

                    // PREVIEW
                    sectionCard(title: "Preview: What Coaches Will See", systemImage: "eye") {
                        Text(previewMessage)
                            .font(.footnote)
                            .foregroundColor(.white)
                            .padding(8)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .background(Color.black.opacity(0.25))
                            .clipShape(RoundedRectangle(cornerRadius: 12))
                    }

                    // SAVE BUTTON
                    Button {
                        sendConfirmation = true
                    } label: {
                        HStack {
                            Spacer()
                            Text("Save & Send Update to Coaches")
                                .font(.headline)
                                .padding()
                            Spacer()
                        }
                        .background(
                            LinearGradient(colors: [.green, .mint],
                                           startPoint: .leading,
                                           endPoint: .trailing)
                        )
                        .foregroundColor(.white)
                        .clipShape(RoundedRectangle(cornerRadius: 20))
                        .shadow(radius: 6, y: 4)
                    }
                    .padding(.top, 4)

                    if sendConfirmation {
                        Text("✅ Saved. Coaches Hub will display the updated info.")
                            .font(.subheadline)
                            .foregroundColor(.green.opacity(0.98))
                    }
                }
                .padding(20)
            }
        }
        .navigationTitle("Admins")
        .navigationBarTitleDisplayMode(.inline)
    }

    // MARK: - PREVIEW MESSAGE BUILDER
    private var previewMessage: String {
        var parts: [String] = []

        if !adminStore.matchName.isEmpty { parts.append("Match: \(adminStore.matchName)") }

        let f = DateFormatter()
        f.dateStyle = .short
        f.timeStyle = .short
        parts.append("Kickoff: \(f.string(from: adminStore.matchDate))")

        if !adminStore.stadiumName.isEmpty { parts.append("Stadium: \(adminStore.stadiumName)") }
        if !adminStore.fieldName.isEmpty { parts.append("Field: \(adminStore.fieldName)") }
        if !adminStore.gateInfo.isEmpty { parts.append("Primary Entrance: \(adminStore.gateInfo)") }

        parts.append("Team Location: \(adminStore.teamSide)")

        if !adminStore.reportToFieldTime.isEmpty { parts.append("Report to Field: \(adminStore.reportToFieldTime)") }
        if !adminStore.departFieldTime.isEmpty { parts.append("Depart After Game: \(adminStore.departFieldTime)") }
        if !adminStore.athleticTrainerName.isEmpty { parts.append("Athletic Trainer: \(adminStore.athleticTrainerName)") }

        if adminStore.hasDelay { parts.append("DELAY: \(adminStore.delayMinutes) minutes (\(adminStore.delayReason)).") }
        if !adminStore.weatherStatus.isEmpty { parts.append("Weather: \(adminStore.weatherStatus)") }
        if !adminStore.dayOfScheduleNotes.isEmpty { parts.append("Schedule Notes: \(adminStore.dayOfScheduleNotes)") }
        if !adminStore.closedGatesInfo.isEmpty { parts.append("Gate Closures: \(adminStore.closedGatesInfo)") }
        if !adminStore.accessRouteNotes.isEmpty { parts.append("Access Route: \(adminStore.accessRouteNotes)") }

        if !adminStore.contactName.isEmpty {
            var contactLine = "Contact: \(adminStore.contactName)"
            if !adminStore.contactRole.isEmpty { contactLine += " (\(adminStore.contactRole))" }
            if !adminStore.contactPhone.isEmpty { contactLine += " • \(adminStore.contactPhone)" }
            if !adminStore.contactRadio.isEmpty { contactLine += " • \(adminStore.contactRadio)" }
            parts.append(contactLine)
        }

        return parts.joined(separator: "\n\n")
    }

    // MARK: - REUSABLE SECTION CARD
    @ViewBuilder
    private func sectionCard<Content: View>(
        title: String,
        systemImage: String,
        @ViewBuilder content: () -> Content
    ) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 8) {
                Image(systemName: systemImage)
                    .foregroundColor(.cyan)
                Text(title)
                    .font(.headline)
                    .foregroundColor(.white)
            }
            content()
        }
        .padding()
        .background(.ultraThinMaterial)
        .clipShape(RoundedRectangle(cornerRadius: 18))
        .overlay(
            RoundedRectangle(cornerRadius: 18)
                .stroke(Color.white.opacity(0.18), lineWidth: 1)
        )
    }

    // MARK: - Styled Inputs
    private func styledTextField(_ placeholder: String, text: Binding<String>) -> some View {
        TextField(placeholder, text: text)
            .padding(10)
            .background(Color.white.opacity(0.95))
            .cornerRadius(10)
            .foregroundColor(.black)
    }

    private func styledNumberField(_ placeholder: String, value: Binding<Int>) -> some View {
        TextField(placeholder, value: value, formatter: NumberFormatter())
            .padding(10)
            .background(Color.white.opacity(0.95))
            .cornerRadius(10)
            .foregroundColor(.black)
            .keyboardType(.numberPad)
    }

    private func styledEditor(text: Binding<String>, minHeight: CGFloat) -> some View {
        TextEditor(text: text)
            .frame(minHeight: minHeight)
            .padding(8)
            .background(Color.black.opacity(0.25))
            .clipShape(RoundedRectangle(cornerRadius: 12))
            .foregroundColor(.white)
    }
}

#Preview {
    NavigationStack {
        AdminUpdatesView()
            .environmentObject(AdminGameCenterStore())
    }
}
