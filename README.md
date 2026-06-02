# AtCoder Streak Widget & App for iOS

Welcome to the **AtCoder Streak Widget**! This iOS side project is a high-fidelity utility designed to keep you motivated during your competitive programming journey. By pulling submission logs directly from the Kenkooo AtCoder API, it monitors your consecutive day streak and ensures you stay on top of your daily goals.

---

## 🌟 Key Architecture & Strategy

This codebase implements a robust, state-of-the-art native iOS architecture:
1. **Timezone-Aware Streak Logic**: Safely parses UNIX epoch seconds into local day boundaries (`yyyy-MM-dd`) using `Calendar` and the device's native local timezone, preventing multi-AC day duplications and handling midnight transitions flawlessly.
2. **Graceful Widget Fallbacks**: The Widget Extension fetches your latest submissions in the background. If a network interruption occurs, it automatically falls back on local shared storage values to prevent rendering empty states.
3. **"Duolingo-Style" Rolling Warnings**: Schedules a rolling 7-day window of daily notifications at 22:00 (10 PM). If you successfully secure an AC submission for today, only today's notification request (`AtCoderStreakReminder_yyyy-MM-dd`) is dynamically canceled, keeping subsequent days intact!
4. **GitHub-Style Contribution Heatmap**: Features a premium custom dashboard grid inside the App that renders the past 35 days of active solve history with glowing indicators, utilizing Apple's native vector graphics (SF Symbols) for perfect multi-device scalability.

---

## 📂 Project Structure

These files are pre-structured under the workspace directory for your convenience:

```
AtCoderStreakWidget/
├── Shared/
│   ├── AtCoderSubmission.swift      # Codable data model for API parser
│   ├── AtCoderStreakCalculator.swift  # Timezone-aware streak calculation engine
│   ├── AtCoderSharedStorage.swift     # Shared UserDefaults manager (App Groups)
│   ├── AtCoderClient.swift            # Async/Await API client fetching Kenkooo
│   └── AtCoderHeatmapView.swift       # Premium GitHub-style contribution grid UI
├── App/
│   ├── NotificationManager.swift      # Local notification scheduler & dynamic suppressions
│   └── AtCoderStreakWidgetApp.swift   # App entry point & premium visual dashboard UI
└── Widget/
    ├── AtCoderWidget.swift            # Widget definitions, TimelineProvider & SwiftUI UI
    └── AtCoderWidgetBundle.swift      # Standard iOS 17+ Widget Bundle entry point
```

---

## 🚀 1-Minute Quick Start (1分鐘極速安裝教學)

如果您想用最快速度在手機或模擬器上跑起來，請遵循以下超精簡 4 步驟：

1. **下載程式碼 (Terminal)**：
   ```bash
   git clone https://github.com/benjamin-shih-tw/AtCoderStreakWidget.git
   ```
2. **建立 Xcode 專案與 Target**：
   * 在 Xcode 中建立一個 iOS SwiftUI App 專案，命名為 `AtCoderStreakWidget`。
   * 新增一個 **Widget Extension** Target，命名為 `AtCoderWidgetExtension`（**不要**勾選 Live Activity 與 Configuration Intent）。
3. **拖曳匯入與衝突清理**：
   * 將 `Shared/` 目錄拖入 Xcode（**同時勾選** App 與 Widget Target）。
   * 將 `App/` 目錄拖入 Xcode（**僅勾選** App Target），並刪除預設的 `ContentView.swift`、`AtCoderStreakWidgetApp.swift`、`Item.swift`。
   * 將 `Widget/` 目錄拖入 Xcode（**僅勾選** Widget Target），並將預設資料夾中自動產生的 `.swift` 模板檔案（如 `AtCoderWidgetExtension.swift`、`AppIntent.swift` 等）全部刪除。
4. **啟用 App Groups**：
   * 在 App 與 Widget Target 的 `Signing & Capabilities` 中各別新增 **App Groups**，勾選相同的 ID（如 `group.你的帳號.AtCoderStreakWidget`）。
   * 打開 Xcode 中的 `AtCoderSharedStorage.swift`，將 `appGroupIdentifier` 修改為您建立的相同 ID。

**🎉 完成！選取您的 iPhone 或模擬器，點擊 Play (執行) 即可啟動！**

---

## 🛠️ Setup Instructions in Xcode

Follow these steps to build and run the project inside Xcode:

### Step 1: Create a New iOS Project
1. Open Xcode and select **Create a New Xcode Project**.
2. Choose **iOS > App** and click Next.
3. Name your project (e.g. `AtCoderStreakWidget`), select **SwiftUI** for Interface, **Swift** for Language, and click Next to create it.

### Step 2: Add the Widget Extension Target
1. Go to **File > New > Target...**
2. Search for and select **Widget Extension**, then click Next.
3. Name the target (e.g. `AtCoderWidgetExtension`).
4. Ensure **Include Live Activity** and **Include Configuration Intent** are **unchecked** (we are building a static widget), and click Finish.
5. If prompted to activate the scheme, click **Activate**.

### Step 3: Enable App Groups (Shared Container)
Because the Main App and Widget Extension run in separate sandboxed processes, they must share access to a single local cache container via iOS **App Groups**:
1. Click on the root of your project directory in Xcode to view your target list.
2. Select your **Main App target** (`AtCoderStreakWidget`), click on the **Signing & Capabilities** tab.
3. Click the `+ Capability` button, find **App Groups**, and add it.
4. Click the `+` under App Groups to create a container. Set the identifier as:
   `group.com.yourname.AtCoderStreakWidget`
5. Select your **Widget target** (`AtCoderWidgetExtension`) and repeat the exact same steps. Add **App Groups** and check the exact same container identifier (`group.com.yourname.AtCoderStreakWidget`).

> [!IMPORTANT]
> Open `Shared/AtCoderSharedStorage.swift` and verify that `appGroupIdentifier` matches the identifier you created:
> ```swift
> public static let appGroupIdentifier = "group.com.yourname.AtCoderStreakWidget"
> ```

### Step 4: Import Code Files
Now drag and drop the folders from `/Users/benjamin/.gemini/antigravity/scratch/AtCoderStreakWidget` into your Xcode File Navigator:

1. **Import `Shared/` Folder**:
   - Drag the `Shared/` folder into Xcode.
   - In the import dialog, select **Create groups** and ensure **BOTH** the `AtCoderStreakWidget` target and the `AtCoderWidgetExtension` target are checked under **Add to targets**. This ensures the data model, storage helper, and clients are compiled into both targets!
2. **Import `App/` Folder**:
   - Drag the `App/` folder into Xcode.
   - Ensure **ONLY** the `AtCoderStreakWidget` target (Main App) is checked.
   - Delete or replace the default `ContentView.swift` and the `@main` App file that Xcode created for you.
3. **Import `Widget/` Folder**:
   - Drag the `Widget/` folder into Xcode.
   - Ensure **ONLY** the `AtCoderWidgetExtension` target is checked.
   - Delete the default template code generated in your widget extension file.

---

## 🧪 How to Verify locally

1. **First Launch**: Run the Main App on your Simulator or Device.
2. **Enable Notifications**: Accept the system permission prompt on startup to authorize "Duolingo-style" warnings.
3. **Input Username**: Enter your AtCoder Username and tap **Sync Streak**. The dashboard will load recent submissions, display your live streak counter, check your status, and automatically schedule notifications.
4. **Place Widget**: Close the App, press and hold the Home Screen, tap the `+` button in the top left, find **AtCoder Streak**, and place the Small Widget on your screen. It will instantly draw your beautiful orange fire meter!
