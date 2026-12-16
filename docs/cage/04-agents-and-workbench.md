# Agent、插件与工作台

[对比目录与版本](README.md) · [环境隔离](02-isolation.md) · [架构](05-architecture.md)

**FayWork 把 Antumi 的工作能力带入每台 VM。** 在工作台切到 B，不会把 A 的项目、进程、登录或等待中的审批搬到 B。Cage 以 Claude 的终端、账号和桌面应用为中心，也能通过插件调用授权的本机能力。

## 日常使用

| 能力 | FayWork | Claude-Cage |
| --- | --- | --- |
| 工作入口 | 保留 Antumi 的任务看板、对话、项目、终端和多种 Agent 适配器 | 以 Claude Code、终端、编辑器和浏览器为主，可安装 Claude Desktop，也有本机 Codex 委派预览 |
| 新 VM 的工具 | 自动准备 Git、curl、rsync 等系统工具和工作台后端，按需提供 Node.js、npm、npx。需要的 Agent CLI 和模型授权要另行准备 | 安装环境时准备 Claude Code、浏览器和开发工具，Claude 账号仍需用户授权 |
| 项目与 Git | 后端在所属环境处理项目、Git 和任务工作树。相同路径可以在不同 VM 指向不同内容 | 终端从项目默认目录启动，能操作项目绑定的共享目录及 Git 元数据 |
| 模型与账号 | 各自保存智能体配置、默认模型和授权。可选择导出和导入部分配置 | 支持多个 Claude 订阅、用量查看、会话分配及授权接续。账号可关联浏览器和网络出口 |
| 后台任务与审批 | 切换后任务继续，通知和审批按来源环境处理。允许 A 的请求不代表允许 B | 隐藏工作台可保留后台任务。主机插件按声明权限和用户确认执行，手机可处理支持的会话审批 |
| 手机端 | 当前预发布提供 Android 两种架构，手机作为工作台客户端。已检查配对入口和模拟器升级，未完成真机配对验收 | 文档提供 Android 和 iPhone 配对、会话接续、工具审批及远程画面操作 |

## 扩展在哪里执行

| 扩展 | FayWork | Claude-Cage |
| --- | --- | --- |
| 插件 | 沿用 Antumi SDK。页面在桌面工作台，后端代码在所属环境执行 | 插件市场同时提供主机插件和环境内插件。调用本机能力要核对插件声明的执行位置和权限 |
| 技能 | 可从 VM 内目录或仓库安装，按环境激活并分配给智能体。可以在 VM 内执行技能附带的脚本 | 按 Claude 的项目、账号和客户端配置管理技能，另有内置技能辅助查找与创建插件 |
| MCP | stdio 服务由所属环境启动。HTTP 客户端从所属环境发出请求，服务实际运行在哪里由服务提供者决定 | 插件可通过 MCP 向 Claude 提供工具。主机工具可在授权范围内操作主机，执行位置取决于所选插件 |

FayWork 保留 Antumi 的插件、技能和 MCP 体系。Cage 的插件市场、Claude 专用账号池和 Claude Desktop 未纳入这一接入方案。若后续要求支持某个工具，应先查它需要在宿主还是 VM 执行，再看现有接口能否承载。

## 真实 VM 验收覆盖了什么

1. A、B 使用相同的项目路径、插件 ID、技能地址和端口。分别核对返回的环境标记、进程和文件，确认未读写另一台 VM 或默认工作台的数据。
2. 从两边调用 stdio MCP 和测试 HTTP MCP。只读模式下写入被拒绝。卸载 A 的扩展后，B 的扩展仍能使用。
3. 两个离线测试任务同时申请操作，在 A 允许、B 拒绝，仅 A 产生目标文件。切换时后台计时仍继续。

以上使用受控扩展和离线测试任务。尚未验证真实模型自主选择工具、第三方账号登录或所有 Agent 的兼容性。

## 核对依据

- FayWork 的[工作台与 Agent 架构](https://github.com/ceenfay/product-faywork-app/blob/cd1845665ef6f02138afb13f640808ebaca60243/docs/ARCHITECTURE.md#L16-L59)、[工具准备](https://github.com/ceenfay/product-faywork-app/blob/cd1845665ef6f02138afb13f640808ebaca60243/docs/FAYWORK-ENVIRONMENTS.md)、[扩展与审批验收](https://github.com/ceenfay/product-faywork-app/blob/cd1845665ef6f02138afb13f640808ebaca60243/docs/FAYWORK-HOST-ACCEPTANCE.md#L68-L85)、[扩展测试](https://github.com/ceenfay/product-faywork-app/blob/cd1845665ef6f02138afb13f640808ebaca60243/scripts/probe-faywork-extensions.ts)和[移动端发布范围](../../README.md#下载预发布版)。
- Cage 的[终端与委派](https://github.com/Lee-xeo/Claude-Cage/blob/cbdfc3c3dc8941629ca1637ecaea9d8dc1bf0024/docs/guide/workbench.md)、[账号管理](https://github.com/Lee-xeo/Claude-Cage/blob/cbdfc3c3dc8941629ca1637ecaea9d8dc1bf0024/docs/guide/accounts.md)、[插件与 MCP](https://github.com/Lee-xeo/Claude-Cage/blob/cbdfc3c3dc8941629ca1637ecaea9d8dc1bf0024/docs/guide/plugins.md)和[手机接续](https://github.com/Lee-xeo/Claude-Cage/blob/cbdfc3c3dc8941629ca1637ecaea9d8dc1bf0024/docs/guide/mobile.md)。
