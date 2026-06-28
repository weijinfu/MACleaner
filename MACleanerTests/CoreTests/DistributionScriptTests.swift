import Foundation
import XCTest

final class DistributionScriptTests: XCTestCase {
    func testDistributionScriptsExistAndAreExecutable() throws {
        let root = URL(fileURLWithPath: FileManager.default.currentDirectoryPath)
        let scripts = [
            "script/stage_app_bundle.sh",
            "script/build_distribution.sh",
            "script/notarize_distribution.sh"
        ]

        for script in scripts {
            let url = root.appendingPathComponent(script)
            var isDirectory: ObjCBool = false
            XCTAssertTrue(FileManager.default.fileExists(atPath: url.path, isDirectory: &isDirectory))
            XCTAssertFalse(isDirectory.boolValue)
            XCTAssertTrue(FileManager.default.isExecutableFile(atPath: url.path))
        }
    }
}
