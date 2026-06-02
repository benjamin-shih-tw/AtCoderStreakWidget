import SwiftUI
import WidgetKit
import UserNotifications

@main
struct AtCoderStreakWidgetApp: App {
    @UIApplicationDelegateAdaptor(AppDelegate.self) var appDelegate
    
    var body: some Scene {
        WindowGroup {
            MainDashboardView()
        }
    }
}

// MARK: - AppDelegate for Notification Setup & Background Hooks
class AppDelegate: NSObject, UIApplicationDelegate, UNUserNotificationCenterDelegate {
    func application(
        _ application: UIApplication,
        didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey : Any]? = nil
    ) -> Bool {
        // App Group Diagnostics
        let groupID = AtCoderSharedStorage.appGroupIdentifier
        if let url = FileManager.default.containerURL(forSecurityApplicationGroupIdentifier: groupID) {
            print("🟢 [App Target] Shared Container URL: \(url.path)")
        } else {
            print("🔴 [App Target] Shared Container URL is NIL! App Group is missing or misconfigured in App Target.")
        }
        
        // Request notifications permission on start
        NotificationManager.shared.requestAuthorization()
        UNUserNotificationCenter.current().delegate = self
        return true
    }
    
    // Allow notifications to show when the app is in the foreground
    func userNotificationCenter(
        _ center: UNUserNotificationCenter,
        willPresent notification: UNNotification,
        withCompletionHandler completionHandler: @escaping (UNNotificationPresentationOptions) -> Void
    ) {
        completionHandler([.banner, .sound, .badge])
    }
}

// MARK: - Main Dashboard View
struct MainDashboardView: View {
    @State private var username: String = AtCoderSharedStorage.shared.username
    @State private var streakCount: Int = AtCoderSharedStorage.shared.cachedStreakCount
    @State private var hasACToday: Bool = AtCoderSharedStorage.shared.cachedHasACToday
    @State private var activeDates: [String] = AtCoderSharedStorage.shared.cachedActiveDates
    @State private var lastUpdated: Date? = AtCoderSharedStorage.shared.cachedLastUpdated
    
    @State private var isLoading = false
    @State private var errorMessage: String? = nil
    @State private var showSuccessBanner = false
    @State private var isFlameAnimating = false
    
