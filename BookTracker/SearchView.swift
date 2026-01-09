import SwiftUI

struct SearchView: View {
    @State private var searchText = ""
    @State private var books: [Book] = []
    @State private var isLoading = false
    @State private var errorMessage: String?
    
    private let bookService = MultiSourceBookService()
    
    var body: some View {
        NavigationStack {
            VStack {
                if isLoading {
                    ProgressView("Searching...")
                        .padding()
                } else if let errorMessage = errorMessage {
                    Text(errorMessage)
                        .foregroundColor(.red)
                        .padding()
                }
                
                if books.isEmpty && !isLoading {
                    ContentUnavailableView("Search for Books", systemImage: "magnifyingglass", description: Text("Find books by title or author."))
                } else {
                    List(books) { book in
                        NavigationLink(destination: BookDetailView(book: book)) {
                            HStack(spacing: 12) {
                                AsyncImage(url: book.coverURL) { image in
                                    image
                                        .resizable()
                                        .aspectRatio(contentMode: .fit)
                                } placeholder: {
                                    Rectangle().fill(Color.gray.opacity(0.3))
                                }
                                .frame(width: 50, height: 75)
                                .cornerRadius(4)
                                
                                VStack(alignment: .leading) {
                                    Text(book.title)
                                        .font(.headline)
                                        .lineLimit(2)
                                    Text(book.authors.joined(separator: ", "))
                                        .font(.subheadline)
                                        .foregroundColor(.secondary)
                                }
                            }
                        }
                    }
                    .listStyle(.plain)
                }
            }
            .searchable(text: $searchText, prompt: "Search title, author...")
            .onSubmit(of: .search) {
                performSearch()
            }
            .navigationTitle("Search")
        }
    }
    
    private func performSearch() {
        guard !searchText.isEmpty else { return }
        
        isLoading = true
        errorMessage = nil
        books = []
        
        Task {
            do {
                let results = try await bookService.search(query: searchText)
                await MainActor.run {
                    self.books = results
                    self.isLoading = false
                    if results.isEmpty {
                        self.errorMessage = "No results found."
                    }
                }
            } catch {
                await MainActor.run {
                    self.errorMessage = "Search failed: \(error.localizedDescription)"
                    self.isLoading = false
                }
            }
        }
    }
}
