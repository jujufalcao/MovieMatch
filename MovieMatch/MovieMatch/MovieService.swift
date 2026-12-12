//
//  MovieService.swift
//  MovieMatch
//
//  Created by Julia Falcao on 12/12/26.
//



import Foundation

struct MovieService {

    private let accessToken = "eyJhbGciOiJIUzI1NiJ9.eyJhdWQiOiI2M2I2NmQyYzAzODcyMDg5MWY2OWVmMDdhNTI1NTBkNyIsIm5iZiI6MTc5NzExNTYwOC43ODksInN1YiI6IjZiMWRjZWQ4Y2NmOTMzNzk4NjUzNzMxNyIsInNjb3BlcyI6WyJhcGlfcmVhZCJdLCJ2ZXJzaW9uIjoxfQ.O9GcUewJpgmGh_Wah7B-CD3zkMYfdaqt6DVTCz-eECQ"

    func fetchMovies(genres: [String]) async throws -> [Movie] {

        let genreIDs = genres.compactMap { genreID(for: $0) }

        guard !genreIDs.isEmpty else {
            return []
        }

        let genreString = genreIDs.map(String.init).joined(separator: "|")

        var components = URLComponents(string: "https://api.themoviedb.org/3/discover/movie")!

        components.queryItems = [
            URLQueryItem(name: "with_genres", value: genreString),
            URLQueryItem(name: "sort_by", value: "popularity.desc"),
            URLQueryItem(name: "language", value: "en-US"),
            URLQueryItem(name: "page", value: "1")
        ]

        var request = URLRequest(url: components.url!)
        request.httpMethod = "GET"
        request.setValue("Bearer \(accessToken)", forHTTPHeaderField: "Authorization")
        request.setValue("application/json", forHTTPHeaderField: "Accept")

        let (data, _) = try await URLSession.shared.data(for: request)

        let response = try JSONDecoder().decode(MovieResponse.self, from: data)

        return response.results
    }

    private func genreID(for genre: String) -> Int? {
        switch genre {
        case "Action": return 28
        case "Comedy": return 35
        case "Drama": return 18
        case "Fantasy": return 14
        case "Horror": return 27
        case "Mystery": return 9648
        case "Romance": return 10749
        case "Science Fiction": return 878
        case "Thriller": return 53
        default: return nil
        }
    }
}
