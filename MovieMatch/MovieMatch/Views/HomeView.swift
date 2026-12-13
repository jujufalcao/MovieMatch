//
//  HomeView.swift
//  MovieMatch
//
//  Created by Julia Falcao on 12/12/26.
//



import SwiftUI
import ParseSwift

struct HomeView: View {

    @State private var navigateToGroups = false
    @Binding var selectedTab: Int

    private var userName: String {
        MovieMatchUser.current?.fullName ?? "Movie Lover"
    }

    var body: some View {
        NavigationStack {
            ZStack {
                Color.black.ignoresSafeArea()

                VStack(spacing: 30) {

                    Spacer()

                    // App Logo and Title
                    VStack(spacing: 12) {
                        Image(systemName: "film")
                            .font(.system(size: 55))
                            .foregroundColor(Color(red: 0.60, green: 0.08, blue: 0.12))

                        Text("MovieMatch")
                            .font(.largeTitle)
                            .fontWeight(.bold)
                            .foregroundColor(Color(red: 0.60, green: 0.08, blue: 0.12))
                    }

                    // Welcome Message
                    VStack(spacing: 10) {
                        Text("Welcome, \(userName)!")
                            .font(.title2)
                            .fontWeight(.bold)
                            .foregroundColor(.white)

                        Text("Find movies everyone will love without any chaos.")
                            .font(.subheadline)
                            .foregroundColor(.gray)
                            .multilineTextAlignment(.center)
                    }

                    // Description
                    Text("Invite your friends, compare your movie tastes, and find something everyone can enjoy. Together ❤️")
                        .font(.body)
                        .foregroundColor(.white)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 20)

                    // Create or Join Group Button
                    Button {
                        navigateToGroups = true
                    } label: {
                        HStack {
                            Image(systemName: "person.2.fill")
                            Text("Create / Join a Group")
                                .fontWeight(.bold)
                        }
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color(red: 0.60, green: 0.08, blue: 0.12))
                        .cornerRadius(12)
                    }
                    .padding(.horizontal, 25)

                    Spacer()
                }
                .padding()
            }
            .navigationBarHidden(true)
            .navigationDestination(isPresented: $navigateToGroups) {
                CreateJoinGroupView(selectedTab: $selectedTab)
            }
        }
    }
}
