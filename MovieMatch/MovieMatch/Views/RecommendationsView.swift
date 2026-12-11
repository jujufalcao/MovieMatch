//
//  RecommendationsView.swift
//  MovieMatch
//
//  Created by Julia Falcao on 12/10/26.
//


import SwiftUI

struct RecommendationsView: View {
    let group: MovieGroup

    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()

            Text("Movie Recommendations")
                .font(.title)
                .fontWeight(.bold)
                .foregroundColor(.white)
        }
    }
}