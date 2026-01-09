import Foundation
import SwiftData

@Model
class Quote {
    var text: String
    var page: Int?
    var date: Date
    
    init(text: String, page: Int? = nil, date: Date = Date()) {
        self.text = text
        self.page = page
        self.date = date
    }
}
