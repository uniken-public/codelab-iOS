# REL-ID iOS Codelab: Basic SDK Integration

[![Swift](https://img.shields.io/badge/Swift-5.0+-orange.svg)](https://swift.org/)
[![REL-ID SDK](https://img.shields.io/badge/REL--ID%20SDK-v25.06.03-green.svg)](https://developer.uniken.com/)
[![iOS](https://img.shields.io/badge/iOS-13.0+-blue.svg)](https://developer.apple.com/ios/)
[![UIKit](https://img.shields.io/badge/UIKit-Storyboards-blue.svg)](https://developer.apple.com/documentation/uikit/)

> **Codelab Step 1:** Learn the fundamentals of REL-ID SDK integration in native Swift iOS applications

This folder contains the source code for the solution of the [REL-ID Initialize](https://codelab.uniken.com/codelabs/ios-relid-initialization-flow/index.html?index=..%2F..index#0)

## 📚 What You'll Learn

In this foundational codelab, you'll master the essential concepts of REL-ID SDK integration in native iOS:

- ✅ **Core SDK Initialization**: Understand the REL-ID SDK lifecycle on iOS
- ✅ **Closure-Based Callbacks**: Handle SDK events using simple Swift closures
- ✅ **Connection Profile Management**: Parse and configure SDK with proper credentials
- ✅ **Error Handling Patterns**: Implement robust error management in Swift
- ✅ **Background Thread Execution**: Run SDK operations without blocking UI
- ✅ **UIKit Integration**: Build Storyboard-based interfaces with SDK integration

## 🎯 Learning Objectives

By the end of this codelab, you'll be able to:

1. **Initialize REL-ID SDK** in a native iOS application using Swift
2. **Handle SDK callbacks** using closure-based architecture
3. **Parse connection profiles** from JSON for SDK configuration
4. **Implement navigation flows** based on SDK responses using AppCoordinator
5. **Debug common initialization issues** in Xcode effectively

## 📁 Project Structure

```
relidcodelab/
├── 📱 Xcode Project Configuration
│   ├── relidcodelab.xcodeproj  # Xcode project file
│   ├── Frameworks/             # RELID.xcframework
│   └── Base.lproj/             # Storyboards and localizations
│
├── 📦 Source Code
│   └── Sources/
│       ├── Tutorial/           # Tutorial screens and navigation
│       │   ├── Navigation/     # AppCoordinator (simple coordinator)
│       │   └── Screens/        # Home, Success, Error ViewControllers
│       └── Uniken/             # REL-ID SDK integration
│           ├── Services/       # Core SDK service layer
│           │   ├── RDNAService.swift           # SDK wrapper
│           │   └── RDNADelegateManager.swift   # Callback handler
│           └── Utils/          # Helper utilities
│               ├── ConnectionProfileParser.swift
│               └── ProgressHelper.swift
│
├── 📚 Configuration Files
│   ├── Info.plist              # iOS app configuration
│   ├── agent_info.json         # REL-ID connection profile
│   └── Main.storyboard         # Complete UI design
```

## 🏗️ Architecture

This codelab uses **simple, educational patterns** focused on SDK integration:

```
ViewControllers (UIKit)
    ↓ Direct calls
RDNAService (SDK wrapper)
    ↓ Callbacks via closures
RDNADelegateManager (Protocol implementation)
    ↓
RELID.xcframework
```

**Key Design Decisions:**
- ✅ **No MVVM** - Direct SDK calls from ViewControllers for clarity
- ✅ **No Combine** - Simple closures for callbacks (like React Native)
- ✅ **Storyboards** - Visual, copy-paste friendly UI design
- ✅ **Singleton Services** - RDNAService.shared pattern
- ✅ **Background Threads** - SDK operations don't block UI

## 🚀 Quick Start

### Prerequisites

Before starting this codelab, ensure you have:

- **Xcode 14.0+** installed
- **iOS 13.0+** deployment target
- **CocoaPods** installed (for framework management)
- **RELID.xcframework** and **REL-ID connection profile** (agent_info.json) from your Uniken administrator

### Installation

```bash
# Navigate to the codelab folder
cd relidcodelab

# Place the agent_info.json file
# Copy your connection profile to the project root (same level as Info.plist)

# Open the project in Xcode
open relidcodelab.xcodeproj

# In Xcode:
# 1. Add RELID.xcframework to project
#    - Drag framework into Xcode project navigator
#    - Target → General → Frameworks, Libraries, and Embedded Content
#    - Add RELID.xcframework → Embed & Sign
#
# 2. Add agent_info.json to project
#    - Drag agent_info.json into Xcode project navigator
#    - Ensure "Copy items if needed" is checked
#    - Add to target
#
# 3. Build and run
#    - Select target device/simulator
#    - Press Cmd+R to build and run
```

### Expected Flow

1. **Home Screen**: Displays SDK version and "Initialize SDK" button
2. **Progress Updates**: Real-time initialization progress messages
3. **Success Screen**: Shows session details after successful initialization
4. **Error Screen**: Displays error codes and troubleshooting steps

## 🎓 Learning Checkpoints

### Checkpoint 1: Basic Understanding
- [ ] I understand REL-ID SDK initialization flow on iOS
- [ ] I can explain the closure-based callback architecture
- [ ] I know how to handle SDK responses in Swift

### Checkpoint 2: Implementation Skills
- [ ] I can integrate REL-ID SDK in a new iOS app
- [ ] I can implement proper error handling with RDNAError
- [ ] I can create background thread execution for SDK calls

### Checkpoint 3: Advanced Concepts
- [ ] I understand connection profile parsing in Swift
- [ ] I can debug common SDK issues in Xcode
- [ ] I can implement custom progress tracking with RDNAInitProgressStatus

## 📚 Additional Resources

- **REL-ID Developer Documentation**: [https://developer.uniken.com/](https://developer.uniken.com/)
- **Swift Language Guide**: [https://docs.swift.org/swift-book/](https://docs.swift.org/swift-book/)
- **UIKit Documentation**: [https://developer.apple.com/documentation/uikit/](https://developer.apple.com/documentation/uikit/)
- **SDK Type Mappings**: See `SDK_TYPE_MAPPINGS.md` for React Native → Swift type conversions

## 💡 Pro Tips

1. **Always handle both success and error callbacks** - REL-ID SDK is asynchronous
2. **Use background threads for SDK operations** - Prevents UI blocking
3. **Test on real devices** - SDK behavior can differ between simulator and device
4. **Keep connection profiles secure** - Never commit agent_info.json to version control
5. **Enable SDK logging during development** - Set `loggingLevel: .LOG_REQ_RESP`
6. **Read SDK headers first** - Check RDNA.h and RDNAStruct.h for accurate types
7. **Use closures, not Combine** - Keeps code simple and educational


## 🧪 Testing the Integration

1. **Launch app** - Should display SDK version on home screen
2. **Click Initialize** - Progress messages should appear
3. **Wait for completion** - Should navigate to success screen with session details
4. **Test error handling** - Modify agent_info.json to trigger errors

## 🔍 Debugging Tips

- **Enable SDK logs**: Set `loggingLevel: .LOG_REQ_RESP` in RDNAService.initialize
- **Check Xcode console**: All debug prints appear in console output
- **Verify thread execution**: SDK operations run on background thread, UI updates on main
- **Inspect RDNAError**: Check `longErrorCode`, `errorCode.rawValue`, `errorString`

---

**Ready to build secure iOS apps with REL-ID? Let's start coding! 🚀**

*This codelab provides hands-on experience with REL-ID SDK fundamentals in native iOS. Master these concepts before advancing to Mobile Threat Detection features.*


