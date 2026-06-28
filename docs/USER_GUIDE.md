# MACleaner 使用文档

MACleaner 是一款原生 macOS 清理工具，用于查找应用残留、缓存、重复文件、大文件、启动项、登录项和开发工具缓存。应用的核心原则是安全优先：MACleaner 不会永久删除文件，所有清理操作都会先展示预览，并通过 macOS 废纸篓完成。

## 1. 系统要求

- macOS 14 或更新版本。
- 推荐使用非沙盒、Developer ID 签名和 notarized 的发布版本。
- 如需扫描完整磁盘、浏览器数据、部分系统日志、开发工具目录或系统级启动项，建议授予 Full Disk Access。

## 2. 安装与启动

### 从本地构建启动

开发构建可使用：

```bash
./script/build_and_run.sh
```

仅验证应用包是否可构建：

```bash
./script/build_and_run.sh --verify
```

### 构建发布包

本地生成 `.app` 和 `.dmg`：

```bash
./script/build_distribution.sh
```

如需 Developer ID 签名，先设置签名身份：

```bash
export MACLEANER_SIGN_IDENTITY="Developer ID Application: Your Name (TEAMID)"
./script/build_distribution.sh
```

如需 notarization，可在配置 notary profile 后运行：

```bash
./script/notarize_distribution.sh
```

## 3. 安全模型

MACleaner 的清理行为遵循以下规则：

- 扫描不会修改文件。
- 清理前始终展示待处理项目预览。
- 清理只会调用 macOS 的废纸篓机制。
- 不使用永久删除。
- 不自动清理任何项目。
- 每个项目移动到废纸篓后会展示成功或失败结果。

如果误操作，可打开废纸篓并将文件拖回原位置。注意：是否能完整恢复取决于废纸篓状态和 macOS 对原路径的访问权限。

## 4. Full Disk Access

macOS 会限制普通应用访问部分目录。缺少 Full Disk Access 时，MACleaner 仍会尽量扫描可访问位置，但可能出现跳过路径、扫描结果不完整或系统目录不可读。

建议授权的功能包括：

- Disk Analyzer
- Storage Visualization
- Duplicate Finder
- Cache Cleaner
- Developer Cleanup
- Package Cleanup
- Startup Items
- Login Items

打开授权位置：

1. 打开 System Settings。
2. 进入 Privacy & Security。
3. 进入 Full Disk Access。
4. 添加并启用 MACleaner。
5. 重新启动 MACleaner。

应用内的权限提示会打开对应的系统设置页面。某些 macOS 版本可能只会打开隐私设置总页，需要手动进入 Full Disk Access。

## 5. 主界面

主窗口使用原生 macOS 侧边栏布局。

侧边栏分为：

- Overview：系统概览。
- Cleaning：应用卸载、缓存清理、开发工具清理、包管理器清理。
- Storage：磁盘分析、存储可视化、大文件扫描、重复文件查找。
- System：启动项和登录项。

常用交互：

- 选择侧边栏功能进入对应模块。
- 使用表格多选项目。
- 右键项目打开上下文菜单。
- 使用 Reveal in Finder 在 Finder 中定位文件。
- 使用 Open / Preview 通过 macOS 默认应用打开文件或目录。
- 使用 Preview Trash 查看清理预览。

## 6. Dashboard

Dashboard 提供系统清理概览，包括：

- 已安装应用数量。
- 可回收缓存空间。
- 启动项数量。
- Full Disk Access 状态。
- 推荐下一步操作。

使用方式：

1. 打开 Dashboard。
2. 点击 Refresh 或按 `Command-R` 刷新。
3. 根据推荐项进入对应模块进一步检查。

Dashboard 不会执行清理操作，只用于汇总和导航。

## 7. Application Uninstaller

Application Uninstaller 用于扫描应用和相关文件。

扫描位置：

- `/Applications`
- `~/Applications`

显示信息：

- 图标。
- 应用名称。
- Bundle Identifier。
- 版本。
- 安装大小。
- 发布者或签名身份。
- 最近打开时间。

相关文件匹配位置：

- `~/Library/Caches`
- `~/Library/Application Support`
- `~/Library/Containers`
- `~/Library/Preferences`
- `~/Library/Logs`
- `~/Library/Saved Application State`

使用方式：

