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

    @State private var memberIDs: [String] = []
    @State private var memberNames: [String] = []
    @State private var submittedIDs: Set<String> = []
    @State private var currentGroup: MovieGroup?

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

                if isLoading && memberIDs.isEmpty {
                    ProgressView()
                        .tint(.white)
                } else {
                    VStack(spacing: 20) {

                        ForEach(memberIDs.indices, id: \.self) { index in
                            HStack {

                                Text(
                                    index < memberNames.count
                                    ? memberNames[index]
                                    : "Group Member"
                                )
                                .foregroundColor(.white)

                                Spacer()

                                let hasSubmitted = submittedIDs.contains(memberIDs[index])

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
            RecommendationsView(group: currentGroup ?? group)
        }
        .alert("Error", isPresented: $showError) {
            Button("OK", role: .cancel) { }
        } message: {
            Text(errorMessage)
        }
        .task {
            while !Task.isCancelled {

                await refreshStatus()

                if !memberIDs.isEmpty &&
                    memberIDs.allSatisfy({
                        submittedIDs.contains($0)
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

            // Get the latest group record from Back4App
            guard let groupID = group.objectId else {
                errorMessage = "Could not identify this group."
                showError = true
                isLoading = false
                return
            }

            let groups = try await MovieGroup.query(
                "objectId" == groupID
            ).find()

            guard let latestGroup = groups.first else {
                errorMessage = "Could not find this group."
                showError = true
                isLoading = false
                return
            }

            currentGroup = latestGroup

            // Get the latest member IDs and names
            let ids = latestGroup.memberIDs ?? []
            let names = latestGroup.memberNames ?? []

            memberIDs = ids
            memberNames = names

            print("GROUP MEMBERS FOUND: \(ids.count)")

            for index in ids.indices {
                let name = index < names.count ? names[index] : "Group Member"
                print("MEMBER: \(name)")
                print("MEMBER ID: \(ids[index])")
            }

            // Find all preferences belonging to this group
            let groupPointer = try Pointer(latestGroup)

            let preferences = try await GenrePreference.query(
                "group" == groupPointer
            ).find()

            print("PREFERENCES FOUND: \(preferences.count)")

            // Get the IDs of users who submitted preferences
            let submittedUserIDs = Set(
                preferences.compactMap {
                    $0.user?.objectId
                }
            )

            // Only count submissions from actual group members
            submittedIDs = submittedUserIDs.intersection(Set(ids))

            print("SUBMITTED MEMBERS: \(submittedIDs.count)")

            isLoading = false

        } catch {

            isLoading = false
            errorMessage = error.localizedDescription
            showError = true

            print("WAITING VIEW ERROR: \(error.localizedDescription)")
        }
    }
}
