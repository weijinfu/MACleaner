# MACleaner

![MACleaner product poster](docs/assets/poster.png)

MACleaner is a native macOS 14+ cleaning utility built with Swift, SwiftUI, AppKit where needed, Swift Concurrency, Combine, and CryptoKit.

The app is designed around a safety-first rule: scan results are recommendations, and cleanup actions must always be reviewed before files are moved to the macOS Trash.

## Features

- Dashboard with disk usage, cleanup summary, and recommended actions
- Application uninstaller with bundle metadata and related file discovery
- Disk analyzer with recursive size aggregation
- Storage visualization based on disk scan data
- Large file scanner with configurable threshold
- Duplicate finder using size grouping, SHA256, and byte comparison
- Cache cleaner for user caches, logs, browser data, Xcode, simulator, and developer caches
- Developer and package manager cleanup
- Startup and login item inspection
- Menu bar monitor

## Safety

MACleaner does not permanently delete files.

- No automatic cleanup
- No `rm -rf`
- Preview before every cleanup
- Files are moved with `FileManager.trashItem`
- Per-item cleanup results are reported after each operation

Some scans require Full Disk Access for complete results. Without it, macOS may block protected locations and MACleaner will report skipped or limited paths.

## Build

Requirements:

- macOS 14 or newer
- Xcode or Xcode Command Line Tools
- Swift 5.10 toolchain

Run the app:

```bash
./script/build_and_run.sh
```

Verify launch:

```bash
./script/build_and_run.sh --verify
```

Run tests:

```bash
swift test
```

Build a release app and DMG:

```bash
./script/build_distribution.sh
```

## Project Structure

```text
MACleanerApp/      SwiftUI app, scenes, feature views, settings, app state
MACleanerCore/     Models, scan services, metadata, trash, permissions, hashing
MACleanerTests/    Unit and integration-style service tests
docs/              User guide and product assets
script/            Build, packaging, and notarization scripts
```

## Documentation

- [User Guide](docs/USER_GUIDE.md)

## Status

MACleaner is under active development. The current focus is a production-quality native macOS experience with safe cleanup workflows, cancellable scans, and maintainable service boundaries.
