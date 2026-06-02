import Foundation

/// Core algorithm to calculate the consecutive active days (streak) from submission data.
public struct AtCoderStreakCalculator {
    
    /// Result structure returning calculated streak details.
    public struct StreakResult: Equatable {
        public let streakCount: Int
        public let hasACToday: Bool
        public let activeDates: [String] // Sorted list of unique AC dates formatted as "yyyy-MM-dd"
        
        public init(streakCount: Int, hasACToday: Bool, activeDates: [String]) {
            self.streakCount = streakCount
            self.hasACToday = hasACToday
            self.activeDates = activeDates
        }
    }
    
    /// Calculates the current AtCoder Streak and whether the user has accepted submissions today.
    /// - Parameters:
    ///   - submissions: Array of AtCoderSubmissions fetched from the API.
    ///   - referenceDate: The current date (useful for timezone and test consistency, defaults to Date()).
    ///   - calendar: Calendar instance configured with appropriate locale and timezone (defaults to current calendar).
    ///   - timeZone: TimeZone to parse timestamps into localized days (defaults to device's current timezone).
    /// - Returns: A `StreakResult` containing the streak count, AC status for today, and list of sorted unique AC dates.
    public static func calculateStreak(
        from submissions: [AtCoderSubmission],
        referenceDate: Date = Date(),
        calendar: Calendar = Calendar.current,
        timeZone: TimeZone = TimeZone.current
    ) -> StreakResult {
        // 1. Filter only Accepted ("AC") submissions
        let acSubmissions = submissions.filter { $0.result.uppercased() == "AC" }
        
        // 2. Setup date formatter for the target timezone
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd"
        formatter.timeZone = timeZone
        
        // Convert epochSeconds to date strings
        let acDateStrings = acSubmissions.map { submission -> String in
            let date = Date(timeIntervalSince1970: TimeInterval(submission.epochSecond))
            return formatter.string(from: date)
        }
        
        // De-duplicate dates by putting them in a Set
        let acSet = Set(acDateStrings)
        let sortedDates = acSet.sorted(by: >) // Decending order (latest first)
        
        let todayStr = formatter.string(from: referenceDate)
        let hasACToday = acSet.contains(todayStr)
        
        guard let yesterday = calendar.date(byAdding: .day, value: -1, to: referenceDate) else {
            return StreakResult(streakCount: 0, hasACToday: hasACToday, activeDates: sortedDates)
        }
        let yesterdayStr = formatter.string(from: yesterday)
        
        // Decide the starting date for our backwards streak count
        let startComponentsDate: Date
        
        if hasACToday {
            startComponentsDate = referenceDate
        } else if acSet.contains(yesterdayStr) {
            startComponentsDate = yesterday
        } else {
            // Neither today nor yesterday had an AC. Streak is broken (0).
            return StreakResult(streakCount: 0, hasACToday: hasACToday, activeDates: sortedDates)
        }
        
        var streak = 0
        var checkDate = startComponentsDate
        
        // Walk backwards day-by-day and check if the user had an AC
        while true {
            let checkStr = formatter.string(from: checkDate)
            if acSet.contains(checkStr) {
                streak += 1
                // Go back one day
                guard let prevDate = calendar.date(byAdding: .day, value: -1, to: checkDate) else {
                    break
                }
                checkDate = prevDate
            } else {
                break // Streak broken
            }
        }
        
        return StreakResult(streakCount: streak, hasACToday: hasACToday, activeDates: sortedDates)
    }
}
