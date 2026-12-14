//
//  MainTabView.swift
//  MovieMatch
//
//  Created by Julia Falcao on 12/12/26.
//


import SwiftUI

struct MainTabView: View {

    @Binding var isLoggedIn: Bool

    var body: some View {
        TabView {

            HomeView()
                .tabItem {
                    Image(systemName: "house")
                    Text("Home")
                }

            ProfileView(isLoggedIn: $isLoggedIn)
                .tabItem {
                    Image(systemName: "person")
                    Text("Profile")
                }
        }
        .tint(Color(red: 0.60, green: 0.08, blue: 0.12))
    }
}
