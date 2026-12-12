//
//  RecommendationsView.swift
//  MovieMatch
//
//  Created by Julia Falcao on 12/10/26.
//



import SwiftUI
import ParseSwift

struct RecommendationsView: View {

    let group: MovieGroup

    @State private var sharedGenres: [String] = []
    @State private var combinedGenres: [String] = []
    @State private var hasCommonGenres = false
    @State private var isLoading = true
    @State private var errorMessage = ""

    var body: some View {

        ZStack {
            Color.black.ignoresSafeArea()

            VStack(spacing: 25) {

                Text("MovieMatch")
                    .font(.largeTitle)
                    .fontWeight(.bold)
                    .foregroundColor(Color(red: 0.60, green: 0.08, blue: 0.12))

                Text("Movie Recommendations")
                    .font(.title2)
                    .fontWeight(.bold)
                    .foregroundColor(.white)

                if isLoading {

                    ProgressView()
                        .tint(.white)

                } else if !errorMessage.isEmpty {

                    Text(errorMessage)
                        .foregroundColor(.red)
                        .multilineTextAlignment(.center)

                } else if hasCommonGenres {

                    Text("Your group has genres in common!")
                        .font(.headline)
                        .foregroundColor(.white)

                    Text("We'll use these shared genres to find movies everyone might enjoy.")
                        .foregroundColor(.gray)
                        .multilineTextAlignment(.center)

                    VStack(spacing: 12) {
                        ForEach(sharedGenres, id: \.self) { genre in
                            Text(genre)
                                .fontWeight(.semibold)
                                .foregroundColor(.white)
                                .frame(maxWidth: .infinity)
                                .padding()
                                .background(Color(red: 0.60, green: 0.08, blue: 0.12))
                                .cornerRadius(12)
                        }
                    }

                } else {

                    Text("No Shared Genres")
                        .font(.headline)
                        .foregroundColor(.white)

                    Text("Your group has different tastes, but it's okay! Here are some recommendations based on your combined genres.")
                        .foregroundColor(.gray)
                        .multilineTextAlignment(.center)

                    VStack(spacing: 12) {
                        ForEach(combinedGenres, id: \.self) { genre in
                            Text(genre)
                                .fontWeight(.semibold)
                                .foregroundColor(.white)
                                .frame(maxWidth: .infinity)
                                .padding()
                                .background(Color.brown.opacity(0.7))
                                .cornerRadius(12)
                        }
                    }
                }

                Spacer()
            }
            .padding(25)
        }
        .navigationTitle("Recommendations")
        .navigationBarTitleDisplayMode(.inline)
        .task {
            await comparePreferences()
        }
    }

    @MainActor
    private func comparePreferences() async {

        do {

            // Get the group members
            let memberIDs = group.memberIDs ?? []

            guard !memberIDs.isEmpty else {
                errorMessage = "Could not find the group members."
                isLoading = false
                return
            }

            // Find all preferences saved for this group
            let groupPointer = try Pointer(group)

            let preferences = try await GenrePreference.query(
                "group" == groupPointer
            ).find()

            // Get the latest preferences for each group member
            var memberGenreSets: [Set<String>] = []

            for memberID in memberIDs {

                let userPreferences = preferences.filter {
                    $0.user?.objectId == memberID
                }

                guard let latestPreference = userPreferences.max(by: {
                    ($0.updatedAt ?? $0.createdAt ?? .distantPast) <
                    ($1.updatedAt ?? $1.createdAt ?? .distantPast)
                }) else {
                    errorMessage = "Could not find preferences for every group member."
                    isLoading = false
                    return
                }

                memberGenreSets.append(
                    Set(latestPreference.genres ?? [])
                )
            }

            // Find genres that EVERY member selected
            let shared = memberGenreSets.dropFirst().reduce(
                memberGenreSets[0]
            ) {
                $0.intersection($1)
            }

            // Combine all genres selected by the group
            let combined = memberGenreSets.reduce(into: Set<String>()) {
                $0.formUnion($1)
            }

            sharedGenres = shared.sorted()
            combinedGenres = combined.sorted()

            hasCommonGenres = !shared.isEmpty

            isLoading = false

        } catch {

            errorMessage = error.localizedDescription
            isLoading = false

            print("PREFERENCE COMPARISON ERROR: \(error.localizedDescription)")
        }
    }
}

