import WidgetKit
import SwiftUI
import UserNotifications

// MARK: - Widget Entry Model
public struct StreakEntry: TimelineEntry {
    public let date: Date
    public let username: String
    public let streakCount: Int
    public let hasACToday: Bool
    public let isConfigured: Bool
    
    public init(date: Date, username: String, streakCount: Int, hasACToday: Bool, isConfigured: Bool) {
        self.date = date
        self.username = username
        self.streakCount = streakCount
        self.hasACToday = hasACToday
        self.isConfigured = isConfigured
    }
}

// MARK: - Timeline Provider
struct Provider: TimelineProvider {
    
    // Placeholder shown in Widget Gallery
    func placeholder(in context: Context) -> StreakEntry {
        StreakEntry(
            date: Date(),
            username: "tourist",
            streakCount: 7,
            hasACToday: true,
            isConfigured: true
        )
    }

    // Fast preview state (e.g. quick rendering or during transitions)
    func getSnapshot(in context: Context, completion: @escaping (StreakEntry) -> Void) {
        let storage = AtCoderSharedStorage.shared
        let username = storage.username
        let isConfigured = !username.isEmpty
        
        let entry = StreakEntry(
            date: Date(),
            username: isConfigured ? username : "User",
            streakCount: isConfigured ? storage.cachedStreakCount : 3,
            hasACToday: isConfigured ? storage.cachedHasACToday : false,
            isConfigured: isConfigured
        )
        completion(entry)
    }

    // Core timeline update logic
    func getTimeline(in context: Context, completion: @escaping (Timeline<StreakEntry>) -> Void) {
        let storage = AtCoderSharedStorage.shared
        let username = storage.username
        
        // App Group Diagnostics
        let groupID = AtCoderSharedStorage.appGroupIdentifier
        if let url = FileManager.default.containerURL(forSecurityApplicationGroupIdentifier: groupID) {
            print("🟢 [Widget Target] Shared Container URL: \(url.path)")
        } else {
            print("🔴 [Widget Target] Shared Container URL is NIL! App Group is missing or misconfigured in Widget Target.")
        }
        
        // If no username configured yet, prompt setup
        guard !username.isEmpty else {
            let entry = StreakEntry(
                date: Date(),
                username: "",
                streakCount: 0,
                hasACToday: false,
                isConfigured: false
            )
            // Refresh every hour checking if configured
            let nextUpdate = Calendar.current.date(byAdding: .hour, value: 1, to: Date())!
            let timeline = Timeline(entries: [entry], policy: .after(nextUpdate))
            completion(timeline)
            return
        }
        
        // Fetch new data asynchronously
        Task {
            var streakCount = storage.cachedStreakCount
            var hasACToday = storage.cachedHasACToday
            
            do {
                // Fetch and parse the latest submission list
                let result = try await AtCoderClient.shared.fetchAndCalculateStreak(username: username)
                streakCount = result.streakCount
                hasACToday = result.hasACToday
                
                // Secure Streak: cancel notifications in background if we detected an AC today!
                if hasACToday {
                    NotificationManager.shared.cancelReminderForToday()
                }
            } catch {
                print("Widget timeline fetch failed: \(error.localizedDescription). Using cached storage values.")
                // Graceful fallback to cached values
                streakCount = storage.cachedStreakCount
                hasACToday = storage.cachedHasACToday
            }
            
            let entry = StreakEntry(
                date: Date(),
                username: username,
                streakCount: streakCount,
                hasACToday: hasACToday,
                isConfigured: true
            )
            
            // Schedule the next background timeline refresh in 2 hours
            let nextUpdate = Calendar.current.date(byAdding: .hour, value: 2, to: Date())!
            let timeline = Timeline(entries: [entry], policy: .after(nextUpdate))
            
            completion(timeline)
        }
    }
}

// MARK: - Widget View Layout
struct AtCoderWidgetEntryView : View {
    var entry: Provider.Entry
    
    // Support modern dark/light system colors
    @Environment(\.colorScheme) var colorScheme

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            
            // Header: User or App name
            HStack {
                Text(entry.isConfigured ? "@\(entry.username)" : "AtCoder Streak")
                    .font(.system(size: 11, weight: .bold, design: .monospaced))
                    .foregroundColor(.orange)
                    .lineLimit(1)
                
                Spacer()
                
                // Small indicator dot
                Circle()
                    .fill(entry.hasACToday ? Color.green : Color.orange.opacity(0.5))
                    .frame(width: 6, height: 6)
            }
            
            // Streak content block
            HStack(spacing: 8) {
                // Premium native SF Symbols vector Flame (Immune to emoji encoding bugs)
                Image(systemName: "flame.fill")
                    .font(.system(size: 32))
                    .foregroundColor(entry.hasACToday ? .orange : .gray)
                    .shadow(color: entry.hasACToday ? .orange.opacity(0.5) : .clear, radius: 8)
                
                VStack(alignment: .leading, spacing: -2) {
                    Text("\(entry.streakCount)")
                        .font(.system(size: 28, weight: .black, design: .rounded))
                        .foregroundColor(.white)
                    
                    Text("Days Streak")
                        .font(.system(size: 9, weight: .medium, design: .rounded))
                        .foregroundColor(.secondary)
                }
            }
            
            Spacer(minLength: 0)
            
            // Bottom prompt banner
            if !entry.isConfigured {
                HStack(spacing: 4) {
                    Image(systemName: "gearshape.fill")
                        .font(.system(size: 9))
                        .foregroundColor(.gray)
                    Text("Open App to Setup")
                        .font(.system(size: 9, weight: .semibold, design: .rounded))
                        .foregroundColor(.gray)
                }
            } else if entry.hasACToday {
                HStack(spacing: 4) {
                    Image(systemName: "checkmark.seal.fill")
                        .font(.system(size: 9))
                        .foregroundColor(.green)
                    Text("Today secured!")
                        .font(.system(size: 9, weight: .bold, design: .rounded))
                        .foregroundColor(.green)
                }
            } else {
                HStack(spacing: 4) {
                    Image(systemName: "exclamationmark.triangle.fill")
                        .font(.system(size: 9))
                        .foregroundColor(.red)
                    Text("今天還沒 AC 喔！")
                        .font(.system(size: 9, weight: .bold, design: .rounded))
                        .foregroundColor(.red)
                }
            }
        }
        .padding(14)
        // iOS 17 container background styling with premium gradient and blur compatibility
        .containerBackground(
            LinearGradient(
                colors: [Color(red: 0.1, green: 0.1, blue: 0.16), Color(red: 0.05, green: 0.05, blue: 0.08)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            ),
            for: .widget
        )
    }
}

// MARK: - Widget Configurations
struct AtCoderWidget: Widget {
    let kind: String = "AtCoderWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: Provider()) { entry in
            AtCoderWidgetEntryView(entry: entry)
        }
        .configurationDisplayName("AtCoder Streak")
        .description("Tracks your consecutive daily AC streak on AtCoder and warns you when it is at risk.")
        .supportedFamilies([.systemSmall])
    }
}
