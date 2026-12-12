# FayWork

FayWork 总库负责组织业务规划、网站和 App，以及开发时使用的上游参考代码。

| 路径 | 仓库 | 用途 |
| --- | --- | --- |
| `business` | `ceenfay/product-faywork-business` | 业务规划，跟踪 `ceen` |
| `src/website` | `ceenfay/product-faywork-website` | 服务端与官网，跟踪 `ceen` |
| `src/app` | `ceenfay/product-faywork-app` | App 产品代码，跟踪默认分支 `ceen` |
| `res/antumi` | `flyhero/antumi` | Antumi 原版源码参考，跟踪 `main` |
| `res/cage` | `Lee-xeo/Claude-Cage` | Cage 原版源码参考，跟踪 `main` |
| `res/agent-vm` | `sylvinus/agent-vm` | Cage 所基于的原始 VM 项目，跟踪 `main` |

`res` 仅用于阅读、对照和跟踪上游代码，不参与构建，也不是 App 的依赖。App 必须能够独立克隆、安装依赖、验证和构建；实际采用的运行模块代码及依赖将在 App 仓库内维护。仓库分工见 [ADR 0001](docs/adr/0001-app-baseline-and-references.md)。

产品方向是保留 Antumi 工作台与默认本机运行，增加多个持久虚拟机环境；切换只改变当前查看对象，其他环境继续工作。定义见 [术语表](GLOSSARY.md) 和 [ADR 0002](docs/adr/0002-antumi-first-environment-lifecycle.md)。[研究结论与实施方案](https://github.com/ceenfay/product-faywork-business/blob/ceen/docs/antumi-cage-integration-plan.md) 比较 Antumi、Cage 与 agent-vm，列出接入位置、选型条件及验证步骤。

App 已增加主界面的环境选择器和管理窗口，支持创建、切换、启动、停止、取消创建或启动、重命名、网络设置和删除持久 VM。单个 VM 的工作台崩溃后可重新查看，保留 VM、浏览器及其他环境；core 崩溃后原终端任务仍继续。Linux x64 最新完成 16 项真实双 VM 检查，Windows x64 完成 17 项，包含产品自动准备私有 QEMU、故障恢复、独立停止、持久化和删除。Windows 自动化来自 runner Session 0；macOS 本轮新增故障场景尚未完成复验，Apple Silicon 此前的 13 项仍作为历史记录。用法与证据见[环境管理](https://github.com/ceenfay/product-faywork-app/blob/ceen/docs/FAYWORK-ENVIRONMENTS.md)、[宿主验收](https://github.com/ceenfay/product-faywork-app/blob/ceen/docs/FAYWORK-HOST-ACCEPTANCE.md)及 [App PR #8](https://github.com/ceenfay/product-faywork-app/pull/8)。最新功能已合入 `ceen`，完整源码 CI 通过类型检查、9480 项测试与桌面构建（34 项测试按平台条件跳过）。

真实模型任务按用户安排暂缓；Linux arm64、普通用户交互桌面、完整故障/无障碍/升级回滚矩阵、安装包、品牌与更新交付仍有独立关口。尚未发布 App 安装包或 Release，[总目标 #3](https://github.com/ceenfay/product-faywork/issues/3)保持开放。

## 检出

需要完整开发参考时：

```sh
git clone --recurse-submodules https://github.com/ceenfay/product-faywork.git
```

已有总库只检出产品代码，不下载参考代码：

```sh
git submodule update --init business src/website src/app
git -C src/app switch ceen
```

部分子仓库为私有仓库，需要相应的 GitHub 访问权限。子模块固定到总库提交记录中的版本；`.gitmodules` 的 `branch` 指定主动更新时使用的分支，不会自动更新总库或合并产品代码。

## App 开发

App 的 `main` 保留 Antumi 原始历史并同步上游，`ceen` 承载 FayWork 改动。远程与同步方式、独立构建和 CI 说明见 [App 开发说明](https://github.com/ceenfay/product-faywork-app/blob/ceen/FAYWORK.md)。

参考代码需要更新时，在总库运行以下命令，检查差异后提交新的子模块版本：

```sh
git submodule update --remote res/antumi res/cage res/agent-vm
```

原 `src/cage` 已由 `src/app` 替代；历史仓库 `ceenfay/product-faywork-cage` 保留已有代码和发布记录。