1. 打开 Application Uninstaller。
2. 点击 Scan Applications 或按 `Command-R`。
3. 在应用列表中选择一个应用。
4. 检查右侧或下方显示的相关文件。
5. 使用 Open / Preview 或 Reveal in Finder 确认文件。
6. 选择要清理的相关文件。
7. 点击 Trash Selected 或通过右键菜单选择 Preview Trash。
8. 在预览窗口确认后移动到废纸篓。

注意事项：

- Bundle Identifier 缺失的应用可能无法准确匹配相关文件。
- 发布者信息依赖代码签名，未签名应用会显示未知或有限信息。
- 最近打开时间由 macOS 元数据提供，可能不存在或不可靠。

## 8. Disk Analyzer

Disk Analyzer 用于递归分析目录空间占用。

统计内容：

- 逻辑大小。
- 实际分配大小。
- 文件数量。
- 文件夹数量。

使用方式：

1. 打开 Disk Analyzer。
2. 点击 Choose Folder 或按 `Command-O`。
3. 选择要分析的文件夹。
4. 等待扫描结果逐步出现。
5. 使用排序、过滤或搜索定位大目录。
6. 使用 Go Up 或 `Command-Left` 返回上级。
7. 扫描中可点击 Cancel 或按 `Esc` 取消。

适用场景：

- 找出 Home 目录中占用最大的文件夹。
- 对比逻辑大小和实际磁盘占用。
- 为后续 Storage Visualization 提供数据基础。

注意事项：

- 扫描大型目录需要时间。
- 无权限目录会被跳过并记录为扫描问题。
- 该模块只分析空间，不直接清理文件。

## 9. Storage Visualization

Storage Visualization 使用可视化方式展示目录占用比例，适合快速判断空间集中在哪些目录。

使用方式：

1. 打开 Storage Visualization。
2. 点击 Choose Folder 或按 `Command-O`。
3. 选择要可视化的目录。
4. 查看不同区域的相对大小。
5. 需要进一步检查时，可结合 Disk Analyzer 使用。
6. 扫描中可点击 Cancel 或按 `Esc` 取消。

注意事项：

- 可视化基于扫描树数据。
- 极深或极大的目录可能需要较长时间生成完整结果。
- 当前功能用于分析，不执行删除。

## 10. Large File Scanner

Large File Scanner 用于查找超过阈值的大文件。

默认阈值：

- 100 MB。

使用方式：

1. 打开 Large File Scanner。
2. 点击 Choose Folder 或按 `Command-O`。
3. 选择扫描目录。
4. 查看超过阈值的文件。
5. 使用 Open / Preview 检查文件内容。
6. 使用 Reveal in Finder 定位文件。
7. 选择确认不需要的文件。
8. 点击 Trash Selected 或按 `Delete`。
9. 在预览窗口确认后移动到废纸篓。

修改默认阈值：

1. 打开 Settings。
2. 进入 Scanning。
3. 调整 Large Files 默认阈值。

建议：

- 不要仅凭大小删除文件。
- 对 `.dmg`、`.zip`、视频、虚拟机镜像、Xcode archives 等文件先预览或定位确认。

## 11. Duplicate Finder

Duplicate Finder 用于找出重复文件。

检测管线：

1. 按文件大小分组。
2. 只对同大小候选文件计算 SHA256。
3. 对哈希相同的文件执行字节比较。
4. 输出重复文件组。

这种流程避免一开始就哈希所有文件，适合大数据集。

使用方式：

1. 打开 Duplicate Finder。
2. 点击 Choose Folder 或按 `Command-O`。
3. 选择扫描目录。
4. 等待重复组逐步出现。
5. 展开或查看每个重复组。
6. 点击 Select Duplicates 自动选择每组中除第一个以外的文件。
7. 手动调整选择，保留需要的副本。
8. 点击 Trash Selected 或按 `Delete`。
9. 在预览窗口确认后移动到废纸篓。

注意事项：

- MACleaner 不会自动决定保留哪一个文件。
- `Select Duplicates` 只是辅助选择，仍应人工检查。
- 网络盘、云同步目录和照片图库目录需要特别谨慎。

## 12. Cache Cleaner

Cache Cleaner 用于计算并清理常见缓存和日志。

支持范围：

- 用户缓存。
- Xcode DerivedData。
- Xcode Archives。
- Simulator caches。
- 浏览器缓存。
- 日志文件。

