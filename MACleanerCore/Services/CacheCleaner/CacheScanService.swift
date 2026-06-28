import Foundation

public protocol CacheLocationProviding: Sendable {
    func cacheLocations() -> [CacheLocation]
}

public protocol CacheScanServicing: Sendable {
    func scanCaches() async -> [CacheItem]
}

public final class DefaultCacheLocationProvider: CacheLocationProviding, @unchecked Sendable {
    private let fileManager: FileManager

    public init(fileManager: FileManager = .default) {
        self.fileManager = fileManager
    }

    public func cacheLocations() -> [CacheLocation] {
        let home = fileManager.homeDirectoryForCurrentUser
        let library = home.appendingPathComponent("Library", isDirectory: true)
        let xcode = library.appendingPathComponent("Developer/Xcode", isDirectory: true)
        let developerCoreSimulator = library.appendingPathComponent("Developer/CoreSimulator", isDirectory: true)
        let applicationSupport = library.appendingPathComponent("Application Support", isDirectory: true)
        var locations: [CacheLocation] = [
            CacheLocation(id: "user-caches", name: "User Caches", category: "User", url: library.appendingPathComponent("Caches", isDirectory: true), requiresFullDiskAccess: false),
            CacheLocation(id: "logs", name: "Log Files", category: "User", url: library.appendingPathComponent("Logs", isDirectory: true), requiresFullDiskAccess: false),
            CacheLocation(id: "xcode-derived-data", name: "Xcode DerivedData", category: "Developer", url: xcode.appendingPathComponent("DerivedData", isDirectory: true), requiresFullDiskAccess: false),
            CacheLocation(id: "xcode-archives", name: "Xcode Archives", category: "Developer", url: xcode.appendingPathComponent("Archives", isDirectory: true), requiresFullDiskAccess: false),
            CacheLocation(id: "simulator-shared-caches", name: "Simulator Shared Caches", category: "Developer", url: developerCoreSimulator.appendingPathComponent("Caches", isDirectory: true), requiresFullDiskAccess: false),
            CacheLocation(id: "safari-caches", name: "Safari Caches", category: "Browsers", url: library.appendingPathComponent("Containers/com.apple.Safari/Data/Library/Caches", isDirectory: true), requiresFullDiskAccess: true),
            CacheLocation(id: "chrome-caches", name: "Chrome Caches", category: "Browsers", url: library.appendingPathComponent("Caches/Google/Chrome", isDirectory: true), requiresFullDiskAccess: false),
            CacheLocation(id: "chrome-service-worker", name: "Chrome Service Workers", category: "Browsers", url: applicationSupport.appendingPathComponent("Google/Chrome/Default/Service Worker/CacheStorage", isDirectory: true), requiresFullDiskAccess: false),
            CacheLocation(id: "edge-caches", name: "Microsoft Edge Caches", category: "Browsers", url: library.appendingPathComponent("Caches/Microsoft Edge", isDirectory: true), requiresFullDiskAccess: false),
            CacheLocation(id: "brave-caches", name: "Brave Caches", category: "Browsers", url: library.appendingPathComponent("Caches/BraveSoftware/Brave-Browser", isDirectory: true), requiresFullDiskAccess: false),
            CacheLocation(id: "firefox-caches", name: "Firefox Caches", category: "Browsers", url: library.appendingPathComponent("Caches/Firefox", isDirectory: true), requiresFullDiskAccess: false),
            CacheLocation(id: "mozilla-caches", name: "Mozilla Caches", category: "Browsers", url: library.appendingPathComponent("Caches/Mozilla", isDirectory: true), requiresFullDiskAccess: false)
        ]

        let simulatorDevices = developerCoreSimulator.appendingPathComponent("Devices", isDirectory: true)
        if let deviceURLs = try? fileManager.contentsOfDirectory(at: simulatorDevices, includingPropertiesForKeys: nil) {
            for deviceURL in deviceURLs {
                let cachesURL = deviceURL.appendingPathComponent("data/Library/Caches", isDirectory: true)
                locations.append(CacheLocation(
                    id: "simulator-device-\(deviceURL.lastPathComponent)",
                    name: "Simulator \(deviceURL.lastPathComponent) Caches",
                    category: "Developer",
                    url: cachesURL,
                    requiresFullDiskAccess: false
                ))
            }
        }

        return locations
    }
}

public final class CacheScanService: CacheScanServicing, @unchecked Sendable {
    private let locationProvider: any CacheLocationProviding
    private let sizingService: any FileSizingServicing
    private let fileManager: FileManager

    public init(
        locationProvider: any CacheLocationProviding = DefaultCacheLocationProvider(),
        sizingService: any FileSizingServicing = FileSizingService(),
        fileManager: FileManager = .default
    ) {
        self.locationProvider = locationProvider
        self.sizingService = sizingService
        self.fileManager = fileManager
    }

    public func scanCaches() async -> [CacheItem] {
        var items: [CacheItem] = []

        for location in locationProvider.cacheLocations() {
            guard fileManager.fileExists(atPath: location.url.path) else {
                continue
            }
            let childURLs = (try? fileManager.contentsOfDirectory(
                at: location.url,
                includingPropertiesForKeys: [.isDirectoryKey, .fileSizeKey],
                options: [.skipsHiddenFiles]
            )) ?? []

            for childURL in childURLs {
                let size = await sizingService.sizeOfItem(at: childURL)
                guard size > 0 else { continue }
                items.append(CacheItem(
                    name: childURL.lastPathComponent,
                    category: location.name,
                    url: childURL,
                    size: size,
                    requiresFullDiskAccess: location.requiresFullDiskAccess
                ))
            }
        }

        return items.sorted { $0.size > $1.size }
    }
}
