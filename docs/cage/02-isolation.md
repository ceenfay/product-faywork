# 环境隔离、项目共享与浏览器

[对比目录与版本](README.md) · [虚拟机生命周期](01-vm-lifecycle.md) · [网络策略](03-network.md)

**先看文件在哪里，再看程序在哪里运行。** FayWork 默认不挂载本机项目目录，但浏览器进程留在本机。Cage 可以把授权的项目目录直接共享进 VM，浏览器则运行在 Debian 内。两种做法保护的对象不同。

## 文件、账号与权限

| 对比项 | FayWork | Claude-Cage |
| --- | --- | --- |
| 隔离单位 | 每台 VM 有自己的系统、持久磁盘、工作账号与后端。放在同一台 VM 的多个项目仍共享这个系统 | 同一配置的本机项目共享一个 Debian 环境。需要分开系统时使用独立配置和实例 |
| 宿主凭据 | 不导入宿主的 SSH 公钥列表、不转发 SSH agent，不自动复制模型授权和代理变量。App 使用私有管理连接 | 不自动导入宿主的 Claude 登录、浏览器资料或 SSH 密钥。明确授予的共享和插件权限另计 |
| 工作账号与系统配置 | 管理员负责装系统工具、应用网络策略。后端和日常命令使用普通账号 `faywork`，验收检查它不能免密 sudo。重命名工作台不会改变账号 | 创建时可设置主机名、账户名、主目录和显示选项。主机插件在宿主执行，有单独的授权流程 |
| 本机项目 | 默认挂载列表为空。可从 VM 内克隆仓库，在独立副本上工作。当前管理界面没有把本机目录绑定给 VM 的入口 | 一个项目可绑定多个本机目录，修改、删除和 Git 操作会影响原文件。解绑保留原文件 |
| 本机端口 | 禁用 Lima 自动端口映射。工作台通过所属 VM 的连接访问服务 | 开发服务默认在对应环境内访问，宿主访问可显式设置 SSH 转发 |
| 跨环境配置 | 允许用户选择配置并预览导入。目标 VM 需要另装技能，导入的新增或变更 MCP 默认停用 | 账号和代理等偏好保存在配置目录，工具及登录数据还依赖虚拟磁盘。更换存储位置要走迁移流程 |

## 浏览器与数据去向

| 场景 | FayWork | Claude-Cage |
| --- | --- | --- |
| 浏览网页 | 宿主 Electron 持有页面。每个 VM 工作台有独立的持久会话分区，浏览器和插件登录页使用该环境的 SOCKS 通道 | Chromium 进程在 VM 内。独立 Claude 账号可分别保留浏览器的 Cookie 和网站存储 |
| 下载文件 | 原件保存在本机下载目录的 `FayWork` 子目录，另传一份给 VM。删除 VM 不删除本机原件。旧版的 `Antumi` 下载目录保留 | 环境内下载使用独立暂存目录。明确导出到主机的文件和共享项目需按主机数据管理 |
| 检查隔离 | 应分别验证页面状态、网络请求和文件副本的归属。会话分区不能证明浏览器进程也在 VM 内 | 浏览器在 VM 内仍可使用已授权的共享和工具。检查时要同时核对授权范围 |

**如何复核**　让 A、B 两台 VM 使用同名项目和相同端口，写入不同标记。切换工作台、重开应用、停止 A 后，分别检查 B 的文件、会话和进程。另用同名下载验证主机副本是否保留。宿主下载目录和显式共享目录不能计入 VM 独占磁盘。

## 核对依据

- FayWork 的[虚拟机模板与工作账号](https://github.com/ceenfay/product-faywork-app/blob/cd1845665ef6f02138afb13f640808ebaca60243/packages/desktop/src/main/faywork/lima-vm.ts#L36-L74)、[工作台会话分区](https://github.com/ceenfay/product-faywork-app/blob/cd1845665ef6f02138afb13f640808ebaca60243/packages/desktop/src/main/faywork/desktop-environments.ts)、[浏览器及登录页](https://github.com/ceenfay/product-faywork-app/blob/cd1845665ef6f02138afb13f640808ebaca60243/packages/desktop/src/main/browser/browser-host.ts)、[配置迁移](../../README.md#在主界面使用环境)和[升级验收](../../README.md#验收进度)。
- Cage 的[项目绑定](https://github.com/Lee-xeo/Claude-Cage/blob/cbdfc3c3dc8941629ca1637ecaea9d8dc1bf0024/docs/guide/workbench.md#L8-L20)、[系统与共享边界](https://github.com/Lee-xeo/Claude-Cage/blob/cbdfc3c3dc8941629ca1637ecaea9d8dc1bf0024/docs/guide/guest-systems.md)、[账号浏览器](https://github.com/Lee-xeo/Claude-Cage/blob/cbdfc3c3dc8941629ca1637ecaea9d8dc1bf0024/docs/guide/accounts.md#L8-L18)和[主机插件授权](https://github.com/Lee-xeo/Claude-Cage/blob/cbdfc3c3dc8941629ca1637ecaea9d8dc1bf0024/docs/guide/plugins.md#L65-L81)。