使用方式：

1. 打开 Cache Cleaner。
2. 点击 Scan Caches 或按 `Command-R`。
3. 查看各缓存位置、分类、大小和访问状态。
4. 选择要清理的项目。
5. 使用 Open / Preview 或 Reveal in Finder 检查。
6. 点击 Trash Selected 或按 `Delete`。
7. 在预览窗口确认后移动到废纸篓。

建议：

- 正在运行的应用可能会重新生成缓存。
- 清理浏览器缓存前建议关闭浏览器。
- 清理 Xcode 数据前建议关闭 Xcode、Simulator 和相关构建任务。

## 13. Developer Cleanup

Developer Cleanup 用于查找开发工具产生的可清理文件。

常见目标包括：

- Xcode DerivedData。
- Xcode Archives。
- Simulator 数据和缓存。
- SwiftPM 构建缓存。
- 其他开发工具缓存。

使用方式：

1. 打开 Developer Cleanup。
2. 点击 Scan 或按 `Command-R`。
3. 查看候选项、路径、分类和大小。
4. 使用 Reveal in Finder 定位确认。
5. 选择要清理的项目。
6. 点击 Trash Selected 或按 `Delete`。
7. 在预览窗口确认后移动到废纸篓。

注意事项：

- 删除 DerivedData 通常安全，但会导致下次构建重新生成索引和编译缓存。
- 删除 Archives 会影响 Xcode Organizer 中的归档记录。
- 删除 Simulator 数据可能影响模拟器状态和测试环境。

## 14. Package Cleanup

Package Cleanup 用于查找包管理器缓存和构建产物。

支持范围包括：

- Homebrew。
- npm。
- Yarn。
- pnpm。
- pip。
- Cargo。
- Gradle。
- Maven。

使用方式：

1. 打开 Package Cleanup。
2. 点击 Scan 或按 `Command-R`。
3. 查看包管理器缓存候选项。
4. 选择确认可清理的项目。
5. 点击 Trash Selected 或按 `Delete`。
6. 在预览窗口确认后移动到废纸篓。

建议：

- 清理包缓存后，后续安装依赖可能需要重新下载。
- 对离线开发环境或固定依赖缓存要谨慎。
- 不确定用途时先 Reveal in Finder 检查目录内容。

## 15. Startup Items

Startup Items 用于检查 LaunchAgents 和 LaunchDaemons plist 文件。

显示内容：

- Label。
- 类型。
- 用户或系统范围。
- Run At Load。
- Keep Alive。
- 命令路径。

使用方式：

1. 打开 Startup Items。
2. 点击 Scan Startup Items 或按 `Command-R`。
3. 查看启动项列表。
4. 使用 Open / Preview 检查 plist 内容。
5. 使用 Reveal in Finder 定位文件。
6. 对明确不需要的 plist，点击 Trash Selected Plists 或按 `Delete`。
7. 在预览窗口确认后移动到废纸篓。

注意事项：

- 系统级 LaunchDaemons 可能需要管理员权限或 Full Disk Access 才能读取。
- 删除 plist 可能改变应用或服务的自动启动行为。
- 对不熟悉的条目，建议先搜索 Label 或检查 ProgramArguments。

## 16. Login Items

Login Items 用于检查可读取的用户登录项和后台项文件。

macOS 对许多登录项使用受保护数据库管理，因此 MACleaner 只显示可读取的文件型条目，并提供打开 System Settings 的入口。

使用方式：

1. 打开 Login Items。
2. 点击 Scan Login Items 或按 `Command-R`。
3. 查看可读取条目。
4. 点击 Open System Settings 管理由 macOS 保护的登录项。
5. 对文件型条目，可使用 Open / Preview 或 Reveal in Finder 检查。
6. 确认后点击 Trash Selected Files 或按 `Delete`。
7. 在预览窗口确认后移动到废纸篓。

建议：

- 优先通过 System Settings 关闭应用登录启动。
- 只有明确知道来源的文件型条目才建议移到废纸篓。

## 17. 菜单栏监控

MACleaner 包含菜单栏入口，用于快速查看概览和进入主窗口。

可执行操作：

- 刷新菜单栏摘要。
- 打开主窗口。
- 打开 Full Disk Access 设置。
- 退出应用。

菜单栏监控适合快速查看当前可清理概况，但实际清理仍应回到主窗口完成预览和确认。

