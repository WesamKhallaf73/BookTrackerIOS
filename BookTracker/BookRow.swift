import SwiftUI

struct BookRow: View {
    let book: Book
    
    var body: some View {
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
                    
                    if !book.genres.isEmpty {
                        Text(book.genres.first!)
                            .font(.caption2)
                            .padding(.horizontal, 6)
                            .padding(.vertical, 2)
                            .background(Color.gray.opacity(0.2))
                            .cornerRadius(4)
                    }
                    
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
}
