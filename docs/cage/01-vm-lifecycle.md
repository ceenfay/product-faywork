# 虚拟机、资源与生命周期

[对比目录与版本](README.md) · [环境隔离](02-isolation.md) · [架构](05-architecture.md)

**两边都能同时运行多台本地 VM。** FayWork 在一个窗口管理多台 VM。Cage 每份配置对应一个本地环境，使用不同的 `CLAUDE_CAGE_CONFIG` 路径可以同时打开多个工作台。比较时要区分“换项目”和“换虚拟机”。

## 从第一次打开到再次使用

| 操作 | FayWork | Claude-Cage |
| --- | --- | --- |
| 第一次打开 | 直接进入默认工作台，本机可用。用户创建 VM 时才准备引擎和镜像 | 本地模式先完成账户、代理和环境安装引导。云端模式可单独使用服务器容器 |
| 创建与下载 | 校验引擎及 Debian 13 镜像，下载中断后可重试，下载源支持时可续传。创建期间可回到原工作台 | 校验 Debian 13 镜像，安装开发工具和浏览器。中断后可在原安装记录上继续 |
| 调整资源 | 新建时设 CPU、内存、磁盘容量。现有管理界面未提供创建后扩容入口 | 支持自动或手动配置 CPU、内存上限，保存后下次启动生效。可选择环境存储盘 |
| 同时处理两个项目 | 可在同一 VM 内开多个项目，也可分别放入两台 VM | 同一配置里的项目共用系统、工具和文件。需要独立系统时使用另一份配置 |
| 切换或隐藏 | 底栏切换当前查看环境，后台 VM、任务和工作台保持连接。停止某台 VM 需单独操作 | 隐藏窗口或锁定后后台任务可继续，退出时可选择保留环境。不同本机配置各有工作台 |
| 中断与重试 | 创建或启动可取消，已生成的磁盘可保留。重开时检查实际状态，未完成的操作可按原环境 ID 重试 | 可继续安装、重启或恢复存储。盘未接回或迁移未完成时提供恢复入口 |
| 停止、删除与升级 | 停止保留磁盘，删除会清理所属磁盘、配置和浏览器数据。重开 App 回到默认工作台 | 停止结束运行中的终端，持久文件保留。重置并重建 VM 会清除盘内文件和登录。应用更新和卸载保留个人数据，另有迁盘和备份说明 |

**停止后仍有文件，不代表进程还在运行。** 两端都应分别检查任务是否存活、文件是否仍在、工作台能否重连。FayWork 的本机、WSL、普通 SSH 设置仍沿用 Antumi 的重启流程，和底栏切换 VM 是两项操作。

## 宿主与虚拟化

| 宿主 | FayWork | Claude-Cage |
| --- | --- | --- |
| Apple Silicon Mac | Lima 调用 Apple Virtualization.framework（VZ），Debian ARM64 | 使用系统虚拟化能力，Debian ARM64 |
| Intel Mac | 同样使用 VZ，Debian x86_64 | 随附 QEMU，使用 Hypervisor.framework 加速 |
| Windows x64 | 需要 Windows 虚拟机监控程序平台（WHP）、OpenSSH 和 tar，首次使用下载并校验私有 QEMU | 需要 WHP，使用 QEMU。两个产品当前均未支持 Windows ARM64 |
| Linux | x64 和 ARM64 有运行时适配，需对应的 QEMU。当前桌面发布及双 VM 实测覆盖 x64 | x86_64 要求 KVM 与设备访问权限，指南另列 ARM64 源码构建条件 |

## Mac 首次打开与签名

FayWork 的[预发布流程](https://github.com/ceenfay/product-faywork-app/blob/cd1845665ef6f02138afb13f640808ebaca60243/FAYWORK.md#L68-L77)给两个架构的 App 使用临时签名，未经 Apple 公证。v0.23.2.3 在 Intel Mac 上出现过浏览器下载后首次打开被 Gatekeeper 拦截的情况，安装包摘要和应用文件均与发布版一致。测试环境能启动 App，仍需单独验证用户下载后的首次打开。

Cage 的 [Apple Silicon](https://github.com/Lee-xeo/Claude-Cage/blob/cbdfc3c3dc8941629ca1637ecaea9d8dc1bf0024/.github/workflows/macos-build.yml#L124-L163) 和 [Intel](https://github.com/Lee-xeo/Claude-Cage/blob/cbdfc3c3dc8941629ca1637ecaea9d8dc1bf0024/.github/workflows/macos-intel-build.yml#L184-L226) 工作流允许手动选择签名、公证和验证。此处核对了工作流，具体安装包是否已公证仍需按发布文件验证。

## 已验证到哪一步

FayWork 此前在 Intel Mac、Apple Silicon、Linux x64 和 Windows x64 上做过双 VM 验收。Windows 在非交互式的 Session 0 中运行。本次预发布版还在 Intel Mac 上验证了旧 VM 升级后保留 ID、自定义名称和工作台数据。该升级结果不能代替其他平台的同版本升级测试。

- FayWork 的[环境操作](https://github.com/ceenfay/product-faywork-app/blob/cd1845665ef6f02138afb13f640808ebaca60243/docs/FAYWORK-ENVIRONMENTS.md)、[平台与驱动选择](https://github.com/ceenfay/product-faywork-app/blob/cd1845665ef6f02138afb13f640808ebaca60243/packages/desktop/src/main/faywork/environment-resources.ts)、[管理命令](https://github.com/ceenfay/product-faywork-app/blob/cd1845665ef6f02138afb13f640808ebaca60243/packages/desktop/src/shared/faywork-environments.ts)和[跨平台验收](../../README.md#验收进度)。
- Cage 的[系统要求](https://github.com/Lee-xeo/Claude-Cage/blob/cbdfc3c3dc8941629ca1637ecaea9d8dc1bf0024/docs/guide/guest-systems.md)、[多配置并行](https://github.com/Lee-xeo/Claude-Cage/blob/cbdfc3c3dc8941629ca1637ecaea9d8dc1bf0024/docs/guide/workbench.md#L95-L120)、[关闭与停止](https://github.com/Lee-xeo/Claude-Cage/blob/cbdfc3c3dc8941629ca1637ecaea9d8dc1bf0024/docs/guide/workbench.md#L312-L323)、[停止与重建](https://github.com/Lee-xeo/Claude-Cage/blob/cbdfc3c3dc8941629ca1637ecaea9d8dc1bf0024/cmd/cage/main.go#L47-L96)和[资源与维护](https://github.com/Lee-xeo/Claude-Cage/blob/cbdfc3c3dc8941629ca1637ecaea9d8dc1bf0024/docs/guide/maintenance.md)。
