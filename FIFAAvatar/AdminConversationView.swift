//
//  AdminConversationView.swift
//  FIFAAvatar
//
//  Created by Griselda Bassette on 12/4/25.
//
import SwiftUI

struct AdminConversationView: View {

    @EnvironmentObject var store: CoachAdminMessageStore
    let conversationID: UUID

    @State private var messageText: String = ""
    @State private var showReactionsForID: UUID? = nil

    var body: some View {
        ZStack {
            LinearGradient(
                colors: [.red, .white, .blue],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()

            if let convo = store.conversation(withID: conversationID) {

                VStack {
                    ScrollView {
                        VStack(spacing: 16) {
                            ForEach(convo.messages) { msg in
                                messageBubble(msg)
                            }

                            if convo.isTyping {
                                HStack {
                                    Text("Admin is typing…")
                                        .font(.caption)
                                        .foregroundColor(.white.opacity(0.75))
                                    Spacer()
                                }
                            }
                        }
                        .padding()
                    }

                    HStack(spacing: 12) {
                        TextField("Reply to coach…", text: $messageText)
                            .padding(10)
                            .background(Color.white.opacity(0.95))
                            .cornerRadius(12)

                        Button {
                            let trimmed = messageText.trimmingCharacters(in: .whitespacesAndNewlines)
                            guard !trimmed.isEmpty else { return }
                            store.sendMessage(trimmed, from: .admin, in: conversationID)
                            messageText = ""
                        } label: {
                            Text("Send")
                                .fontWeight(.semibold)
                                .padding(.horizontal, 16)
                                .padding(.vertical, 10)
                                .background(Color.green)
                                .foregroundColor(.white)
                                .cornerRadius(12)
                        }
                    }
                    .padding()
                    .background(Color.black.opacity(0.15))
                }
                .navigationTitle(convo.coachName)
                .navigationBarTitleDisplayMode(.inline)
                .onAppear {
                    store.markAllAsRead(conversationID: conversationID) // ✅ correct signature
                }

            } else {
                Text("Conversation not found.")
                    .foregroundColor(.white)
                    .padding()
            }
        }
    }

    @ViewBuilder
    private func messageBubble(_ msg: CoachAdminMessage) -> some View {
        VStack(alignment: msg.sender == .admin ? .trailing : .leading, spacing: 4) {

            HStack {
                if msg.sender == .admin { Spacer() }

                Text(msg.text)
                    .padding(10)
                    .background(msg.sender == .admin ? Color.green.opacity(0.95) : Color.white.opacity(0.95))
                    .foregroundColor(.black)
                    .cornerRadius(14)
                    .shadow(radius: 2, y: 1)
                    .onLongPressGesture {
                        showReactionsForID = msg.id
                    }

                if msg.sender == .coach { Spacer() }
            }

            if let reaction = msg.reaction {
                HStack {
                    if msg.sender == .admin { Spacer() }
                    Text(reaction).font(.title2)
                    if msg.sender == .coach { Spacer() }
                }
            }

            if showReactionsForID == msg.id {
                ReactionPopup { emoji in
                    store.addReaction(emoji, toMessageID: msg.id, in: conversationID) // ✅ correct signature
                    showReactionsForID = nil
                }
            }
        }
    }
}

#Preview {
    let store = CoachAdminMessageStore()
    let convoID = store.createConversationIfNeeded(coachName: "Coach Alvarez")
    store.sendMessage("What time is warm-up?", from: .coach, in: convoID)
    store.sendMessage("Warm-up 3:30 PM. Kickoff 4:00 PM.", from: .admin, in: convoID)

    return NavigationStack {
        AdminConversationView(conversationID: convoID)
    }
    .environmentObject(store)
}
