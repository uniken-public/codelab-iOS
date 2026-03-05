//
//  MenuViewController.swift
//  relidcodelab
//
//  Purpose: Side drawer menu for post-login screens
//  Architecture: Simple TableView-based menu with centralized action handling
//

import UIKit
import RELID
import SideMenu

/// Menu View Controller - Side drawer menu
class MenuViewController: UITableViewController {

    // MARK: - Static Setup Method

    /// Setup side menu for any view controller
    /// Call this from viewDidLoad of authenticated screens (Dashboard, Notifications)
    static func setupSideMenu(for viewController: UIViewController) {
        // Create menu view controller
        let menuViewController = MenuViewController(style: .plain)

        // Wrap in navigation controller
        let menuNavigationController = SideMenuNavigationController(rootViewController: menuViewController)

        // Configure menu presentation
        menuNavigationController.leftSide = true
        menuNavigationController.menuWidth = 280
        menuNavigationController.presentationStyle = .menuSlideIn
        menuNavigationController.presentationStyle.backgroundColor = .black
        menuNavigationController.presentationStyle.presentingEndAlpha = 0.5

        // Animation options
        menuNavigationController.animationOptions = .transitionFlipFromLeft

        // Set as the left menu
        SideMenuManager.default.leftMenuNavigationController = menuNavigationController

        // Enable gestures
        SideMenuManager.default.addPanGestureToPresent(toView: viewController.view)
    }

    /// Present the side menu
    /// Call this from menu button tap actions
    static func presentMenu(from viewController: UIViewController) {
        if let menu = SideMenuManager.default.leftMenuNavigationController {
            viewController.present(menu, animated: true, completion: nil)
        }
    }

    // MARK: - Properties

    private var menuItems: [MenuItem] = []

    struct MenuItem {
        let icon: String
        let title: String
        let subtitle: String?
        let action: MenuAction
    }

    enum MenuAction {
        case dashboard
        case notifications
        case notificationHistory
        case dataSigning
        case ldaToggling
        case deviceManagement
        case updatePassword
        case changeLanguage  // INTERNATIONALIZATION-SPECIFIC
        case logout
    }

