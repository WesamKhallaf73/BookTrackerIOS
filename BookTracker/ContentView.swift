import SwiftUI
import SwiftData

struct ContentView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \Book.dateAdded, order: .reverse) private var books: [Book]
    @State private var sortOption: SortOption = .none
    
    enum SortOption {
        case none, author, genre
    }
    
    var uniqueAuthors: [String] {
        let allAuthors = books.flatMap { $0.authors }
        return Array(Set(allAuthors)).sorted()
    }
    
    var uniqueGenres: [String] {
        let allGenres = books.flatMap { $0.genres }
        return Array(Set(allGenres)).sorted()
    }
    
    var body: some View {
        TabView {
            // Tab 1: Library
            NavigationStack {
                List {
                    if sortOption == .none {
                        ForEach(books) { book in
                            BookRow(book: book)
                        }
                        .onDelete(perform: deleteBooks)
                    } else if sortOption == .author {
                        ForEach(uniqueAuthors, id: \.self) { author in
                            Section(header: Text(author)) {
                                ForEach(books.filter { $0.authors.contains(author) }) { book in
                                    BookRow(book: book)
                                }
                            }
                        }
                    } else if sortOption == .genre {
                        ForEach(uniqueGenres, id: \.self) { genre in
                            Section(header: Text(genre)) {
                                ForEach(books.filter { $0.genres.contains(genre) }) { book in
                                    BookRow(book: book)
                                }
                            }
                        }
                    }
                }
                .overlay(Group {
                    if books.isEmpty {
                        ContentUnavailableView("Your Library is Empty", systemImage: "books.vertical", description: Text("Search for books to add them to your collection."))
                    }
                })
                .navigationTitle("My Library")
                .toolbar {
                    ToolbarItem(placement: .topBarTrailing) {
                        Menu {
                            Picker("Group By", selection: $sortOption) {
                                Text("No Grouping").tag(SortOption.none)
                                Text("Author").tag(SortOption.author)
                                Text("Genre").tag(SortOption.genre)
                            }
                        } label: {
                            Label("Sort", systemImage: "line.3.horizontal.decrease.circle")
                        }
                    }
                }
            }
            .tabItem {
                Label("Library", systemImage: "books.vertical")
            }
            
            // Tab 2: Search
            SearchView()
                .tabItem {
                    Label("Search", systemImage: "magnifyingglass")
                }
            
            // Tab 3: For You (AI)
            RecommendationView()
                .tabItem {
                    Label("For You", systemImage: "sparkles")
                }
        }
    }
    
    private func deleteBooks(offsets: IndexSet) {
        withAnimation {
            for index in offsets {
                modelContext.delete(books[index])
            }
        }
    }
}
