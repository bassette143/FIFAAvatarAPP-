//
//  CoachAdminMessageStore.swift
//  FIFAAvatar
//
//  Created by Griselda Bassette on 1/13/26.
//
import Foundation

final class CoachAdminMessageStore: ObservableObject {

    @Published var conversations: [CoachConversation] = []

    // MARK: - Create / Get conversation (✅ fixes your 3 errors)

    func createConversationIfNeeded(coachName: String) -> UUID {
        let trimmed = coachName.trimmingCharacters(in: .whitespacesAndNewlines)
        let name = trimmed.isEmpty ? "Coach" : trimmed

        if let existing = conversations.first(where: { $0.coachName == name }) {
            return existing.id
        }

        let convo = CoachConversation(coachName: name)
        conversations.append(convo)
        return convo.id
    }

    func upsertConversation(_ conversation: CoachConversation) {
        if let idx = conversations.firstIndex(where: { $0.id == conversation.id }) {
            conversations[idx] = conversation
        } else {
            conversations.append(conversation)
        }
    }

    func conversation(withID id: UUID) -> CoachConversation? {
        conversations.first(where: { $0.id == id })
    }

    // MARK: - Messaging

    func sendMessage(_ text: String,
                     from sender: CoachSender,
                     in conversationID: UUID) {

        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }

        let newMsg = CoachAdminMessage(sender: sender, text: trimmed)

        // ✅ If conversation doesn't exist, create it USING the SAME conversationID
        if let idx = conversations.firstIndex(where: { $0.id == conversationID }) {
            conversations[idx].messages.append(newMsg)
        } else {
            let fallback = CoachConversation(
                id: conversationID,          // ✅ keep the ID consistent
                coachName: "Coach",
                messages: [newMsg],
                isTyping: false
            )
            conversations.append(fallback)
        }
    }

    // MARK: - Read receipts

    func markAllAsRead(conversationID: UUID) {
        guard let idx = conversations.firstIndex(where: { $0.id == conversationID }) else { return }

        for i in conversations[idx].messages.indices {
            conversations[idx].messages[i].isRead = true
        }
    }

    // MARK: - Reactions

    func addReaction(_ emoji: String,
                     toMessageID messageID: UUID,
                     in conversationID: UUID) {

        guard let cIdx = conversations.firstIndex(where: { $0.id == conversationID }) else { return }
        guard let mIdx = conversations[cIdx].messages.firstIndex(where: { $0.id == messageID }) else { return }

        conversations[cIdx].messages[mIdx].reaction = emoji
    }

    // MARK: - Typing + demo reply

    func setAdminTyping(_ isTyping: Bool, in conversationID: UUID) {
        guard let idx = conversations.firstIndex(where: { $0.id == conversationID }) else { return }
        conversations[idx].isTyping = isTyping
    }

    func simulateAdminReply(in conversationID: UUID,
                            delaySeconds: Double = 1.8,
                            replyText: String = "✅ We received your question and will update shortly.") {

        setAdminTyping(true, in: conversationID)

        DispatchQueue.main.asyncAfter(deadline: .now() + delaySeconds) { [weak self] in
            guard let self else { return }
            self.setAdminTyping(false, in: conversationID)
            self.sendMessage(replyText, from: .admin, in: conversationID) // ✅ uses CoachSender.admin
        }
    }
}
