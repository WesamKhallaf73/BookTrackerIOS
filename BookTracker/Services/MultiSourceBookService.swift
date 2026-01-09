import Foundation

class MultiSourceBookService: BookServiceProtocol {
    private let services: [BookServiceProtocol]
    
    init(services: [BookServiceProtocol] = [GoogleBooksService(), OpenLibraryService()]) {
        self.services = services
    }
    
    func search(query: String) async throws -> [Book] {
        // Run searches in parallel
        return await withTaskGroup(of: [Book].self) { group in
            for service in services {
                group.addTask {
                    do {
                        return try await service.search(query: query)
                    } catch {
                        print("Service failed: \(error)")
                        return []
                    }
                }
            }
            
            var allBooks: [Book] = []
            for await books in group {
                allBooks.append(contentsOf: books)
            }
            
            return deduplicate(books: allBooks)
        }
    }
    
    private func deduplicate(books: [Book]) -> [Book] {
        var uniqueBooks: [Book] = []
        var seenKeys: Set<String> = []
        
        for book in books {
            // Create a unique key based on Title and Author (simple normalization)
            let titleKey = book.title.lowercased().trimmingCharacters(in: .whitespacesAndNewlines)
            let authorKey = book.authors.first?.lowercased().trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
            let key = "\(titleKey)|\(authorKey)"
            
            if !seenKeys.contains(key) {
                seenKeys.insert(key)
                uniqueBooks.append(book)
            }
        }
        
        return uniqueBooks
    }
}
