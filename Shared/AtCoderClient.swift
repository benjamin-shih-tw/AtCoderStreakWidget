import Foundation

/// API client for interacting with the Kenkooo AtCoder API.
public class AtCoderClient {
    public static let shared = AtCoderClient()
    
    private init() {}
    
    /// Errors that can occur during fetching and processing.
    public enum ClientError: Error, LocalizedError {
        case emptyUsername
        case invalidURL
        case networkError(Error)
        case invalidResponse
        case decodingError(Error)
        
        public var errorDescription: String? {
            switch self {
            case .emptyUsername:
                return "Username is empty."
            case .invalidURL:
                return "Failed to build the API request URL."
            case .networkError(let err):
                return "Network request failed: \(err.localizedDescription)"
            case .invalidResponse:
                return "Received invalid response from the server."
            case .decodingError(let err):
                return "Failed to decode submission data: \(err.localizedDescription)"
            }
        }
    }
    
    /// Fetches submissions for the configured user and calculates the streak.
    /// - Parameters:
    ///   - username: AtCoder username.
    ///   - daysToFetch: How many days of past submissions to fetch (default: 90 days to balance performance and streak length).
    /// - Returns: A tuple containing the calculated streak result and updated last refreshed time.
    public func fetchAndCalculateStreak(
        username: String,
        daysToFetch: Int = 90
    ) async throws -> AtCoderStreakCalculator.StreakResult {
        
        let trimmedUsername = username.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedUsername.isEmpty else {
            throw ClientError.emptyUsername
        }
        
        // Calculate timestamp for starting boundary (daysToFetch days ago)
        let calendar = Calendar.current
        let fetchStartDate = calendar.date(byAdding: .day, value: -daysToFetch, to: Date()) ?? Date()
        let fromSecond = Int(fetchStartDate.timeIntervalSince1970)
        
        // Construct API URL
        let urlString = "https://kenkoooo.com/atcoder/atcoder-api/v3/user/submissions?user=\(trimmedUsername)&from_second=\(fromSecond)"
        guard let url = URL(string: urlString) else {
            throw ClientError.invalidURL
        }
        
        var request = URLRequest(url: url)
        request.setValue("AtCoderStreakWidget/1.0 (iOS; App-and-Widget)", forHTTPHeaderField: "User-Agent")
        request.timeoutInterval = 15.0
        
        let (data, response) = try await URLSession.shared.data(for: request)
        
        guard let httpResponse = response as? HTTPURLResponse, (200...299).contains(httpResponse.statusCode) else {
            throw ClientError.invalidResponse
        }
        
        let decoder = JSONDecoder()
        let submissions: [AtCoderSubmission]
        do {
            submissions = try decoder.decode([AtCoderSubmission].self, from: data)
        } catch {
            throw ClientError.decodingError(error)
        }
        
        // Calculate streak details
        let result = AtCoderStreakCalculator.calculateStreak(
            from: submissions,
            referenceDate: Date(),
            calendar: calendar,
            timeZone: TimeZone.current
        )
        
        // Save to Shared Storage
        let storage = AtCoderSharedStorage.shared
        storage.cachedStreakCount = result.streakCount
        storage.cachedHasACToday = result.hasACToday
        storage.cachedLastUpdated = Date()
        storage.cachedActiveDates = result.activeDates
        
        return result
    }
}
