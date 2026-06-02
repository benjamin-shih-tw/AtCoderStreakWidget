import Foundation

/// Shared storage manager utilizing UserDefaults with App Groups support to share data between the main App and Widget.
public class AtCoderSharedStorage {
    public static let shared = AtCoderSharedStorage()
    
    /// The App Group identifier configured in Xcode Capabilities.
    /// Update this value to match your actual App Group container identifier.
    public static let appGroupIdentifier = "group.benjaminshih2.AtCoderStreakWidget"
    
    private let defaults: UserDefaults
    
    private init() {
        // Attempt to initialize suite for App Group, fallback to standard defaults if not configured
        if let sharedDefaults = UserDefaults(suiteName: AtCoderSharedStorage.appGroupIdentifier) {
            self.defaults = sharedDefaults
        } else {
            print("Warning: App Group suite could not be loaded. Falling back to standard UserDefaults. (Ensure App Groups capability is added in Xcode)")
            self.defaults = UserDefaults.standard
        }
    }
    
    // MARK: - Storage Keys
    private enum Keys {
        static let username = "atcoder_username"
        static let cachedStreakCount = "cached_streak_count"
        static let cachedHasACToday = "cached_has_ac_today"
        static let cachedLastUpdated = "cached_last_updated"
        static let cachedActiveDates = "cached_active_dates"
    }
    
    // MARK: - Properties
    
    /// The configured AtCoder Username.
    public var username: String {
        get {
            return defaults.string(forKey: Keys.username) ?? ""
        }
        set {
            defaults.set(newValue.trimmingCharacters(in: .whitespacesAndNewlines), forKey: Keys.username)
        }
    }
    
    /// The cached consecutive days streak count.
    public var cachedStreakCount: Int {
        get {
            return defaults.integer(forKey: Keys.cachedStreakCount)
        }
        set {
            defaults.set(newValue, forKey: Keys.cachedStreakCount)
        }
    }
    
    /// The cached value indicating whether the user had an accepted submission today.
    public var cachedHasACToday: Bool {
        get {
            return defaults.bool(forKey: Keys.cachedHasACToday)
        }
        set {
            defaults.set(newValue, forKey: Keys.cachedHasACToday)
        }
    }
    
    /// Timestamp of the last successful network update.
    public var cachedLastUpdated: Date? {
        get {
            return defaults.object(forKey: Keys.cachedLastUpdated) as? Date
        }
        set {
            defaults.set(newValue, forKey: Keys.cachedLastUpdated)
        }
    }
    
    /// Recent unique dates (formatted as "yyyy-MM-dd") with AC submissions.
    public var cachedActiveDates: [String] {
        get {
            return defaults.stringArray(forKey: Keys.cachedActiveDates) ?? []
        }
        set {
            defaults.set(newValue, forKey: Keys.cachedActiveDates)
        }
    }
    
    /// Utility to clear all cached data.
    public func clearCache() {
        defaults.removeObject(forKey: Keys.cachedStreakCount)
        defaults.removeObject(forKey: Keys.cachedHasACToday)
        defaults.removeObject(forKey: Keys.cachedLastUpdated)
        defaults.removeObject(forKey: Keys.cachedActiveDates)
    }
}