## 18. Settings

Settings 包含两类配置。

General：

- Interface language / 界面语言：在 English 和 简体中文之间切换。该设置会立即应用到主导航、Dashboard、模块标题摘要和 Settings。
- Require preview before moving files to Trash：移动到废纸篓前要求预览。
- Show Full Disk Access guidance：显示 Full Disk Access 指引。

Scanning：

- Large Files 默认阈值，单位为 MB。

建议保持清理预览开启。这是避免误操作的核心保护。

## 19. 快捷键

常用快捷键：

- `Command-R`：刷新或重新扫描当前支持该操作的页面。
- `Command-O`：选择扫描目录。
- `Command-Left`：Disk Analyzer 返回上一级。
- `Delete`：对已选项目发起清理预览。
- `Esc`：取消当前扫描或关闭取消型对话。
- `Command-Option-,`：打开设置。

快捷键是否生效取决于当前页面和焦点状态。

## 20. 扫描进度与取消

所有扫描任务都设计为异步运行，不应阻塞主界面。

扫描过程中可能显示：

- 当前路径。
- 已发现项目数量。
- 已处理项目数量。
- 已扫描字节数。
- 跳过路径或错误。

需要停止时，点击 Cancel 或按 `Esc`。取消后已展示的增量结果可能仍保留在当前页面，重新扫描会刷新结果。

## 21. 清理报告

确认移动到废纸篓后，MACleaner 会显示清理报告。

报告包含：

- 成功移动到废纸篓的项目。
- 失败项目。
- 每个失败项目的错误信息。

常见失败原因：

- 文件已被移动或删除。
- 文件正在被其他进程使用。
- 权限不足。
- 目标位于 macOS 保护目录。
- 废纸篓不可用或磁盘状态异常。

## 22. 常见问题

### 为什么扫描结果不完整？

最常见原因是权限不足。授予 Full Disk Access 并重启应用后重新扫描。

### 为什么某些文件不能移动到废纸篓？

可能是权限不足、文件被占用、路径已变化，或目标位于系统保护目录。使用 Reveal in Finder 检查位置，必要时关闭相关应用后重试。

### 清理缓存会不会破坏应用？

多数缓存会由应用重新生成，但可能导致首次启动变慢、重新登录、重新下载资源或重新编译。对浏览器、开发工具、模拟器数据应先确认。

### Duplicate Finder 会不会误判？

重复判断使用大小、SHA256 和字节比较。正常情况下只有内容完全相同才会归为重复。是否删除某个副本仍由用户决定。

### 可以恢复清理的文件吗？

MACleaner 只移动到废纸篓。只要废纸篓未清空，通常可以从废纸篓恢复。恢复结果受 macOS 权限和原路径状态影响。

### 为什么 Login Items 不能显示所有登录项？

macOS 将部分登录项放在受保护的系统数据库中。MACleaner 会显示可读取文件型条目，并提供打开 System Settings 的入口来管理 Apple 保护的项目。

## 23. 推荐使用流程

首次使用建议按以下顺序：

1. 打开 Dashboard 查看整体状态。
2. 授予 Full Disk Access 并重启应用。
3. 运行 Cache Cleaner，先清理明确可再生成的缓存。
4. 运行 Large File Scanner，检查大文件。
5. 运行 Disk Analyzer 或 Storage Visualization，定位空间集中目录。
6. 运行 Application Uninstaller，清理已卸载或不再使用应用的相关文件。
7. 运行 Duplicate Finder，谨慎处理重复文件。
8. 检查 Startup Items 和 Login Items，减少不必要的后台启动。

## 24. 不建议的操作

- 不要在不了解用途的情况下清理系统目录。
- 不要清理正在运行应用的数据目录。
- 不要批量删除云同步目录中的文件，除非确认同步影响。
- 不要清理当前项目正在使用的构建缓存，除非准备重新构建。
- 不要把废纸篓当作长期备份。

## 25. 维护与反馈

如果需要报告问题，请尽量提供：

- macOS 版本。
- MACleaner 构建方式或版本。
- 使用的功能模块。
- 授权 Full Disk Access 与否。
- 扫描路径。
- 清理报告中的错误信息。

不要在问题报告中包含敏感文件内容、私钥、令牌、浏览器 Cookie 或个人隐私路径截图。
