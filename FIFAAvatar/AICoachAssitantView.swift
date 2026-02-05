//
//  AICoachAssitantView.swift
//  FIFAAvatar
//
//  Created by Griselda Bassette on 1/14/26.
//
import SwiftUI

struct AICoachAssistantView: View {

    // ✅ Admin-filled data source
    @EnvironmentObject var adminStore: AdminGameCenterStore

    // ✅ Messaging store (even if not used yet, it must exist in Environment)
    @EnvironmentObject var coachAdminStore: CoachAdminMessageStore

    // ✅ Local UI state
    @State private var messages: [CoachChatMessage] = [
        .init(isUser: false, text: "Hi Coach. Ask me about kickoff time, delays, report/depart times, rules, or today’s athletic trainer.")
    ]
    @State private var userInput: String = ""
    @State private var isSending: Bool = false

    var body: some View {
        ZStack {
            LinearGradient(
                colors: [
                    Color.blue.opacity(0.9),
                    Color.white,
                    Color.red.opacity(0.85)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()

            VStack(spacing: 16) {
                header
                chatCard
                quickLinks
                inputBar
            }
            .padding()
        }
        .navigationTitle("AI Assistant")
        .navigationBarTitleDisplayMode(.inline)
        .onAppear {
            if adminStore.hasDelay {
                messages.append(.init(
                    isUser: false,
                    text: "⚠️ Current delay: \(adminStore.delayReason) (\(adminStore.delayMinutes) min)."
                ))
            }
        }
    }

    // MARK: - Header
    private var header: some View {
        HStack(spacing: 12) {
            Image("playeravatar")
                .resizable()
                .scaledToFit()
                .frame(width: 60, height: 60)
                .clipShape(Circle())
                .shadow(radius: 6)

            VStack(alignment: .leading) {
                Text("Coach AI Assistant")
                    .font(.title2.bold())
                    .foregroundColor(.white)

                Text("Admin & coaching support")
                    .font(.caption)
                    .foregroundColor(.white.opacity(0.9))
            }

            Spacer()
        }
    }

    // MARK: - Chat
    private var chatCard: some View {
        ScrollView {
            VStack(spacing: 10) {
                ForEach(messages) { msg in
                    HStack {
                        if msg.isUser { Spacer() }

                        Text(msg.text)
                            .padding(12)
                            .foregroundColor(msg.isUser ? .white : .black)
                            .background(
                                RoundedRectangle(cornerRadius: 16)
                                    .fill(msg.isUser ? Color.red : Color.white.opacity(0.95))
                            )
                            .frame(maxWidth: 320, alignment: msg.isUser ? .trailing : .leading)

                        if !msg.isUser { Spacer() }
                    }
                }
            }
            .padding(.vertical, 10)
            .padding(.horizontal, 8)
        }
        .frame(minHeight: 220)
        .background(Color.white.opacity(0.85))
        .clipShape(RoundedRectangle(cornerRadius: 18))
        .shadow(radius: 6)
    }

    // MARK: - Quick Links
    private var quickLinks: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Quick Access")
                .font(.headline)

            NavigationLink("📋 Gameday Brief") { CoachGamedayBriefView() }
            NavigationLink("⏱ Live Game Status") { CoachLiveGameStatusView() }
            NavigationLink("👥 Team Management") { CoachTeamManagementView() }
            NavigationLink("📖 FIFA Compliance") { CoachComplianceView() }
            NavigationLink("💬 Communication Tools") { CoachCommunicationToolsView() }
            NavigationLink("🚑 Facilities & Emergency") { CoachFacilitiesEmergencyView() }
        }
        .padding()
        .background(Color.white.opacity(0.9))
        .clipShape(RoundedRectangle(cornerRadius: 18))
    }

    // MARK: - Input
    private var inputBar: some View {
        HStack(spacing: 10) {
            TextField("Ask a question…", text: $userInput)
                .textFieldStyle(.roundedBorder)

            Button {
                send()
            } label: {
                Text(isSending ? "…" : "Send")
            }
            .disabled(userInput.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty || isSending)
            .buttonStyle(.borderedProminent)
        }
    }

    // MARK: - Logic
    private func send() {
        let trimmed = userInput.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }

        messages.append(.init(isUser: true, text: trimmed))
        userInput = ""
        isSending = true

        let reply = generateReply(for: trimmed)
        messages.append(.init(isUser: false, text: reply))

        isSending = false
    }

    private func generateReply(for question: String) -> String {
        let q = question.lowercased()

        if adminStore.hasDelay {
            return "There is currently a delay due to \(adminStore.delayReason). Estimated delay: \(adminStore.delayMinutes) minutes."
        }

        if q.contains("start") || q.contains("kickoff") || q.contains("time") {
            return "Kickoff is scheduled for \(adminStore.matchDate.formatted(date: .omitted, time: .shortened))."
        }

        if q.contains("report") {
            return adminStore.reportToFieldTime.isEmpty
            ? "Report-to-field time is not posted yet."
            : "Report to field: \(adminStore.reportToFieldTime)."
        }

        if q.contains("depart") || q.contains("leave") {
            return adminStore.departFieldTime.isEmpty
            ? "Depart-after-game time is not posted yet."
            : "Depart field after game: \(adminStore.departFieldTime)."
        }

        if q.contains("trainer") || q.contains("athletic trainer") {
            return "The assigned athletic trainer today is \(adminStore.athleticTrainerName.isEmpty ? "TBD" : adminStore.athleticTrainerName)."
        }

        if q.contains("contact") || q.contains("who do i call") {
            if adminStore.contactName.isEmpty { return "No contact person is posted yet." }
            var line = "\(adminStore.contactName)"
            if !adminStore.contactRole.isEmpty { line += " (\(adminStore.contactRole))" }
            if !adminStore.contactPhone.isEmpty { line += " • \(adminStore.contactPhone)" }
            return "Contact: \(line)"
        }

        return "Check Quick Access below for details, or ask: kickoff time, delays, report/depart time, trainer, or contact."
    }
}

// MARK: - Local model
struct CoachChatMessage: Identifiable {
    let id = UUID()
    let isUser: Bool
    let text: String
}

// MARK: - Preview (WITH ENV OBJECTS)
#Preview {
    let admin = AdminGameCenterStore()
    admin.hasDelay = true
    admin.delayReason = "Weather"
    admin.delayMinutes = 30
    admin.athleticTrainerName = "Grace Bassette, ATC"
    admin.reportToFieldTime = "5:45 PM"
    admin.departFieldTime = "No later than 10 min after final whistle"
    admin.contactName = "Alicia Nelson"
    admin.contactRole = "Game Operations"
    admin.contactPhone = "305-555-1212"

    return NavigationStack {
        AICoachAssistantView()
            .environmentObject(admin)
            .environmentObject(CoachAdminMessageStore())
    }
}
