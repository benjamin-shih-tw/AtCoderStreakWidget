import Foundation
import UserNotifications

/// Manager class for handling the rolling 7-day local notifications warning users to solve AtCoder.
public class NotificationManager {
    public static let shared = NotificationManager()
    
    private init() {}
    
    /// Requests local notification authorization from the user.
    /// - Parameter completion: Callback with authorization status.
    public func requestAuthorization(completion: ((Bool) -> Void)? = nil) {
        let center = UNUserNotificationCenter.current()
        center.requestAuthorization(options: [.alert, .sound]) { granted, error in
            if let error = error {
                print("Error requesting notification authorization: \(error.localizedDescription)")
            }
            print("Notification permission status: \(granted)")
            if granted {
                // Pre-schedule notifications immediately upon grant
                self.scheduleNextSevenDays()
            }
            completion?(granted)
        }
    }
    
    /// Schedules a rolling 7-day window of daily notifications at 22:00 (10 PM).
    /// Using individual identifiers per day ("AtCoderStreakReminder_yyyy-MM-dd") allows us
    /// to dynamically cancel today's notification without altering the rest of the week.
    public func scheduleNextSevenDays() {
        let center = UNUserNotificationCenter.current()
        let calendar = Calendar.current
        let today = Date()
        
        // We schedule reminders for today (if before 22:00) and the next 6 days
        for i in 0..<7 {
            guard let targetDate = calendar.date(byAdding: .day, value: i, to: today) else { continue }
            
            // Format target date as "yyyy-MM-dd" for the notification identifier
            let formatter = DateFormatter()
            formatter.dateFormat = "yyyy-MM-dd"
            formatter.timeZone = TimeZone.current
            let dateStr = formatter.string(from: targetDate)
            let identifier = "AtCoderStreakReminder_\(dateStr)"
            
            // Construct trigger date components for 22:00 (10 PM)
            var triggerComponents = calendar.dateComponents([.year, .month, .day], from: targetDate)
            triggerComponents.hour = 22
            triggerComponents.minute = 0
            
            guard let scheduledTime = calendar.date(from: triggerComponents), scheduledTime > Date() else {
                // If 22:00 today has already passed, skip scheduling for today
                continue
            }
            
            // Create notification content
            let content = UNMutableNotificationContent()
            content.title = "🔥 AtCoder Streak 警告！"
            content.body = "快點打開 AtCoder 解題！今天你的 Streak 快要斷了！😱"
            content.sound = .default
            
            // Precise trigger matching year, month, day, hour, minute
            let notificationTriggerComponents = calendar.dateComponents([.year, .month, .day, .hour, .minute], from: scheduledTime)
            let trigger = UNCalendarNotificationTrigger(dateMatching: notificationTriggerComponents, repeats: false)
            
            let request = UNNotificationRequest(
                identifier: identifier,
                content: content,
                trigger: trigger
            )
            
            center.add(request) { error in
                if let error = error {
                    print("Failed to schedule notification \(identifier): \(error.localizedDescription)")
                } else {
                    print("Successfully scheduled reminder for: \(dateStr) at 22:00 (ID: \(identifier))")
                }
            }
        }
    }
    
    /// Cancels today's pending notification request.
    /// This should be triggered when the system detects that the user has accomplished an AC today.
    public func cancelReminderForToday() {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd"
        formatter.timeZone = TimeZone.current
        let todayStr = formatter.string(from: Date())
        let identifier = "AtCoderStreakReminder_\(todayStr)"
        
        let center = UNUserNotificationCenter.current()
        center.removePendingNotificationRequests(withIdentifiers: [identifier])
        print("Streak secured! Canceled tonight's reminder notification: \(identifier)")
    }
    
    /// Helper to evaluate cached status and automatically suppress today's notification if already AC'd.
    public func checkAndCancelTodayNotificationIfNeeded() {
        if AtCoderSharedStorage.shared.cachedHasACToday {
            cancelReminderForToday()
        } else {
            // Ensure reminders are scheduled for the coming week in case they were cleared
            scheduleNextSevenDays()
        }
    }
}
