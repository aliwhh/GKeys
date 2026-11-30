import Foundation

/// Core metadata and Phase 0 placeholder action used by both host app and keyboard extension.
public enum KeyboardCoreInfo {
    public static let appDisplayName: String = "GKeys"
    public static let coreVersion: String = "0.1.0"
    public static let phaseZeroKeyLabel: String = "G"
    public static let phaseZeroKeyOutput: String = "g"
}

/// Minimal key output model for Phase 0 pipeline verification.
public enum SimpleKeyAction: Equatable, Sendable {
    case insertText(String)
    case deleteBackward
}

public struct SimpleKeyProcessor {
    public init() {}

    public func outputText(for action: SimpleKeyAction) -> String? {
        switch action {
        case .insertText(let text):
            return text
        case .deleteBackward:
            return nil
        }
    }
}