    // MARK: - Lifecycle

    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        setupMenuItems()
        registerForLanguageChanges()
    }

    deinit {
        NotificationCenter.default.removeObserver(self)
    }

    // MARK: - Setup

    private func setupUI() {
        // Background color
        tableView.backgroundColor = UIColor.white
        tableView.separatorStyle = .none
        tableView.bounces = false

        // Register cell
        tableView.register(MenuCell.self, forCellReuseIdentifier: "MenuCell")

        // Add header view
        let headerView = createHeaderView()
        tableView.tableHeaderView = headerView
    }

    private func createHeaderView() -> UIView {
        let headerView = UIView(frame: CGRect(x: 0, y: 0, width: 280, height: 150))
        headerView.backgroundColor = UIColor(red: 0.129, green: 0.588, blue: 0.953, alpha: 1) // #2196f3

        // App icon/logo
        let iconLabel = UILabel(frame: CGRect(x: 20, y: 40, width: 60, height: 60))
        iconLabel.text = "🔐"
        iconLabel.font = UIFont.systemFont(ofSize: 40)
        iconLabel.textAlignment = .center
        iconLabel.backgroundColor = UIColor.white
        iconLabel.layer.cornerRadius = 30
        iconLabel.clipsToBounds = true
        headerView.addSubview(iconLabel)

        // Title
        let titleLabel = UILabel(frame: CGRect(x: 20, y: 110, width: 240, height: 24))
        titleLabel.text = "REL-ID Codelab"
        titleLabel.font = UIFont.boldSystemFont(ofSize: 18)
        titleLabel.textColor = .white
        headerView.addSubview(titleLabel)

        return headerView
    }

    private func setupMenuItems() {
        // Get current language for display
        let currentLang = LanguageManager.shared.currentLanguage
        let languageSubtitle = "\(currentLang.displayText) (\(currentLang.nativeName))"

        var items = [
            MenuItem(icon: "🏠", title: "Dashboard", subtitle: nil, action: .dashboard),
            MenuItem(icon: "🔔", title: "Notifications", subtitle: nil, action: .notifications),
            MenuItem(icon: "📜", title: "Notification History", subtitle: nil, action: .notificationHistory),
            MenuItem(icon: "✍️", title: "Data Signing", subtitle: nil, action: .dataSigning),
            MenuItem(icon: "🔐", title: "LDA Toggling", subtitle: nil, action: .ldaToggling),
            MenuItem(icon: "📱", title: "Device Management", subtitle: nil, action: .deviceManagement)
        ]

        // Conditionally add Update Password if available
        if CredentialUpdateManager.shared.isPasswordUpdateAvailable {
            items.append(MenuItem(icon: "🔑", title: "Update Password", subtitle: nil, action: .updatePassword))
        }

        // INTERNATIONALIZATION: Add language change option with current language subtitle
        items.append(MenuItem(icon: "🌐", title: "Change Language", subtitle: languageSubtitle, action: .changeLanguage))

        items.append(MenuItem(icon: "🚪", title: "Logout", subtitle: nil, action: .logout))

        menuItems = items
    }

    // Refresh menu items (called when credentials are updated)
    func refreshMenuItems() {
        setupMenuItems()
        tableView.reloadData()
    }

    // MARK: - Language Change Notifications

    private func registerForLanguageChanges() {
        // Register for language change success
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(handleLanguageChange),
            name: LanguageManager.languageDidChangeNotification,
            object: nil
        )

        // Register for language change failures
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(handleLanguageChangeFailed),
            name: LanguageManager.languageChangeFailedNotification,
            object: nil
        )
    }

    @objc private func handleLanguageChange(_ notification: Notification) {
        // Language changed successfully
        if let userInfo = notification.userInfo,
           let newLanguage = userInfo["currentLanguage"] as? Language {
            print("MenuViewController - Language changed to: \(newLanguage.displayText)")

            // Refresh menu items to update the language subtitle
            setupMenuItems()
            tableView.reloadData()
        }
    }

    @objc private func handleLanguageChangeFailed(_ notification: Notification) {
        // Language change failed
        if let userInfo = notification.userInfo,
           let error = userInfo["error"] as? String {
            print("MenuViewController - Language change failed: \(error)")

            // Show error alert only on failure
            if let presentingVC = navigationController?.presentingViewController {
                let alert = UIAlertController(
                    title: "Language Change Failed",
                    message: error,
                    preferredStyle: .alert
                )
                alert.addAction(UIAlertAction(title: "OK", style: .default))
                presentingVC.present(alert, animated: true)
            }
        }
    }

    // MARK: - TableView DataSource

    override func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return menuItems.count
    }

    override func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "MenuCell", for: indexPath) as! MenuCell
        let menuItem = menuItems[indexPath.row]
        cell.configure(with: menuItem)
        return cell
    }

    // MARK: - TableView Delegate

    override func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
        let menuItem = menuItems[indexPath.row]
        print("MenuViewController - Menu item selected: \(menuItem.title)")
        handleMenuAction(menuItem.action)
    }

    override func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        return 60
    }

    // MARK: - Menu Actions

    private func handleMenuAction(_ action: MenuAction) {
        print("MenuViewController - handleMenuAction called with: \(action)")

        // Capture navigation controller BEFORE dismissing
        guard let sideMenuNav = navigationController?.presentingViewController,
              let navController = (sideMenuNav as? UINavigationController) ?? sideMenuNav.navigationController else {
            print("MenuViewController - Could not find navigation controller before dismiss")
            dismiss(animated: true)
            return
        }

        print("MenuViewController - Found navigation controller before dismiss")

        // Dismiss menu first
        dismiss(animated: true) {
            print("MenuViewController - Menu dismissed, executing action")

            switch action {
            case .dashboard:
                // Navigate to dashboard
                print("MenuViewController - Navigating to dashboard")
                self.navigateToDashboard(using: navController)

            case .notifications:
                // Navigate to notifications (requires session data)
                print("MenuViewController - Navigating to notifications")
                self.navigateToNotifications(using: navController)

            case .notificationHistory:
                // Navigate to notification history (requires session data)
                print("MenuViewController - Navigating to notification history")
                self.navigateToNotificationHistory(using: navController)

            case .dataSigning:
                // Navigate to data signing (DATA-SIGNING-SPECIFIC!)
                print("MenuViewController - Navigating to data signing")
                AppCoordinator.shared.showDataSigningInput()

            case .ldaToggling:
                // Navigate to LDA toggling (requires session data)
                print("MenuViewController - Navigating to LDA toggling")
                self.navigateToLDAToggling(using: navController)

            case .deviceManagement:
                // Navigate to device management (DEVICE-MANAGEMENT-SPECIFIC!)
                print("MenuViewController - Navigating to device management")
                self.navigateToDeviceManagement(using: navController)

            case .updatePassword:
                // Navigate to update password
                print("MenuViewController - Navigating to update password")
                self.navigateToUpdatePassword(using: navController)

            case .changeLanguage:
                // Show language picker (INTERNATIONALIZATION-SPECIFIC!)
                print("MenuViewController - Showing language picker")
                self.showLanguagePicker(from: sideMenuNav)

            case .logout:
                // Show logout confirmation
                print("MenuViewController - Showing logout confirmation")
                self.confirmLogout(from: sideMenuNav)
            }
        }
    }

    // MARK: - Language Selection (INTERNATIONALIZATION-SPECIFIC!)

    private func showLanguagePicker(from presentingViewController: UIViewController) {
        print("MenuViewController - showLanguagePicker called")

        // Get current language and supported languages from LanguageManager
        let currentLang = LanguageManager.shared.currentLanguage
        let supportedLangs = LanguageManager.shared.supportedLanguages

        // Load language picker from storyboard
        let storyboard = UIStoryboard(name: "Main", bundle: nil)
        guard let languagePicker = storyboard.instantiateViewController(withIdentifier: "LanguagePickerViewController") as? LanguagePickerViewController else {
            print("MenuViewController - Failed to load LanguagePickerViewController from storyboard")
            return
        }

        // Configure with languages
        languagePicker.configure(languages: supportedLangs, currentLanguage: currentLang)
        languagePicker.delegate = self

        // Configure modal presentation
        languagePicker.modalPresentationStyle = .pageSheet
        if #available(iOS 15.0, *) {
            if let sheet = languagePicker.sheetPresentationController {
                sheet.detents = [.medium(), .large()]
                sheet.prefersGrabberVisible = true
            }
        }

        // Present as modal from the presenting view controller
        presentingViewController.present(languagePicker, animated: true, completion: nil)
    }

    private func navigateToDashboard(using navController: UINavigationController) {
        print("MenuViewController - navigateToDashboard called")

        // Find DashboardViewController in navigation stack
        for viewController in navController.viewControllers {
            if viewController is DashboardViewController {
                // Dashboard exists, pop to it
                print("MenuViewController - Found DashboardVC, popping to it")
                navController.popToViewController(viewController, animated: true)
                return
            }
        }

        // Dashboard not found, pop to root
        print("MenuViewController - Dashboard not found, popping to root")
        navController.popToRootViewController(animated: true)
    }

    private func navigateToNotifications(using navController: UINavigationController) {
        print("MenuViewController - navigateToNotifications called")
        print("MenuViewController - Nav controller has \(navController.viewControllers.count) view controllers")

        // Check if already on notifications screen
        if navController.viewControllers.last is GetNotificationsViewController {
            print("MenuViewController - Already on Notifications screen")
            return
        }

        // Check if we can get session data from DashboardViewController
        for viewController in navController.viewControllers {
            print("MenuViewController - Checking VC: \(type(of: viewController))")
            if let dashboardVC = viewController as? DashboardViewController {
                // Get session data from Dashboard and navigate
                print("MenuViewController - Found DashboardVC, calling navigateToNotifications")
                dashboardVC.navigateToNotifications()
                return
            }
        }

        // If no dashboard found, show alert
        print("MenuViewController - No DashboardViewController found in stack")
        let alert = UIAlertController(
            title: "Notifications",
            message: "Please login first to view notifications.",
            preferredStyle: .alert
        )
        alert.addAction(UIAlertAction(title: "OK", style: .default))

        if let topVC = navController.viewControllers.last {
            topVC.present(alert, animated: true)
        }
    }

    private func navigateToNotificationHistory(using navController: UINavigationController) {
        print("MenuViewController - navigateToNotificationHistory called")
        print("MenuViewController - Nav controller has \(navController.viewControllers.count) view controllers")

        // Check if already on notification history screen
        if navController.viewControllers.last is NotificationHistoryViewController {
            print("MenuViewController - Already on Notification History screen")
            return
        }

        // Check if we can get session data from DashboardViewController
        for viewController in navController.viewControllers {
            print("MenuViewController - Checking VC: \(type(of: viewController))")
            if let dashboardVC = viewController as? DashboardViewController {
                // Get session data from Dashboard and navigate
                print("MenuViewController - Found DashboardVC, calling navigateToNotificationHistory")
                dashboardVC.navigateToNotificationHistory()
                return
            }
        }

        // If no dashboard found, show alert
        print("MenuViewController - No DashboardViewController found in stack")
        let alert = UIAlertController(
            title: "Notification History",
            message: "Please login first to view notification history.",
            preferredStyle: .alert
        )
        alert.addAction(UIAlertAction(title: "OK", style: .default))

        if let topVC = navController.viewControllers.last {
            topVC.present(alert, animated: true)
        }
    }

    private func navigateToLDAToggling(using navController: UINavigationController) {
        print("MenuViewController - navigateToLDAToggling called")

        // Check if already on LDA toggling screen
        if navController.viewControllers.last is LDATogglingViewController {
            print("MenuViewController - Already on LDA Toggling screen")
            return
        }

        // Check if we can get session data from DashboardViewController
        for viewController in navController.viewControllers {
            if let dashboardVC = viewController as? DashboardViewController {
                // Get session data from Dashboard and navigate
                print("MenuViewController - Found DashboardVC, calling navigateToLDAToggling")
                dashboardVC.navigateToLDAToggling()
                return
            }
        }

        // If no dashboard found, show alert
        print("MenuViewController - No DashboardViewController found in stack")
        let alert = UIAlertController(
            title: "LDA Toggling",
            message: "Please login first to manage authentication modes.",
            preferredStyle: .alert
        )
        alert.addAction(UIAlertAction(title: "OK", style: .default))

        if let topVC = navController.viewControllers.last {
            topVC.present(alert, animated: true)
        }
    }

    private func navigateToDeviceManagement(using navController: UINavigationController) {
        print("MenuViewController - navigateToDeviceManagement called")

        // Check if already on device management screen
        if navController.viewControllers.last is DeviceManagementViewController {
            print("MenuViewController - Already on Device Management screen")
            return
        }

        // Check if we can get session data from DashboardViewController
        for viewController in navController.viewControllers {
            if let dashboardVC = viewController as? DashboardViewController {
                // Get session data from Dashboard and navigate
                print("MenuViewController - Found DashboardVC, calling navigateToDeviceManagement")
                dashboardVC.navigateToDeviceManagement()
                return
            }
        }

        // If no dashboard found, show alert
        print("MenuViewController - No DashboardViewController found in stack")
        let alert = UIAlertController(
            title: "Device Management",
            message: "Please login first to manage your devices.",
            preferredStyle: .alert
        )
        alert.addAction(UIAlertAction(title: "OK", style: .default))

        if let topVC = navController.viewControllers.last {
            topVC.present(alert, animated: true)
        }
    }

    private func navigateToUpdatePassword(using navController: UINavigationController) {
        print("MenuViewController - navigateToUpdatePassword called")

        // Check if already on update password screen
        if navController.viewControllers.last is UpdatePasswordViewController {
            print("MenuViewController - Already on Update Password screen")
            return
        }

        // Call initiateUpdateFlowForCredential API
        // This will trigger getPassword callback with challengeMode=2
        // AppCoordinator will then navigate to UpdatePasswordViewController
        print("MenuViewController - Calling initiateUpdateFlowForCredential")
        let error = RDNAService.shared.initiateUpdateFlowForCredential("Password")

        if error.longErrorCode == 0 {
            print("MenuViewController - InitiateUpdateFlowForCredential successful")
            print("MenuViewController - Waiting for getPassword callback with challengeMode=2")
            // SDK will trigger getPassword callback
            // AppCoordinator handles navigation to UpdatePasswordViewController
        } else {
            print("MenuViewController - InitiateUpdateFlowForCredential failed: \(error.errorString)")

            // Show error alert
            let alert = UIAlertController(
                title: "Update Password Error",
                message: error.errorString ?? "Failed to initiate password update flow",
                preferredStyle: .alert
            )
            alert.addAction(UIAlertAction(title: "OK", style: .default))

            if let topVC = navController.viewControllers.last {
                topVC.present(alert, animated: true)
            }
        }
    }

    private func confirmLogout(from presentingVC: UIViewController) {
        // Show confirmation alert
        let alert = UIAlertController(
            title: "Logout",
            message: "Are you sure you want to logout?",
            preferredStyle: .alert
        )

        alert.addAction(UIAlertAction(title: "Cancel", style: .cancel))
        alert.addAction(UIAlertAction(title: "Logout", style: .destructive) { _ in
            // Get navigation controller
            guard let navController = (presentingVC as? UINavigationController) ?? presentingVC.navigationController else {
                print("MenuViewController - No navigation controller found for logout")
                return
            }

            // Find DashboardViewController to get userID
            var userID: String?
            for viewController in navController.viewControllers {
                if let dashboardVC = viewController as? DashboardViewController {
                    // Access userID from DashboardViewController
                    userID = dashboardVC.getUserID()
                    break
                }
            }

            // Perform logout with proper API
            if let userID = userID {
                print("MenuViewController - Calling logOff with userID: \(userID)")
                let error = RDNAService.shared.logOff(userID)
                if error.longErrorCode != 0 {
                    print("MenuViewController - Error during logout: \(error.errorString)")
                }
            } else {
                print("MenuViewController - No userID found, calling resetAuthState")
                let error = RDNAService.shared.resetAuthState()
                if error.longErrorCode != 0 {
                    print("MenuViewController - Error during resetAuthState: \(error.errorString)")
                }
            }

        })

        presentingVC.present(alert, animated: true)
    }
}

