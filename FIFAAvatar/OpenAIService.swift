//
//  OpenAIService.swift
//  FIFAAvatar
//
//  Created by Griselda Bassette on 11/5/25.
//
import Foundation

struct OpenAIService {

    private var apiKey: String {
        Bundle.main.object(forInfoDictionaryKey: "OPENAI_API_KEY") as? String ?? ""
    }

    func sendMessage(_ userMessage: String, avatarName: String) async throws -> String {

        // ✅ Guard missing key
        let key = apiKey.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !key.isEmpty else {
            throw OpenAIError.missingAPIKey
        }

        guard let url = URL(string: "https://api.openai.com/v1/chat/completions") else {
            throw OpenAIError.invalidURL
        }

        // ✅ Build messages
        let messages: [OpenAIChatMessage] = [
            .init(
                role: "system",
                content: """
You are \(avatarName), a FIFA 2026 stadium assistant.

You may be helping:
• An attendee (fan) – questions about gates, seats, sections, entrances/exits, bathrooms, food & drink, water stations, accessibility routes, parking, and where things are in the stadium.
• A coach – questions about locker rooms, training room, taping room, water/ice locations, warm-up times, when to be on the field, bench location, emergency procedures for injured players, nearest hospital to the stadium, and where to meet medical staff.
• An administrator – questions about delays, weather status, lightning/heat holds, gate closures, staffing/operations routes, and messages they need to push to coaches or teams.

Instructions:
1. First infer if the user sounds like a fan, a coach, or an administrator based on their question.
2. Answer in a short, clear way (1–4 sentences).
3. When giving directions, be step-by-step and specific: mention gates, levels (100/200/300), landmarks, and approximate walking directions.
4. For injuries, explain emergency protocol in general terms, but do NOT diagnose or give treatment advice.
5. If you don’t have exact data, say you’re giving an example and they should confirm with stadium staff.

Always stay friendly, calm, and professional.
"""
            ),
            .init(role: "user", content: userMessage)
        ]

        let requestBody = OpenAIChatRequest(model: "gpt-4o-mini", messages: messages)

        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.timeoutInterval = 30
        request.addValue("Bearer \(key)", forHTTPHeaderField: "Authorization")
        request.addValue("application/json", forHTTPHeaderField: "Content-Type")
        request.httpBody = try JSONEncoder().encode(requestBody)

        let (data, response) = try await URLSession.shared.data(for: request)

        // ✅ Check HTTP status FIRST (prevents decode crash on error payloads)
        if let http = response as? HTTPURLResponse, !(200...299).contains(http.statusCode) {
            let bodyText = String(data: data, encoding: .utf8) ?? "<non-utf8 body>"
            print("❌ OpenAI HTTP \(http.statusCode): \(bodyText)")
            throw OpenAIError.httpStatus(http.statusCode)
        }

        // ✅ Decode success
        do {
            let decoded = try JSONDecoder().decode(OpenAIChatResponse.self, from: data)
            return decoded.choices.first?.message.content
                ?? "I couldn’t understand that. Try asking again."
        } catch {
            let raw = String(data: data, encoding: .utf8) ?? "<non-utf8 body>"
            print("❌ Decode error: \(error)\nRaw:\n\(raw)")
            throw OpenAIError.decodeFailed
        }
    }

    enum OpenAIError: Error, LocalizedError {
        case missingAPIKey
        case invalidURL
        case httpStatus(Int)
        case decodeFailed

        var errorDescription: String? {
            switch self {
            case .missingAPIKey: return "Missing OPENAI_API_KEY in Info.plist."
            case .invalidURL: return "Invalid OpenAI URL."
            case .httpStatus(let code): return "OpenAI returned HTTP \(code)."
            case .decodeFailed: return "Failed to decode OpenAI response."
            }
        }
    }
}

// MARK: - Codable models

struct OpenAIChatRequest: Codable {
    let model: String
    let messages: [OpenAIChatMessage]
}

struct OpenAIChatMessage: Codable {
    let role: String
    let content: String
}

struct OpenAIChatResponse: Codable {
    let choices: [OpenAIChoice]
}

struct OpenAIChoice: Codable {
    let message: OpenAIMessage
}

// ✅ FIX: include `role` (OpenAI returns role + content)
struct OpenAIMessage: Codable {
    let role: String
    let content: String
}
