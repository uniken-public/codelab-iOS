//
//  RenameDeviceViewController.swift
//  relidcodelab
//
//  Transformed from: RenameDeviceDialog.tsx
//  Purpose: Modal dialog for renaming devices with validation
//  Architecture: Storyboard-based UIViewController
//

import UIKit

/// Rename Device Modal - Allows user to rename a device with validation
class RenameDeviceViewController: UIViewController {

    // MARK: - IBOutlets

    @IBOutlet weak var overlayView: UIView!
    @IBOutlet weak var dialogContainer: UIView!
    @IBOutlet weak var titleLabel: UILabel!
    @IBOutlet weak var currentNameLabel: UILabel!
    @IBOutlet weak var currentNameValueLabel: UILabel!
    @IBOutlet weak var newNameLabel: UILabel!
    @IBOutlet weak var newNameTextField: UITextField!
    @IBOutlet weak var errorLabel: UILabel!
    @IBOutlet weak var cancelButton: UIButton!
    @IBOutlet weak var renameButton: UIButton!

    // MARK: - Properties

    var currentDeviceName: String = ""
    var onSubmit: ((String) -> Void)?
    var onCancel: (() -> Void)?

    private var errorMessage: String? {
        didSet {
            errorLabel.text = errorMessage
            errorLabel.isHidden = errorMessage == nil
        }
    }

    // MARK: - Lifecycle

    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        setupActions()

        // Set initial values
        currentNameValueLabel.text = currentDeviceName
        newNameTextField.text = currentDeviceName
    }

    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        newNameTextField.becomeFirstResponder()
    }

    // MARK: - Setup

    private func setupUI() {
        // View controller background (clear for modal overlay effect)
        view.backgroundColor = .clear

        // Overlay styling
        overlayView.backgroundColor = UIColor.black.withAlphaComponent(0.5)

        // Dialog container styling
        dialogContainer.backgroundColor = .white
        dialogContainer.layer.cornerRadius = 12
        dialogContainer.layer.masksToBounds = true

        // Title styling
        titleLabel.text = "Rename Device"
        titleLabel.font = UIFont.systemFont(ofSize: 18, weight: .bold)
        titleLabel.textColor = UIColor(hex: "#2c3e50")
        titleLabel.textAlignment = .center

        // Current name label styling
        currentNameLabel.text = "Current Name:"
        currentNameLabel.font = UIFont.systemFont(ofSize: 14, weight: .semibold)
        currentNameLabel.textColor = UIColor(hex: "#7f8c8d")

        // Current name value styling
        currentNameValueLabel.font = UIFont.systemFont(ofSize: 16, weight: .medium)
        currentNameValueLabel.textColor = UIColor(hex: "#2c3e50")
        currentNameValueLabel.numberOfLines = 0

        // New name label styling
        newNameLabel.text = "New Name:"
        newNameLabel.font = UIFont.systemFont(ofSize: 14, weight: .semibold)
        newNameLabel.textColor = UIColor(hex: "#2c3e50")

        // Text field styling
        newNameTextField.placeholder = "Enter new device name"
        newNameTextField.font = UIFont.systemFont(ofSize: 16)
        newNameTextField.textColor = UIColor(hex: "#2c3e50")
        newNameTextField.backgroundColor = UIColor(hex: "#f8f9fa")
        newNameTextField.layer.borderColor = UIColor(hex: "#e0e0e0")?.cgColor
        newNameTextField.layer.borderWidth = 1
        newNameTextField.layer.cornerRadius = 8
        newNameTextField.autocapitalizationType = .words
        newNameTextField.autocorrectionType = .no

        // Add padding to text field
        let paddingView = UIView(frame: CGRect(x: 0, y: 0, width: 12, height: 0))
        newNameTextField.leftView = paddingView
        newNameTextField.leftViewMode = .always
        let rightPaddingView = UIView(frame: CGRect(x: 0, y: 0, width: 12, height: 0))
        newNameTextField.rightView = rightPaddingView
        newNameTextField.rightViewMode = .always

        // Error label styling
        errorLabel.font = UIFont.systemFont(ofSize: 12, weight: .regular)
        errorLabel.textColor = UIColor(hex: "#e74c3c")
        errorLabel.numberOfLines = 0
        errorLabel.isHidden = true

        // Cancel button styling
        cancelButton.setTitle("Cancel", for: .normal)
        cancelButton.titleLabel?.font = UIFont.systemFont(ofSize: 16, weight: .semibold)
        cancelButton.setTitleColor(UIColor(hex: "#7f8c8d"), for: .normal)
        cancelButton.backgroundColor = UIColor(hex: "#f8f9fa")
        cancelButton.layer.cornerRadius = 8

        // Rename button styling
        renameButton.setTitle("Rename", for: .normal)
        renameButton.titleLabel?.font = UIFont.systemFont(ofSize: 16, weight: .semibold)
        renameButton.setTitleColor(.white, for: .normal)
        renameButton.setTitleColor(.white, for: .disabled)
        renameButton.backgroundColor = UIColor(hex: "#007AFF")
        renameButton.layer.cornerRadius = 8
    }

    private func setupActions() {
        cancelButton.addTarget(self, action: #selector(cancelTapped), for: .touchUpInside)
        renameButton.addTarget(self, action: #selector(renameTapped), for: .touchUpInside)
        newNameTextField.addTarget(self, action: #selector(textFieldChanged), for: .editingChanged)
    }

    // MARK: - Actions

    @IBAction func cancelTapped(_ sender: UIButton) {
        newNameTextField.resignFirstResponder()
        dismiss(animated: true) {
            self.onCancel?()
        }
    }

    @IBAction func renameTapped(_ sender: UIButton) {
        guard let newName = newNameTextField.text?.trimmingCharacters(in: .whitespacesAndNewlines) else {
            return
        }

        // Validate input
        if newName.isEmpty {
            errorMessage = "Device name cannot be empty"
            newNameTextField.layer.borderColor = UIColor(hex: "#e74c3c")?.cgColor
            return
        }

        if newName == currentDeviceName {
            errorMessage = "New name must be different from current name"
            newNameTextField.layer.borderColor = UIColor(hex: "#e74c3c")?.cgColor
            return
        }

        if newName.count < 3 {
            errorMessage = "Device name must be at least 3 characters"
            newNameTextField.layer.borderColor = UIColor(hex: "#e74c3c")?.cgColor
            return
        }

        if newName.count > 50 {
            errorMessage = "Device name must be less than 50 characters"
            newNameTextField.layer.borderColor = UIColor(hex: "#e74c3c")?.cgColor
            return
        }

        // Valid input - submit
        newNameTextField.resignFirstResponder()
        dismiss(animated: true) {
            self.onSubmit?(newName)
        }
    }

    @objc private func textFieldChanged() {
        // Clear error on text change
        errorMessage = nil
        newNameTextField.layer.borderColor = UIColor(hex: "#e0e0e0")?.cgColor
    }
}
