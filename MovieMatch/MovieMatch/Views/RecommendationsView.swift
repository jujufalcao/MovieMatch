//
//  RecommendationsView.swift
//  MovieMatch
//
//  Created by Julia Falcao on 12/10/26.
//


import SwiftUI
import ParseSwift

struct RecommendationsView: View {

    let group: MovieGroup

    @State private var sharedGenres: [String] = []
    @State private var combinedGenres: [String] = []
    @State private var hasCommonGenres = false

    @State private var movies: [Movie] = []
    @State private var isLoading = true
    @State private var errorMessage = ""
    
    @State private var showSunny = false

    private let movieService = MovieService()

    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()

            ScrollView {
                VStack(spacing: 25) {

                    Text("MovieMatch")
                        .font(.largeTitle)
                        .fontWeight(.bold)
                        .foregroundColor(Color(red: 0.60, green: 0.08, blue: 0.12))

                    Text("Movie Recommendations")
                        .font(.title2)
                        .fontWeight(.bold)
                        .foregroundColor(.white)

                    // Genre comparison
                    if isLoading {
                        ProgressView().tint(.white)
                    } else if hasCommonGenres {
                        Text("Here are your genres in common: \(sharedGenres.joined(separator: ", "))")
                            .font(.subheadline)
                            .foregroundColor(.gray)
                            .multilineTextAlignment(.center)
                    } else {
                        Text("No genres in common. Combining everyone's preferences!")
                            .font(.subheadline)
                            .foregroundColor(.gray)
                            .multilineTextAlignment(.center)
                    }

                    // Movie recommendations
                    if !isLoading && errorMessage.isEmpty {
                        Text("Movies You Might Like")
                            .font(.title2)
                            .fontWeight(.bold)
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity, alignment: .leading)

                        if movies.isEmpty {
                            Text("No movies found. Try selecting different genres.")
                                .foregroundColor(.gray)
                        } else {
                            ForEach(movies) { movie in
                                movieCard(movie)
                            }
                        }
                    }

                    if !errorMessage.isEmpty && !movies.isEmpty {
                        Text(errorMessage)
                            .foregroundColor(.red)
                    }
                }
                .padding(25)
            }
        }
        .navigationTitle("Recommendations")
        .navigationBarTitleDisplayMode(.inline)
        .overlay(alignment: .bottomTrailing) {

            if !isLoading {
                Button {
                    showSunny = true
                } label: {
                    Image(systemName: "sparkles")
                        .font(.system(size: 24, weight: .bold))
                        .foregroundColor(.white)
                        .frame(width: 60, height: 60)
                        .background(
                            Color(red: 0.60, green: 0.08, blue: 0.12)
                        )
                        .clipShape(Circle())
                        .shadow(color: .black.opacity(0.4), radius: 6)
                }
                .padding(.trailing, 20)
                .padding(.bottom, 25)
            }
        }
        .sheet(isPresented: $showSunny) {
            NavigationStack {
                SunnyChatView(context: sunnyContext)
            }
        }
        .task {
            await comparePreferences()
        }
    }

    private var sunnyContext: String {

        let genres = hasCommonGenres ? sharedGenres : combinedGenres

        let genreDescription = hasCommonGenres
            ? "Genres in common"
            : "Combined group genres (no shared genres)"

        let movieList = movies.isEmpty
            ? "No movies are currently available."
            : movies.map { movie in
                """
                - \(movie.title)
                - Release year: \(movie.releaseYear)
                - Rating: \(String(format: "%.1f", movie.voteAverage))/10
                - Description: \(movie.overview)
                """
            }.joined(separator: "\n")

        return """
        You are helping a MovieMatch group choose a movie.

        Group name: \(group.name ?? "Movie Group")

        \(genreDescription):
        \(genres.joined(separator: ", "))

        Current movie recommendations:
        \(movieList)
        """
    }
    
    // Displays the selected genres
    private func genreList(_ genres: [String], color: Color) -> some View {
        VStack(spacing: 12) {
            ForEach(genres, id: \.self) { genre in
                Text(genre)
                    .fontWeight(.semibold)
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(color)
                    .cornerRadius(12)
            }
        }
    }

    // Displays an individual movie
    private func movieCard(_ movie: Movie) -> some View {
        HStack(alignment: .top, spacing: 15) {

            if let posterURL = movie.posterURL {
                AsyncImage(url: posterURL) { image in
                    image
                        .resizable()
                        .scaledToFill()
                } placeholder: {
                    Color.gray.opacity(0.3)
                }
                .frame(width: 110, height: 160)
                .clipShape(RoundedRectangle(cornerRadius: 10))
            } else {
                RoundedRectangle(cornerRadius: 10)
                    .fill(Color.gray.opacity(0.3))
                    .frame(width: 110, height: 160)
            }

            VStack(alignment: .leading, spacing: 8) {

                Text(movie.title)
                    .font(.headline)
                    .foregroundColor(.white)

                Text(movie.releaseYear)
                    .font(.subheadline)
                    .foregroundColor(.gray)

                Text("⭐ \(movie.voteAverage, specifier: "%.1f") / 10")
                    .font(.caption)
                    .foregroundColor(.yellow)

                Text(movie.overview.isEmpty ? "No description available." : movie.overview)
                    .font(.caption)
                    .foregroundColor(.gray)
                    .lineLimit(5)
            }

            Spacer(minLength: 0)
        }
        .padding()
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.white.opacity(0.08))
        .cornerRadius(15)
    }

    // Compares group preferences and fetches movies
    @MainActor
    private func comparePreferences() async {
        do {
            let memberIDs = group.memberIDs ?? []

            guard !memberIDs.isEmpty else {
                errorMessage = "Could not find the group members."
                isLoading = false
                return
            }

            let groupPointer = try Pointer(group)
            let preferences = try await GenrePreference.query("group" == groupPointer).find()

            var memberGenreSets: [Set<String>] = []

            for memberID in memberIDs {
                let userPreferences = preferences.filter {
                    $0.user?.objectId == memberID
                }

                guard let latestPreference = userPreferences.max(by: {
                    ($0.updatedAt ?? $0.createdAt ?? .distantPast) <
                    ($1.updatedAt ?? $1.createdAt ?? .distantPast)
                }) else {
                    errorMessage = "Could not find preferences for every group member."
                    isLoading = false
                    return
                }

                memberGenreSets.append(Set(latestPreference.genres ?? []))
            }

            let shared = memberGenreSets.dropFirst().reduce(memberGenreSets[0]) {
                $0.intersection($1)
            }

            let combined = memberGenreSets.reduce(into: Set<String>()) {
                $0.formUnion($1)
            }

            sharedGenres = shared.sorted()
            combinedGenres = combined.sorted()
            hasCommonGenres = !shared.isEmpty

            // Use shared genres when available, otherwise combine preferences
            let genresToSearch = hasCommonGenres ? sharedGenres : combinedGenres

            movies = try await movieService.fetchMovies(genres: genresToSearch)

            isLoading = false

        } catch {
            errorMessage = "Could not load movies. Please try again."
            isLoading = false
            print("RECOMMENDATIONS ERROR: \(error.localizedDescription)")
        }
    }
}
