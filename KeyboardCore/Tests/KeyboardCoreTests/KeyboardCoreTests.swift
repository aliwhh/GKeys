import XCTest
@testable import KeyboardCore

final class KeyboardCoreTests: XCTestCase {
    func testCoreMetadata() {
        XCTAssertEqual(KeyboardCoreInfo.appDisplayName, "GKeys")
        XCTAssertEqual(KeyboardCoreInfo.phaseZeroKeyOutput, "g")
    }

    func testSimpleKeyProcessor() {
        let processor = SimpleKeyProcessor()
        XCTAssertEqual(processor.outputText(for: .insertText("g")), "g")
        XCTAssertNil(processor.outputText(for: .deleteBackward))
    }
}
