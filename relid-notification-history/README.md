# REL-ID iOS Codelab: Notification History Management

[![Swift](https://img.shields.io/badge/Swift-5.0-orange.svg)](https://swift.org/)
[![REL-ID SDK](https://img.shields.io/badge/REL--ID%20SDK-v25.06.03-green.svg)](https://developer.uniken.com/)
[![iOS](https://img.shields.io/badge/iOS-13.0%2B-blue.svg)](https://developer.apple.com/ios/)
[![Notification History](https://img.shields.io/badge/Feature-Notification%20History-purple.svg)]()

> **Codelab Advanced:** Master notification history retrieval, display, and filtering with REL-ID SDK in iOS

This folder contains the source code for the solution demonstrating [REL-ID Notification History Management](https://codelab.uniken.com/codelabs/ios-notification-history/index.html?index=..%2F..index#0) using iOS native architecture with comprehensive historical tracking, filtering, and status management.

## 🔐 What You'll Learn

In this notification history management codelab, you'll master production-ready notification history patterns:

- ✅ **History Retrieval**: `getNotificationHistory()` API with 9 filter parameters for flexible querying
- ✅ **Historical Display**: UITableView with sorted notifications by timestamp and color-coded status badges
- ✅ **Status Tracking**: Visual indicators (UPDATED, EXPIRED, DISCARDED, DISMISSED) with color coding
- ✅ **Detail Modal**: Full notification view with custom DetailModalViewController (storyboard-based) showing complete metadata
- ✅ **UTC Conversion**: Automatic local timestamp conversion for user-friendly display
- ✅ **Auto-Loading**: Notifications history loaded automatically in viewDidLoad
- ✅ **Pull-to-Refresh**: UIRefreshControl functionality for real-time synchronization
- ✅ **Empty State Handling**: User-friendly messages when no history available
- ✅ **Error Handling**: Two-layer error checking (API errors and status codes)
- ✅ **Menu Integration**: Accessible via "📜 Notification History" menu item

## 🎯 Learning Objectives

By completing this Notification History codelab, you'll be able to:

### Notification History Management
1. **Implement history retrieval** with `getNotificationHistory()` API and 9 filter parameters
2. **Handle onGetNotificationHistory delegate** with two-layer error checking pattern
3. **Display historical data** with UITableView, sorted by timestamp, status badges, and color coding
4. **Build detail modal** using custom DetailModalViewController with storyboard for viewing complete notification information
5. **Convert UTC timestamps** to local time for user-friendly display
6. **Implement auto-loading** pattern with viewDidLoad lifecycle method
7. **Handle empty states** and error scenarios gracefully
8. **Manage delegate methods** with proper lifecycle management to prevent issues

### iOS Development
9. **Build UITableView screens** with UIRefreshControl and optimized cell rendering
10. **Implement custom modal view controllers** with storyboard-based UI (blue header, scrollable content, cancel button)
11. **Manage view controllers** with proper lifecycle methods (viewDidLoad, viewWillDisappear)
12. **Use Swift structs** for SDK integration with proper type safety
13. **Handle navigation** through menu and custom view controller transitions
14. **Debug iOS applications** with proper logging and error handling

## 🏗️ Prerequisites

Before starting this codelab, ensure you've completed:

- **[REL-ID iOS MFA Codelab](https://codelab.uniken.com/codelabs/ios-mfa-activation-login-flow/index.html?index=..%2F..index#0)** - Complete MFA implementation required
- **[REL-ID iOS Additional Device Activation Flow With Notifications Codelab](https://codelab.uniken.com/codelabs/ios-mfa-additional-device-activation-flow/index.html?index=..%2F..index#0)** - Notification retrieval and display
- Understanding of UITableView and UIRefreshControl patterns
- Experience with UIViewController lifecycle (viewDidLoad, viewWillAppear, viewWillDisappear)
- Knowledge of REL-ID SDK delegate-based architecture
- Familiarity with Swift structs and protocol definitions
- Basic understanding of notification systems and historical data display

## 📁 Notification History Project Structure

```
relid-notification-history/
├── 📱 iOS Notification History App
│   ├── relidcodelab.xcodeproj   # Xcode project
│   ├── relidcodelab.xcworkspace  # Workspace with CocoaPods
│   └── Frameworks/
│       └── RELID.xcframework/   # REL-ID Native SDK
│
├── 📦 Notification History Source Architecture (relidcodelab/)
│   ├── Sources/
│   │   ├── Tutorial/            # Notification History Implementation
│   │   │   ├── Screens/         # View Controllers
│   │   │   │   ├── MFA/                             # MFA screens
│   │   │   │   │   ├── MenuViewController.swift         # Menu with history option
│   │   │   │   │   ├── DashboardViewController.swift    # Dashboard
│   │   │   │   │   ├── CheckUserViewController.swift    # User validation
│   │   │   │   │   └── ...                              # Other MFA screens
│   │   │   │   ├── Notification/                    # 🆕 Notification Management
│   │   │   │   │   ├── GetNotificationsViewController.swift    # Active notifications
│   │   │   │   │   ├── NotificationHistoryViewController.swift # 🆕 History screen
│   │   │   │   │   │                                          # - Auto-loads history
│   │   │   │   │   │                                          # - Detail modal
│   │   │   │   │   │                                          # - Status badges
│   │   │   │   │   │                                          # - UTC conversion
│   │   │   │   │   │                                          # - Pull-to-refresh
│   │   │   │   │   └── DetailModalViewController (nested)     # 🆕 Detail modal
│   │   │   │   │                                              # - Blue header
│   │   │   │   │                                              # - Scrollable content
│   │   │   │   │                                              # - Cancel button
│   │   │   │   └── Components/                       # Reusable components
│   │   │   │       ├── PaddedLabel.swift                # Status badges
│   │   │   │       └── ...                              # Other components
│   │   │   ├── Navigation/      # Navigation coordination
│   │   │   │   └── AppCoordinator.swift              # Screen navigation
│   │   │   └── Utils/           # Utilities
│   │   │       └── UIExtensions.swift                # Swift extensions
│   │   └── Uniken/              # 🛡️ REL-ID SDK Integration
│   │       ├── Services/        # SDK service layer
│   │       │   ├── RDNAService.swift              # SDK API wrapper
│   │       │   │                                  # - getNotifications()
│   │       │   │                                  # - getNotificationHistory()
│   │       │   └── RDNADelegateManager.swift      # Delegate management
│   │       │                                      # - onGetNotificationHistory
│   │       │                                      # - onGetNotifications
│   │       ├── CP/              # Connection profile
│   │       │   └── agent_info.json               # Server configuration
│   │       ├── Utils/           # Utilities
│   │       │   ├── ConnectionProfileParser.swift  # Profile parser
│   │       │   └── UIColor+Extensions.swift       # Color helpers
│   │       ├── MTD/             # Mobile Threat Detection
│   │       └── Session/         # Session management
│   ├── Base.lproj/
│   │   ├── Main.storyboard      # UI definitions (includes DetailModalViewController)
│   │   └── LaunchScreen.storyboard
│   ├── AppDelegate.swift
│   ├── SceneDelegate.swift
│   └── Info.plist               # App configuration
│
└── 📚 Dependencies
    ├── Podfile                  # CocoaPods dependencies
    └── Pods/                    # Installed pods
```

## 🚀 Quick Start

### Installation & Setup

```bash
# Navigate to the codelab folder
cd relid-notification-history

# Ensure RELID.xcframework is present in project root
ls RELID.xcframework

# Open the Xcode workspace (recommended - includes CocoaPods)
open relidcodelab.xcworkspace

# RELID.xcframework is already included in Frameworks/
# (embedded and signed in project settings)

# In Xcode:
# 1. Select your target (relidcodelab)
# 2. Go to "Signing & Capabilities"
# 3. Select your development team
# 4. Build and run (Cmd + R)
```

### Verify Notification History Features

Once the app launches, verify these notification history capabilities:

**Notification History Retrieval**:

1. ✅ Complete MFA flow and log in to dashboard
2. ✅ Navigate to "📜 Notification History" from menu
3. ✅ `getNotificationHistory()` called automatically in viewDidLoad
4. ✅ Historical notifications displayed in UITableView (sorted by timestamp, latest first)
5. ✅ Status badges visible with color coding:
   - Green: UPDATED, ACCEPTED
   - Red: REJECTED, DISCARDED
   - Orange: EXPIRED
   - Gray: DISMISSED
   - Blue: Other statuses

**Detail Modal & Timestamps**:

6. ✅ Tap notification row → Detail modal displays
7. ✅ Modal shows complete notification info with:
   - Blue header with white "Notification Details" title
   - Scrollable content area containing:
     - Subject (bold, 18pt)
     - Message (multi-line)
     - Status with color-coded value
     - Action Performed with color-coded value
     - Created timestamp (converted to local time)
     - Updated timestamp (converted to local time)
     - Expiry timestamp (converted to local time)
     - Signing Status (if available)
   - Blue Cancel button at bottom
8. ✅ UTC timestamps automatically converted to local time (epoch milliseconds → local date)
9. ✅ Tap "Cancel" button → Modal dismisses with animation

**Pull-to-Refresh & Error Handling**:

10. ✅ Pull down on history table → Refresh control displays
11. ✅ History reloads with latest data from server
12. ✅ When no history available → "No notification history found" message with retry button
13. ✅ Tap retry button → History reloads
14. ✅ API errors display user-friendly error messages from server
15. ✅ Status code errors show StatusMsg from response

**Delegate Management**:

16. ✅ Open Notification History for the first time → Delegate registered
17. ✅ Navigate away → viewWillDisappear called, delegate cleared
18. ✅ Open Notification History again → New delegate registered (no issues)
19. ✅ Response handled only once (not multiple times)

## 🎓 Learning Checkpoints

### Checkpoint 1: Notification History Basics
- [ ] I understand how `getNotificationHistory()` retrieves historical notifications
- [ ] I can implement filtered history retrieval with 9 parameters (recordCount, startIndex, enterpriseId, dates, status, action, keyword, deviceId)
- [ ] I know how to handle `onGetNotificationHistory` delegate method with two-layer error checking
- [ ] I can display historical notifications with UITableView sorted by timestamp

### Checkpoint 2: Status Display & Color Coding
- [ ] I understand different notification statuses (UPDATED, EXPIRED, DISCARDED, DISMISSED)
- [ ] I can implement color-coding for different statuses using UIColor
- [ ] I know how to display status badges with appropriate colors
- [ ] I can display action performed with color-coding based on action type

### Checkpoint 3: Detail Modal & Timestamps
- [ ] I can build custom modal view controller with storyboard (DetailModalViewController)
- [ ] I understand how to create modal presentation with blue header and scrollable content
- [ ] I know how to convert epoch timestamps (milliseconds) to local time using DateFormatter
- [ ] I can display multiple timestamp fields (created, updated, expiry) with proper conversion

### Checkpoint 4: Auto-Loading & Pull-to-Refresh
- [ ] I understand auto-loading pattern with viewDidLoad lifecycle method
- [ ] I can implement pull-to-refresh with UIRefreshControl
- [ ] I know how to handle empty states with user-friendly messages
- [ ] I can implement two-layer error checking (error.longErrorCode and StatusCode)

### Checkpoint 5: Delegate Management
- [ ] I understand delegate lifecycle management with viewDidLoad and viewWillDisappear
- [ ] I know when to clear delegates (in viewWillDisappear)
- [ ] I can set delegates when view controller appears
- [ ] I understand proper delegate reference management to prevent retain cycles

### Checkpoint 6: iOS Development
- [ ] I understand UITableView optimization with dequeueReusableCell
- [ ] I know how to implement custom modal view controllers with storyboard UI
- [ ] I can create .overFullScreen modals with custom presentation
- [ ] I understand Swift integration with REL-ID SDK types
- [ ] I can maintain session parameters across view controller navigation

## 🔄 Notification History User Flows

### Scenario 1: Viewing Notification History
1. **User in Dashboard** → Taps menu button
2. **User taps "📜 Notification History"** → NavigationController.pushViewController
3. **NotificationHistoryViewController loads** → viewDidLoad called
4. **Register delegate** → Set onGetNotificationsHistory closure
5. **Auto-load history** → `getNotificationHistory()` called with default parameters
6. **SDK returns history** → `onGetNotificationsHistory` delegate method triggered
7. **Two-layer error checking** → Check error.longErrorCode, then StatusCode
8. **History displayed** → UITableView with sorted items, status badges (color-coded)
9. **User taps history row** → Detail modal displays (.overFullScreen presentation)
10. **Modal shows details** → Complete notification info (blue header, scrollable content, epoch timestamps converted to local time)
11. **User taps Cancel** → Modal dismisses, returns to history table

### Scenario 2: Pull-to-Refresh
1. **User in Notification History** → Sees current history table
2. **User pulls down** → UIRefreshControl displays
3. **API called** → `getNotificationHistory()` with same parameters
4. **History updated** → UITableView reloadData() with latest data
5. **Refresh control hidden** → User sees updated history

### Scenario 3: Empty Notification History
1. **NotificationHistoryViewController loads** → Auto-calls `getNotificationHistory()`
2. **SDK returns empty array** → No historical notifications found
3. **Empty state displayed** → "No notification history found" message with retry button
4. **User taps retry** → `getNotificationHistory()` called again

### Scenario 4: Returning to Notification History (Proper Cleanup)
1. **User visits Notification History** → Delegate registered in viewDidLoad
2. **User navigates away** → viewWillDisappear executes, delegate cleared
3. **User returns to Notification History** → New delegate registered (old one cleared)
4. **Response received** → Delegate method called only ONCE (no multiple calls)

### Scenario 5: Error Handling
1. **API error occurs** → error.longErrorCode !== 0
2. **Layer 1 check triggers** → Display error.errorString
3. **Error state displayed** → User-friendly error message with retry button

**Important Notes**:

- **Filter Parameters**: 9 parameters available (recordCount, startIndex, enterpriseId, startDate, endDate, notificationStatus, actionPerformed, keywordSearch, deviceId)
- **UTC Conversion**: All timestamps automatically converted to local time using DateFormatter with ISO8601 parsing
- **Delegate Cleanup**: Clear delegate in viewWillDisappear to prevent memory issues
- **Two-Layer Error Checking**: Always check error.longErrorCode first, then StatusCode
- **Status Color Coding**: Green (success), Red (rejected), Orange (expired), Gray (dismissed), Blue (other)
- **Delegate Uniqueness**: Only NotificationHistoryViewController uses `onGetNotificationHistory`, so simple delegate pattern works

## 🔄 Notification History Filter Parameters

The `getNotificationHistory()` API supports 9 filter parameters for flexible querying:

| Parameter | Type | Description | Example |
|-----------|------|-------------|---------|
| `recordCount` | Int | Number of records to retrieve | 10 |
| `startIndex` | Int | Starting index for pagination | 1 |
| `enterpriseId` | String | Filter by enterprise ID | "" (empty for all) |
| `startDate` | String | Filter from this date | "" (empty for all) |
| `endDate` | String | Filter until this date | "" (empty for all) |
| `notificationStatus` | String | Filter by status | "UPDATED", "EXPIRED", etc. |
| `actionPerformed` | String | Filter by action | "APPROVE", "REJECT", etc. |
| `keywordSearch` | String | Search by keyword | "" (empty for all) |
| `deviceId` | String | Filter by device ID | "" (empty for all) |

**Default Parameters for Basic Retrieval**:
```swift
rdnaService.getNotificationHistory(
    recordCount: 10,    // Get 10 most recent
    startIndex: 1,      // Start from first record
    enterpriseId: "",   // All enterprises
    startDate: "",      // No start date filter
    endDate: "",        // No end date filter
    notificationStatus: "",  // All statuses
    actionPerformed: "",     // All actions
    keywordSearch: "",       // No keyword filter
    deviceId: ""             // All devices
)
```

## 🎨 Status Badge Color Coding

Notification history uses color-coded status badges for visual clarity:

| Status | Color | UIColor | Meaning |
|--------|-------|---------|---------|
| UPDATED, ACCEPTED | Green | UIColor(red: 0.30, green: 0.69, blue: 0.31, alpha: 1.0) | Successfully processed |
| REJECTED, DISCARDED | Red | UIColor(red: 0.96, green: 0.26, blue: 0.21, alpha: 1.0) | Declined or discarded |
| EXPIRED | Orange | UIColor(red: 1.0, green: 0.60, blue: 0.0, alpha: 1.0) | Expired before action |
| DISMISSED | Gray | UIColor(red: 0.62, green: 0.62, blue: 0.62, alpha: 1.0) | User dismissed |
| Other statuses | Blue | UIColor(red: 0.13, green: 0.59, blue: 0.95, alpha: 1.0) | Default color |

**Swift Extension Example**:
```swift
extension UIColor {
    static var notificationUpdated: UIColor {
        return UIColor(red: 0.30, green: 0.69, blue: 0.31, alpha: 1.0)
    }

    static var notificationRejected: UIColor {
        return UIColor(red: 0.96, green: 0.26, blue: 0.21, alpha: 1.0)
    }

    static var notificationExpired: UIColor {
        return UIColor(red: 1.0, green: 0.60, blue: 0.0, alpha: 1.0)
    }
}
```

## 🕐 Epoch Timestamp Conversion

All notification timestamps are returned as **epoch time in milliseconds** and must be converted to local time:

**Epoch Timestamp Format**:
- Format: `TimeInterval` (Double) representing milliseconds since January 1, 1970 UTC
- Example: `1728474189000.0` (milliseconds)

**Conversion Logic Using DateFormatter**:
```swift
fileprivate func convertUTCToLocal(_ epochTime: TimeInterval) -> String {
    guard epochTime > 0 else { return "Not available" }

    // Convert epoch time from milliseconds to seconds, then to Date
    let date = Date(timeIntervalSince1970: epochTime / 1000.0)

    // Format to local time string
    let localFormatter = DateFormatter()
    localFormatter.dateStyle = .medium
    localFormatter.timeStyle = .short
    localFormatter.timeZone = TimeZone.current
    let localTime = localFormatter.string(from: date)

    return localTime
}
```

**Example Conversion**:
- Epoch (milliseconds): `1728474189000.0`
- Converted to Date: `Date(timeIntervalSince1970: 1728474189.0)`
- Local String: `"Oct 9, 2025 at 12:39 PM"` (formatted for user's timezone)

**Important Notes**:
- SDK returns timestamps in **milliseconds**, not seconds
- Must divide by 1000.0 before creating Date object
- DateFormatter automatically handles timezone conversion
- Display format: `.medium` date style, `.short` time style

## ⚠️ Two-Layer Error Checking Pattern

All notification history responses use two-layer error checking:

**Layer 1 - API Error** (`error.longErrorCode`):
```swift
guard let error = response.error, error.longErrorCode == 0 else {
    // Display error.errorString
    showError(response.error?.errorString ?? "Unknown error")
    return
}
```

**Layer 2 - Status Code** (`pArgs.response.StatusCode`):
```swift
guard response.pArgs?.response?.StatusCode == 100 else {
    // Display StatusMsg
    showError(response.pArgs?.response?.StatusMsg ?? "Request failed")
    return
}
```

**Success** (Both checks pass):
```swift
if let history = response.pArgs?.response?.ResponseData?.history {
    // Process and display history
    displayHistory(history)
}
```

## 🔧 Delegate Management

To prevent delegate issues when visiting the screen multiple times:

**Pattern**:
1. Set delegate in `viewDidLoad` lifecycle method
2. Clear delegate in `viewWillDisappear` lifecycle method
3. Result: Proper delegate lifecycle management

**Implementation Example**:
```swift
class NotificationHistoryViewController: UIViewController {

    override func viewDidLoad() {
        super.viewDidLoad()

        // Register delegate closure
        RDNADelegateManager.shared.onGetNotificationsHistory = { [weak self] status in
            self?.handleNotificationHistory(status)
        }

        // Load history
        loadNotificationHistory()
    }

    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)

        // Clear delegate to prevent issues
        RDNADelegateManager.shared.onGetNotificationsHistory = nil
    }
}
```

**Why This Matters**:
- Proper lifecycle management prevents retain cycles
- Ensures delegate methods are called only when view controller is active
- Response processed only once (no duplicate logs)

## 🎓 Learning Checkpoints Summary

Use this checklist to verify your implementation:

**Core Features**:
- [ ] Notification history retrieval with `getNotificationHistory()` API
- [ ] Auto-loading pattern in viewDidLoad lifecycle method
- [ ] UITableView display sorted by timestamp (newest first)
- [ ] Status badges with color coding using PaddedLabel and UIColor
- [ ] Detail modal using custom DetailModalViewController with storyboard UI
- [ ] Epoch timestamp conversion (milliseconds → local time) using DateFormatter
- [ ] Pull-to-refresh functionality with UIRefreshControl

**Error Handling**:
- [ ] Layer 1: API error checking (error.longErrorCode)
- [ ] Layer 2: Status code checking (StatusCode)
- [ ] Empty state handling
- [ ] User-friendly error messages

**Delegate Management**:
- [ ] Delegate registration in `viewDidLoad`
- [ ] Delegate cleanup in `viewWillDisappear`
- [ ] Proper delegate lifecycle management
- [ ] No retain cycles

**iOS Patterns**:
- [ ] UITableView optimization with dequeueReusableCell
- [ ] Pull-to-refresh with UIRefreshControl
- [ ] Custom modal view controller with storyboard UI (.overFullScreen presentation)
- [ ] Navigation parameter passing through properties (var item, var historyViewController)
- [ ] Swift type safety with SDK structs (RDNAStatusGetNotificationHistory, RDNANotificationHistory)

## 📚 Advanced Resources

- **REL-ID Notifications API**: [Notifications API Guide](https://developer.uniken.com/docs/notification-management)
- **REL-ID SDK Documentation**: [REL-ID SDK Reference](https://developer.uniken.com/docs/rel-id-sdk)
- **UITableView Performance**: [Apple UITableView Guide](https://developer.apple.com/documentation/uikit/uitableview)
- **Custom Modal Presentation**: [Apple View Controller Presentation Guide](https://developer.apple.com/documentation/uikit/view_controllers/presenting_a_view_controller)
- **View Controller Lifecycle**: [Apple View Controller Programming Guide](https://developer.apple.com/library/archive/featuredarticles/ViewControllerPGforiPhoneOS/)
- **Storyboard UI Design**: [Interface Builder Guide](https://developer.apple.com/xcode/interface-builder/)

## 💡 Pro Tips

### Notification History Implementation
1. **Auto-load history** - Call `getNotificationHistory()` in `viewDidLoad`
2. **Sort by timestamp** - Display newest history items first for better UX
3. **Color-code status** - Use PaddedLabel with UIColor for visual badge indicators
4. **Convert epoch timestamps** - Always convert milliseconds to local time (divide by 1000.0)
5. **Handle empty states** - Show user-friendly messages when no data
6. **Use default filters** - Start with empty filters to get all history

### Error Handling Best Practices
7. **Two-layer checking** - Always check error.longErrorCode first, then StatusCode
8. **Show server messages** - Display error.errorString and StatusMsg from server
9. **Log error codes** - Include error codes in NSLog or print statements for debugging
10. **Handle empty arrays** - Check for empty history array and show appropriate message

### Delegate Management
11. **Cleanup in viewWillDisappear** - Clear delegate to prevent issues
12. **Set delegate in viewDidLoad** - Register when view controller loads
13. **Avoid retain cycles** - Use weak references when needed
14. **Test navigation** - Ensure delegate works correctly on repeated visits

### iOS Development
15. **Optimize UITableView** - Use `dequeueReusableCell`, register cell classes
16. **Pull-to-refresh UX** - Provide visual feedback with UIRefreshControl
17. **Pass session params** - Always pass userID, sessionID through initializers
18. **Use Swift type safety** - Leverage SDK struct definitions
19. **Test on device** - Some features only work on real devices
20. **Use Xcode debugger** - Debug view controller state and properties effectively

---

**📜 Congratulations! You've mastered Notification History Management in iOS!**

*You're now equipped to implement production-ready notification history features with:*

- **Historical Tracking**: Complete notification history with 9 filter parameters
- **Visual Status Indicators**: Color-coded PaddedLabel badges for quick status recognition
- **Detail Modal**: Custom DetailModalViewController with blue header, scrollable content, and cancel button
- **Epoch Conversion**: User-friendly local timestamp display from milliseconds using DateFormatter
- **Error Handling**: Two-layer error checking (longErrorCode + StatusCode) with server messages
- **Delegate Management**: Proper closure lifecycle management with viewDidLoad/viewWillDisappear
- **Pull-to-Refresh**: Real-time synchronization with UIRefreshControl
- **Storyboard UI**: Professional modal presentation with .overFullScreen style

*Use this knowledge to create user-friendly notification history experiences in iOS applications that provide complete audit trails and historical insights!*
