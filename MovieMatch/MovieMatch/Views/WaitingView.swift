//
//  WaitingView.swift
//  MovieMatch
//
//  Created by Julia Falcao on 12/10/26.
//


import SwiftUI
import ParseSwift

struct WaitingView: View {
    let group: MovieGroup

    @State private var members: [MovieMatchUser] = []
    @State private var submittedIDs: Set<String> = []
    @State private var isLoading = true
    @State private var errorMessage = ""
    @State private var showError = false
    @State private var navigateToRecommendations = false

    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()

            VStack(spacing: 25) {
                Text("MovieMatch")
                    .font(.largeTitle)
                    .fontWeight(.bold)
                    .foregroundColor(Color(red: 0.60, green: 0.08, blue: 0.12))

                Text("Waiting for everyone")
                    .font(.title2)
                    .fontWeight(.bold)
                    .foregroundColor(.white)

                Text(group.name ?? "Your Group")
                    .foregroundColor(.gray)

                if isLoading && members.isEmpty {
                    ProgressView()
                        .tint(.white)
                } else {
                    VStack(spacing: 20) {
                        ForEach(members, id: \.objectId) { member in
                            HStack {
                                Text(member.fullName ?? member.username ?? "Group Member")
                                    .foregroundColor(.white)

                                Spacer()

                                let hasSubmitted = submittedIDs.contains(member.objectId ?? "")

                                Text(hasSubmitted ? "Submitted" : "Pending")
                                    .font(.subheadline)
                                    .foregroundColor(hasSubmitted ? .green : .orange)
                            }
                        }
                    }
                }

                Spacer()

                Text("Waiting for all members to submit their preferences...")
                    .font(.footnote)
                    .foregroundColor(.gray)
                    .multilineTextAlignment(.center)
            }
            .padding(25)
        }
        .navigationTitle("Group Status")
        .navigationBarTitleDisplayMode(.inline)
        .navigationDestination(isPresented: $navigateToRecommendations) {
            RecommendationsView(group: group)
        }
        .alert("Error", isPresented: $showError) {
            Button("OK", role: .cancel) { }
        } message: {
            Text(errorMessage)
        }
        .task {
            while !Task.isCancelled {
                await refreshStatus()

                if !members.isEmpty &&
                    members.allSatisfy({
                        submittedIDs.contains($0.objectId ?? "")
                    }) {
                    navigateToRecommendations = true
                    break
                }

                try? await Task.sleep(nanoseconds: 5_000_000_000)
            }
        }
    }

    @MainActor
    private func refreshStatus() async {
        do {
            let fetchedMembers = try await MovieMatchUser.queryRelations(
                "members",
                parent: group
            ).find()

            let groupPointer = try Pointer(group)

            let preferences = try await GenrePreference.query(
                "group" == groupPointer
            ).find()

            var ids = Set<String>()

            for member in fetchedMembers {
                guard let memberID = member.objectId else { continue }

                if preferences.contains(where: {
                    $0.user?.objectId == memberID
                }) {
                    ids.insert(memberID)
                }
            }

            members = fetchedMembers
            submittedIDs = ids
            isLoading = false

        } catch {
            isLoading = false
            errorMessage = error.localizedDescription
            showError = true
        }
    }
}
