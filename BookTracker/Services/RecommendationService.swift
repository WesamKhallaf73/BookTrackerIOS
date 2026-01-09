import Foundation
import NaturalLanguage

struct RecommendationResult: Identifiable {
    let id = UUID()
    let basedOn: Book
    let recommendedBooks: [Book]
}

class RecommendationService {
    private let bookService = GoogleBooksService() // Use Google Books for candidates
    
    // We try to use the English embedding model. 
    // On Simulator this might fail if not downloaded, but usually works on device.
    private lazy var embedding: NLEmbedding? = {
        return NLEmbedding.sentenceEmbedding(for: .english)
    }()
    
    func generateRecommendations(basedOn sourceBook: Book) async throws -> RecommendationResult {
        // 1. Fetch Candidates (Broad Search)
        // We search effectively for "Books like [Title] by [Author]"
        // To get broad results, we can search by Subject/Genre if available, or just Author.
        // Let's try searching for the Author first to get similar writing styles.
        // 1. Fetch Candidates (Broad Search)
        // Try searching by author first, but fallback to title or subject if needed.
        var candidates: [Book] = []
        
        if let author = sourceBook.authors.first {
            // "inauthor" search
            let authorQuery = "inauthor:\"\(author)\""
            candidates = try await bookService.search(query: authorQuery)
        }
        
        // If author search yields no results (or no author), try title keywords
        if candidates.isEmpty {
            let titleQuery = sourceBook.title
            candidates = try await bookService.search(query: titleQuery)
        }
        
        // Filter out the book itself
        candidates.removeAll { $0.title == sourceBook.title }
        
        // 2. Semantic Ranking (The AI)
        // If we have an embedding model and the source book has a description, we rank.
        if let embedding = embedding, !sourceBook.desc.isEmpty {
            let sortedCandidates = rankBySimilarity(sourceBook: sourceBook, candidates: candidates, using: embedding)
            return RecommendationResult(basedOn: sourceBook, recommendedBooks: Array(sortedCandidates.prefix(10)))
        } else {
            // Fallback: Just return candidates (shuffled)
            return RecommendationResult(basedOn: sourceBook, recommendedBooks: Array(candidates.shuffled().prefix(10)))
        }
    }
    
    private func rankBySimilarity(sourceBook: Book, candidates: [Book], using embedding: NLEmbedding) -> [Book] {
        // Map candidates to (Book, Distance)
        let ranked = candidates.map { book -> (Book, Double) in
            // If no description, put it at the end (max distance)
            guard !book.desc.isEmpty else {
                return (book, 2.0) // Max distance is usually 2.0 (Cosine distance)
            }
            
            // Calculate distance (lower is better)
            // NLEmbedding.distance expects Strings, not vectors
            let distance = embedding.distance(between: sourceBook.desc, and: book.desc)
            return (book, distance)
        }
        
        // Sort by distance ascending
        let sorted = ranked.sorted { $0.1 < $1.1 }
        
        return sorted.map { $0.0 }
    }
}
