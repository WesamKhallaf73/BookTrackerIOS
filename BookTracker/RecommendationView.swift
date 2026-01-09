import SwiftUI
import SwiftData

struct RecommendationView: View {
    // Fetch ALL books first to avoid Predicate issues with Optionals, then filter in memory for now.
    @Query private var allBooks: [Book]
    
    var highRatedBooks: [Book] {
        allBooks.filter { ($0.rating ?? 0) >= 4 }
    }
    
    @State private var recommendations: [Book] = []
    @State private var sourceBook: Book?
    @State private var isLoading = false
    @State private var errorMessage: String?
    
    private let service = RecommendationService()
    
    // ...
    
    var body: some View {
        NavigationStack {
            VStack {
                // Debug Info (Optional, remove later)
                // Text("High Rated Books: \(highRatedBooks.count)")
                //    .font(.caption).foregroundColor(.gray)
                
                if highRatedBooks.isEmpty {
                    ContentUnavailableView(
                        "Rate Books to Get Recommendations",
                        systemImage: "star.fill",
                        description: Text("Rate books 4 stars or more to unlock AI recommendations.")
                    )
                } else if isLoading {
                    ProgressView("Analyzing your taste...")
                } else if let sourceBook = sourceBook {
                    ScrollView {
                        VStack(alignment: .leading, spacing: 20) {
                            Text("Because you liked")
                                .font(.subheadline)
                                .foregroundColor(.secondary)
                                .padding(.horizontal)
                            
                            HStack {
                                Text(sourceBook.title)
                                    .font(.title2)
                                    .bold()
                                Spacer()
                                Image(systemName: "hand.thumbsup.fill")
                                    .foregroundColor(.blue)
                            }
                            .padding(.horizontal)
                            
                            if recommendations.isEmpty {
                                Text("No similar books found for this title.")
                                    .foregroundColor(.secondary)
                                    .padding()
                                    .frame(maxWidth: .infinity, alignment: .center)
                            } else {
                                ScrollView(.horizontal, showsIndicators: false) {
                                    HStack(spacing: 15) {
                                        ForEach(recommendations) { book in
                                            NavigationLink(destination: BookDetailView(book: book)) {
                                                VStack {
                                                    AsyncImage(url: book.coverURL) { image in
                                                        image
                                                            .resizable()
                                                            .aspectRatio(contentMode: .fill)
                                                    } placeholder: {
                                                        Rectangle().fill(Color.gray.opacity(0.3))
                                                    }
                                                    .frame(width: 120, height: 180)
                                                    .cornerRadius(8)
                                                    .shadow(radius: 2)
                                                    
                                                    Text(book.title)
                                                        .font(.caption)
                                                        .bold()
                                                        .lineLimit(2)
                                                        .multilineTextAlignment(.center)
                                                        .frame(maxWidth: 120)
                                                        .foregroundColor(.primary)
                                                }
                                            }
                                        }
                                    }
                                    .padding(.horizontal)
                                }
                            }
                            
                            Button(action: refreshRecommendations) {
                                Label("Inspire me again", systemImage: "arrow.clockwise")
                                    .frame(maxWidth: .infinity)
                                    .padding()
                                    .background(Color.gray.opacity(0.1))
                                    .cornerRadius(10)
                            }
                            .padding()
                        }
                        .padding(.vertical)
                    }
                } else {
                    // Initial State (User has books but we haven't loaded recs yet)
                    VStack(spacing: 20) {
                        Image(systemName: "sparkles")
                            .font(.system(size: 60))
                            .foregroundColor(.purple)
                        Text("Ready for your next adventure?")
                            .font(.title2)
                            .bold()
                        Button("Get AI Recommendations") {
                            refreshRecommendations()
                        }
                        .buttonStyle(.borderedProminent)
                    }
                }
            }
            .navigationTitle("For You")
            .onAppear {
                if recommendations.isEmpty && !highRatedBooks.isEmpty {
                    refreshRecommendations()
                }
            }
        }
    }
    
    private func refreshRecommendations() {
        guard let randomBook = highRatedBooks.randomElement() else { return }
        
        isLoading = true
        sourceBook = randomBook
        
        Task {
            do {
                let result = try await service.generateRecommendations(basedOn: randomBook)
                await MainActor.run {
                    self.recommendations = result.recommendedBooks
                    self.isLoading = false
                }
            } catch {
                await MainActor.run {
                    self.errorMessage = error.localizedDescription
                    self.isLoading = false
                }
            }
        }
    }
}
