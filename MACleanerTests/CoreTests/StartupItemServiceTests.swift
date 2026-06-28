import Foundation
import MACleanerCore
import XCTest

final class StartupItemServiceTests: XCTestCase {
    func testStartupItemServiceParsesLaunchAgentPlist() async throws {
        let fixture = try TemporaryFixture()
        defer { fixture.cleanup() }

        let plistURL = fixture.url.appendingPathComponent("com.example.agent.plist")
        let plist: [String: Any] = [
            "Label": "com.example.agent",
            "ProgramArguments": ["/usr/bin/true", "--flag"],
            "RunAtLoad": true,
            "KeepAlive": false
        ]
        let data = try PropertyListSerialization.data(fromPropertyList: plist, format: .xml, options: 0)
        try data.write(to: plistURL)

        let service = StartupItemService(roots: [(fixture.url, .launchAgent, true)])
        let items = await service.scanStartupItems()

        XCTAssertEqual(items.count, 1)
        XCTAssertEqual(items[0].label, "com.example.agent")
        XCTAssertEqual(items[0].command, "/usr/bin/true --flag")
        XCTAssertTrue(items[0].runAtLoad)
        XCTAssertFalse(items[0].keepAlive)
        XCTAssertTrue(items[0].isUserScoped)
    }
}
