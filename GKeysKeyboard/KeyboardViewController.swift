import UIKit
import KeyboardCore

/// Phase 0 minimal keyboard controller verifying pipeline, embedding, and textDocumentProxy input.
final class KeyboardViewController: UIInputViewController {
    private let processor = SimpleKeyProcessor()

    private let containerView: UIView = {
        let view = UIView()
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()

    private let statusLabel: UILabel = {
        let label = UILabel()
        label.translatesAutoresizingMaskIntoConstraints = false
        label.font = UIFont.systemFont(ofSize: 12, weight: .medium)
        label.textColor = .secondaryLabel
        label.textAlignment = .center
        return label
    }()

    private let primaryKeyButton: UIButton = {
        let button = UIButton(type: .system)
        button.translatesAutoresizingMaskIntoConstraints = false
        button.setTitle(KeyboardCoreInfo.phaseZeroKeyLabel, for: .normal)
        button.titleLabel?.font = UIFont.systemFont(ofSize: 24, weight: .medium)
        button.setTitleColor(.label, for: .normal)
        button.backgroundColor = .secondarySystemBackground
        button.layer.cornerRadius = 8
        button.layer.shadowColor = UIColor.black.cgColor
        button.layer.shadowOpacity = 0.15
        button.layer.shadowOffset = CGSize(width: 0, height: 1)
        button.layer.shadowRadius = 0.5
        button.accessibilityLabel = "Type letter g"
        return button
    }()

    private let globeButton: UIButton = {
        let button = UIButton(type: .system)
        button.translatesAutoresizingMaskIntoConstraints = false
        let image = UIImage(systemName: "globe")
        button.setImage(image, for: .normal)
        button.tintColor = .label
        button.backgroundColor = .tertiarySystemFill
        button.layer.cornerRadius = 8
        button.accessibilityLabel = "Next Keyboard"
        return button
    }()

    override func viewDidLoad() {
        super.viewDidLoad()
        configureUI()
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        updateInputModeSwitchVisibility()
    }

    override func textDidChange(_ textInput: UITextInput?) {
        super.textDidChange(textInput)
        updateInputModeSwitchVisibility()
    }

    private func configureUI() {
        view.backgroundColor = .systemGroupedBackground
        view.addSubview(containerView)
        containerView.addSubview(statusLabel)
        containerView.addSubview(primaryKeyButton)
        containerView.addSubview(globeButton)

        let bundleId = Bundle.main.bundleIdentifier ?? "unknown"
        statusLabel.text = "\(KeyboardCoreInfo.appDisplayName) Phase 0 (\(bundleId))"

        let heightConstraint = containerView.heightAnchor.constraint(equalToConstant: 216)
        heightConstraint.priority = UILayoutPriority(999)

        NSLayoutConstraint.activate([
            containerView.topAnchor.constraint(equalTo: view.topAnchor),
            containerView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            containerView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            containerView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            heightConstraint,

            statusLabel.topAnchor.constraint(equalTo: containerView.topAnchor, constant: 12),
            statusLabel.leadingAnchor.constraint(equalTo: containerView.leadingAnchor, constant: 16),
            statusLabel.trailingAnchor.constraint(equalTo: containerView.trailingAnchor, constant: -16),

            primaryKeyButton.centerXAnchor.constraint(equalTo: containerView.centerXAnchor),
            primaryKeyButton.centerYAnchor.constraint(equalTo: containerView.centerYAnchor),
            primaryKeyButton.widthAnchor.constraint(equalToConstant: 84),
            primaryKeyButton.heightAnchor.constraint(equalToConstant: 52),

            globeButton.leadingAnchor.constraint(equalTo: containerView.safeAreaLayoutGuide.leadingAnchor, constant: 12),
            globeButton.bottomAnchor.constraint(equalTo: containerView.safeAreaLayoutGuide.bottomAnchor, constant: -12),
            globeButton.widthAnchor.constraint(equalToConstant: 46),
            globeButton.heightAnchor.constraint(equalToConstant: 44)
        ])

        primaryKeyButton.addTarget(self, action: #selector(handlePrimaryKeyTap), for: .touchUpInside)
        globeButton.addTarget(self, action: #selector(handleInputModeList(from:with:)), for: .allTouchEvents)
        updateInputModeSwitchVisibility()
    }

    private func updateInputModeSwitchVisibility() {
        globeButton.isHidden = !needsInputModeSwitchKey
    }

    @objc private func handlePrimaryKeyTap() {
        guard let output = processor.outputText(for: .insertText(KeyboardCoreInfo.phaseZeroKeyOutput)) else {
            return
        }
        textDocumentProxy.insertText(output)
    }
}
