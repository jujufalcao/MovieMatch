//
//  GenreSelectionView.swift
//  MovieMatch
//
//  Created by Julia Falcao on 12/5/26.
//



import SwiftUI

struct GenreSelectionView: View {

    @State private var selectedGenres: Set<String> = []

    private let genres = [
        "Action", "Adventure",
        "Animation", "Comedy",
        "Crime", "Documentary",
        "Drama", "Fantasy",
        "Horror", "Mystery",
        "Romance", "Science Fiction",
        "Thriller", "Western"
    ]

    private let columns = [
        GridItem(.flexible()),
        GridItem(.flexible())
    ]

    var body: some View {

        ZStack {
            Color.black
                .ignoresSafeArea()

            VStack(spacing: 25) {

                // Header
                VStack(spacing: 10) {
                    Text("MovieMatch")
                        .font(.largeTitle)
                        .fontWeight(.bold)
                        .foregroundColor(.white)

                    Text("What do you like to watch?")
                        .font(.title2)
                        .fontWeight(.bold)
                        .foregroundColor(.white)

                    Text("Select all the genres you enjoy.")
                        .font(.subheadline)
                        .foregroundColor(.gray)
                }
                .padding(.top, 30)

                // Genre Selection
                LazyVGrid(columns: columns, spacing: 15) {

                    ForEach(genres, id: \.self) { genre in

                        Button {
                            if selectedGenres.contains(genre) {
                                selectedGenres.remove(genre)
                            } else {
                                selectedGenres.insert(genre)
                            }
                        } label: {

                            Text(genre)
                                .fontWeight(.semibold)
                                .foregroundColor(.white)
                                .frame(maxWidth: .infinity)
                                .padding()
                                .background(
                                    selectedGenres.contains(genre)
                                    ? Color.red
                                    : Color.clear
                                )
                                .overlay(
                                    RoundedRectangle(cornerRadius: 12)
                                        .stroke(
                                            Color.red,
                                            lineWidth: 1
                                        )
                                )
                                .cornerRadius(12)
                        }
                    }
                }

                Spacer()

                // Continue Button
                Button {
                    // We'll implement this next
                } label: {
                    Text("Continue")
                        .fontWeight(.bold)
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(
                            selectedGenres.isEmpty
                            ? Color.gray
                            : Color.red
                        )
                        .cornerRadius(12)
                }
                .disabled(selectedGenres.isEmpty)
            }
            .padding(.horizontal, 25)
            .padding(.bottom, 20)
        }
        .navigationTitle("Choose Genres")
        .navigationBarTitleDisplayMode(.inline)
    }
}

#Preview {
    NavigationStack {
        GenreSelectionView()
    }
}
