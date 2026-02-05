//
//  AvatarAssistantViewModel.swift
//  FIFAAvatar
//
//  Created by Griselda Bassette on 11/25/25.
import Foundation
import Observation

@Observable
final class AvatarAssistantViewModel {

    let avatarName: String

    var messages: [AvatarMessage] = []
    var userRequest: String = ""
    var isSending: Bool = false

    var pendingRouteTitle: String? = nil
    var pendingRouteSteps: [DirectionStep] = []

    private let service = OpenAIService()

    private let parkingKey = "fifa_savedParkingSpot"
    private var savedParkingSpot: String {
        get { UserDefaults.standard.string(forKey: parkingKey) ?? "" }
        set { UserDefaults.standard.set(newValue, forKey: parkingKey) }
    }

    init(avatarName: String) {
        self.avatarName = avatarName
        self.messages = [
            AvatarMessage(
                isUser: false,
                text: """
Hi, I’m \(avatarName). Tell me where you are (Section/Row/Level or “main entrance / VIP / north gate”) and what you need (wings, bathroom, water, first aid, training room). I’ll guide you.
"""
            )
        ]
    }

    @MainActor
    func send() async {
        let trimmed = userRequest.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }

        messages.append(.init(isUser: true, text: trimmed))
        userRequest = ""

        isSending = true
        defer { isSending = false }

        if handleParkingIfPossible(userText: trimmed) { return }
        if handleLocalDirectionsIfPossible(userText: trimmed) { return }

        do {
            let reply = try await service.sendMessage(trimmed, avatarName: avatarName)
            messages.append(.init(isUser: false, text: reply))
        } catch {
            messages.append(.init(isUser: false, text: "I’m having trouble connecting right now. Try again in a moment."))
        }
    }

    // MARK: - Parking
    private func handleParkingIfPossible(userText: String) -> Bool {
        let lower = userText.lowercased()

        // Recall
        if lower.contains("where did i park")
            || (lower.contains("parking") && lower.contains("where"))
            || lower.contains("my parking")
            || lower.contains("parking spot") {

            if savedParkingSpot.isEmpty {
                messages.append(.init(isUser: false, text: "I don’t have a parking spot saved yet. Tell me: “Save parking: Level 3 Row B Spot 24”."))
            } else {
                messages.append(.init(isUser: false, text: "🚗 You parked at: \(savedParkingSpot)."))
            }
            return true
        }

        // Save ONLY when they clearly mean to save
        let wantsSave = lower.contains("save parking") || lower.hasPrefix("parking:")
        if wantsSave {
            let cleaned = userText
                .replacingOccurrences(of: "save parking", with: "", options: .caseInsensitive)
                .replacingOccurrences(of: "parking:", with: "", options: .caseInsensitive)
                .trimmingCharacters(in: .whitespacesAndNewlines)

            guard !cleaned.isEmpty else {
                messages.append(.init(isUser: false, text: "Tell me your parking details (example: Level 3 • Row B • Spot 24)."))
                return true
            }

            savedParkingSpot = cleaned
            messages.append(.init(isUser: false, text: "✅ Saved your parking spot: \(cleaned). Ask anytime: “Where did I park?”"))
            return true
        }

        return false
    }

    // MARK: - Local directions + route steps
    private func handleLocalDirectionsIfPossible(userText: String) -> Bool {
        let lower = userText.lowercased()

        let keywords = [
            "where", "take me", "direction", "directions", "how do i get", "how to get", "find",
            "bathroom", "restroom", "toilet",
            "food", "eat", "wings", "tenders", "pizza", "burger", "sushi",
            "water", "hydration", "refill",
            "first aid", "medical", "trainer", "training room",
            "gate", "entrance", "vip", "north", "south", "main",
            "seat", "section", "row", "level"
        ]

        guard keywords.contains(where: { lower.contains($0) }) else { return false }

        // If we can’t parse a start, we still try to answer “where is X” with a helpful default.
        guard let start = StadiumParsingV2.parseStartingPoint(from: userText) else {
            if let dest = StadiumParsingV2.parseDestination(from: userText, start: nil) {
                messages.append(.init(
                    isUser: false,
                    text: "I can help. For the nearest route, tell me where you are (ex: “Section 214 Row H Level 200” or “main entrance”). In the meantime: **\(dest.name)** is closest to **\(dest.gate)** on **Level \(dest.level)**. \(dest.notes)"
                ))
                return true
            }

            messages.append(.init(
                isUser: false,
                text: """
Tell me where you are first.
Examples:
• Section 214 Row H Level 200
• Main entrance
• VIP entrance
• North gate / South gate
"""
            ))
            return true
        }

        guard let dest = StadiumParsingV2.parseDestination(from: userText, start: start) else {
            messages.append(.init(
                isUser: false,
                text: """
What do you need directions to?
Try:
• chicken wings • chicken tenders • pizza • burgers
• bathroom • water • first aid • training room
• Gate A / B / C / D (or “main entrance”, “VIP”, “north gate”, “south gate”)
"""
            ))
            return true
        }

        pendingRouteSteps = DirectionsEngine.directionsSteps(from: start, to: dest)
        pendingRouteTitle = "Route to \(dest.name)"

        let readable = DirectionsEngine.directions(from: start, to: dest)
        messages.append(.init(isUser: false, text: readable))

        return true
    }
}
