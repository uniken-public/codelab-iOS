# REL-ID Swift iOS Codelab: Device Management

[![Swift](https://img.shields.io/badge/Swift-5.0%2B-orange.svg)](https://swift.org/)
[![iOS](https://img.shields.io/badge/iOS-14.0%2B-blue.svg)](https://developer.apple.com/ios/)
[![REL-ID SDK](https://img.shields.io/badge/REL--ID%20SDK-Latest-green.svg)](https://developer.uniken.com/)
[![Device Management](https://img.shields.io/badge/Device%20Management-Enabled-orange.svg)]()
[![Real-time Sync](https://img.shields.io/badge/Real--time%20Sync-Pull%20to%20Refresh-purple.svg)]()
[![Cooling Period](https://img.shields.io/badge/Cooling%20Period-Server%20Enforced-red.svg)]()

> **Codelab Advanced:** Master multi-device management with REL-ID SDK server synchronization and cooling period enforcement

This folder contains the source code for the solution demonstrating [REL-ID Device Management](https://codelab.uniken.com/codelabs/ios-device-management-flow/index.html?index=..%2F..index#0) with comprehensive device lifecycle management, real-time synchronization, and server-enforced cooling periods.

## 🔐 What You'll Learn

In this advanced device management codelab, you'll master production-ready device management patterns:

- ✅ **Device Listing API**: `getRegisteredDeviceDetails()` with cooling period detection
- ✅ **Device Update Operations**: Rename and delete with `updateDeviceDetails()` API
- ✅ **Cooling Period Management**: Server-enforced cooling periods between operations
- ✅ **Current Device Protection**: Preventing accidental deletion of active device
- ✅ **Closure-Based Pattern**: Understanding Swift closure-based response architecture
- ✅ **Event-Driven Architecture**: Handle `onGetRegistredDeviceDetails` and `onUpdateDeviceDetails` callbacks
- ✅ **Three-Layer Error Handling**: API errors, status codes, and error callbacks
- ✅ **Real-time Synchronization**: Pull-to-refresh and automatic device list updates

## 🎯 Learning Objectives

By completing this Device Management codelab, you'll be able to:

1. **Implement device listing workflows** with proper cooling period detection and handling
2. **Build device management interfaces** with rename and delete operations using UIKit
3. **Handle server-enforced cooling periods** with visual warnings and action disabling
4. **Protect current device** from accidental deletion with validation checks
5. **Design closure-based patterns** with proper callback lifecycle management
6. **Implement three-layer error handling** for comprehensive error detection
7. **Create real-time sync experiences** with UIRefreshControl functionality
8. **Debug device management flows** and troubleshoot operation-related issues

## 🏗️ Prerequisites

Before starting this codelab, ensure you've completed:

- **[REL-ID MFA Codelab](https://codelab.uniken.com/codelabs/ios-mfa-activation-login-flow/index.html?index=..%2F..index#0)** - Complete MFA implementation required
- Understanding of REL-ID SDK event-driven architecture patterns
- Experience with UIKit UITableView and UIRefreshControl
- Knowledge of Swift closures and completion handlers
- Familiarity with Swift optionals and error handling
- Basic understanding of server-client synchronization patterns

## 📁 Device Management Project Structure

```
relid-device-management/
├── 📱 Swift iOS MFA + Device Management App
│   ├── relidcodelab.xcodeproj/     # Xcode project configuration
│   ├── relidcodelab.xcworkspace/   # CocoaPods workspace
│   ├── Podfile                     # CocoaPods dependencies
│   └── RELID.xcframework/          # REL-ID Native SDK
│
├── 📦 Device Management Source Architecture
│   └── relidcodelab/
│       └── Sources/
│           ├── Tutorial/            # Device Management Implementation
│           │   ├── Navigation/      # Enhanced navigation with device management
│           │   │   └── AppCoordinator.swift        # Coordinator pattern navigation
│           │   ├── Screens/         # Device Management Screens
│           │   │   ├── Components/  # Reusable UI components
│           │   │   │   └── PaddedLabel.swift       # Custom UI components
│           │   │   ├── MFA/         # MFA flow screens
│           │   │   │   ├── CheckUserViewController.swift
│           │   │   │   ├── ActivationCodeViewController.swift
│           │   │   │   ├── SetPasswordViewController.swift
│           │   │   │   ├── VerifyPasswordViewController.swift
│           │   │   │   ├── UserLDAConsentViewController.swift
│           │   │   │   ├── VerifyAuthViewController.swift
│           │   │   │   ├── DashboardViewController.swift
│           │   │   │   └── MenuViewController.swift
│           │   │   └── DeviceManagement/ # 🔐 Device Management Flow
│           │   │       ├── DeviceManagementViewController.swift   # 🆕 Device list with pull-to-refresh
│           │   │       ├── DeviceDetailViewController.swift       # 🆕 Device details & actions
│           │   │       └── RenameDeviceViewController.swift       # 🆕 Rename modal dialog
│           │   ├── TutorialHomeViewController.swift     # Initialization trigger
│           │   ├── TutorialSuccessViewController.swift  # Init success
│           │   ├── TutorialErrorViewController.swift    # Init error
│           │   └── SecurityExitViewController.swift     # Threat termination
│           └── Uniken/              # 🛡️ Enhanced REL-ID Integration
│               ├── Services/        # 🆕 Enhanced SDK service layer
│               │   ├── RDNAService.swift                # Added device management APIs
│               │   │                                    # - getRegisteredDeviceDetails()
│               │   │                                    # - updateDeviceDetails()
│               │   └── RDNADelegateManager.swift        # Complete callback management
│               │                                        # - onGetRegistredDeviceDetails
│               │                                        # - onUpdateDeviceDetails
│               └── Session/         # Session management
│                   └── SessionManager.swift
│
└── 📚 Production Configuration
    ├── Podfile                      # CocoaPods dependencies
    ├── Main.storyboard              # UI definitions
    └── Info.plist                   # App configuration
```

## 🚀 Quick Start

### Installation & Setup

```bash
# Navigate to the codelab folder
cd relid-device-management

# Place the RELID.xcframework at root folder of this project
# (refer to Project Structure above for more info)

# Install CocoaPods dependencies
pod install

# Open the workspace (NOT .xcodeproj)
open relidcodelab.xcworkspace

# Build and run in Xcode
# Select target device/simulator and press Cmd+R
```

### Verify Device Management Features

Once the app launches, verify these device management capabilities:

1. ✅ Complete MFA flow available (prerequisite from previous codelab)
2. ✅ Device Management screen accessible from drawer navigation
3. ✅ `getRegisteredDeviceDetails()` API integration with device list display
4. ✅ Pull-to-refresh functionality for real-time device synchronization
5. ✅ Cooling period banner when server cooling period is active
6. ✅ Device detail screen with rename and delete operations
7. ✅ `updateDeviceDetails()` API integration with proper error handling
8. ✅ Current device protection preventing accidental deletion

## 🔑 REL-ID Device Management Operation Types

### Official REL-ID Device Management API Mapping

> **⚠️ Critical**: Device management operations follow a callback pattern. Always set closures in RDNADelegateManager BEFORE calling APIs.

| API Method | Operation Type | Callback | Description | Documentation |
|------------|---------------|----------|-------------|---------------|
| `getRegisteredDeviceDetails()` | **List Devices** | `onGetRegistredDeviceDetails` | Fetches all user devices with cooling period info | [📖 API Docs](https://developer.uniken.com/docs/get-registered-devices) |
| `updateDeviceDetails()` | **Rename Device** (status: "Update") | `onUpdateDeviceDetails` | Updates device name with server validation | [📖 API Docs](https://developer.uniken.com/docs/update-device-details) |
| `updateDeviceDetails()` | **Delete Device** (status: "Delete") | `onUpdateDeviceDetails` | Removes non-current device from account | [📖 API Docs](https://developer.uniken.com/docs/update-device-details) |

> **🎯 Production Recommendation**: Always implement three-layer error handling (API errors, status codes, error callbacks) for robust device management.

### How to Use Device Management APIs

REL-ID device management supports three primary operations:

#### **1. List Devices** - View All Registered Devices
```swift
let userID = "john.doe"
_ = rdnaService.getRegisteredDeviceDetails(userID: userID)
// Wait for onGetRegistredDeviceDetails callback
```
- **Use Case**: Display all devices registered to user account
- **Returns**: Device list with cooling period information
- **Status Code 100**: Success with device data
- **Status Code 146**: Cooling period active - disable all operations
- **📖 Official Documentation**: [Get Registered Devices API](https://developer.uniken.com/docs/get-registered-devices)

#### **2. Rename Device** - Update Device Display Name
```swift
let devices = [deviceToUpdate] // Array of RDNADeviceDetails
devices[0].setDeviceName("My iPhone 14 Pro")
_ = rdnaService.updateDeviceDetails(userID: userID, devices: devices)
// Wait for onUpdateDeviceDetails callback
```
- **Use Case**: User-friendly device name customization
- **Validation**: Cannot rename during cooling period
- **Server Response**: StatusCode 100 (success) or 146 (cooling period)
- **📖 Official Documentation**: [Update Device Details API](https://developer.uniken.com/docs/update-device-details)

#### **3. Delete Device** - Remove Device from Account
```swift
let devices = [deviceToDelete] // Array of RDNADeviceDetails
devices[0].deleteDevice() // Marks device for deletion
_ = rdnaService.updateDeviceDetails(userID: userID, devices: devices)
// Wait for onUpdateDeviceDetails callback
```
- **Use Case**: Remove lost or unused devices
- **Protection**: Cannot delete current device (currentDevice: true)
- **Validation**: Cannot delete during cooling period
- **Confirmation**: Always show destructive action UIAlertController
- **📖 Official Documentation**: [Update Device Details API](https://developer.uniken.com/docs/update-device-details)

## 🎓 Learning Checkpoints

### Checkpoint 1: Closure-Based Pattern Understanding
- [ ] I understand the closure-based callback pattern (API call + closure callback)
- [ ] I know why closures must be set in RDNADelegateManager BEFORE API calls
- [ ] I can implement proper closure cleanup to avoid retain cycles
- [ ] I understand when to use ViewController-specific vs global callbacks
- [ ] I can debug issues related to missing or incorrectly timed closures

### Checkpoint 2: Device Listing & Synchronization
- [ ] I can implement `getRegisteredDeviceDetails()` API with proper error handling
- [ ] I understand how to parse device list from `onGetRegistredDeviceDetails` callback
- [ ] I know how to detect cooling period from StatusCode 146
- [ ] I can implement UIRefreshControl for real-time device synchronization
- [ ] I understand the RDNADeviceDetails structure (deviceUUID, deviceName, currentDevice, deviceStatus)

### Checkpoint 3: Device Update Operations
- [ ] I can implement device rename with `updateDeviceDetails()` and setDeviceName()
- [ ] I can implement device deletion with `updateDeviceDetails()` and deleteDevice()
- [ ] I understand the device array structure required by the SDK
- [ ] I know how to handle update responses in `onUpdateDeviceDetails` callback
- [ ] I can differentiate between rename and delete operation responses

### Checkpoint 4: Cooling Period Management
- [ ] I understand what cooling periods are and why they exist
- [ ] I can detect cooling period from `deviceManagementCoolingPeriodEndTimestamp`
- [ ] I know how to disable UI actions when StatusCode is 146
- [ ] I can display visual warnings when cooling period is active
- [ ] I understand how to handle cooling period errors in update operations

### Checkpoint 5: Three-Layer Error Handling
- [ ] I can implement Layer 1: API-level error detection (longErrorCode !== 0)
- [ ] I can implement Layer 2: Status code validation (StatusCode 100, 146, etc.)
- [ ] I can implement Layer 3: Error callback handling for SDK errors
- [ ] I understand when each error layer catches different failure scenarios
- [ ] I can provide user-friendly error messages for all error types

### Checkpoint 6: Current Device Protection
- [ ] I understand why current device deletion must be prevented
- [ ] I can identify current device using `currentDevice` property
- [ ] I know how to disable delete button for current device
- [ ] I can display appropriate UI indicators for current device (badge, etc.)
- [ ] I understand the security implications of current device protection

## 🔄 Device Management User Flow

### Scenario 1: Standard Device Listing with Real-time Sync
1. **User navigates to Device Management** → From menu navigation
2. **API call initiated** → `getRegisteredDeviceDetails(userID:)` called automatically
3. **Loading indicator displayed** → User sees UIActivityIndicatorView during API call
4. **Device list received** → `onGetRegistredDeviceDetails` callback provides device array
5. **Cooling period check** → StatusCode 146 detection and banner display
6. **Device list rendered** → UITableView displays all devices with metadata
7. **Current device highlighted** → Badge or indicator for current device
8. **User pulls to refresh** → Manual refresh triggers new API call via UIRefreshControl
9. **List updates** → Latest device data synchronized from server
10. **User taps device** → Navigate to DeviceDetailViewController for actions

### Scenario 2: Device Rename Operation
1. **User taps device cell** → Navigate to DeviceDetailViewController
2. **User taps "Rename Device"** → Presents RenameDeviceViewController modally
3. **Current name pre-filled** → UITextField shows existing device name
4. **User enters new name** → Real-time validation as user types
5. **User taps "Rename"** → `updateDeviceDetails(userID:devices:)` called with updated device
6. **Loading state shown** → Modal shows UIActivityIndicatorView
7. **Update response received** → `onUpdateDeviceDetails` callback with StatusCode 100
8. **Success confirmation** → UIAlertController displays "Device renamed successfully"
9. **UI updates immediately** → Device name updates in detail screen
10. **User returns to list** → Navigate back, device list shows updated name

### Scenario 3: Device Deletion with Protection
1. **User navigates to device detail** → Taps non-current device
2. **Delete button enabled** → Button active only for non-current devices
3. **User taps "Remove Device"** → Destructive action UIAlertController appears
4. **Confirmation dialog shown** → "Are you sure? This cannot be undone."
5. **User confirms deletion** → `updateDeviceDetails(userID:devices:)` called with deleted device
6. **Delete processing** → UIActivityIndicatorView replaces button
7. **Delete response received** → `onUpdateDeviceDetails` callback with StatusCode 100
8. **Success confirmation** → UIAlertController with "Device deleted successfully"
9. **Navigation back** → Automatic return to device list
10. **Device list refreshed** → Deleted device no longer appears in list

### Scenario 4: Cooling Period Enforcement
1. **User performs operation** → Rename or delete device
2. **Server applies cooling period** → 30-minute cooldown starts
3. **User returns to device list** → Pull-to-refresh or automatic load
4. **API returns StatusCode 146** → Cooling period detected
5. **Warning banner displayed** → "Device management in cooling period. Please try again later."
6. **All actions disabled** → Rename and delete buttons grayed out
7. **User attempts operation** → Validation prevents API call
8. **Error message shown** → "Actions disabled during cooling period"
9. **Cooling period expires** → After configured time (e.g., 30 minutes)
10. **Operations re-enabled** → Next API call returns StatusCode 100, actions enabled

### Scenario 5: Error Handling (Network Failures, Current Device Protection)
1. **User attempts delete current device** → Taps delete on device with currentDevice: true
2. **Validation catches attempt** → Client-side check prevents API call
3. **Error alert displayed** → "Cannot delete the current device"
4. **User attempts network operation** → Rename/delete with no network
5. **Network error occurs** → Error in Layer 3 error handling
6. **Layer 3 catches error** → Error callback handles network timeout
7. **User-friendly error shown** → "Failed to complete operation. Please check connection."
8. **User retries operation** → Taps retry button
9. **Network restored** → Operation succeeds on retry
10. **Success confirmation** → Operation completes successfully

## 💡 Pro Tips

### Device Management Implementation Best Practices
1. **Use closure-based callbacks** - Set closures in RDNADelegateManager before API calls
2. **Register callbacks before API calls** - Closures must be set before calling SDK APIs
3. **Implement proper error handling** - Check API errors (longErrorCode) and status codes (100, 146)
4. **Protect current device** - Never allow deletion of device with currentDevice: true
5. **Enforce cooling periods** - Disable all operations when StatusCode is 146
6. **Pass complete device objects** - Include all device fields in updateDeviceDetails
7. **Use UIRefreshControl** - Provide manual refresh for real-time synchronization
8. **Show loading states** - Always provide visual feedback with UIActivityIndicatorView
9. **Confirm destructive actions** - Use UIAlertController for delete operations

### Security & User Experience
10. **Validate before API calls** - Check cooling period and current device before operations
11. **Display cooling period warnings** - Show prominent banner when StatusCode 146
12. **Highlight current device** - Use badges or indicators for current device visibility
13. **Auto-refresh after operations** - Reload device list after successful rename/delete
14. **Clean up closures properly** - Avoid retain cycles with [weak self]
15. **Provide timestamp context** - Display "Last accessed" and "Created" timestamps
16. **Optimize table rendering** - Use UITableView with proper cell reuse for performance

## 🔗 Key Implementation Files

### Core Device Listing API Implementation
```swift
// RDNAService.swift - Device Listing API
func getRegisteredDeviceDetails(userID: String) -> RDNAError {
    let rdna = RDNA.sharedInstance()
    let error = rdna.getRegisteredDeviceDetails(userID)
    return error
}
```

### Device Update API Implementation
```swift
// RDNAService.swift - Device Update API (Rename/Delete)
func updateDeviceDetails(userID: String, devices: [RDNADeviceDetails]) -> RDNAError {
    let rdna = RDNA.sharedInstance()
    let error = rdna.updateDeviceDetails(userID, withDevices: devices)
    return error
}
```

### Closure-Based Callback Pattern
```swift
// DeviceManagementViewController.swift - Closure Setup with Cleanup
private func loadDevices() {
    activityIndicator.startAnimating()

    // Set callback closure
    delegateManager.onGetRegistredDeviceDetails = { [weak self] status in
        guard let self = self else { return Int32(0) }

        DispatchQueue.main.async {
            self.activityIndicator.stopAnimating()
            self.refreshControl.endRefreshing()

            // Layer 1: Check API error
            if let error = status.error, error.longErrorCode != 0 {
                self.showError("Failed to load devices: \(error.errorString ?? "Unknown error")")
                return
            }

            // Layer 2: Check status code
            guard let responseStatus = status.status else {
                self.showError("Invalid response from server")
                return
            }

            let statusCode = responseStatus.statusCode

            if statusCode == 146 {
                // Cooling period active
                self.isCoolingPeriodActive = true
                self.coolingPeriodEndTimestamp = status.deviceManagementCoolingPeriodEndTimestamp
                self.showCoolingPeriodBanner()
            } else if statusCode == 100 {
                // Success
                self.isCoolingPeriodActive = false
                self.coolingPeriodBannerView.isHidden = true
            }

            // Update device list
            if let devices = status.devices {
                self.devices = devices
                self.tableView.reloadData()
            }
        }

        return Int32(0)
    }

    // Call API
    let error = rdnaService.getRegisteredDeviceDetails(userID: userID)
    if error.longErrorCode != 0 {
        DispatchQueue.main.async {
            self.activityIndicator.stopAnimating()
            self.showError("Failed to initiate request: \(error.errorString ?? "Unknown error")")
        }
    }
}

// Cleanup
deinit {
    delegateManager.onGetRegistredDeviceDetails = nil
    delegateManager.onUpdateDeviceDetails = nil
}
```

### Unified Callback Pattern for Rename and Delete
```swift
// DeviceDetailViewController.swift - Unified Handler for Rename and Delete
private func updateDevice(newName: String, isDelete: Bool) {
    let operation = isDelete ? "delete" : "rename"

    if isDelete {
        isDeleting = true
    } else {
        isRenaming = true
    }

    // Set callback closure
    delegateManager.onUpdateDeviceDetails = { [weak self] status in
        guard let self = self else { return Int32(0) }

        DispatchQueue.main.async {
            self.isDeleting = false
            self.isRenaming = false

            // Layer 1: Check API error
            if let error = status.error, error.longErrorCode != 0 {
                self.showError("Failed to \(operation) device: \(error.errorString ?? "Unknown error")")
                return
            }

            // Layer 2: Check status code
            guard let responseStatus = status.status else {
                self.showError("Invalid response from server")
                return
            }

            let statusCode = responseStatus.statusCode

            if statusCode == 100 {
                // Success
                let message = isDelete ? "Device deleted successfully" : "Device renamed successfully"
                self.showSuccess(message) {
                    self.navigationController?.popViewController(animated: true)
                }
            } else if statusCode == 146 {
                self.showError("Device management is in cooling period")
            } else {
                self.showError("Failed to \(operation) device")
            }
        }

        return Int32(0)
    }

    // Prepare device for update
    if isDelete {
        device.deleteDevice()
    } else {
        device.setDeviceName(newName)
    }

    // Call API
    let error = rdnaService.updateDeviceDetails(userID: userID, devices: [device])
    if error.longErrorCode != 0 {
        DispatchQueue.main.async {
            self.isDeleting = false
            self.isRenaming = false
            self.showError("Failed to initiate request: \(error.errorString ?? "Unknown error")")
        }
    }
}

func handleRenameDevice(newName: String) {
    updateDevice(newName: newName, isDelete: false)
}

func performDeleteDevice() {
    updateDevice(newName: "", isDelete: true)
}
```

**Why This Pattern is Better:**
1. **DRY Principle**: Single handler method for both operations eliminates code duplication
2. **Prevents Memory Leaks**: [weak self] prevents retain cycles
3. **Simpler Code**: Unified callback handling reduces complexity
4. **Easier Maintenance**: Changes to error handling only need to be made once
5. **Swift Best Practice**: Proper memory management with closures

### Three-Layer Error Handling Implementation
```swift
// DeviceDetailViewController.swift - Complete Error Handling
private func updateDevice(newName: String, isDelete: Bool) {
    let operation = isDelete ? "delete" : "rename"

    // Set callback closure
    delegateManager.onUpdateDeviceDetails = { [weak self] status in
        guard let self = self else { return Int32(0) }

        DispatchQueue.main.async {
            // Layer 1: API Error Check
            if let error = status.error, error.longErrorCode != 0 {
                self.showError("Failed to \(operation) device: \(error.errorString ?? "Unknown error")")
                return
            }

            // Layer 2: Status Code Check
            guard let responseStatus = status.status else {
                self.showError("Invalid response from server")
                return
            }

            let statusCode = responseStatus.statusCode
            let statusMsg = responseStatus.statusMsg ?? ""

            if statusCode == 100 {
                // Success
                let message = isDelete ? "Device deleted successfully" : "Device renamed successfully"
                self.showSuccess(message) {
                    self.navigationController?.popViewController(animated: true)
                }
            } else if statusCode == 146 {
                self.showError("Device management is currently in cooling period.")
            } else {
                self.showError(statusMsg.isEmpty ? "Failed to \(operation) device" : statusMsg)
            }
        }

        return Int32(0)
    }

    // Prepare device
    if isDelete {
        device.deleteDevice()
    } else {
        device.setDeviceName(newName)
    }

    // Layer 3: API Call Error Check
    let error = rdnaService.updateDeviceDetails(userID: userID, devices: [device])
    if error.longErrorCode != 0 {
        DispatchQueue.main.async {
            self.showError("Failed to initiate request: \(error.errorString ?? "Unknown error")")
        }
    }
}
```

### Cooling Period Detection & UI
```swift
// DeviceManagementViewController.swift - Cooling Period Banner
private func showCoolingPeriodBanner() {
    coolingPeriodBannerView.isHidden = false

    if coolingPeriodEndTimestamp > 0 {
        let endDate = Date(timeIntervalSince1970: TimeInterval(coolingPeriodEndTimestamp / 1000))
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.timeStyle = .short
        coolingPeriodLabel.text = "⏳ Cooling Period Active\nDevice management operations are temporarily disabled.\nEnds: \(formatter.string(from: endDate))"
    } else {
        coolingPeriodLabel.text = "⏳ Cooling Period Active\nDevice management operations are temporarily disabled."
    }
}

// DeviceDetailViewController.swift - Disabled Actions During Cooling Period
renameButton.isEnabled = !isCoolingPeriodActive && !isRenaming
deleteButton.isEnabled = !isCoolingPeriodActive && !isDeleting && !device.currentDevice

renameButton.alpha = renameButton.isEnabled ? 1.0 : 0.5
deleteButton.alpha = deleteButton.isEnabled ? 1.0 : 0.5
```

### Current Device Protection
```swift
// DeviceDetailViewController.swift - Protect Current Device from Deletion
let isCurrentDevice = device.currentDevice

// Hide delete button for current device
deleteButton.isHidden = isCurrentDevice

// Validation check
@objc private func handleDeleteDevice() {
    if device.currentDevice {
        showError("Cannot delete the current device.")
        return
    }

    let alert = UIAlertController(
        title: "Delete Device",
        message: "Are you sure you want to delete \"\(device.deviceName ?? "this device")\"? This action cannot be undone.",
        preferredStyle: .alert
    )

    alert.addAction(UIAlertAction(title: "Cancel", style: .cancel))
    alert.addAction(UIAlertAction(title: "Delete", style: .destructive) { [weak self] _ in
        self?.performDeleteDevice()
    })

    present(alert, animated: true)
}
```

---

## 📚 Related Documentation

### Official REL-ID Device Management APIs
- **[Get Registered Devices API](https://developer.uniken.com/docs/get-registered-devices)** - Complete API reference for fetching device lists with cooling period information
- **[Update Device Details API](https://developer.uniken.com/docs/update-device-details)** - Comprehensive guide for rename and delete operations with device array structure

### REL-ID Developer Resources
- **[REL-ID Developer Portal](https://developer.uniken.com/)** - Main developer documentation hub

### Swift & iOS Resources
- **[Swift Documentation](https://swift.org/documentation/)** - Official Swift language documentation
- **[UIKit Documentation](https://developer.apple.com/documentation/uikit)** - Apple's UIKit framework documentation
- **[iOS Human Interface Guidelines](https://developer.apple.com/design/human-interface-guidelines/ios)** - iOS design best practices

---

**🔐 Congratulations! You've mastered Device Management with REL-ID SDK on iOS!**

*You're now equipped to implement secure, production-ready device management workflows with proper synchronization, cooling period enforcement, and error handling using Swift and UIKit. Use this knowledge to create robust device management experiences that provide users with complete control over their registered devices while maintaining security through server-enforced cooling periods and current device protection.*
