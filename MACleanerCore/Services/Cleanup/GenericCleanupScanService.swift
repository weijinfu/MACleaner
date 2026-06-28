import Foundation

public protocol CleanupLocationProviding: Sendable {
    func cleanupLocations() -> [CleanupLocation]
}

public protocol CleanupScanServicing: Sendable {
    func scanCleanupItems() async -> [CleanupItem]
}

public final class GenericCleanupScanService: CleanupScanServicing, @unchecked Sendable {
    private let locationProvider: any CleanupLocationProviding
    private let sizingService: any FileSizingServicing
    private let fileManager: FileManager

    public init(
        locationProvider: any CleanupLocationProviding,
        sizingService: any FileSizingServicing = FileSizingService(),
        fileManager: FileManager = .default
    ) {
        self.locationProvider = locationProvider
        self.sizingService = sizingService
        self.fileManager = fileManager
    }

    public func scanCleanupItems() async -> [CleanupItem] {
        var items: [CleanupItem] = []

        for location in locationProvider.cleanupLocations() where fileManager.fileExists(atPath: location.url.path) {
            if location.isBroadContainer {
                let children = (try? fileManager.contentsOfDirectory(
                    at: location.url,
                    includingPropertiesForKeys: [.isDirectoryKey, .fileSizeKey],
                    options: [.skipsHiddenFiles]
                )) ?? []

                for child in children {
                    let size = await sizingService.sizeOfItem(at: child)
                    guard size > 0 else { continue }
                    items.append(CleanupItem(name: child.lastPathComponent, category: location.name, url: child, size: size))
                }
            } else {
                let size = await sizingService.sizeOfItem(at: location.url)
                guard size > 0 else { continue }
                items.append(CleanupItem(name: location.name, category: location.category, url: location.url, size: size))
            }
        }

        return items.sorted { $0.size > $1.size }
    }
}

public final class DeveloperCleanupLocationProvider: CleanupLocationProviding, @unchecked Sendable {
    private let fileManager: FileManager

    public init(fileManager: FileManager = .default) {
        self.fileManager = fileManager
    }

    public func cleanupLocations() -> [CleanupLocation] {
        let library = fileManager.homeDirectoryForCurrentUser.appendingPathComponent("Library", isDirectory: true)
        let developer = library.appendingPathComponent("Developer", isDirectory: true)
        let xcode = developer.appendingPathComponent("Xcode", isDirectory: true)

        return [
            CleanupLocation(id: "xcode-derived-data", name: "Xcode DerivedData", category: "Developer", url: xcode.appendingPathComponent("DerivedData", isDirectory: true)),
            CleanupLocation(id: "xcode-archives", name: "Xcode Archives", category: "Developer", url: xcode.appendingPathComponent("Archives", isDirectory: true)),
            CleanupLocation(id: "xcode-device-support", name: "Xcode DeviceSupport", category: "Developer", url: xcode.appendingPathComponent("iOS DeviceSupport", isDirectory: true)),
            CleanupLocation(id: "xcode-user-data-previews", name: "Xcode Previews", category: "Developer", url: xcode.appendingPathComponent("UserData/Previews", isDirectory: true)),
            CleanupLocation(id: "simulator-devices", name: "Simulator Devices", category: "Developer", url: developer.appendingPathComponent("CoreSimulator/Devices", isDirectory: true)),
            CleanupLocation(id: "swiftpm-cache", name: "SwiftPM Cache", category: "Developer", url: library.appendingPathComponent("Caches/org.swift.swiftpm", isDirectory: true))
        ]
    }
}

public final class PackageManagerCleanupLocationProvider: CleanupLocationProviding, @unchecked Sendable {
    private let fileManager: FileManager

    public init(fileManager: FileManager = .default) {
        self.fileManager = fileManager
    }

    public func cleanupLocations() -> [CleanupLocation] {
        let home = fileManager.homeDirectoryForCurrentUser
        let library = home.appendingPathComponent("Library", isDirectory: true)

        return [
            CleanupLocation(id: "homebrew-cache", name: "Homebrew Cache", category: "Package Managers", url: library.appendingPathComponent("Caches/Homebrew", isDirectory: true)),
            CleanupLocation(id: "npm-cache", name: "npm Cache", category: "Package Managers", url: home.appendingPathComponent(".npm", isDirectory: true)),
            CleanupLocation(id: "yarn-cache", name: "Yarn Cache", category: "Package Managers", url: library.appendingPathComponent("Caches/Yarn", isDirectory: true)),
            CleanupLocation(id: "pnpm-store", name: "pnpm Store", category: "Package Managers", url: library.appendingPathComponent("pnpm/store", isDirectory: true)),
            CleanupLocation(id: "pip-cache", name: "pip Cache", category: "Package Managers", url: library.appendingPathComponent("Caches/pip", isDirectory: true)),
            CleanupLocation(id: "cargo-cache", name: "Cargo Registry Cache", category: "Package Managers", url: home.appendingPathComponent(".cargo/registry/cache", isDirectory: true)),
            CleanupLocation(id: "gradle-cache", name: "Gradle Cache", category: "Package Managers", url: home.appendingPathComponent(".gradle/caches", isDirectory: true)),
            CleanupLocation(id: "maven-cache", name: "Maven Repository", category: "Package Managers", url: home.appendingPathComponent(".m2/repository", isDirectory: true))
        ]
    }
}
