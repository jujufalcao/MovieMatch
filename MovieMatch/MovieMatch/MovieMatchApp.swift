//
//  MovieMatchApp.swift
//  MovieMatch
//
//  Created by Julia Falcao on 12/5/26.
//


import SwiftUI
import ParseSwift

@main
struct MovieMatchApp: App {

    init() {
        ParseSwift.initialize(
            applicationId: "Ju0jeJOD6lNDt8DkAlcdXXQMBl97Xr6PggrVBZqB",
            clientKey: "KZ85FGqC4TQa4T24iIhYLYmFlevhwELrEYNpepXK",
            serverURL: URL(string: "https://parseapi.back4app.com")!
        )
    }

    var body: some Scene {
        WindowGroup {
            NavigationStack {
                WelcomeView()
            }
        }
    }
}

