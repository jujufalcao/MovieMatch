//
//  MainTabView.swift
//  MovieMatch
//
//  Created by Julia Falcao on 12/12/26.
//



import SwiftUI

struct MainTabView: View {
    @State private var selectedTab = 0

    var body: some View {
        TabView(selection: $selectedTab) {

            HomeView(selectedTab: $selectedTab)
                .tabItem {
                    Image(systemName: "house")
                    Text("Home")
                }
                .tag(0)

            WaitingView(selectedTab: $selectedTab)
                .tabItem {
                    Image(systemName: "film")
                    Text("Discover")
                }
                .tag(1)

            ProfileView()
                .tabItem {
                    Image(systemName: "person")
                    Text("Profile")
                }
                .tag(2)
        }
        .tint(Color(red: 0.60, green: 0.08, blue: 0.12))
    }
}
