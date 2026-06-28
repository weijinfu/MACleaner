import Foundation
import MACleanerCore
import XCTest

final class LoginItemServiceTests: XCTestCase {
    func testLoginItemServiceParsesLaunchAgentPlist() async throws {
        let fixture = try TemporaryFixture()
        defer { fixture.cleanup() }

        let plistURL = fixture.url.appendingPathComponent("com.example.login.plist")
        let plist: [String: Any] = [
            "Label": "com.example.login",
            "Program": "/usr/bin/true"
        ]
        let data = try PropertyListSerialization.data(fromPropertyList: plist, format: .xml, options: 0)
        try data.write(to: plistURL)

        let service = LoginItemService(roots: [(fixture.url, .launchAgent, true)])
        let items = await service.scanLoginItems()

        XCTAssertEqual(items.count, 1)
        XCTAssertEqual(items[0].name, "com.example.login")
        XCTAssertEqual(items[0].command, "/usr/bin/true")
        XCTAssertEqual(items[0].source, .launchAgent)
    }

    func testLoginItemServiceIncludesReadableManagedFileMarker() async throws {
        let fixture = try TemporaryFixture()
        defer { fixture.cleanup() }

        let managedFile = fixture.url.appendingPathComponent("backgrounditems.btm")
        try Data("opaque".utf8).write(to: managedFile)

        let service = LoginItemService(roots: [(managedFile, .backgroundItem, true)])
        let items = await service.scanLoginItems()

        XCTAssertEqual(items.count, 1)
        XCTAssertEqual(items[0].name, "backgrounditems")
        XCTAssertEqual(items[0].source, .backgroundItem)
    }
}
