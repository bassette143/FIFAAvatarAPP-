//
//  CoachAdminModels.swift
//  FIFAAvatar
//
//  Created by Griselda Bassette on 1/13/26.
//
import Foundation

enum CoachSender: String, Codable {
    case coach
    case admin
}

struct CoachAdminMessage: Identifiable, Equatable, Codable {
    let id: UUID
    let sender: CoachSender
    let text: String
    let timestamp: Date
    var isRead: Bool
    var reaction: String?

    init(
        id: UUID = UUID(),
        sender: CoachSender,
        text: String,
        timestamp: Date = Date(),
        isRead: Bool = false,
        reaction: String? = nil
    ) {
        self.id = id
        self.sender = sender
        self.text = text
        self.timestamp = timestamp
        self.isRead = isRead
        self.reaction = reaction
    }
}

struct CoachConversation: Identifiable, Equatable, Codable {
    let id: UUID
    let coachName: String
    var messages: [CoachAdminMessage]
    var isTyping: Bool

    init(
        id: UUID = UUID(),
        coachName: String,
        messages: [CoachAdminMessage] = [],
        isTyping: Bool = false
    ) {
        self.id = id
        self.coachName = coachName
        self.messages = messages
        self.isTyping = isTyping
    }
}
