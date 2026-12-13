//
//  WaitingView.swift
//  MovieMatch
//
//  Created by Julia Falcao on 12/10/26.
//


import SwiftUI
import ParseSwift

struct WaitingView: View {

    // Optional group so Discover can work without one
    var group: MovieGroup? = nil

    @State private var memberIDs: [String] = []
    @State private var memberNames: [String] = []
    @State private var submittedIDs: Set<String> = []
    @State private var currentGroup: MovieGroup?

    @State private var isLoading = true
    @State private var errorMessage = ""
    @State private var showError = false
    
    @Binding var selectedTab: Int

    private var allMembersSubmitted: Bool {
        !memberIDs.isEmpty &&
        memberIDs.allSatisfy { submittedIDs.contains($0) }
    }

    var body: some View {
        NavigationStack {
            ZStack {
                Color.black.ignoresSafeArea()

                if isLoading && currentGroup == nil {
                    ProgressView()
                        .tint(.white)

                } else if let currentGroup = currentGroup {

                    if allMembersSubmitted {
                        // Show recommendations if everyone has submitted
                        RecommendationsView(group: currentGroup)

                    } else {
                        // Show the waiting screen if waiting for everyone to submit
                        waitingContent
                    }

                } else {
                    // Show when user has not joined/created group
                    noGroupContent
                }
            }
            .navigationTitle("Discover")
            .navigationBarTitleDisplayMode(.inline)
            .toolbarColorScheme(.dark, for: .navigationBar)
            .alert("Error", isPresented: $showError) {
                Button("OK", role: .cancel) { }
            } message: {
                Text(errorMessage)
            }
            .task {
                while !Task.isCancelled {
                    await refreshStatus()

                    if allMembersSubmitted {
                        break
                    }

                    try? await Task.sleep(
                        nanoseconds: 5_000_000_000
                    )
                }
            }
        }
    }

    // MARK: - No Group Screen

    private var noGroupContent: some View {
        VStack(spacing: 25) {

            Spacer()

            Image(systemName: "film")
                .font(.system(size: 55))
                .foregroundColor(Color(red: 0.60, green: 0.08, blue: 0.12))

            Text("No group exists.")
                .font(.title2)
                .fontWeight(.bold)
                .foregroundColor(.white)

            Text("Create or join one to discover your movies!")
                .font(.subheadline)
                .foregroundColor(.gray)
                .multilineTextAlignment(.center)

            NavigationLink {
                CreateJoinGroupView(selectedTab: $selectedTab)
            } label: {
                Text("Create / Join a Group")
                    .fontWeight(.bold)
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(
                        Color(red: 0.60, green: 0.08, blue: 0.12)
                    )
                    .cornerRadius(12)
            }
            .padding(.horizontal, 25)

            Spacer()
        }
        .padding()
    }

    // MARK: - Waiting Screen

    private var waitingContent: some View {
        VStack(spacing: 25) {

            Text("MovieMatch")
                .font(.largeTitle)
                .fontWeight(.bold)
                .foregroundColor(Color(red: 0.60, green: 0.08, blue: 0.12))

            Text("Waiting for everyone")
                .font(.title2)
                .fontWeight(.bold)
                .foregroundColor(.white)

            Text(currentGroup?.name ?? "Your Group")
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

                            let hasSubmitted = submittedIDs.contains(
                                memberIDs[index]
                            )

                            Text(hasSubmitted ? "Submitted" : "Pending")
                                .font(.subheadline)
                                .foregroundColor(
                                    hasSubmitted ? .green : .orange
                                )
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

    // MARK: - Refresh Group Status
    // Finds the user's group, retrieves members, and checks which members have submitted preferences

    @MainActor
    private func refreshStatus() async {

        do {
            let latestGroup: MovieGroup

            if let groupID = group?.objectId {

                // Use the group passed from another screen
                let groups = try await MovieGroup.query(
                    "objectId" == groupID
                ).find()

                guard let foundGroup = groups.first else {
                    currentGroup = nil
                    isLoading = false
                    return
                }

                latestGroup = foundGroup

            } else {

                // Find the logged-in user's group
                guard let userID = MovieMatchUser.current?.objectId else {
                    isLoading = false
                    return
                }

                let groups = try await MovieGroup.query().find()

                guard let foundGroup = groups.first(where: {
                    $0.memberIDs?.contains(userID) == true
                }) else {
                    currentGroup = nil
                    memberIDs = []
                    memberNames = []
                    submittedIDs = []
                    isLoading = false
                    return
                }

                latestGroup = foundGroup
            }

            currentGroup = latestGroup

            let ids = latestGroup.memberIDs ?? []
            let names = latestGroup.memberNames ?? []

            memberIDs = ids
            memberNames = names

            // Find submitted preferences
            let groupPointer = try Pointer(latestGroup)

            let preferences = try await GenrePreference.query(
                "group" == groupPointer
            ).find()

            let submittedUserIDs = Set(
                preferences.compactMap {
                    $0.user?.objectId
                }
            )

            submittedIDs = submittedUserIDs.intersection(Set(ids))

            isLoading = false

        } catch {
            isLoading = false
            errorMessage = error.localizedDescription
            showError = true

            print("DISCOVER ERROR: \(error.localizedDescription)")
        }
    }
}
