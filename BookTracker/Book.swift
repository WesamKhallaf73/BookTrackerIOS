import Foundation
import SwiftData

enum BookStatus: String, Codable, CaseIterable {
    case wantToRead = "Want to Read"
    case reading = "Reading"
    case read = "Read"
}

@Model
class Book {
    var id: UUID
    var remoteId: String // ID from the API (Google Books / Open Library)
    var title: String
    var authors: [String]
    var genres: [String]
    var desc: String
    var coverURL: URL?
    var isbn: String?
    var language: String?
    
    // User Data
    var status: BookStatus
    var rating: Int? // 1-5 stars
    var dateAdded: Date
    var dateStarted: Date?
    var dateFinished: Date?
    
    @Relationship(deleteRule: .cascade)
    var reviews: [Review] = []
    
    @Relationship(deleteRule: .cascade)
    var quotes: [Quote] = []
    
    init(
        id: UUID = UUID(),
        remoteId: String,
        title: String,
        authors: [String],
        genres: [String] = [],
        desc: String,
        coverURL: URL? = nil,
        isbn: String? = nil,
        language: String? = nil,
        status: BookStatus = .wantToRead
    ) {
        self.id = id
        self.remoteId = remoteId
        self.title = title
        self.authors = authors
        self.genres = genres
        self.desc = desc
        self.coverURL = coverURL
        self.isbn = isbn
        self.language = language
        self.status = status
        self.dateAdded = Date()
    }
}