// MARK: - Menu Cell

class MenuCell: UITableViewCell {

    private let iconLabel = UILabel()
    private let titleLabel = UILabel()
    private let subtitleLabel = UILabel()
    private let stackView = UIStackView()

    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        setupViews()
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
        setupViews()
    }

    private func setupViews() {
        // Icon
        iconLabel.translatesAutoresizingMaskIntoConstraints = false
        iconLabel.font = UIFont.systemFont(ofSize: 24)
        iconLabel.textAlignment = .center
        contentView.addSubview(iconLabel)

        // Stack view for title and subtitle
        stackView.axis = .vertical
        stackView.spacing = 2
        stackView.translatesAutoresizingMaskIntoConstraints = false
        contentView.addSubview(stackView)

        // Title
        titleLabel.font = UIFont.systemFont(ofSize: 16)
        titleLabel.textColor = UIColor(red: 0.172, green: 0.243, blue: 0.314, alpha: 1) // #2c3e50
        stackView.addArrangedSubview(titleLabel)

        // Subtitle
        subtitleLabel.font = UIFont.systemFont(ofSize: 13)
        subtitleLabel.textColor = UIColor.systemGray
        stackView.addArrangedSubview(subtitleLabel)

        // Constraints
        NSLayoutConstraint.activate([
            iconLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 20),
            iconLabel.centerYAnchor.constraint(equalTo: contentView.centerYAnchor),
            iconLabel.widthAnchor.constraint(equalToConstant: 40),
            iconLabel.heightAnchor.constraint(equalToConstant: 40),

            stackView.leadingAnchor.constraint(equalTo: iconLabel.trailingAnchor, constant: 16),
            stackView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -20),
            stackView.centerYAnchor.constraint(equalTo: contentView.centerYAnchor)
        ])

        // Background
        backgroundColor = .white
        selectionStyle = .default

        // Hover effect on selection
        let selectedView = UIView()
        selectedView.backgroundColor = UIColor(red: 0.129, green: 0.588, blue: 0.953, alpha: 0.1)
        selectedBackgroundView = selectedView
    }

    func configure(with menuItem: MenuViewController.MenuItem) {
        iconLabel.text = menuItem.icon
        titleLabel.text = menuItem.title

        // Show/hide subtitle based on availability
        if let subtitle = menuItem.subtitle {
            subtitleLabel.text = subtitle
            subtitleLabel.isHidden = false
        } else {
            subtitleLabel.text = nil
            subtitleLabel.isHidden = true
        }
    }
}

// MARK: - LanguagePickerDelegate

extension MenuViewController: LanguagePickerDelegate {

    func languagePickerDidSelectLanguage(_ language: Language) {
        print("MenuViewController - User selected language: \(language.displayText)")

        // AFTER SDK initialization: Call setSDKLanguage() API and await callback
        // SDK is already initialized, so dynamic language change works
        LanguageManager.shared.changeLanguage(language)

        // Note: Success/failure will be handled by notification observers
        // handleLanguageChange() will show the success alert with current language
        // handleLanguageChangeFailed() will show the error alert
    }

    func languagePickerDidCancel() {
        print("MenuViewController - User cancelled language selection")
    }
}
