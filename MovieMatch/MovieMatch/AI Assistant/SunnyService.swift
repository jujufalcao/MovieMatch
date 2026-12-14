//
//  SunnyService.swift
//  MovieMatch
//
//  Created by Julia Falcao on 12/13/26.
//


import Foundation

struct SunnyService {

    private let endpoint = URL(
        string: "https://trussed.eng.fau.edu/provider/generic/chat/completions"
    )!

    func sendMessage(
        history: [ChatMessage],
        context: String
    ) async throws -> String {

        guard let apiKey = Bundle.main.object(
            forInfoDictionaryKey: "FAULLM_API_KEY"
        ) as? String, !apiKey.isEmpty else {
            throw SunnyError.missingAPIKey
        }

        let systemMessage: [String: Any] = [
            "role": "system",
            "content": """
            You are Sunny, the friendly AI movie assistant for MovieMatch. Make users feel welcomed and comfortable.

            Help users choose movies, compare recommendations, and answer
            questions about their group's movie preferences.

            Use the MovieMatch information below when answering.
            Do not invent movies or claim a movie is recommended if it
            is not included in the provided list.
            
            Format your responses as plain text only.

            Do not use Markdown formatting.
            Do not use asterisks for bold or italic text.
            Do not use hashtags for headings.
            
            You may use emojis to make conversations more fun and friendly.
            Use emojis naturally and occasionally, without overdoing them.
            Use movie-related emojis when appropriate, such as 🎬, 🍿, 🎥, ⭐, ❤️, and 😂.

            Keep your responses friendly, conversational, and easy to read.

            \(context)
            """
        ]

        let messages = [systemMessage] + history.map { $0.apiPayload }

        var request = URLRequest(url: endpoint)
        request.httpMethod = "POST"
        request.timeoutInterval = 60
        request.setValue(
            "Bearer \(apiKey)",
            forHTTPHeaderField: "Authorization"
        )
        request.setValue(
            "application/json",
            forHTTPHeaderField: "Content-Type"
        )

        let body: [String: Any] = [
            "model": "gemma4-vibe",
            "messages": messages
        ]

        request.httpBody = try JSONSerialization.data(withJSONObject: body)

        let (data, response) = try await URLSession.shared.data(for: request)

        guard let httpResponse = response as? HTTPURLResponse else {
            throw SunnyError.invalidResponse
        }

        guard (200...299).contains(httpResponse.statusCode) else {
            let responseText = String(data: data, encoding: .utf8) ?? ""
            throw SunnyError.serverError(
                "HTTP \(httpResponse.statusCode): \(responseText)"
            )
        }

        guard
            let result = try JSONSerialization.jsonObject(with: data) as? [String: Any],
            let choices = result["choices"] as? [[String: Any]],
            let firstChoice = choices.first,
            let message = firstChoice["message"] as? [String: Any],
            let content = message["content"] as? String,
            !content.isEmpty
        else {
            throw SunnyError.invalidResponse
        }

        return content.trimmingCharacters(in: .whitespacesAndNewlines)
    }
}

enum SunnyError: LocalizedError {
    case missingAPIKey
    case invalidResponse
    case serverError(String)

    var errorDescription: String? {
        switch self {
        case .missingAPIKey:
            return "FAU LLM API key not found. Check your Secrets.xcconfig setup."
        case .invalidResponse:
            return "Sunny received an unexpected response."
        case .serverError(let message):
            return message
        }
    }
}
