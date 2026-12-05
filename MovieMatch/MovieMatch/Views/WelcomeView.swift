//
//  WelcomeView.swift
//  MovieMatch
//
//  Created by Julia Falcao on 12/5/26.
//



import SwiftUI

struct WelcomeView: View {
    @State private var email = ""
    @State private var password = ""
    @State private var navigateToGroups = false

    var body: some View {
        ZStack {
            Color.black
                .ignoresSafeArea()

            VStack(spacing: 25) {

                Spacer()

                // App Title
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

            

                // Login Form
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

                    Button(action: {
                        navigateToGroups = true
                    }) {
                        Text("Log In")
                            .fontWeight(.bold)
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(Color.red)
                            .cornerRadius(12)
                    }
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
        .navigationDestination(isPresented: $navigateToGroups) {
                    CreateJoinGroupView()
        }
    }
}

#Preview {
    WelcomeView()
}
