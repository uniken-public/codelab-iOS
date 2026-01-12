# REL-ID iOS Swift Codelab: Mobile Threat Detection

[![Swift](https://img.shields.io/badge/Swift-5.0-orange.svg)](https://swift.org/)
[![iOS](https://img.shields.io/badge/iOS-13.0%2B-blue.svg)](https://developer.apple.com/ios/)
[![REL-ID SDK](https://img.shields.io/badge/REL--ID%20SDK-v25.06.03-green.svg)](https://developer.uniken.com/)
[![Security](https://img.shields.io/badge/Security-MTD%20Enabled-red.svg)](https://developer.uniken.com/docs/mobile-threat-detection)

> **Codelab Step 2:** Master advanced Mobile Threat Detection implementation with REL-ID SDK on native iOS

This folder contains the complete Swift/iOS implementation of the [REL-ID MTD Codelab](https://codelab.uniken.com/codelabs/ios-mtd-flow/index.html?index=..%2F..index#0)

---

## 🛡️ What You'll Learn

In this advanced codelab, you'll master production-ready Mobile Threat Detection patterns for iOS:

- ✅ **Mobile Threat Detection (MTD)**: Real-time threat detection and response on iOS
- ✅ **User Consent Flows**: Handle non-critical threats with UIAlertController patterns
- ✅ **Terminating Threats**: Manage critical security threats with iOS HIG-compliant exits
- ✅ **Platform-Specific Exits**: iOS-native SecurityExitScreen (no forced app termination)
- ✅ **Swift Closure Patterns**: Event-driven threat handling without Combine complexity
- ✅ **Production Security Patterns**: Enterprise-grade threat response for iOS apps

---

## 🎯 Learning Objectives

By completing this advanced codelab, you'll be able to:

1. **Implement comprehensive MTD on iOS** with user consent and terminating threat flows
2. **Create iOS HIG-compliant security exits** (apps cannot self-terminate on iOS)
3. **Build sophisticated threat modals** using UITableView and custom cells
4. **Handle complex threat state management** using Swift singletons and closures
5. **Implement production-ready security policies** for enterprise iOS applications
6. **Debug and troubleshoot MTD issues** on iOS devices and simulators

---

## 🏗️ Prerequisites

Before starting this codelab, ensure you've completed:

- **[REL-ID Basic Integration Codelab](https://codelab.uniken.com/codelabs/ios-relid-initialization-flow/index.html?index=..%2F..index#0)** - Foundation concepts required
- Understanding of UIKit basics (ViewControllers, UITableView, Storyboards)
- Experience with iOS navigation patterns (UINavigationController)
- Knowledge of mobile security principles
- Xcode 14.0+ installed
- CocoaPods installed

---

## 📁 Advanced Project Structure

```
relid-MTD/
├── 📱 Complete iOS/Swift App
│   ├── relidcodelab.xcodeproj      # Xcode project
│   ├── relidcodelab.xcworkspace    # CocoaPods workspace
│   ├── RELID.xcframework           # REL-ID native SDK
│   └── Podfile                     # Dependency management
│
├── 📦 Advanced Source Architecture
│   └── relidcodelab/
│       ├── Sources/
│       │   ├── Tutorial/           # Enhanced tutorial flow
│       │   │   ├── Navigation/     # AppCoordinator (closure-based)
│       │   │   │   └── AppCoordinator.swift
│       │   │   └── Screens/        # ViewControllers (simple pattern)
│       │   │       ├── TutorialHomeViewController.swift
│       │   │       ├── TutorialSuccessViewController.swift
│       │   │       ├── TutorialErrorViewController.swift
│       │   │       └── SecurityExitViewController.swift 🆕
│       │   └── Uniken/             # Production REL-ID Integration
│       │       ├── MTD/            # 🆕 MTD-specific components
│       │       │   ├── MTDThreatManager.swift 🆕
│       │       │   └── ThreatDetectionViewController.swift 🆕
│       │       ├── Services/       # SDK wrapper layer
│       │       │   ├── RDNAService.swift (+ takeActionOnThreats)
│       │       │   └── RDNADelegateManager.swift (+ MTD closures)
│       │       ├── Utils/          # Helper utilities
│       │       │   ├── ConnectionProfileParser.swift
│       │       │   └── ProgressHelper.swift
│       │       └── CP/             # Connection profile
│       │           └── agent_info.json
│       ├── Storyboards/
│       │   └── Base.lproj/
│       │       ├── Main.storyboard (+ MTD scenes) 🆕
│       │       └── LaunchScreen.storyboard
│       ├── AppDelegate.swift
│       └── SceneDelegate.swift (+ MTD setup)

```

---

## 🚀 Quick Start

### Installation & Setup

```bash
# Navigate to the codelab folder
cd relid-codelab-ios/relid-MTD

#Embed and sign RELID SDK

# Install CocoaPods dependencies
pod install

# Open the workspace (NOT the .xcodeproj!)
open relidcodelab.xcworkspace

# Build and run
# Xcode → Product → Run (Cmd+R)
# Or select a simulator and click the Play button
```

### First Run

1. **Select a simulator**: iPhone 15 (iOS 17.4+) recommended
2. **Build the project**: Product → Build (Cmd+B)
3. **Run on simulator**: Product → Run (Cmd+R)
4. **Tap "Initialize"** button on TutorialHomeScreen
5. **Observe MTD flow**:
   - Progress updates during initialization
   - Threat detection (if configured)
   - User consent or forced exit based on threat severity

---

## 🎓 Learning Checkpoints

### Checkpoint 1: MTD Architecture Mastery
- [ ] I understand the MTD threat detection lifecycle on iOS
- [ ] I can implement user consent vs terminating threat flows using closures
- [ ] I know how to prevent duplicate threat dialogs with state tracking
- [ ] I can create iOS HIG-compliant security exits (no forced termination)

### Checkpoint 2: Production Implementation
- [ ] I can implement enterprise-grade threat policies in Swift
- [ ] I understand proper threat state management with singletons
- [ ] I can build custom UITableViewCells for threat display
- [ ] I can handle edge cases and error scenarios on iOS

### Checkpoint 3: Security Expertise
- [ ] I know iOS security best practices (HIG compliance)
- [ ] I can implement secure error handling with SDK types
- [ ] I understand threat severity classification and UI design
- [ ] I can debug complex MTD issues using Xcode debugger

---

## 🔄 MTD Flow Sequence

```
App Launch
    ↓
SceneDelegate → MTDThreatManager.setupThreatHandlers()
    ↓
TutorialHomeScreen loads
    ↓
User taps "Initialize" button
    ↓
RDNAService.initialize() called
    ↓
[SDK performs threat checks...]
    ↓
    ├─→ onInitializeProgress → Update progress message
    │
    ├─→ No threats detected → onInitialized → TutorialSuccessScreen ✅
    │
    ├─→ Non-critical threats detected
    │       ↓
    │   onUserConsentThreats fired
    │       ↓
    │   MTDThreatManager.showThreatModal()
    │       ↓
    │   ThreatDetectionViewController presented (Proceed + Exit buttons)
    │       ↓
    │       ├─→ User taps "Proceed Anyway"
    │       │       ↓
    │       │   takeActionOnThreats(shouldProceed=true)
    │       │       ↓
    │       │   onInitialized → TutorialSuccessScreen ✅
    │       │
    │       └─→ User taps "Exit Application"
    │               ↓
    │           takeActionOnThreats(shouldProceed=false)
    │               ↓
    │           Track threat IDs (prevent duplicate dialog)
    │               ↓
    │           onTerminateWithThreats → SecurityExitScreen (iOS) 🛑
    │
    └─→ Critical threats detected
            ↓
        onTerminateWithThreats fired
            ↓
        MTDThreatManager.showThreatModal()
            ↓
        ThreatDetectionViewController presented (Exit button only)
            ↓
        User taps "Exit Application" → SecurityExitScreen (iOS) 🛑
```

---

## 🎨 Design Patterns Used

### 1. Simple Singleton Pattern
**Why**: Global threat state without complex dependency injection
```swift
class MTDThreatManager {
    static let shared = MTDThreatManager()
    private init() {}
}
```

### 2. Closure-Based Callbacks
**Why**: Simpler than Combine, easier to teach
```swift
var onUserConsentThreats: (([RDNAThreat]) -> Void)?
```

### 3. Direct SDK Calls
**Why**: Focus on SDK integration, not iOS architecture
```swift
let error = RDNAService.shared.takeActionOnThreats(threats)
```

### 4. Storyboard-Based UI
**Why**: Visual, familiar, copy-paste friendly for learners
- Main.storyboard contains all 5 scenes
- IBOutlets for UI connections
- Simple constraint-based layout

---

## 📚 Advanced Resources

- **REL-ID MTD Documentation**: [Mobile Threat Detection Guide](https://developer.uniken.com/docs/mobile-threat-detection)
- **iOS HIG**: [Apple Human Interface Guidelines](https://developer.apple.com/design/human-interface-guidelines/)
- **UIKit Documentation**: [Apple UIKit Framework](https://developer.apple.com/documentation/uikit)

---

**🛡️ Congratulations! You've mastered advanced Mobile Threat Detection with REL-ID SDK on iOS!**

*You're now equipped to integrate REL-ID MTD module into iOS applications with comprehensive threat protection. Use this knowledge to protect your users and their data in production environments.*
