# REL-ID Swift/iOS Codelab: Multi-Factor Authentication

[![iOS](https://img.shields.io/badge/iOS-13.0+-blue.svg)](https://developer.apple.com/)
[![Swift](https://img.shields.io/badge/Swift-5.0-orange.svg)](https://swift.org/)
[![REL-ID SDK](https://img.shields.io/badge/REL--ID%20SDK-v25.06.03-green.svg)](https://developer.uniken.com/)
[![MFA](https://img.shields.io/badge/MFA-Enabled-orange.svg)]()

> **Codelab Step 3:** Master Multi-Factor Authentication implementation with REL-ID SDK using native Swift/iOS

This folder contains the Swift/iOS implementation of the [REL-ID MFA Codelab](https://codelab.uniken.com/codelabs/ios-mfa-activation-login-flow/index.html?index=..%2F..index#0)

## 🔐 What You'll Learn

In this advanced codelab, you'll master production-ready Multi-Factor Authentication patterns for iOS:

- ✅ **User Enrollment Flow**: Complete user registration and setup process
- ✅ **Password Management**: Secure password creation and verification with policy validation
- ✅ **Activation Codes**: Handle activation code generation and validation
- ✅ **Biometric Authentication**: Implement Touch ID/Face ID consent workflows
- ✅ **Session Management**: Post-login dashboard with session information
- ✅ **Event-Driven Navigation**: SDK callbacks trigger automatic screen transitions
- ✅ **Simple iOS Patterns**: UIKit ViewControllers with closure-based callbacks

## 🎯 Learning Objectives

By completing this MFA codelab, you'll be able to:

1. **Implement complete user enrollment** with secure registration flows in Swift
2. **Build password management systems** with policy validation and display
3. **Handle activation code workflows** for user verification
4. **Create biometric consent flows** for Touch ID and Face ID
5. **Implement event-driven navigation** using SDK callbacks
6. **Work with RELID SDK** using simple closure patterns (no Combine complexity)
7. **Debug and troubleshoot MFA flows** effectively in Xcode

## 🏗️ Prerequisites

Before starting this codelab, ensure you've completed:

- **[REL-ID Basic Integration Codelab (iOS)](https://codelab.uniken.com/codelabs/ios-relid-initialization-flow/index.html?index=..%2F..index#0)** - Foundation concepts required
- Understanding of UIKit and Storyboards
- Experience with UIViewController lifecycle
- Knowledge of authentication and security principles
- Xcode 14.0+ installed
- CocoaPods installed

## 📁 MFA Project Structure

```
relid-MFA/
├── relidcodelab.xcworkspace     # Xcode workspace (use this!)
├── relidcodelab.xcodeproj       # Xcode project
├── Podfile                       # CocoaPods dependencies
├── RELID.xcframework            # REL-ID SDK framework
│
├── relidcodelab/                # Main app target
│   ├── AppDelegate.swift        # App lifecycle
│   ├── SceneDelegate.swift      # Scene lifecycle
│   ├── Info.plist              # App configuration
│   │
│   ├── Base.lproj/             # Storyboards
│   │   ├── Main.storyboard     # All 11 screen scenes
│   │   └── LaunchScreen.storyboard
│   │
│   └── Sources/                 # Swift source files
│       ├── Tutorial/            # MFA tutorial flow
│       │   ├── Navigation/      # Navigation coordinator
│       │   │   └── AppCoordinator.swift  # Event-driven navigation
│       │   └── Screens/         # ViewControllers
│       │       ├── MFA/         # 🆕 MFA-specific screens
│       │       │   ├── CheckUserViewController.swift         # User input & setUser API
│       │       │   ├── ActivationCodeViewController.swift   # OTP input & resend
│       │       │   ├── UserLDAConsentViewController.swift   # Biometric consent
│       │       │   ├── SetPasswordViewController.swift      # Password creation (WITH POLICY!)
│       │       │   ├── VerifyPasswordViewController.swift   # Password verification (login)
│       │       │   └── DashboardViewController.swift        # Post-login session display
│       │       └── Tutorial/    # Base tutorial screens
│       │           ├── TutorialHomeViewController.swift
│       │           ├── TutorialErrorViewController.swift
│       │           ├── TutorialSuccessViewController.swift
│       │           └── SecurityExitViewController.swift
│       └── Uniken/              # REL-ID Integration
│           ├── Services/        # SDK service layer
│           │   ├── RDNAService.swift          # SDK API wrapper (12 methods)
│           │   └── RDNADelegateManager.swift  # SDK callbacks (51 methods, 13 active)
│           ├── Utils/           # Helper utilities
│           │   ├── ConnectionProfileParser.swift
│           │   ├── PasswordPolicyHelper.swift  # 🆕 Password policy validation
│           │   ├── ProgressHelper.swift
│           │   └── UIColor+Extensions.swift
│           ├── MTD/             # Mobile Threat Defense
│           │   ├── MTDThreatManager.swift
│           │   └── ThreatDetectionViewController.swift
│           └── CP/              # Connection Profile
│               └── agent_info.json
```

## 🚀 Quick Start

### Installation & Setup

```bash
# Navigate to the iOS MFA codelab folder
cd relid-codelab-ios/relid-MFA

# Add RELID.xcframework to project

# Install CocoaPods dependencies
pod install

# ⚠️ IMPORTANT: Always use the .xcworkspace file, NOT .xcodeproj
open relidcodelab.xcworkspace
```

### Run the Application

1. Open `relidcodelab.xcworkspace` in Xcode (NOT .xcodeproj)
2. Select a simulator (iPhone 14 or newer recommended)
3. Press `Cmd+R` to build and run
4. The app will launch to the Tutorial Home screen

### Configure Connection Profile

The `agent_info.json` file in `Sources/Uniken/CP/` contains your REL-ID server connection details:

```json
{
  "RelIds": [{"RelId": "YOUR_REL_ID"}],
  "Profiles": [{"Host": "YOUR_HOST", "Port": "YOUR_PORT"}]
}
```

Update these values with your REL-ID Gateway Manager credentials.


## 🎓 Learning Checkpoints

### Checkpoint 1: MFA Flow Mastery
- [ ] I understand the complete user enrollment process in Swift
- [ ] I can implement password creation and verification with policy validation
- [ ] I know how to handle activation codes using REL-ID SDK
- [ ] I can create user consent workflows for biometric authentication
- [ ] I understand CheckUserViewController for user input and setUser API integration
- [ ] I can use PasswordPolicyHelper to parse and display password requirements

### Checkpoint 2: Navigation & UX
- [ ] I understand event-driven navigation with SDK callbacks
- [ ] I can implement AppCoordinator for centralized navigation
- [ ] I know how to use closures in RDNADelegateManager
- [ ] I can create clean, simple ViewControllers focused on SDK integration
- [ ] I understand the difference between SET and VERIFY challenge modes

### Checkpoint 3: Security & Production
- [ ] I know MFA security best practices for iOS
- [ ] I can implement secure password handling with policy validation
- [ ] I understand privacy and consent management (LDA enrollment)
- [ ] I can debug complex MFA workflows using Xcode
- [ ] I understand how to use SDK types correctly (enums, non-optional properties)


## 📚 Advanced Resources

- **REL-ID MFA Documentation**: [Multi-Factor Authentication Guide](https://developer.uniken.com/docs/mfa)
- **REL-ID SDK Headers**: Check `RELID.xcframework/Headers/` for complete API reference
- **Transformation Log**: `TRANSFORMATION_LOG_MFA_*.md` - Complete transformation documentation

## 💡 Pro Tips

1. **Always use .xcworkspace** - NOT .xcodeproj (CocoaPods requirement)
2. **Test on real devices** - Touch ID/Face ID require physical iOS devices
3. **Check SDK callbacks** - Use print statements in RDNADelegateManager to debug flow
4. **Verify types against headers** - Don't assume types, check RDNA.h and RDNAStruct.h
5. **Use Instruments** - Profile app performance during MFA flows
6. **Handle all challengeModes** - SET vs VERIFY determines which password screen to show
7. **Test password policies** - Configure different policies in Gateway Manager to test validation
8. **Use the simulator** - While biometric features won't work, the MFA flow logic can be tested

---

**🔐 Congratulations! You've mastered Multi-Factor Authentication with REL-ID SDK for iOS!**

*You're now equipped to integrate REL-ID MFA module into native iOS applications with comprehensive authentication flows. Use this knowledge to build secure, user-friendly authentication experiences using Swift and UIKit.*
