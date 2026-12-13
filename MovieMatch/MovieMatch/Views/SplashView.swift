//
//  SplashView.swift
//  MovieMatch
//
//  Created by Julia Falcao on 12/12/26.
//

import SwiftUI

struct SplashView: View {

    @State private var showLogin = false
    @State private var showLogo = false

    private let appRed = Color(
        red: 0.60,
        green: 0.08,
        blue: 0.12
    )

    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()

            if showLogin {
                WelcomeView()
                    .transition(.opacity)
            } else {
                VStack(spacing: 15) {

                    Image(systemName: "film")
                        .font(.system(size: 75))
                        .foregroundColor(appRed)

                    Text("MovieMatch")
                        .font(.system(size: 38, weight: .bold))
                        .foregroundColor(appRed)

                    VStack(spacing: 5) {
                        Text("Julia Falcao")
                            .font(.subheadline)
                            .foregroundColor(.white)

                        Text("z23761373")
                            .font(.subheadline)
                            .foregroundColor(.gray)
                    }
                    .padding(.top, 15)
                }
                .opacity(showLogo ? 1 : 0)
                .transition(.opacity)
            }
        }
        .animation(.easeInOut(duration: 1.0), value: showLogin)
        .onAppear {
            withAnimation(.easeIn(duration: 1.0)) {
                showLogo = true
            }

            DispatchQueue.main.asyncAfter(
                deadline: .now() + 2.5
            ) {
                withAnimation(.easeInOut(duration: 1.0)) {
                    showLogin = true
                }
            }
        }
    }
}

