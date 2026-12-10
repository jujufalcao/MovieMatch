//
//  GenreSelectionView.swift
//  MovieMatch
//
//  Created by Julia Falcao on 12/5/26.
//



import SwiftUI
import ParseSwift

struct GenreSelectionView: View {
    let group: MovieGroup
    
    @State private var selectedGenres: Set<String> = []
    @State private var isSaving = false
    @State private var errorMessage = ""
    @State private var showError = false
    @State private var navigateToWaiting = false
    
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
                    Task {
                        await savePreferences()
                    }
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
                .disabled(selectedGenres.isEmpty || isSaving)
            }
            .padding(.horizontal, 25)
            .padding(.bottom, 20)
        }
        .navigationDestination(isPresented: $navigateToWaiting) {
            WaitingView(group: group)
        }
        .alert("Error", isPresented: $showError) {
            Button("OK", role: .cancel) { }
        } message: {
            Text(errorMessage)
        }
    }
    
    private func savePreferences() async {
        guard let currentUser = MovieMatchUser.current else {
            errorMessage = "Please log in before submitting your preferences."
            showError = true
            return
        }
        
        isSaving = true
        
        do {
            let userPointer = try Pointer(currentUser)
            let groupPointer = try Pointer(group)
            
            let preference = GenrePreference(
                user: userPointer,
                group: groupPointer,
                genres: Array(selectedGenres)
            )
            
            _ = try await preference.save()
            
            isSaving = false
            navigateToWaiting = true
            
        } catch {
            isSaving = false
            errorMessage = error.localizedDescription
            showError = true
        }
    }
}
struct GenreSelectionView_Previews: PreviewProvider {
    static var previews: some View {
        NavigationStack {
            GenreSelectionView(
                group: MovieGroup()
            )
        }
    }
}
