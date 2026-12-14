//
//  WelcomeView.swift
//  MovieMatch
//
//  Created by Julia Falcao on 12/5/26.
//



import SwiftUI
import ParseSwift

struct WelcomeView: View {
    @State private var email = ""
    @State private var password = ""
    @State private var isLoading = false
    @State private var errorMessage = ""
    @State private var showError = false
    @State private var isLoggedIn = false

    var body: some View {
        Group {
            if isLoggedIn {
                MainTabView(isLoggedIn: $isLoggedIn)
            } else {
                NavigationStack {
                    ZStack {
                        Color.black.ignoresSafeArea()

                        VStack(spacing: 25) {
                            Spacer()

                            VStack(spacing: 10) {
                                Image(systemName: "film")
                                    .font(.system(size: 55))
                                    .foregroundColor(.red)

                                Text("MovieMatch")
                                    .font(.largeTitle)
                                    .fontWeight(.bold)
                                    .foregroundColor(.white)

                                Text("Find movies everyone will love.")
                                    .font(.subheadline)
                                    .foregroundColor(.gray)
                            }
                            .padding(40)

                            VStack(spacing: 15) {
                                TextField("Email", text: $email)
                                    .keyboardType(.emailAddress)
                                    .textInputAutocapitalization(.never)
                                    .autocorrectionDisabled()
                                    .padding()
                                    .background(Color.white)
                                    .cornerRadius(12)

                                SecureField("Password", text: $password)
                                    .padding()
                                    .background(Color.white)
                                    .cornerRadius(12)

                                Button(action: loginUser) {
                                    if isLoading {
                                        ProgressView()
                                            .tint(.white)
                                            .frame(maxWidth: .infinity)
                                            .padding()
                                    } else {
                                        Text("Log In")
                                            .fontWeight(.bold)
                                            .foregroundColor(.white)
                                            .frame(maxWidth: .infinity)
                                            .padding()
                                    }
                                }
                                .background(Color.red)
                                .cornerRadius(12)
                                .disabled(isLoading)
                                .padding(.bottom, 50)

                                NavigationLink(destination: RegistrationView()) {
                                    HStack(spacing: 4) {
                                        Text("Don't have an account? ")
                                            .foregroundColor(.gray)

                                        Text("Sign up.")
                                            .fontWeight(.semibold)
                                            .foregroundColor(.red)
                                    }
                                    .font(.subheadline)
                                }
                            }
                            .padding(.horizontal, 30)

                            Spacer()
                        }
                    }
                    .alert("Login Failed", isPresented: $showError) {
                        Button("OK", role: .cancel) { }
                    } message: {
                        Text(errorMessage)
                    }
                }
            }
        }
    }

    
    private func loginUser() {
        let cleanEmail = email.trimmingCharacters(in: .whitespaces)

        guard !cleanEmail.isEmpty, !password.isEmpty else {
            errorMessage = "Please enter your email and password."
            showError = true
            return
        }

        isLoading = true

        Task {
            do {
                let loggedInUser = try await MovieMatchUser.login(
                    username: cleanEmail,
                    password: password
                )

                print("Logged in:", loggedInUser.email ?? "")

                await MainActor.run {
                    isLoading = false
                    isLoggedIn = true
                }

            } catch {
                await MainActor.run {
                    isLoading = false
                    errorMessage = "Invalid email or password. Please try again."
                    showError = true
                }
            }
        }
    }
}

#Preview {
    WelcomeView()
}
