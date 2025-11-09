//
//  OpenAIService.swift
//  FIFAAvatar
//
//  Created by Griselda Bassette on 11/5/25.
//

import Foundation

struct OpenAIService {
    // Make sure Info.plist has: OPENAI_API_KEY
    private let apiKey: String = Bundle.main.object(forInfoDictionaryKey: "OPENAI_API_KEY") as? String ?? ""

    func sendMessage(_ userMessage: String) async throws -> String {
        // 1. Endpoint
        guard let url = URL(string: "https://api.openai.com/v1/chat/completions") else {
            throw URLError(.badURL)
        }

        // 2. Build the request body using Codable
        let messages: [OpenAIChatMessage] = [
            OpenAIChatMessage(role: "system",
                              content: "You are a FIFA stadium assistant. Help guests find entrances, seats, bathrooms, first aid, water stations, parking, and VIP/accessible gates. Be short."),
            OpenAIChatMessage(role: "user", content: userMessage)
        ]

        let requestBody = OpenAIChatRequest(
            model: "gpt-4o-mini",
            messages: messages
        )

        let encoder = JSONEncoder()
        let jsonData = try encoder.encode(requestBody)

        // 3. Build URLRequest
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("Bearer \(apiKey)", forHTTPHeaderField: "Authorization")
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.httpBody = jsonData

        // 4. Send the request
        let (data, _) = try await URLSession.shared.data(for: request)

        // 5. Decode response
        let decoder = JSONDecoder()
        let response = try decoder.decode(OpenAIChatResponse.self, from: data)

        if let reply = response.choices.first?.message.content {
            return reply
        } else {
            return "I couldn't get a reply. Try again."
        }
    }
}

// MARK: - Request Models

struct OpenAIChatRequest: Encodable {
    let model: String
    let messages: [OpenAIChatMessage]
}

struct OpenAIChatMessage: Encodable {
    let role: String
    let content: String
}

// MARK: - Response Models

struct OpenAIChatResponse: Decodable {
    let choices: [OpenAIChoice]
}

struct OpenAIChoice: Decodable {
    let message: OpenAIMessage
}

struct OpenAIMessage: Decodable {
    let role: String
    let content: String
}
