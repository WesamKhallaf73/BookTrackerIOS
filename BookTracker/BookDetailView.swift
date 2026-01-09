import SwiftUI
import SwiftData

struct BookDetailView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    
    @Bindable var book: Book
    @State private var showingAddReview = false
    @State private var showingAddQuote = false
    @State private var newReviewText = ""
    @State private var newReviewRating = 5
    @State private var newQuoteText = ""
    @State private var newQuotePageStr = ""
    
    // Check if book is already saved
    var isSaved: Bool {
        book.modelContext != nil
    }
    
    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                // Cover Image
                AsyncImage(url: book.coverURL) { image in
                    image
                        .resizable()
                        .aspectRatio(contentMode: .fit)
                } placeholder: {
                    Rectangle()
                        .fill(Color.gray.opacity(0.3))
                        .overlay(Text("No Cover"))
                }
                .frame(height: 250)
                .cornerRadius(10)
                .shadow(radius: 5)
                
                // Title & Author
                VStack(spacing: 8) {
                    Text(book.title)
                        .font(.title2)
                        .bold()
                        .multilineTextAlignment(.center)
                    
                    Text(book.authors.joined(separator: ", "))
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                }
				
                // Action Button (Add or Status)
                if !isSaved {
                    Button(action: addToLibrary) {
                        Label("Add to Library", systemImage: "plus")
                            .font(.headline)
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(Color.blue)
                            .foregroundColor(.white)
                            .cornerRadius(10)
                    }
                    .padding(.horizontal)
                } else {
                    Picker("Status", selection: $book.status) {
                        ForEach(BookStatus.allCases, id: \.self) { status in
                            Text(status.rawValue).tag(status)
                        }
                    }
                    .pickerStyle(.segmented)
                    .padding(.horizontal)
                    
                    // Rating
                    HStack {
                        Text("Rating:")
                        ForEach(1...5, id: \.self) { star in
                            Image(systemName: (book.rating ?? 0) >= star ? "star.fill" : "star")
                                .foregroundColor(.yellow)
                                .onTapGesture {
                                    book.rating = star
                                }
                        }
                    }
                }
                
                Divider()
                
                // Description
                if !book.desc.isEmpty {
                    VStack(alignment: .leading, spacing: 10) {
                        Text("Description")
                            .font(.headline)
                        Text(book.desc)
                            .font(.body)
                            .foregroundColor(.secondary)
                    }
                    .padding(.horizontal)
                }
                
                if isSaved {
                    savedBookContent
                }
            }
            .padding(.vertical)
        }
        .navigationBarTitleDisplayMode(.inline)
    }
    
    private var savedBookContent: some View {
        VStack(spacing: 20) {
            Divider()
            
            // Quotes Section
            VStack(alignment: .leading) {
                HStack {
                    Text("Quotes")
                        .font(.headline)
                    Spacer()
                    Button(action: { showingAddQuote = true }) {
                        Image(systemName: "plus")
                    }
                }
                
                if book.quotes.isEmpty {
                    Text("No quotes yet.")
                        .italic()
                        .foregroundColor(.gray)
                } else {
                    ForEach(book.quotes) { quote in
                        VStack(alignment: .leading) {
                            Text("As \(quote.date.formatted(date: .abbreviated, time: .omitted))")
                            Text("\"\(quote.text)\"")
                                .italic()
                            if let page = quote.page {
                                Text("Page \(page)")
                                    .font(.caption)
                                    .foregroundColor(.gray)
                            }
                        }
                        .padding(.vertical, 4)
                    }
                }
            }
            .padding(.horizontal)
            .sheet(isPresented: $showingAddQuote) {
                NavigationStack {
                    Form {
                        TextField("Inspirational quote...", text: $newQuoteText)
                        TextField("Page Number (Optional)", text: $newQuotePageStr)
                            .keyboardType(.numberPad)
                    }
                    .navigationTitle("Add Quote")
                    .toolbar {
                        Button("Save") {
                            let page = Int(newQuotePageStr)
                            let quote = Quote(text: newQuoteText, page: page)
                            book.quotes.append(quote)
                            showingAddQuote = false
                            newQuoteText = ""
                            newQuotePageStr = ""
                        }
                    }
                }
                .presentationDetents([.medium])
            }
            
            Divider()
            
            // Reviews Section
            VStack(alignment: .leading) {
                HStack {
                    Text("My Reviews")
                        .font(.headline)
                    Spacer()
                    Button(action: { showingAddReview = true }) {
                        Image(systemName: "plus")
                    }
                }
                
                if book.reviews.isEmpty {
                    Text("No reviews yet.")
                        .italic()
                        .foregroundColor(.gray)
                } else {
                    ForEach(book.reviews) { review in
                        VStack(alignment: .leading) {
                            HStack {
                                Text("\(review.rating)/5 Stars")
                                    .font(.caption)
                                    .bold()
                                Spacer()
                                Text(review.date.formatted(date: .abbreviated, time: .omitted))
                                    .font(.caption)
                            }
                            Text(review.content)
                        }
                        .padding(.vertical, 4)
                    }
                }
            }
            .padding(.horizontal)
            .sheet(isPresented: $showingAddReview) {
                NavigationStack {
                    Form {
                        Picker("Rating", selection: $newReviewRating) {
                            ForEach(1...5, id: \.self) {
                                Text("\($0)").tag($0)
                            }
                        }
                        TextEditor(text: $newReviewText)
                            .frame(height: 100)
                    }
                    .navigationTitle("Add Review")
                    .toolbar {
                        Button("Save") {
                            let review = Review(content: newReviewText, rating: newReviewRating)
                            book.reviews.append(review)
                            showingAddReview = false
                            newReviewText = ""
                        }
                    }
                }
                .presentationDetents([.medium])
            }
        }
    }
    
    private func addToLibrary() {
        modelContext.insert(book)
        // Auto-navigate or give feedback could be added here
        // For now, it just "saves" and updates the UI state (isSaved becomes true)
        // If we want to navigate back, we can use dismiss()
        // But usually user might want to edit status immediately
    }
}