    var body: some View {
        ZStack {
            // Premium background: Deep space dark gradient
            LinearGradient(
                colors: [Color(red: 0.08, green: 0.08, blue: 0.14), Color(red: 0.03, green: 0.03, blue: 0.05)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()
            
            // Subtle ambient glows
            VStack {
                HStack {
                    Circle()
                        .fill(Color.orange.opacity(0.12))
                        .frame(width: 250, height: 250)
                        .blur(radius: 60)
                        .offset(x: -80, y: -50)
                    Spacer()
                }
                Spacer()
                HStack {
                    Spacer()
                    Circle()
                        .fill(Color.purple.opacity(0.12))
                        .frame(width: 300, height: 300)
                        .blur(radius: 80)
                        .offset(x: 100, y: 100)
                }
            }
            .ignoresSafeArea()
            
            ScrollView {
                VStack(spacing: 24) {
                    
                    // Header Title
                    VStack(spacing: 4) {
                        Text("ATCODER STREAK")
                            .font(.system(size: 13, weight: .bold, design: .monospaced))
                            .foregroundColor(.orange)
                            .tracking(3)
                        
                        Text("Streak Guardian")
                            .font(.system(size: 28, weight: .black, design: .rounded))
                            .foregroundColor(.white)
                    }
                    .padding(.top, 24)
                    
                    // Glassmorphic Flame Card
                    VStack(spacing: 16) {
                        // The Glowing Fire Emoji
                        ZStack {
                            Circle()
                                .fill(hasACToday ? Color.orange.opacity(0.2) : Color.gray.opacity(0.08))
                                .frame(width: 130, height: 130)
                                .blur(radius: isFlameAnimating && hasACToday ? 20 : 10)
                                .scaleEffect(isFlameAnimating && hasACToday ? 1.15 : 1.0)
                                .animation(
                                    hasACToday ? .easeInOut(duration: 1.5).repeatForever(autoreverses: true) : .default,
                                    value: isFlameAnimating
                                )
                            
                            Text("🔥")
                                .font(.system(size: 75))
                                .grayscale(hasACToday ? 0.0 : 1.0)
                                .scaleEffect(isFlameAnimating && hasACToday ? 1.08 : 0.95)
                                .rotationEffect(.degrees(isFlameAnimating && hasACToday ? 5 : -5))
                                .animation(
                                    hasACToday ? .easeInOut(duration: 1.2).repeatForever(autoreverses: true) : .default,
                                    value: isFlameAnimating
                                )
                        }
                        .padding(.top, 16)
                        .onAppear {
                            isFlameAnimating = true
                        }
                        
                        // Streak Number
                        VStack(spacing: 2) {
                            Text("\(streakCount)")
                                .font(.system(size: 64, weight: .black, design: .rounded))
                                .foregroundColor(.white)
                                .shadow(color: hasACToday ? .orange.opacity(0.5) : .clear, radius: 10)
                            
                            Text("Days Streak")
                                .font(.system(size: 14, weight: .semibold, design: .rounded))
                                .foregroundColor(.secondary)
                        }
                        
                        // Today's Status Banner
                        HStack(spacing: 8) {
                            Circle()
                                .fill(hasACToday ? Color.green : Color.red)
                                .frame(width: 8, height: 8)
                            
                            Text(hasACToday ? "Today has been AC'd! Good job!" : "Today not AC'd yet! (今天還沒 AC 喔！)")
                                .font(.system(size: 13, weight: .medium, design: .rounded))
                                .foregroundColor(hasACToday ? .green : .red)
                        }
                        .padding(.horizontal, 16)
                        .padding(.vertical, 8)
                        .background(hasACToday ? Color.green.opacity(0.1) : Color.red.opacity(0.1))
                        .cornerRadius(20)
                        .padding(.bottom, 16)
                    }
                    .frame(maxWidth: .infinity)
                    .background(Color.white.opacity(0.04))
                    .background(.ultraThinMaterial)
                    .cornerRadius(24)
                    .overlay(
                        RoundedRectangle(cornerRadius: 24)
                            .stroke(
                                LinearGradient(
                                    colors: [.white.opacity(0.15), .clear, .white.opacity(0.05)],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                ),
                                lineWidth: 1
                            )
                    )
                    .padding(.horizontal)
                    
                    // Username Settings Card
                    VStack(alignment: .leading, spacing: 16) {
                        Text("Configuration")
                            .font(.system(size: 16, weight: .bold, design: .rounded))
                            .foregroundColor(.white)
                        
                        VStack(alignment: .leading, spacing: 8) {
                            Text("AtCoder Username")
                                .font(.system(size: 12, weight: .medium))
                                .foregroundColor(.secondary)
                            
                            HStack {
                                Image(systemName: "person.fill")
                                    .foregroundColor(.orange)
                                    .padding(.leading, 12)
                                
                                TextField("Enter AtCoder ID", text: $username)
                                    .foregroundColor(.white)
                                    .font(.system(size: 15, weight: .semibold))
                                    .autocorrectionDisabled()
                                    .textInputAutocapitalization(.never)
                                    .padding(.vertical, 12)
                                    .padding(.trailing, 12)
                                    .onChange(of: username) { oldValue, newValue in
                                        AtCoderSharedStorage.shared.username = newValue
                                    }
                            }
                            .background(Color.white.opacity(0.05))
                            .cornerRadius(12)
                            .overlay(
                                RoundedRectangle(cornerRadius: 12)
                                    .stroke(Color.white.opacity(0.1), lineWidth: 1)
                            )
                        }
                        
                        // Interactive Button
                        Button(action: performDataSync) {
                            HStack {
                                if isLoading {
                                    ProgressView()
                                        .progressViewStyle(CircularProgressViewStyle(tint: .black))
                                        .padding(.trailing, 8)
                                } else {
                                    Image(systemName: "arrow.triangle.2.circlepath")
                                        .font(.system(size: 16, weight: .bold))
                                }
                                
                                Text(isLoading ? "Syncing..." : "Sync Streak")
                                    .font(.system(size: 16, weight: .bold, design: .rounded))
                            }
                            .foregroundColor(.black)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 14)
                            .background(username.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? Color.gray : Color.orange)
                            .cornerRadius(12)
                            .shadow(color: username.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? .clear : .orange.opacity(0.3), radius: 8, y: 4)
                        }
                        .disabled(username.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty || isLoading)
                        
                        if let last = lastUpdated {
                            HStack {
                                Spacer()
                                Text("Last sync: \(formattedDate(last))")
                                    .font(.system(size: 11, weight: .medium, design: .monospaced))
                                    .foregroundColor(.secondary)
                                Spacer()
                            }
                            .padding(.top, 4)
                        }
                    }
                    .padding(20)
                    .background(Color.white.opacity(0.03))
                    .cornerRadius(20)
                    .overlay(
                        RoundedRectangle(cornerRadius: 20)
                            .stroke(Color.white.opacity(0.08), lineWidth: 1)
                    )
                    .padding(.horizontal)
                    
                    // Recent AC Heatmap / Dates Card
                    if !activeDates.isEmpty {
                        VStack(alignment: .leading, spacing: 20) {
                            
                            // Graphical Heatmap Visualizer (GitHub Contribution style)
                            AtCoderHeatmapView(activeDates: activeDates)
                            
                            Divider()
                                .background(Color.white.opacity(0.1))
                            
                            Text("Recent Solve History")
                                .font(.system(size: 16, weight: .bold, design: .rounded))
                                .foregroundColor(.white)
                            
                            VStack(alignment: .leading, spacing: 10) {
                                ForEach(activeDates.prefix(7), id: \.self) { dateString in
                                    HStack {
                                        Text("✅")
                                        Text(dateString)
                                            .font(.system(size: 14, weight: .semibold, design: .monospaced))
                                            .foregroundColor(.white)
                                        Spacer()
                                        Text("Accepted (AC)")
                                            .font(.system(size: 12, weight: .bold))
                                            .foregroundColor(.green.opacity(0.8))
                                            .padding(.horizontal, 8)
                                            .padding(.vertical, 2)
                                            .background(Color.green.opacity(0.1))
                                            .cornerRadius(6)
                                    }
                                    .padding(.vertical, 6)
                                    .padding(.horizontal, 10)
                                    .background(Color.white.opacity(0.02))
                                    .cornerRadius(8)
                                }
                            }
                        }
                        .padding(20)
                        .background(Color.white.opacity(0.03))
                        .cornerRadius(20)
                        .overlay(
                            RoundedRectangle(cornerRadius: 20)
                                .stroke(Color.white.opacity(0.08), lineWidth: 1)
                        )
                        .padding(.horizontal)
                    }
                    
                    // Instructions & Guide
                    VStack(alignment: .leading, spacing: 12) {
                        HStack(spacing: 8) {
                            Image(systemName: "bell.badge.fill")
                                .foregroundColor(.orange)
                            Text("Duolingo-Style Protection")
                                .font(.system(size: 14, weight: .bold, design: .rounded))
                                .foregroundColor(.white)
                        }
                        
                        Text("• Local reminders are scheduled daily at 22:00.\n• If you achieve an AC, the notification is automatically dismissed.\n• Ensure notification permissions are enabled in Settings.\n• Add the Widget to your iOS Home Screen for real-time tracking.")
                            .font(.system(size: 12))
                            .foregroundColor(.secondary)
                            .lineSpacing(4)
                    }
                    .padding(20)
                    .background(Color.white.opacity(0.01))
                    .cornerRadius(16)
                    .padding(.horizontal)
                    .padding(.bottom, 40)
                }
            }
            
            // Notification Toasts
            VStack {
                if showSuccessBanner {
                    HStack(spacing: 8) {
                        Image(systemName: "checkmark.circle.fill")
                            .foregroundColor(.green)
                        Text("Sync Successful! Streak updated.")
                            .font(.system(size: 14, weight: .bold, design: .rounded))
                            .foregroundColor(.white)
                    }
                    .padding(.horizontal, 16)
                    .padding(.vertical, 12)
                    .background(Color(red: 0.1, green: 0.15, blue: 0.1))
                    .cornerRadius(12)
                    .overlay(
                        RoundedRectangle(cornerRadius: 12)
                            .stroke(Color.green.opacity(0.3), lineWidth: 1)
                    )
                    .transition(.move(edge: .top).combined(with: .opacity))
                    .padding(.top, 16)
                }
                
                if let error = errorMessage {
                    HStack(spacing: 8) {
                        Image(systemName: "exclamationmark.triangle.fill")
                            .foregroundColor(.red)
                        Text(error)
                            .font(.system(size: 14, weight: .semibold, design: .rounded))
                            .foregroundColor(.white)
                    }
                    .padding(.horizontal, 16)
                    .padding(.vertical, 12)
                    .background(Color(red: 0.2, green: 0.08, blue: 0.08))
                    .cornerRadius(12)
                    .overlay(
                        RoundedRectangle(cornerRadius: 12)
                            .stroke(Color.red.opacity(0.3), lineWidth: 1)
                    )
                    .transition(.move(edge: .top).combined(with: .opacity))
                    .padding(.top, 16)
                }
                Spacer()
            }
            .animation(.spring(), value: showSuccessBanner)
            .animation(.spring(), value: errorMessage)
        }
    }
    
    // MARK: - Actions
    private func performDataSync() {
        guard !username.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else { return }
        
        isLoading = true
        errorMessage = nil
        
        Task {
            do {
                let result = try await AtCoderClient.shared.fetchAndCalculateStreak(username: username)
                
                // Update local states
                await MainActor.run {
                    self.streakCount = result.streakCount
                    self.hasACToday = result.hasACToday
                    self.activeDates = result.activeDates
                    self.lastUpdated = Date()
                    self.isLoading = false
                    
                    // Dynamically cancel today's notification alert if we have AC'd today!
                    NotificationManager.shared.checkAndCancelTodayNotificationIfNeeded()
                    
                    // Notify WidgetCenter to redraw all active widgets
                    WidgetCenter.shared.reloadAllTimelines()
                    
                    // Show success banner
                    withAnimation {
                        self.showSuccessBanner = true
                    }
                    DispatchQueue.main.asyncAfter(deadline: .now() + 3.0) {
                        withAnimation {
                            self.showSuccessBanner = false
                        }
                    }
                }
            } catch {
                await MainActor.run {
                    self.isLoading = false
                    withAnimation {
                        self.errorMessage = error.localizedDescription
                    }
                    DispatchQueue.main.asyncAfter(deadline: .now() + 4.0) {
                        withAnimation {
                            self.errorMessage = nil
                        }
                    }
                }
            }
        }
    }
    
    private func formattedDate(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd HH:mm:ss"
        return formatter.string(from: date)
    }
}
