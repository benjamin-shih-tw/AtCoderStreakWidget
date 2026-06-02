import SwiftUI

/// A beautiful, GitHub-style contribution heatmap view showing the past 35 days of submissions.
public struct AtCoderHeatmapView: View {
    public let activeDates: [String] // Array of "yyyy-MM-dd" dates that have AC submissions
    
    private let calendar = Calendar.current
    private let columns = Array(repeating: GridItem(.flexible(), spacing: 6), count: 7)
    
    public init(activeDates: [String]) {
        self.activeDates = activeDates
    }
    
    /// Computes the last 35 days ending today
    private var last35Days: [Date] {
        var daysList: [Date] = []
        let today = Date()
        // Compute from 34 days ago up to today (total 35 days, making a clean 5-row by 7-column grid)
        for i in (0..<35).reversed() {
            if let date = calendar.date(byAdding: .day, value: -i, to: today) {
                daysList.append(date)
            }
        }
        return daysList
    }
    
    public var body: some View {
        let activeSet = Set(activeDates)
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd"
        formatter.timeZone = TimeZone.current
        
        return VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Last 5 Weeks Activity")
                    .font(.system(size: 14, weight: .bold, design: .rounded))
                    .foregroundColor(.white)
                
                Spacer()
                
                // Legend
                HStack(spacing: 4) {
                    Text("Less")
                        .font(.system(size: 10))
                        .foregroundColor(.secondary)
                    
                    RoundedRectangle(cornerRadius: 2)
                        .fill(Color.white.opacity(0.08))
                        .frame(width: 10, height: 10)
                    
                    RoundedRectangle(cornerRadius: 2)
                        .fill(Color.orange.opacity(0.8))
                        .frame(width: 10, height: 10)
                    
                    Text("More")
                        .font(.system(size: 10))
                        .foregroundColor(.secondary)
                }
            }
            
            // Grid Layout
            LazyVGrid(columns: columns, spacing: 6) {
                ForEach(last35Days, id: \.self) { date in
                    let dateStr = formatter.string(from: date)
                    let isAC = activeSet.contains(dateStr)
                    let isToday = calendar.isDateInToday(date)
                    
                    RoundedRectangle(cornerRadius: 4)
                        .fill(isAC ? Color.orange.opacity(0.8) : Color.white.opacity(0.08))
                        .aspectRatio(1.0, contentMode: .fit)
                        .overlay(
                            RoundedRectangle(cornerRadius: 4)
                                .stroke(isToday ? Color.white : (isAC ? Color.orange : Color.clear), lineWidth: isToday ? 1.5 : 0.5)
                        )
                        .shadow(color: isAC ? .orange.opacity(0.3) : .clear, radius: 4)
                }
            }
            
            // Grid label helpers (Day names)
            HStack {
                Text("Mon")
                Spacer()
                Text("Wed")
                Spacer()
                Text("Fri")
                Spacer()
                Text("Sun")
            }
            .font(.system(size: 9, weight: .semibold, design: .rounded))
            .foregroundColor(.secondary)
            .padding(.horizontal, 4)
        }
    }
}
