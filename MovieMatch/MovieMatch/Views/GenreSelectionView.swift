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
        "Action", "Comedy",
        "Drama", "Fantasy",
        "Horror", "Mystery",
        "Romance", "Science Fiction",
        "Thriller"
    ]
    
    private let genreEmoji: [String: String] = [
        "Action": "⚔️",
        "Comedy": "😂",
        "Drama": "🎭",
        "Fantasy": "🧙",
        "Horror": "👻",
        "Mystery": "🕵️",
        "Romance": "❤️",
        "Science Fiction": "🚀",
        "Thriller": "🔪",
    ]
    
    var body: some View {
        
        ZStack {
            Color.black
                .ignoresSafeArea()
            
            VStack(spacing: 18) {
                
                // Header
                VStack(spacing: 10) {
                    Text("MovieMatch")
                        .font(.largeTitle)
                        .fontWeight(.bold)
                        .foregroundColor(Color(red: 0.60, green: 0.08, blue: 0.12))
                        .padding(.bottom, 50)
                }
                .padding(.top, 30)

                // Subtitle above the cards
                Text("Select the genres you enjoy:")
                    .font(.title2)
                    .fontWeight(.bold)
                    .foregroundColor(.white)
                    .padding(.bottom, 20)
                
                Text("\(selectedGenres.count) genres selected")
                    .font(.subheadline)
                    .foregroundColor(.gray)
                    .padding(.bottom, -20)
                
                // Genre Selection
                
                ScrollView(.horizontal, showsIndicators: false) {
                    LazyHStack(spacing: 15) {
                        
                        ForEach(genres, id: \.self) { genre in
                            
                            Button {
                                if selectedGenres.contains(genre) {
                                    selectedGenres.remove(genre)
                                } else {
                                    selectedGenres.insert(genre)
                                }
                            } label: {
                                
                                VStack(spacing: 15) {
                                    
                                    Text(genreEmoji[genre] ?? "🎬")
                                        .font(.system(size: 40))
                                    
                                    Text(genre)
                                        .font(.headline)
                                        .foregroundColor(.white)
                                    
                                    if selectedGenres.contains(genre) {
                                        Image(systemName: "checkmark.circle.fill")
                                            .foregroundColor(.white)
                                    } else {
                                        Image(systemName: "plus.circle")
                                            .foregroundColor(.gray)
                                    }
                                }
                                .frame(width: 150, height: 150)
                                .background(
                                    selectedGenres.contains(genre)
                                    ? Color(red: 0.60, green: 0.08, blue: 0.12)
                                    : Color(red: 0.38, green: 0.19, blue: 0.23)
                                )
                                .clipShape(RoundedRectangle(cornerRadius: 20))
                                .overlay(
                                    RoundedRectangle(cornerRadius: 20)
                                        .stroke(
                                            selectedGenres.contains(genre) ? Color.white : Color.clear,
                                            lineWidth: 1.5
                                        )
                                )
                                .shadow(color: .black.opacity(0.3), radius: 5, y: 3)
                            }
                        }
                    }
                    .padding(.horizontal, 2)
                    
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
    
    struct GenreSelectionView_Previews: PreviewProvider {
        static var previews: some View {
            NavigationStack {
                GenreSelectionView()
            }
        }
    }
}
