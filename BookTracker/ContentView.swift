import SwiftUI
import SwiftData

struct ContentView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \Book.dateAdded, order: .reverse) private var books: [Book]
    
    var body: some View {
        TabView {
            // Tab 1: Library
            NavigationStack {
                List {
                    ForEach(books) { book in
                        NavigationLink(destination: BookDetailView(book: book)) {
                            HStack {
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
                                    Text(book.authors.joined(separator: ", "))
                                        .font(.caption)
                                        .foregroundColor(.secondary)
                                    
                                    if book.status == .reading {
                                        Text("📖 Reading")
                                            .font(.caption2)
                                            .foregroundColor(.blue)
                                            .padding(.top, 2)
                                    }
                                }
                            }
                        }
                    }
                    .onDelete(perform: deleteBooks)
                }
                .overlay(Group {
                    if books.isEmpty {
                        ContentUnavailableView("Your Library is Empty", systemImage: "books.vertical", description: Text("Search for books to add them to your collection."))
                    }
                })
                .navigationTitle("My Library")
                .toolbar {
                    EditButton()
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
