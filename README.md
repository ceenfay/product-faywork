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

`res` 仅用于阅读、对照和跟踪上游代码，不参与构建。App 可以独立克隆、安装依赖、验证和构建。运行模块及依赖由 App 仓库维护。仓库分工见 [ADR 0001](docs/adr/0001-app-baseline-and-references.md)。

产品方向是保留 Antumi 工作台与默认本机运行，增加多个持久虚拟机环境。切换只改变当前查看对象，其他环境继续工作。定义见 [术语表](GLOSSARY.md) 和 [ADR 0002](docs/adr/0002-antumi-first-environment-lifecycle.md)。[研究结论与实施方案](https://github.com/ceenfay/product-faywork-business/blob/ceen/docs/antumi-cage-integration-plan.md) 比较 Antumi、Cage 与 agent-vm，列出接入位置、选型条件及验证步骤。

## 在主界面使用环境

打开 App 直接进入 Antumi 工作台。本机、WSL 和 SSH 的原有入口保留。需要虚拟机时，再从左下角的「默认环境」菜单操作。

1. 选择「创建虚拟机环境…」，输入名称或使用建议名。「资源与网络」可调整 CPU、内存、磁盘和网络。首次创建需要联网下载组件和安装系统工具，之后应用所选网络策略。
2. 提交创建后可以关闭管理窗口，在原工作台继续工作。点击底栏进度或错误提示可回到管理窗口。准备好后，从环境菜单选择要查看的环境。
3. 切换只改变当前查看的工作台。其他环境的终端、浏览器和任务继续工作。在「管理环境…」中可重命名、改网络、启动、停止或删除。停止保留虚拟磁盘，删除清除该环境的磁盘、配置和浏览器数据。

**遇到中断或超时**

如果下载中断或安装超时，选择「重试启动」。应用会在同一环境检查进度，下载源支持续传时可以接着下载。上一次安装或 Debian 自动更新仍在运行时，界面会提示等待。取消会等当前步骤结束后再正常停机。

如果虚拟机显示「运行中」但启动检查未完成，「查看」会暂时不可用。先点「重试启动」。如果仍然失败，确认可以中断该环境的任务后，再点「停止…」并重新启动。可展开「错误详情」查看原始信息。

**首次联网与离线使用**

新环境需要先联网准备系统工具。选择「离线」会限制虚拟机的对外连接。首次查看时，桌面端仍可能联网获取校验过的 Node.js 安装包。同一架构的多台虚拟机可复用这份安装包，各自保留独立的工具和用户数据。VM 不会自动继承本机的模型授权。

**切换与重启**

用底栏环境菜单切换时，应用保持运行。修改默认工作台原有的本机、WSL 或 SSH 运行位置会按 Antumi 的原有流程重启应用，桌面浏览器和窗口会关闭。

**从文件夹导入技能**

切到目标 VM，打开「设置 → 技能 → 从文件夹导入」。这里选择的是该 VM 里的文件夹，目录下要有 `SKILL.md`。导入后勾选要启用的技能和适用的智能体，保存后在下次启动智能体时生效。其他环境可以独立使用同名技能。

**在环境之间迁移配置**

在来源工作台打开「设置 → 配置迁移」，勾选要迁移的类别并导出。切到目标工作台，在同一页面选择配置文件，核对预览里的新增、更新和冲突项，再点「确认导入」。预览后取消不会写入配置。如果首次使用引导挡住了按钮，点「退出引导」即可继续。

智能体引用的技能需要在目标环境重新安装和选择。新增或改动的 MCP 服务默认停用，检查命令、目录和权限后再启用。

导出文件会保留聊天命令和智能体指令。模型服务商的 API Key、MCP 环境变量和请求头的值不会导出，但写在 MCP 参数或地址里的令牌会保留。请妥善保管文件。

**浏览器下载**

内置浏览器把原件存入本机下载目录下的 `Antumi` 文件夹，下载完成后再把副本传给所属虚拟机。删除虚拟机时本机原件会保留。

**运行条件**

Windows x64 需要启用 Windows 虚拟机监控程序平台，并提供系统 OpenSSH 和 tar。首次创建会自动准备私有 QEMU。Linux 需预装对应架构的 QEMU。Intel Mac 与 Apple Silicon 使用系统虚拟化框架。详见[支持范围](https://github.com/ceenfay/product-faywork-app/blob/ceen/docs/FAYWORK-ENVIRONMENTS.md#支持范围)。

从源码运行时，默认工作台无需 VM 后端。要创建 VM，先按[独立构建步骤](https://github.com/ceenfay/product-faywork-app/blob/ceen/docs/FAYWORK-ENVIRONMENTS.md#开发与验收)准备相同架构的 Linux 后端。App 构建和验证不依赖总库或参考目录。

## 验收进度

App 的 `main` 和 `res/antumi` 已同步到 Antumi [`6e527cb5`](https://github.com/flyhero/antumi/commit/6e527cb5770b1830e18b9f48ede34d9ec9b3f1ca)。[#20](https://github.com/ceenfay/product-faywork-app/pull/20)、[#22](https://github.com/ceenfay/product-faywork-app/pull/22) 和 [#24](https://github.com/ceenfay/product-faywork-app/pull/24) 将 315 个上游提交合入 `ceen`，包含 0.23.2 及后续的团队模型选择、配置迁移、ZCode 更新和团队任务恢复修复。[#21](https://github.com/ceenfay/product-faywork-app/pull/21) 修正了中文环境下的移动端测试，[#23](https://github.com/ceenfay/product-faywork-app/pull/23) 修复了共享后端的连接清理问题。新工作台刚连上就关闭时，原工作台仍能沿用已有连接。

总库固定在 App 的 [`ceaea24e`](https://github.com/ceenfay/product-faywork-app/commit/ceaea24ea25c2f39c89b9b2f0bff1b2983b4c7ee)。[合入后的完整检查](https://github.com/ceenfay/product-faywork-app/actions/runs/49341416965)通过了工作区及验收脚本的类型检查、10,532 项测试和桌面构建，另有 38 项按运行条件跳过。[Apple Silicon 中文全量](https://github.com/ceenfay/product-faywork-app/actions/runs/49282419539/attempts/3)通过 10,537 项，跳过 33 项。Intel Mac 的双 VM 验收通过，中文全量测试仍有失败。

Linux x64、Apple Silicon、Intel Mac 和 Windows x64 已实测双 VM 的创建与恢复、网络切换、插件、技能、MCP 和受控离线任务审批。Windows 使用组织 runner 的 Session 0。慢速线路的复验会预取部分官方原件并重新核验。各平台的轮次与范围见[验收表](https://github.com/ceenfay/product-faywork-business/blob/ceen/docs/antumi-cage-integration-plan.md#逐次合入与跨平台验收)。

真实模型、外部账号、普通 Windows 交互桌面、Linux arm64、完整故障恢复及无障碍和安装包升级回滚仍待验证。尚未发布 App 安装包或 Release，品牌和更新源留在发行阶段处理。[总目标 #3](https://github.com/ceenfay/product-faywork/issues/3) 保持开放。

## 检出

以下命令会一并下载三个上游参考仓库。

```sh
git clone --recurse-submodules https://github.com/ceenfay/product-faywork.git
```

已有总库可以单独检出业务、网站和 App。

```sh
git submodule update --init business src/website src/app
```

部分子仓库为私有仓库，需要相应的 GitHub 访问权限。子模块固定到总库提交记录中的版本。`.gitmodules` 的 `branch` 指定主动更新时使用的分支，不会自动更新总库或合并产品代码。

## App 开发

App 的 `main` 保留 Antumi 原始历史并同步上游，`ceen` 承载 FayWork 改动。远程与同步方式、独立构建和 CI 说明见 [App 开发说明](https://github.com/ceenfay/product-faywork-app/blob/ceen/FAYWORK.md)。

需要开发 App 时，在总库执行 `git -C src/app switch ceen`。本地分支可能与总库固定版本不同，仅复现验收版本时保留子模块检出的提交。

要更新开发参考代码，请在总库执行下方命令，先核对差异再提交新的子模块版本。

```sh
git submodule update --remote res/antumi res/cage res/agent-vm
```

`src/app` 已接替 `src/cage`。历史仓库 `ceenfay/product-faywork-cage` 保留已有代码和发布记录。
