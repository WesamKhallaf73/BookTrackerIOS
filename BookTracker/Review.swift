import Foundation
import SwiftData

@Model
class Review {
    var content: String
    var date: Date
    var rating: Int
    
    init(content: String, date: Date = Date(), rating: Int) {
        self.content = content
        self.date = date
        self.rating = rating
    }
}
