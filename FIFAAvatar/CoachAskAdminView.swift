//
//  CoachAskAdminView.swift
//  FIFAAvatar
//
//  Created by Griselda Bassette on 12/4/25.
//
import SwiftUI

struct CoachAskAdminView: View {

    @EnvironmentObject var store: CoachAdminMessageStore

    // ✅ Identify which coach is asking (you can pass a real name later)
    var coachName: String = "Coach Smith"

    @State private var conversationID: UUID? = nil
    @State private var messageText: String = ""
    @State private var showReactionsForMessageID: UUID? = nil

    var body: some View {
        ZStack {
            LinearGradient(colors: [.red, .white, .blue],
                           startPoint: .topLeading,
                           endPoint: .bottomTrailing)
            .ignoresSafeArea()

            VStack {
                if let convo = currentConversation {
                    ScrollView {
                        VStack(alignment: .leading, spacing: 12) {
                            ForEach(convo.messages) { msg in
                                messageBubble(msg, in: convo.id)
                            }

                            if convo.isTyping {
                                HStack {
                                    Text("Admin is typing…")
                                        .font(.caption)
                                        .foregroundColor(.white.opacity(0.7))
                                    Spacer()
                                }
                            }
                        }
                        .padding()
                    }

                    HStack(spacing: 12) {
                        TextField("Ask admin a question…", text: $messageText)
                            .padding()
                            .background(Color.white)
                            .cornerRadius(12)

                        Button("Send") {
                            sendCoachMessage(conversationID: convo.id)
                        }
                        .padding(.horizontal)
                        .foregroundColor(.white)
                    }
                    .padding()
                } else {
                    ProgressView("Loading…")
                        .tint(.white)
                        .padding()
                }
            }
        }
        .navigationTitle("Ask Administrators")
        .navigationBarTitleDisplayMode(.inline)
        .onAppear {
            // ✅ Get (or create) the conversation in the store one time
            conversationID = store.createConversationIfNeeded(coachName: coachName)

            if let id = conversationID {
                store.markAllAsRead(conversationID: id)
            }
        }
    }

    // MARK: - Helpers

    private var currentConversation: CoachConversation? {
        guard let id = conversationID else { return nil }
        return store.conversations.first(where: { $0.id == id })
    }

    private func sendCoachMessage(conversationID: UUID) {
        let trimmed = messageText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }

        store.sendMessage(trimmed, from: .coach, in: conversationID)
        messageText = ""

        // Optional: simulate admin typing + reply (remove later if you do real admin)
        store.simulateAdminReply(in: conversationID)
    }

    @ViewBuilder
    private func messageBubble(_ msg: CoachAdminMessage, in conversationID: UUID) -> some View {
        VStack(alignment: msg.sender == .coach ? .trailing : .leading, spacing: 6) {

            HStack {
                if msg.sender == .coach { Spacer() }

                Text(msg.text)
                    .padding()
                    .background(msg.sender == .coach ? Color.blue : Color.white)
                    .foregroundColor(msg.sender == .coach ? .white : .black)
                    .cornerRadius(12)
                    .onLongPressGesture {
                        showReactionsForMessageID = msg.id
                    }

                if msg.sender == .admin { Spacer() }
            }

            if let reaction = msg.reaction {
                HStack {
                    if msg.sender == .coach { Spacer() }
                    Text(reaction).font(.title2)
                    if msg.sender == .admin { Spacer() }
                }
            }

            if msg.sender == .coach {
                Text(msg.isRead ? "Seen" : "Delivered")
                    .font(.caption2)
                    .foregroundColor(.white.opacity(0.6))
                    .frame(maxWidth: .infinity, alignment: .trailing)
            }

            if showReactionsForMessageID == msg.id {
                ReactionPopup { emoji in
                    store.addReaction(emoji, toMessageID: msg.id, in: conversationID)
                    showReactionsForMessageID = nil
                }
            }
        }
    }
}

#Preview {
    NavigationStack {
        CoachAskAdminView(coachName: "Coach Smith")
    }
    .environmentObject(CoachAdminMessageStore())
}
