//
//  SunnyChatView.swift
//  MovieMatch
//
//  Created by Julia Falcao on 12/13/26.
//


import SwiftUI

struct SunnyChatView: View {

    let context: String

    @Environment(\.dismiss) private var dismiss
    @State private var messages: [ChatMessage] = [
        ChatMessage(
            role: .assistant,
            content: "Hi! I'm Sunny, your MovieMatch assistant. Ask me anything about your group's movie recommendations!"
        )
    ]

    @State private var draftMessage = ""
    @State private var isSending = false
    @State private var errorMessage: String?

    private let service = SunnyService()

    var body: some View {
        VStack(spacing: 0) {

            ScrollView {
                LazyVStack(spacing: 16) {
                    ForEach(messages) { message in
                        HStack {
                            if message.role == .user {
                                Spacer()
                            }

                            Text(message.content)
                                .padding(12)
                                .background(
                                    message.role == .user
                                    ? Color(red: 0.60, green: 0.08, blue: 0.12)
                                    : Color.gray.opacity(0.2)
                                )
                                .foregroundColor(.white)
                                .clipShape(RoundedRectangle(cornerRadius: 14))

                            if message.role == .assistant {
                                Spacer()
                            }
                        }
                    }

                    if isSending {
                        HStack {
                            ProgressView()
                                .tint(.white)
                            Text("Sunny is thinking...")
                                .foregroundColor(.gray)
                            Spacer()
                        }
                    }
                }
                .padding()
            }

            if let errorMessage {
                Text(errorMessage)
                    .foregroundColor(.red)
                    .font(.caption)
                    .padding(.horizontal)
            }

            HStack {
                TextField("Ask Sunny something...", text: $draftMessage)
                    .textFieldStyle(.roundedBorder)

                Button {
                    sendMessage()
                } label: {
                    Image(systemName: "arrow.up.circle.fill")
                        .font(.system(size: 30))
                        .foregroundColor(
                            Color(red: 0.60, green: 0.08, blue: 0.12)
                        )
                }
                .disabled(
                    draftMessage.trimmingCharacters(in: .whitespaces).isEmpty
                    || isSending
                )
            }
            .padding()
        }
        .background(Color.black.ignoresSafeArea())
        .navigationTitle("Sunny")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button("Done") {
                    dismiss()
                }
                .foregroundColor(.red)
            }
        }
        .preferredColorScheme(.dark)    }

    private func sendMessage() {
        let question = draftMessage.trimmingCharacters(
            in: .whitespacesAndNewlines
        )

        guard !question.isEmpty else { return }

        messages.append(
            ChatMessage(role: .user, content: question)
        )

        draftMessage = ""
        errorMessage = nil
        isSending = true

        Task {
            do {
                let reply = try await service.sendMessage(
                    history: messages,
                    context: context
                )

                messages.append(
                    ChatMessage(role: .assistant, content: reply)
                )
            } catch {
                errorMessage = error.localizedDescription
            }

            isSending = false
        }
    }
}
