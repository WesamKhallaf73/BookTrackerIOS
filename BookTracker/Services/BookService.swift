import Foundation

protocol BookServiceProtocol {
    func search(query: String) async throws -> [Book]
}
