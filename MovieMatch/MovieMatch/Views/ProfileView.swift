//
//  ProfileView.swift
//  MovieMatch
//
//  Created by Julia Falcao on 12/12/26.
//

import SwiftUI
import ParseSwift

struct ProfileView: View {

    @State private var showLogoutAlert = false
    @Binding var isLoggedIn: Bool

    private var currentUser: MovieMatchUser? {
        MovieMatchUser.current
    }

    var body: some View {
        NavigationStack {
            ZStack {
                Color.black.ignoresSafeArea()

                VStack(spacing: 25) {

                    // Profile Heading
                    VStack(spacing: 12) {
                        Image(systemName: "person.crop.circle.fill")
                            .font(.system(size: 80))
                            .foregroundColor(.gray)

                        Text(currentUser?.fullName ?? "MovieMatch Member")
                            .font(.title2)
                            .fontWeight(.bold)
                            .foregroundColor(.white)

                        Text("MovieMatch Member ❤️")
                            .font(.subheadline)
                            .foregroundColor(.gray)
                    }
                    .padding(.top, 30)

                    // Account Information
                    VStack(alignment: .leading, spacing: 22) {

                        Text("Account Information")
                            .font(.headline)
                            .foregroundColor(.white)

                        profileRow(
                            icon: "person",
                            title: "Full Name",
                            value: currentUser?.fullName ?? "Not available"
                        )

                        profileRow(
                            icon: "envelope",
                            title: "Email",
                            value: currentUser?.email ?? "Not available"
                        )

                        profileRow(
                            icon: "calendar",
                            title: "Date Joined",
                            value: formattedDate
                        )
                    }
                    .padding()
                    .background(Color.white.opacity(0.08))
                    .cornerRadius(15)

                    Spacer()

                    // Log Out Button
                    Button {
                        showLogoutAlert = true
                    } label: {
                        Text("Log Out")
                            .fontWeight(.bold)
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(Color(red: 0.60, green: 0.08, blue: 0.12))
                            .cornerRadius(12)
                    }

                    Spacer()
                }
                .padding()
            }
            .navigationTitle("Profile")
            .navigationBarTitleDisplayMode(.inline)
            .toolbarColorScheme(.dark, for: .navigationBar)
            .alert("Log Out", isPresented: $showLogoutAlert) {
                Button("Cancel", role: .cancel) { }

                Button("Log Out", role: .destructive) {
                    logoutUser()
                }
            } message: {
                Text("Are you sure you want to log out?")
            }
        }
    }

    // Display account information
    private func profileRow(
        icon: String,
        title: String,
        value: String
    ) -> some View {

        HStack(spacing: 15) {
            Image(systemName: icon)
                .foregroundColor(.gray)
                .frame(width: 25)

            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.caption)
                    .foregroundColor(.gray)

                Text(value)
                    .font(.body)
                    .foregroundColor(.white)
            }

            Spacer()
        }
    }

    // Format registration date
    private var formattedDate: String {
        guard let date = currentUser?.createdAt else {
            return "Not available"
        }

        return date.formatted(date: .long, time: .omitted)
    }

    // Log out the current user
    private func logoutUser() {
        Task {
            do {
                try await MovieMatchUser.logout()

                isLoggedIn = false

            } catch {
                print("LOGOUT ERROR: \(error.localizedDescription)")
            }
        }
    }
}

