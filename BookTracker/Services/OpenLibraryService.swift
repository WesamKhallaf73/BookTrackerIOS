import Foundation

class OpenLibraryService: BookServiceProtocol {
    private let baseURL = "https://openlibrary.org/search.json"
    
    func search(query: String) async throws -> [Book] {
        guard let encodedQuery = query.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed),
              let url = URL(string: "\(baseURL)?q=\(encodedQuery)&limit=20") else {
            throw URLError(.badURL)
        }
        
        // Open Library can be slow, giving it a bit longer timeout if needed, but default is usually fine.
        let (data, _) = try await URLSession.shared.data(from: url)
        
        let response = try JSONDecoder().decode(OpenLibraryResponse.self, from: data)
        
        return response.docs?.compactMap { doc in
            let coverURL: URL?
            if let coverId = doc.cover_i {
                coverURL = URL(string: "https://covers.openlibrary.org/b/id/\(coverId)-M.jpg")
            } else {
                coverURL = nil
            }
            
            return Book(
                remoteId: doc.key ?? UUID().uuidString,
                title: doc.title ?? "Unknown Title",
                authors: doc.author_name ?? ["Unknown Author"],
                genres: Array(doc.subject?.prefix(3) ?? []),
                desc: "", // Open Library search result usually doesn't have full description
                coverURL: coverURL,
                isbn: doc.isbn?.first,
                language: doc.language?.first
            )
        } ?? []
    }
}

// MARK: - API Models

struct OpenLibraryResponse: Codable {
    let docs: [OpenLibraryDoc]?
}

struct OpenLibraryDoc: Codable {
    let key: String?
    let title: String?
    let author_name: [String]?
    let subject: [String]?
    let cover_i: Int?
    let isbn: [String]?
    let language: [String]?
}
