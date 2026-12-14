//
//  RegistrationView.swift
//  MovieMatch
//
//  Created by Julia Falcao on 12/5/26.
//


import SwiftUI
import ParseSwift

struct RegistrationView: View {
    @Environment(\.dismiss) private var dismiss

    @State private var fullName = ""
    @State private var email = ""
    @State private var password = ""
    @State private var confirmPassword = ""

    @State private var isLoading = false
    @State private var errorMessage = ""
    @State private var showError = false
    @State private var showSuccess = false

    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()

            ScrollView {
                VStack(spacing: 22) {

                    // App Title
                    VStack(spacing: 10) {
                        Image(systemName: "film")
                            .font(.system(size: 45))
                            .foregroundColor(.red)

                        Text("Create Account")
                            .font(.largeTitle)
                            .fontWeight(.bold)
                            .foregroundColor(.white)

                        Text("Join MovieMatch and enjoy your next watch with friends.")
                            .font(.subheadline)
                            .foregroundColor(.gray)
                            .multilineTextAlignment(.center)
                    }
                    .padding(50)

                    // Registration Form
                    VStack(spacing: 15) {

                        TextField("Full Name", text: $fullName)
                            .textContentType(.name)
                            .registrationField()

                        TextField("Email", text: $email)
                            .keyboardType(.emailAddress)
                            .textContentType(.emailAddress)
                            .textInputAutocapitalization(.never)
                            .autocorrectionDisabled()
                            .registrationField()

                        SecureField("Password", text: $password)
                            .textContentType(.newPassword)
                            .registrationField()

                        SecureField("Confirm Password", text: $confirmPassword)
                            .textContentType(.newPassword)
                            .registrationField()
                    }
                    .padding([.horizontal, .bottom], 25)

                    // Create Account Button
                    Button(action: registerUser) {
                        if isLoading {
                            ProgressView()
                                .tint(.white)
                                .frame(maxWidth: .infinity)
                                .padding()
                        } else {
                            Text("Create Account")
                                .fontWeight(.bold)
                                .foregroundColor(.white)
                                .frame(maxWidth: .infinity)
                                .padding()
                        }
                    }
                    .background(Color.red)
                    .cornerRadius(12)
                    .padding(.horizontal, 25)
                    .disabled(isLoading)
                    
                    // Return to Login
                    Button {
                        dismiss()
                    } label: {
                        HStack(spacing: 4) {
                            Text("Already have an account? ")
                                .foregroundColor(.gray)

                            Text("Log In.")
                                .fontWeight(.semibold)
                                .foregroundColor(.red)
                        }
                        .font(.subheadline)
                    }

                    Spacer(minLength: 20)
                }
            }
        }
        .navigationBarBackButtonHidden(false)
        .alert(
            showSuccess ? "Account Created!" : "Registration Error",
            isPresented: Binding(
                get: { showSuccess || showError },
                set: { isPresented in
                    if !isPresented {
                        showSuccess = false
                        showError = false
                    }
                }
            )
        ) {
            Button("OK") {
                if showSuccess {
                    showSuccess = false
                    dismiss()
                } else {
                    showError = false
                }
            }
        } message: {
            Text(
                showSuccess
                ? "Your account was created successfully! Please log in with your email and password."
                : errorMessage
            )
        }
    }

    // Register user with Back4App
    private func registerUser() {
        let cleanName = fullName.trimmingCharacters(in: .whitespaces)
        let cleanEmail = email.trimmingCharacters(in: .whitespaces)

        guard !cleanName.isEmpty,
              !cleanEmail.isEmpty,
              !password.isEmpty,
              !confirmPassword.isEmpty else {
            errorMessage = "Please fill out all fields."
            showError = true
            return
        }

        guard password == confirmPassword else {
            errorMessage = "Passwords do not match."
            showError = true
            return
        }

        guard password.count >= 8 else {
            errorMessage = "Password must be at least 8 characters."
            showError = true
            return
        }

        isLoading = true

        Task {
            do {
                // Log out any existing user before creating a new account
                if MovieMatchUser.current != nil {
                    try await MovieMatchUser.logout()
                }
                
                let newUser = MovieMatchUser(
                    username: cleanEmail,
                    email: cleanEmail,
                    password: password,
                    fullName: cleanName
                )
                
                let signedUpUser = try await newUser.signup()
                
                print("Registered user: \(signedUpUser.email ?? "")")
                
                // Log out the newly registered user so they can log in normally
                try await MovieMatchUser.logout()
                
                await MainActor.run {
                    isLoading = false
                    showSuccess = true
                }
            }
        }
    }
}

// Reusable text field styling
extension View {
    func registrationField() -> some View {
        self
            .padding()
            .background(Color.white)
            .foregroundColor(.black)
            .cornerRadius(12)
    }
}

#Preview {
    NavigationStack {
        RegistrationView()
    }
}
