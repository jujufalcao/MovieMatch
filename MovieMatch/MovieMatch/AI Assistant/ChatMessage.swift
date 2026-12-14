//
//  ChatMessage.swift
//  MovieMatch
//
//  Created by Julia Falcao on 12/13/26.
//


import Foundation

enum ChatRole: String {
    case user
    case assistant
}

struct ChatMessage: Identifiable {
    let id = UUID()
    let role: ChatRole
    let content: String

    var apiPayload: [String: Any] {
        [
            "role": role.rawValue,
            "content": content
        ]
    }
}
