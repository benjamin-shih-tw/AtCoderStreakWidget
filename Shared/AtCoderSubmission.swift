import Foundation

/// Data model representing an AtCoder submission fetched from the Kenkooo API.
public struct AtCoderSubmission: Codable, Identifiable, Equatable {
    public let id: Int
    public let epochSecond: Int
    public let problemId: String
    public let result: String // "AC", "WA", etc. We check for "AC"
    
    public enum CodingKeys: String, CodingKey {
        case id
        case epochSecond = "epoch_second"
        case problemId = "problem_id"
        case result
    }
    
    public init(id: Int, epochSecond: Int, problemId: String, result: String) {
        self.id = id
        self.epochSecond = epochSecond
        self.problemId = problemId
        self.result = result
    }
}
