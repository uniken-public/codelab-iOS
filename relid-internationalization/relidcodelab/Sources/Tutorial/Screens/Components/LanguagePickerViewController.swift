//
//  LanguagePickerViewController.swift
//  relidcodelab
//
//  Transformed from: reactnative/relid-internationalization/src/tutorial/screens/components/LanguageSelector.tsx
//  Purpose: Modal view controller for selecting language
//  Architecture: UITableView with delegate pattern for selection callback
//  UI: Storyboard-based with IBOutlets
//

import UIKit

/// Delegate protocol for language selection
protocol LanguagePickerDelegate: AnyObject {
    func languagePickerDidSelectLanguage(_ language: Language)
    func languagePickerDidCancel()
}

/// LanguagePickerViewController - Modal language selector
/// Transformed from React Native LanguageSelector component
class LanguagePickerViewController: UIViewController {

    // MARK: - IBOutlets

    @IBOutlet weak var headerLabel: UILabel!
    @IBOutlet weak var closeButton: UIButton!
    @IBOutlet weak var tableView: UITableView!

    // MARK: - Properties

    weak var delegate: LanguagePickerDelegate?

    private var languages: [Language] = []
    private var currentLanguage: Language

    // MARK: - Initialization

    /// Initialize with languages and current language
    /// Call this after loading from storyboard using configure()
    required init?(coder: NSCoder) {
        // Set default values (will be configured later)
        self.languages = LanguageManager.shared.supportedLanguages
        self.currentLanguage = LanguageManager.shared.currentLanguage
        super.init(coder: coder)
    }

    /// Configure the view controller with specific languages
    /// Call this after instantiating from storyboard
    func configure(languages: [Language], currentLanguage: Language) {
        self.languages = languages
        self.currentLanguage = currentLanguage

        // Reload table if already loaded
        if isViewLoaded {
            tableView.reloadData()
        }
    }

    // MARK: - Lifecycle

    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()

        // Register for language changes
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(handleLanguageChange),
            name: LanguageManager.languageDidChangeNotification,
            object: nil
        )
    }

    deinit {
        NotificationCenter.default.removeObserver(self)
    }

    // MARK: - Setup

    private func setupUI() {
        // TableView setup
        tableView.delegate = self
        tableView.dataSource = self
        tableView.register(LanguageCell.self, forCellReuseIdentifier: LanguageCell.identifier)
        tableView.separatorStyle = .singleLine
        tableView.rowHeight = 60
    }

    // MARK: - Actions

    @IBAction func closeButtonTapped(_ sender: UIButton) {
        delegate?.languagePickerDidCancel()
        dismiss(animated: true, completion: nil)
    }

    @objc private func handleLanguageChange(_ notification: Notification) {
        // Update current language from LanguageManager
        if let userInfo = notification.userInfo,
           let newLanguage = userInfo["currentLanguage"] as? Language {
            currentLanguage = newLanguage
            tableView.reloadData()
        }
    }
}

// MARK: - UITableViewDataSource

extension LanguagePickerViewController: UITableViewDataSource {

    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return languages.count
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        guard let cell = tableView.dequeueReusableCell(withIdentifier: LanguageCell.identifier, for: indexPath) as? LanguageCell else {
            return UITableViewCell()
        }

        let language = languages[indexPath.row]
        let isSelected = language.lang == currentLanguage.lang

        cell.configure(with: language, isSelected: isSelected)

        return cell
    }
}

// MARK: - UITableViewDelegate

extension LanguagePickerViewController: UITableViewDelegate {

    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)

        let selectedLanguage = languages[indexPath.row]

        // Don't change if already selected
        guard selectedLanguage.lang != currentLanguage.lang else {
            print("LanguagePickerViewController - Language already selected: \(selectedLanguage.displayText)")
            return
        }

        print("LanguagePickerViewController - Selected language: \(selectedLanguage.displayText)")

        // Notify delegate
        delegate?.languagePickerDidSelectLanguage(selectedLanguage)

        // Dismiss modal
        dismiss(animated: true, completion: nil)
    }
}

// MARK: - LanguageCell

/// Custom table view cell for displaying language with native name
class LanguageCell: UITableViewCell {

    static let identifier = "LanguageCell"

    // MARK: - UI Elements

    private let displayNameLabel = UILabel()
    private let nativeNameLabel = UILabel()
    private let checkmarkImageView = UIImageView()

    // MARK: - Initialization

    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        setupUI()
        setupConstraints()
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    // MARK: - Setup

    private func setupUI() {
        // Display Name Label (English)
        displayNameLabel.font = .systemFont(ofSize: 16, weight: .medium)
        displayNameLabel.textColor = .label
        displayNameLabel.translatesAutoresizingMaskIntoConstraints = false
        contentView.addSubview(displayNameLabel)

        // Native Name Label (Native script)
        nativeNameLabel.font = .systemFont(ofSize: 14, weight: .regular)
        nativeNameLabel.textColor = .secondaryLabel
        nativeNameLabel.translatesAutoresizingMaskIntoConstraints = false
        contentView.addSubview(nativeNameLabel)

        // Checkmark Image
        checkmarkImageView.image = UIImage(systemName: "checkmark.circle.fill")
        checkmarkImageView.tintColor = .systemBlue
        checkmarkImageView.contentMode = .scaleAspectFit
        checkmarkImageView.translatesAutoresizingMaskIntoConstraints = false
        contentView.addSubview(checkmarkImageView)
    }

    private func setupConstraints() {
        NSLayoutConstraint.activate([
            // Display Name Label
            displayNameLabel.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 10),
            displayNameLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 20),
            displayNameLabel.trailingAnchor.constraint(equalTo: checkmarkImageView.leadingAnchor, constant: -10),

            // Native Name Label
            nativeNameLabel.topAnchor.constraint(equalTo: displayNameLabel.bottomAnchor, constant: 4),
            nativeNameLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 20),
            nativeNameLabel.trailingAnchor.constraint(equalTo: checkmarkImageView.leadingAnchor, constant: -10),
            nativeNameLabel.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -10),

            // Checkmark Image
            checkmarkImageView.centerYAnchor.constraint(equalTo: contentView.centerYAnchor),
            checkmarkImageView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -20),
            checkmarkImageView.widthAnchor.constraint(equalToConstant: 24),
            checkmarkImageView.heightAnchor.constraint(equalToConstant: 24)
        ])
    }

    // MARK: - Configuration

    func configure(with language: Language, isSelected: Bool) {
        displayNameLabel.text = language.displayText
        nativeNameLabel.text = language.nativeName
        checkmarkImageView.isHidden = !isSelected

        // Keep all text left-aligned for consistent layout
        displayNameLabel.textAlignment = .left
        nativeNameLabel.textAlignment = .left
    }

    override func prepareForReuse() {
        super.prepareForReuse()
        displayNameLabel.text = nil
        nativeNameLabel.text = nil
        checkmarkImageView.isHidden = true
    }
}
