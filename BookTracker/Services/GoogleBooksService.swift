import Foundation

class GoogleBooksService: BookServiceProtocol {
    private let baseURL = "https://www.googleapis.com/books/v1/volumes"
    
    func search(query: String) async throws -> [Book] {
        guard let encodedQuery = query.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed),
              let url = URL(string: "\(baseURL)?q=\(encodedQuery)&maxResults=40") else {
            throw URLError(.badURL)
        }
        
        let (data, _) = try await URLSession.shared.data(from: url)
        
        // Debug
        // if let json = String(data: data, encoding: .utf8) { print(json) }
        
        let response = try JSONDecoder().decode(GoogleBooksResponse.self, from: data)
        
        return response.items?.compactMap { item in
            guard let volumeInfo = item.volumeInfo else { return nil }
            
            return Book(
                remoteId: item.id ?? UUID().uuidString,
                title: volumeInfo.title ?? "Unknown Title",
                authors: volumeInfo.authors ?? ["Unknown Author"],
                genres: volumeInfo.categories ?? [],
                desc: volumeInfo.description ?? "",
                coverURL: URL(string: volumeInfo.imageLinks?.thumbnail?.replacingOccurrences(of: "http://", with: "https://") ?? ""),
                isbn: volumeInfo.industryIdentifiers?.first?.identifier,
                language: volumeInfo.language
            )
        } ?? []
    }
}

// MARK: - API Models

struct GoogleBooksResponse: Codable {
    let items: [GoogleBookItem]?
}

struct GoogleBookItem: Codable {
    let id: String?
    let volumeInfo: GoogleBookVolumeInfo?
}

struct GoogleBookVolumeInfo: Codable {
    let title: String?
    let authors: [String]?
    let categories: [String]?
    let description: String?
    let imageLinks: GoogleBookImageLinks?
    let industryIdentifiers: [GoogleBookIndustryIdentifier]?
    let language: String?
}

struct GoogleBookImageLinks: Codable {
    let thumbnail: String?
}

struct GoogleBookIndustryIdentifier: Codable {
    let identifier: String?
}
