# 网络、代理与节点锁定

[对比目录与版本](README.md) · [验收进度](06-priorities.md)

## VM 能访问什么

**区分工作台入口和程序出口。** 受管 VM 的[网页访问服务](https://github.com/ceenfay/product-faywork-app/blob/9cb33eaff59bbee6c2273b1ca9ec30dcb2d1c9b0/packages/core/src/web-access-service.ts)不提供局域网监听选项，只接受登记过的 HTTPS 来源。这个限制管的是谁能打开工作台。Agent 和 Chromium 访问外网仍由 AVM 检查绑定节点和出口地区。切到本机或另外一台 VM 不会替前一台放行。

新 VM 可以离线启动。宿主先校验基础镜像和组件。VM 要访问公网，需绑定节点并通过验证。暂停或撤销授权不会关闭 VM 的终端、工作台和已挂载项目。本机、普通 SSH、WSL 继续使用所在系统自己的网络。

| 场景 | FayWork AVM | Cage |
| --- | --- | --- |
| 一台 VM 一个出口 | 同一宿主账号下、使用同一 AVM 配置的客户端共用节点库。每台 VM 独立保存最终节点的固定 IPv4 和可选的一跳中转。更新、删除来源不能替换原绑定。要撤销须逐台解除。 | [网络指南](https://github.com/Lee-xeo/Claude-Cage/blob/e39f2266d0bea55ace3db52ce59c878055c561f2/docs/guide/network.md)包括导入、测速、中转链、期望出口和出口网卡配置。[同一环境的所有账号](https://github.com/Lee-xeo/Claude-Cage/blob/e39f2266d0bea55ace3db52ce59c878055c561f2/docs/guide/accounts.md#管理所有账号的网络出口)共用同一条路径，保留的旧账号节点不再启用。 |
| 订阅和节点 | 支持经确认的 HTTPS 订阅、配置、链接和手填。只读取 HTTP(S) CONNECT、SOCKS5、带主机指纹的 SSH 节点。凭据依赖宿主文件权限保护。 | 受管 Mihomo 支持更多协议。Clash 配置中同名的节点可能指向不同入口。 |
| 透明转发 | 工作账号、插件、终端和客体 Chromium 通过各自 VM 的虚拟网络出站。允许代理后的公网 IPv4 TCP。业务 DNS 同路使用 DoH 和备用解析。 | [网络隔离](https://github.com/Lee-xeo/Claude-Cage/blob/e39f2266d0bea55ace3db52ce59c878055c561f2/internal/vm/networkconfined.go)配合[出口控制](https://github.com/Lee-xeo/Claude-Cage/blob/e39f2266d0bea55ace3db52ce59c878055c561f2/internal/cage/gate.go)，区分镜像下载、节点解析与客体业务。 |
| 内网与管理 | 默认拒绝业务访问宿主、其他 VM、链路本地、私网及未支持的 UDP、ICMP、IPv6。可选私网功能见[下文](#私网授权)，受管公网不提供直连。 | Cage 另提供显式 [Tailscale 私网接入](https://github.com/Lee-xeo/Claude-Cage/blob/e39f2266d0bea55ace3db52ce59c878055c561f2/docs/guide/tailscale.md)。 |
| 复核 | 实际出口地区必须同时在两家的支持范围内。固定节点不变时，公网 IP 和受支持地区都可以变。授权最长 90 秒。 | Cage 可根据预期出口检查 DNS、终端和浏览器，提供[自动恢复](https://github.com/Lee-xeo/Claude-Cage/blob/e39f2266d0bea55ace3db52ce59c878055c561f2/internal/workbench/network_recovery.go)和可选查询来源。 |

Cage 现在也为具有来源标记的已有账号[准备对应浏览器](https://github.com/Lee-xeo/Claude-Cage/blob/e39f2266d0bea55ace3db52ce59c878055c561f2/internal/workbench/account_network.go)。公共链接和账号链接的[目标选择](07-browser-collaboration.md#浏览器在哪里)影响使用哪份登录资料，同一环境仍共用其网络出口。FayWork 应分别核对标签所属空间和 VM 所绑定的节点。

Cage 导入或刷新 Clash/Mihomo 配置时，顶层 [`hosts` 映射](https://github.com/Lee-xeo/Claude-Cage/blob/e39f2266d0bea55ace3db52ce59c878055c561f2/internal/managedproxy/node_hosts.go)仅用于连接该来源的节点，不改变网页、其他来源或系统的域名解析。忽略本机和内网映射。旧本机配置须重新检测并导入，订阅自带映射时刷新即可。[AVM 导入器](https://github.com/ceenfay/product-faywork-avm/blob/da5d1e369a4868bd175513d9507506b7446d62da/internal/avmnet/import.go)不读取这份映射，导入后先运行 `faywork avm --json network nodes`，将目标节点的 ID 赋给变量 `nodeId`。用 `faywork avm network resolve "$nodeId"` 核对公网 IPv4 候选，再决定是否绑定。

Cage 在[加密 DNS 检查](https://github.com/Lee-xeo/Claude-Cage/blob/e39f2266d0bea55ace3db52ce59c878055c561f2/internal/cage/dns_check.go)里处理旧连接失效，并在工作台显示解析通道故障。核对两边的恢复行为时要分开模拟解析失败、代理失联和地区校验异常。

### 软件安装时怎样联网

Cage 的非容器 VM 在安装或更新软件时，优先向宿主[申请临时维护权限](https://github.com/Lee-xeo/Claude-Cage/blob/662e4bbcba150de19569c1fbe5405ee43d410adb/internal/workbench/maintenance.go#L473-L513)。成功后通过虚拟网卡联网，安装脚本[清除代理环境变量](https://github.com/Lee-xeo/Claude-Cage/blob/662e4bbcba150de19569c1fbe5405ee43d410adb/internal/workbench/maintenance.go#L265-L273)。容器或未取得此权限的路径仍保留 SSH 转发和维护代理。

- 维护权限最长 [30 分钟](https://github.com/Lee-xeo/Claude-Cage/blob/662e4bbcba150de19569c1fbe5405ee43d410adb/internal/cage/gate.go#L504-L568)。工作台根据[软件源、镜像和安装任务](https://github.com/Lee-xeo/Claude-Cage/blob/662e4bbcba150de19569c1fbe5405ee43d410adb/internal/workbench/maintenance.go#L43-L63)提供主机名。普通联网未开放时，网关可为这些主机名[解析 IPv4 地址](https://github.com/Lee-xeo/Claude-Cage/blob/662e4bbcba150de19569c1fbe5405ee43d410adb/internal/cage/gate.go#L636-L670)，只对相应的公网地址开放 [TCP 80 和 443](https://github.com/Lee-xeo/Claude-Cage/blob/662e4bbcba150de19569c1fbe5405ee43d410adb/internal/cage/gate.go#L367-L380)。权限结束时关闭关联连接。这里检查的是地址和端口，同一地址可能承载多个站点。
- FayWork 仍要求 VM 公网流量经过已绑定、校验有效的代理。宿主准备基础镜像与 VM 内的 Agent 安装依赖分开核对。不要把宿主能下载文件理解为离线 VM 已获联网权限。

### 域名记录和遥测

Cage 的[出口网关](https://github.com/Lee-xeo/Claude-Cage/blob/662e4bbcba150de19569c1fbe5405ee43d410adb/internal/cage/gate.go#L579-L621)在内存中最多保留 128 个域名，记录次数、是否曾被拦截和最近查询时间。[受信任的工作台](https://github.com/Lee-xeo/Claude-Cage/blob/662e4bbcba150de19569c1fbe5405ee43d410adb/internal/workbench/guest_profile.go#L143-L168)可以请求这份摘要。域名本身可能暴露正在使用的服务。

Cage 还可在[解析时拦截部分第三方遥测域名](https://github.com/Lee-xeo/Claude-Cage/blob/662e4bbcba150de19569c1fbe5405ee43d410adb/internal/cage/egress.go#L327-L380)，对匹配项返回域名不存在。普通业务域名不按这份名单筛选。另有[命令行遥测设置](04-agents-and-workbench.md#命令行与账号日志)。两者都不验证实际出口地区。FayWork 的节点锁定、地区复查与断网保护沿用下文规则。

### 导入时先检查哪条线路

Cage 的[导入插件](https://github.com/Lee-xeo/Claude-Cage/blob/e39f2266d0bea55ace3db52ce59c878055c561f2/docs/plugins.md)可请求工作台打开[网络设置](https://github.com/Lee-xeo/Claude-Cage/blob/e39f2266d0bea55ace3db52ce59c878055c561f2/ui/src/plugin-network-setup.jsx)。插件可指定已导入的出口节点 ID，这个接口不接收节点凭据。导入默认按[中转链](https://github.com/Lee-xeo/Claude-Cage/blob/e39f2266d0bea55ace3db52ce59c878055c561f2/ui/src/proxy-route.mjs)准备，保留[用户明确选择的单节点模式](https://github.com/Lee-xeo/Claude-Cage/blob/e39f2266d0bea55ace3db52ce59c878055c561f2/ui/src/proxy-settings.jsx)。旧的单节点出口不会自动变成中转。应用配置会改变当前环境所有账号的线路，返回预览不会撤销。继续导入前还要复查出口和联网状态。

FayWork 的节点库由多台 VM 共用。导入节点、绑定到 A 和允许 A 联网要分开核对。给 A 换节点后，还要确认 B 原来的绑定、暂停状态和连接保持不变。

**导入前先检查配置目录。** Mac 上的 `AVM_HOME` 要放在启用所有权、仅本人可访问的位置。0.3.2.113 在读取导入内容或下载订阅前检查目录。Intel Mac 将回执、私网身份和节点库分别单独挂到忽略所有权的临时卷，三次均拒绝写入。重新启用测试卷的所有者跟踪后，同一份测试节点可正常导入。见[配置卷复验](02-isolation.md#mac-配置盘失去所有权保护)。

**状态未知时如何判断。** 节点摘要和当前出口是两项独立查询。新版在[读取绑定](https://github.com/ceenfay/product-faywork-avm/blob/062f56d4767d7771185f2f2c8cfaf952ac5e1b66/internal/avmnet/store.go)时需要核实卷权限。无法核实时，`network status` 返回权限错误。看到节点不代表绑定有效，读取失败也不能证明旧 VM 已经断网。[新版后台](https://github.com/ceenfay/product-faywork-avm/blob/062f56d4767d7771185f2f2c8cfaf952ac5e1b66/docs/avm-network.md#mac-上的配置目录)复查时发现节点库失去保护，会关闭对应代理连接。私网登录目录失去保护时会停止使用该身份。升级前启动的进程仍按旧版本运行，须正常停机再启动。

从 0.23.2.8 起，若清单可读，但单台 VM 的网络状态无法核实，[工作台](https://github.com/ceenfay/product-faywork-app/blob/3e649149ec4742c2851e30d788e99eadd77c9bd0/packages/desktop/src/renderer/src/faywork/EnvironmentControl.tsx)会显示「网络状态未知」，并保留正常停机入口。若整个清单读取失败，界面会清除先前显示的节点、网络状态和可用操作，此时无法从列表停机。两种情况都不能据此认定 VM 已断网。原有文件仍保留。恢复步骤见 [Mac 配置目录](https://github.com/ceenfay/product-faywork-app/blob/3e649149ec4742c2851e30d788e99eadd77c9bd0/docs/FAYWORK-ENVIRONMENTS.md#在-mac-上恢复配置目录权限)。

### 代理拒绝和检测网站限流

Cage 的[出口探测](https://github.com/Lee-xeo/Claude-Cage/blob/e39f2266d0bea55ace3db52ce59c878055c561f2/internal/cage/gate_probe.go)在收到有效 IP 后取消其余请求，等待已启动的探测返回。单次探测的 TLS 握手限时 7 秒。[加密 DNS](https://github.com/Lee-xeo/Claude-Cage/blob/e39f2266d0bea55ace3db52ce59c878055c561f2/internal/cage/egress.go)在同一传输实例内对每个解析服务最多建立两条连接，TLS 握手限时 6 秒。这个上限不适用于 VM 的全部网页连接。

| 触发条件 | Cage | FayWork AVM |
| --- | --- | --- |
| 代理拒绝认证或限流 | SOCKS5 拒绝认证、HTTP CONNECT 返回 407 或 429 时，不再追加出口探测，也不再改试备用 DNS。已经发出的出口探测仍可返回有效结果。通过[受管代理日志](https://github.com/Lee-xeo/Claude-Cage/blob/e39f2266d0bea55ace3db52ce59c878055c561f2/internal/managedproxy/dial_failure.go)判断时，只看当前所选线路对指定主检测目标的拒绝。 | [HTTP(S) 代理](https://github.com/ceenfay/product-faywork-avm/blob/da5d1e369a4868bd175513d9507506b7446d62da/internal/avmnet/transport.go)对 CONNECT 返回 407 时报告认证失败，返回 429 时报告节点限流。中转或最终节点拒绝后，都不改试[备用 DNS](https://github.com/ceenfay/product-faywork-avm/blob/da5d1e369a4868bd175513d9507506b7446d62da/internal/avmnet/dns.go) 和其他出口检测服务，也不回退直连。 |
| 检测网站返回 429 | 可经原代理换用其他出口检测服务。 | [地区采样](https://github.com/ceenfay/product-faywork-avm/blob/da5d1e369a4868bd175513d9507506b7446d62da/internal/avmnet/probe.go)跳过繁忙服务，仍需两份有效证据。[原许可](https://github.com/ceenfay/product-faywork-avm/blob/da5d1e369a4868bd175513d9507506b7446d62da/internal/avmnet/gate.go)不会因换服务而自动续期。 |
| 隧道内的加密 DNS 返回 429 或 5xx | [解析请求](https://github.com/Lee-xeo/Claude-Cage/blob/e39f2266d0bea55ace3db52ce59c878055c561f2/internal/cage/egress.go)仍经原代理轮换备用服务，单次查询连同重试最多 20 秒。 | 经原节点改用[备用解析器](https://github.com/ceenfay/product-faywork-avm/blob/da5d1e369a4868bd175513d9507506b7446d62da/internal/avmnet/dns.go)，每次尝试最多 5 秒。定时复查中若已有明确失败，备用解析也未成功，撤销这台 VM 的旧许可。 |

已获准联网时，Cage 的[普通 TCP 和 DNS 请求](https://github.com/Lee-xeo/Claude-Cage/blob/e39f2266d0bea55ace3db52ce59c878055c561f2/internal/cage/gate.go#L402-L453)收到代理 CONNECT 429，只有这次请求失败。若是 DNS 请求，还会记录解析通道不可用。原许可和其他连接保留。[定期出口复查](https://github.com/Lee-xeo/Claude-Cage/blob/e39f2266d0bea55ace3db52ce59c878055c561f2/internal/workbench/safety.go#L1603-L1621)若因代理拒绝而得不到有效样本，[工作台](https://github.com/Lee-xeo/Claude-Cage/blob/e39f2266d0bea55ace3db52ce59c878055c561f2/internal/workbench/safety.go#L1826-L1837)会请求[关闭此次复查对应的许可和连接](https://github.com/Lee-xeo/Claude-Cage/blob/e39f2266d0bea55ace3db52ce59c878055c561f2/internal/cage/gate.go#L247-L258)，再安排恢复。旧检查结果不能关闭后来重新授权的连接。

FayWork [AVM #20](https://github.com/ceenfay/product-faywork-avm/issues/20) 区分三个时点。普通 TCP 或 DNS 请求碰到代理限流，只中断这次请求，其他获准连接继续工作。代理拒绝认证时撤销许可。出口复查因代理限流得不到有效结果时，关闭这次复查对应的许可和连接，旧结果不能撤销新许可。[诊断信息](https://github.com/ceenfay/product-faywork-app/blob/c0e6f255baef212198451737f7e0fd414ea2a8da/packages/cli/src/network-diagnostics.ts)把限流单独标出，不回显节点凭据。若收到 429 的是隧道内的检测网站，可以沿用原节点换服务，仍需两份有效地区证据。

**检测网站先返回 429 或 5xx，备用网站再超时。** 这次复查已有明确失败，AVM 撤销 A 的旧许可，关闭该许可下的连接。B 的已有连接继续工作。若备用网站仍能提供两份相互符合的有效证据，A 可经原节点通过复查。收到 HTTP 200 后，响应正文缺失、读取超时、断流、JSON 无效或地区证据冲突都会拒绝放行，不再尝试用其他结果覆盖。

**加密 DNS 的服务错误也要计入复查。** 代理隧道已建立时，主解析器可能在隧道内返回 429 或 503。[AVM #25](https://github.com/ceenfay/product-faywork-avm/issues/25) 记录了 0.3.2.105 的复现结果。[存储修订](https://github.com/ceenfay/product-faywork-avm/pull/24)沿用同一份网络代码。备用解析器都超时后，A 的旧许可仍在，原连接还能写入。此时没有续期，B 的连接正常。测试只使用受控回环服务。

从 [AVM 0.3.2.111](https://github.com/ceenfay/product-faywork-avm/releases/tag/v0.3.2.111) 起，[备用解析器](https://github.com/ceenfay/product-faywork-avm/blob/da5d1e369a4868bd175513d9507506b7446d62da/internal/avmnet/dns.go)都未成功时，最后一次超时不能覆盖此前明确的失败。即使第一家地区网站已经成功，解析第二家时才发生上述错误，整轮达到 20 秒的[复查期限](https://github.com/ceenfay/product-faywork-avm/blob/da5d1e369a4868bd175513d9507506b7446d62da/internal/avmnet/probe.go)也会撤销 A 的旧许可并断开旧连接。B 的已有连接不受影响。若备用解析成功，且取得两份有效地区证据，就可以通过复查。只有单纯等待超时才保留原到期时间。

[Cage](https://github.com/Lee-xeo/Claude-Cage/blob/e39f2266d0bea55ace3db52ce59c878055c561f2/internal/cage/gate_probe.go)将全部请求超时且没有明确拒绝的情形单独处理。[AVM](https://github.com/ceenfay/product-faywork-avm/blob/da5d1e369a4868bd175513d9507506b7446d62da/internal/avmnet/probe.go)在地区网站采样时也只为纯超时保留旧许可的剩余时间。重试不会续期。两者取样方式不同，Cage 取首个有效出口 IP，AVM 核对两份地区证据。

[AVM 0.3.2.105](https://github.com/ceenfay/product-faywork-avm/releases/tag/v0.3.2.105) 已包含代理拒绝和地区网站限流的修正。加密 DNS 的复查问题另见 [AVM #25](https://github.com/ceenfay/product-faywork-avm/issues/25)。[AVM #20 的验收记录](https://github.com/ceenfay/product-faywork-avm/issues/20#issuecomment-7997557083)列出四个平台使用受控服务的结果。下方保留修复前的复现过程，桌面和命令行的双 VM 联调另见[验收进度](06-priorities.md#网络与定时复查)。

[引擎测试](https://github.com/ceenfay/product-faywork-avm/blob/da5d1e369a4868bd175513d9507506b7446d62da/internal/avmnet/connect_limit_test.go)使用受控连接检查中转、重试次数、许可和旧结果。[加密通道测试](https://github.com/ceenfay/product-faywork-avm/blob/da5d1e369a4868bd175513d9507506b7446d62da/internal/avmnet/https_test.go)分别验证代理拒绝、加密 DNS 限流和地区网站限流。

[上游测试](https://github.com/Lee-xeo/Claude-Cage/blob/e39f2266d0bea55ace3db52ce59c878055c561f2/internal/cage/egress_lifecycle_test.go)在代理端观察未完成握手的连接是否关闭。[连接统计](https://github.com/Lee-xeo/Claude-Cage/blob/e39f2266d0bea55ace3db52ce59c878055c561f2/internal/workbench/proxy.go)读取失败时返回未知，不能当成零条连接。AVM 的[现有测试](https://github.com/ceenfay/product-faywork-avm/blob/da5d1e369a4868bd175513d9507506b7446d62da/internal/avmnet/https_test.go)用[本地服务](https://github.com/ceenfay/product-faywork-avm/blob/da5d1e369a4868bd175513d9507506b7446d62da/internal/testutil/routefixture/server.go)模拟代理拒绝认证、加密 DNS 限流及地区网站限流。

**AVM 0.3.2.100 离线复现。** 在 Intel Mac 上用 Go 1.27.0 运行网络模块，禁用外部网络，代理连接全部用内存管道模拟。11 个场景各测三轮。代理对所有 CONNECT 请求返回 429 时，单次 DNS 查询和单次出口检测各连接同一代理三次，都停在解析阶段。换成 407 时各一次。普通 TCP 请求收到 429 或 503 时均报告目标不可达。给测试中的网络控制器预置有效许可，单次 TCP 或 DNS 请求遇到 407 时撤销许可，遇到 429 时该次请求失败，许可仍在。此处未运行周期复检。

另让代理接受连接后不回应 TLS 握手，测试调用限时 250 毫秒。全部场景合计 57 条连接，代理端均观察到关闭，未发现连接残留或改连其他地址。本次复现未启动真实 VM。最新双机进度见[分项验收](06-priorities.md#网络与定时复查)。

## 如何处理出口变化

**同一个节点换了公网 IP。** FayWork 锁定代理节点，复查时按 Claude 和 ChatGPT 共同支持的地区判断。同一节点从一个允许地区换到另一个允许地区，其他检查通过就可继续联网。Cage 的[静态 IP 模式](https://github.com/Lee-xeo/Claude-Cage/blob/16d6f710e3f22d650c7717ae0aa7380f273b4d97/docs/guide/network.md#L250-L256)另有地址约束。偏离时先关闭公网，等 30 秒后通过原代理探测，随后按 60、120、240、300 秒退避，最长间隔 300 秒。检测到原地址只会触发完整复检。用户暂停、停机或换节点会取消旧的恢复流程。[迟到的检测结果](https://github.com/Lee-xeo/Claude-Cage/blob/16d6f710e3f22d650c7717ae0aa7380f273b4d97/internal/workbench/network_recovery.go#L145-L197)必须与当前配置和运行状态相符。

**宿主地址也会改变。** Cage 主线的[默认检查](https://github.com/Lee-xeo/Claude-Cage/blob/51ff5816c729d7085dfd7864fa215efef6744616/internal/netguard/netguard.go#L183-L245)在新连接时重新读取宿主网卡，能同时识别带网络掩码的地址和单个 IP 地址。目标指向宿主、网卡清单不可用或地址类型未知时，默认拒绝。显式允许规则另行处理。复验可在两次连接间改变测试网卡地址，确认第二次不会沿用旧判断。

**状态栏显示的速率能证明代理可用吗？** Cage 的[速率接口](https://github.com/Lee-xeo/Claude-Cage/blob/57a06371030c5f44888fd1afe57af4ba20bf7a00/internal/workbench/proxy.go#L1075-L1088)只取代理核心的一次实时上下行采样，不需要列出访问目标。[速率组件](https://github.com/Lee-xeo/Claude-Cage/blob/57a06371030c5f44888fd1afe57af4ba20bf7a00/ui/src/network-speed.jsx#L14-L79)被禁用或可见宽度为零时会中止请求并停止轮询。读不到样本显示横线，空闲时可显示 0。FayWork 判断 VM 是否允许联网，仍要核对绑定的节点、代理连通性和出口地区。实时流量不能替代这些检查。

2026-12-26 再次核对 [Anthropic 地区政策](https://www.anthropic.com/legal/supported-regions)与 [ChatGPT 地区名单](https://help.openai.com/en/articles/7947663-chatgpt-and-openai-api-supported-countries-and-territories)。按既有属地和别名映射，[AVM 0.3.2.113 的地区表](https://github.com/ceenfay/product-faywork-avm/blob/062f56d4767d7771185f2f2c8cfaf952ac5e1b66/internal/avmnet/policy.go)仍匹配 204 个可按国家或地区代码判断的条目。乌克兰另需取得受支持的行政区代码，已核对 21 个。名单对照不能证明具体代理可用或账号已获服务授权。

**复查结果迟到时，以最新选择为准。** 暂停、解绑或换绑后，旧结果不能恢复旧连接或撤销新节点。只发生超时时，原许可保持原来的到期时间。

[两版网络控制器的离线复验](https://github.com/ceenfay/product-faywork-app/issues/37#issuecomment-8109917172)中，A 在复查期间暂停，换绑节点、时间前跳和重建控制器都没有恢复联网。B 从美国出口变到日本出口，原连接仍可用。连续五次超时后，A 的原许可仍在第 90 秒到期。若第 55 秒拿到相互冲突的地区结果，当时即断流。测试用 AVM 0.3.2.111 和 0.3.2.113 的发布源码，10 个场景在普通构建和竞态检查下各跑 3 次，合计 120 次通过。使用虚拟时钟和内存连接，未让宿主休眠或改变物理网络。

<details>
<summary>AVM 0.3.2.111 的 12 个场景怎样复验</summary>

Intel Mac 上两个[网络控制器](https://github.com/ceenfay/product-faywork-avm/blob/da5d1e369a4868bd175513d9507506b7446d62da/internal/avmnet/gate.go)共用节点库，各自建立测试连接。常规运行和 Go 竞态检测各核对同一组场景。时间推进只用于触发复查和许可过期，解析请求使用回环 TLS 服务并实际等待超时。

- 主解析器限流、备用都超时，A 的连接与[宿主侧私网授权](https://github.com/ceenfay/product-faywork-avm/blob/da5d1e369a4868bd175513d9507506b7446d62da/internal/avmnet/private_permit.go)失效。三个解析器都只超时时，原许可仍按 90 秒到期。按控制器时钟复核，原连接在第 88 秒仍可写，第 92 秒已失效。再次通过复查后只能使用新授权。
- A 更换节点后，旧失败不能撤销新绑定。暂停后旧成功或旧失败均不能恢复联网。解绑后旧成功也不能恢复。
- 同一节点的两份样本来自不同公网 IP，地区分别为美国和日本时可续期。同一公网 IP 报告两个地区、地区不受双方共同支持或缺少必要行政区信息时均阻断。

B 的原连接和授权全程有效。以上只核对宿主侧授权与连接，未启动 VM，未登录真实私网，未访问公网。

</details>

FayWork 取得至少两份有效地区证据后才放行。国家代码必须是两个 ASCII 字母。对需要细分地区的出口，同一个公网 IP 的区划证据也必须一致。两次出口 IP 不同时，只要各自都在共同支持的地区内，可以继续使用原节点。证据冲突、地区违规或路径失效时断开旧连接。只有单纯超时可以在旧许可的剩余时间内重试。这个重试不会延长有效期。用户主动暂停后，必须手动恢复。许可由宿主维护，关掉命令行或切换工作台不会改变策略。

[AVM 的路由检查](https://github.com/ceenfay/product-faywork-avm/pull/10)约每两秒查询宿主到代理第一跳的接口与网关。使用中转时检查中转。即使本机 IPv4 未变，观察到网关、接口或路由可见性变化也会关闭旧流，经原绑定重新验证。持续查不到路由时仍有本机地址检查和定期验证。采样间发生又恢复的短暂变化可能漏检。

[宿主地址检查](https://github.com/ceenfay/product-faywork-avm/pull/11)覆盖宿主自己的公网地址。读不到完整地址列表或记录已过期时，拒绝新的业务连接。检测到读取失败后会关闭已有连接，待地址可用且原节点重新通过验证后恢复。

[Linux 隔离网络复测](https://github.com/ceenfay/product-faywork-avm/actions/runs/50610499343/job/156165566762)通过 46 个检查点。把业务目标、最终节点或中转地址临时加到测试网卡后，旧流断开，新连接不能访问这些地址。同一公网子网中的其他地址仍可用。移除地址后只沿原绑定复核。另在两个测试网关关闭后，单独让测试进程耗尽可用文件描述符，验证读取失败时拒绝放行。使用实际内核路由和地址，时钟、代理与地区响应由测试控制。

[四平台测试](https://github.com/ceenfay/product-faywork-avm/actions/runs/50595846642)实际读取各自系统的路由。网关变化、接口切换、旧连接撤销和 B 保活使用受控数据，未改变宿主路由。

[隔离 Linux 路由实测](https://github.com/ceenfay/product-faywork-avm/actions/runs/50599871322/job/156132124858)固定两张测试网卡的 IPv4，实际改变网关、接口和路由可用性。A 的旧许可和连接被撤销，过期的在途探测被取消，重新授权仍只用原节点。B 始终使用原连接收发。37 个检查点通过。测试使用 Linux 内核的真实路由表、AVM 的网络控制代码、内存代理和受控时钟。容器没有外部网络，测试后已移除。

[AVM 0.3.2.55 三平台网络复测](https://github.com/ceenfay/product-faywork-avm/actions/runs/50450434757)在 Linux x64、Windows x64 和 Apple Silicon 上分别运行两套受控网关。共通过 90 次检查，含定向重复。A 的认证失败、代理断开、地区冲突或手动暂停会断开原连接，B 的原连接仍然可用。另测固定节点下的出口变化、加密 DNS 备用解析与模拟唤醒复核。测试在宿主回环网络上运行，没有使用用户的代理。

[两台 KVM 实测](https://github.com/ceenfay/product-faywork-app/actions/runs/50455176595/job/155682012198)中，VM A 的 Codex 和 Claude Code 在未配置应用级代理的情况下，通过受控网关收到模拟服务回复。另一台 VM 没有获取 A 的工具和授权。

[双机断线复验](https://github.com/ceenfay/product-faywork-app/actions/runs/50455191183/job/155682057902)使用 App `a3a126c3` 和 AVM 0.3.2.55。两个客户端退出后，连续检查约 92 秒。A 的旧连接被撤销，15 次请求被阻断，复核通过后在原路由恢复。B 在原路由续期，原连接持续可用，连续完成 92 次请求。

[旧版公网模式复验](https://github.com/ceenfay/product-faywork-app/actions/runs/50455191183/job/155682057902)让旧 VM 先访问一次受控地址。导入 AVM 后，第一条工作命令和重启后访问同一地址均被拒绝。回退保留原盘，没有自动授权旧路由。另测未绑定节点的新 VM 和暂停后迁盘的 VM。两组共 62 项通过，监听端没有收到意外连接。这项检查只覆盖受控目标。

[开机期隔离复验](https://github.com/ceenfay/product-faywork-avm/actions/runs/50467443844/job/155720672809)在禁止外网的 Linux 测试容器中，用 QEMU TCG 启动未绑定节点的客体。三次启动覆盖首次准备、依赖安装与重启。每次的 TCP 和 UDP 探测均遭拒绝，未签发联网许可，未建立公网路由，未发起外网连接，业务 DNS 从未解析成功。测试临时调整了硬件检查并增加计数，保留原网络策略。结果仅覆盖观测到的调用，不代表发行版支持用 TCG 代替 KVM。

[双机手动测速](https://github.com/ceenfay/product-faywork-app/actions/runs/50471875586/job/155734604828)在 App 合入提交上增加两份测试脚本的检查，复用原有网络实现。两台 KVM 的响应保持打开，Code 和 Desktop 测试第三个受控节点。成功时显示采样结果，返回 HTTP 407 后清除旧延迟。A、B 原连接都完整收到后半段，绑定和选择未变。暂停运行中的 A 后，七种工具更新都在安装前被拒，B 继续在线。共 48 项通过，测试客体已清理。

在 Intel Mac 的两个临时停机环境中，用 AVM 0.3.2.55 与 Desktop 控制器导入 12 个测试节点，包括手填、普通及 Base64 分享链接和 Clash 配置内容。无效输入整批拒绝。删除中转和交换同名节点的地址均未改变 B 的有效绑定。HTTPS 订阅授权和刷新另由 Linux 双机验证。

检查 [AVM 网络使用说明](https://github.com/ceenfay/product-faywork-avm/blob/da5d1e369a4868bd175513d9507506b7446d62da/docs/avm-network.md)和[地区规则](https://github.com/ceenfay/product-faywork-avm/blob/da5d1e369a4868bd175513d9507506b7446d62da/internal/avmnet/policy.go)时，重新核实 [Claude 支持范围](https://www.anthropic.com/legal/supported-regions)与 [ChatGPT 支持范围](https://help.openai.com/en/articles/7947663)。2026-12-19 再次核对两份官方支持列表，未发现相对 2026-12-17 版本的国家名单变化。两家公开的区划例外详略不同。抽样只能说明当时的出口。受控测试不能证明公网代理运营商对所有目标都使用同一地区，也不能确定账号资格。

[两台 VM 的浏览器断网测试](https://github.com/ceenfay/product-faywork-app/actions/runs/50623257179/job/156205460651)使用 AVM 0.3.2.74 和两个客体中的 Chromium。两边都已开始下载时，从 Desktop 暂停 A。A 的原连接断开，未生成完整文件，原标签再次请求失败。B 的原下载完成，仍能访问新页面并再次下载。通过 Code 恢复 A 并重新验证后，原标签能发起新下载，旧连接没有复活。测试使用隔离的代理和站点。

## 选择网卡和查询地区

**节点解析和网页解析分开。** Cage 可按[订阅来源](https://github.com/Lee-xeo/Claude-Cage/blob/e39f2266d0bea55ace3db52ce59c878055c561f2/internal/managedproxy/source_dns.go)手动指定最多 4 个 HTTPS DoH 地址，只解析该来源的节点服务器域名。手动设置在刷新后保留。也可切回跟随来源，没有可用地址时使用全局节点解析。多个来源给同一节点域名指定不同 DNS 时，Cage 拒绝更改，保留原配置。AVM 的[节点绑定](https://github.com/ceenfay/product-faywork-avm/blob/da5d1e369a4868bd175513d9507506b7446d62da/docs/avm-network.md)固定已确认的节点地址。刷新来源不会替换正在使用的绑定。

**订阅凭据。** Cage 支持[HTTPS Basic 认证](https://github.com/Lee-xeo/Claude-Cage/blob/e39f2266d0bea55ace3db52ce59c878055c561f2/internal/managedproxy/fetch.go)，跳转到其他主机或端口时移除认证头。完整链接保存在受权限保护的宿主配置中。导入 [FlClash](https://github.com/Lee-xeo/Claude-Cage/blob/e39f2266d0bea55ace3db52ce59c878055c561f2/docs/guide/network.md) 时默认只复制节点，勾选后才保留订阅链接。AVM 每次下载订阅都要显式允许宿主联网，拒绝跳转，刷新时重新提供网址。

**网络复检与时区。** Cage 的[自动复检](https://github.com/Lee-xeo/Claude-Cage/blob/e39f2266d0bea55ace3db52ce59c878055c561f2/internal/workbench/network_recovery.go)首次等待 15 秒。只有宿主内存紧张、最新客机采样正常时，按时复检。客机内存紧张，或宿主内存紧张且缺少最新客机采样时，每轮最多推迟 5 分钟。同一出口 IP 和国家代码下，时区结果冲突时可以[沿用已确认的时区](https://github.com/Lee-xeo/Claude-Cage/blob/e39f2266d0bea55ace3db52ce59c878055c561f2/internal/workbench/region.go)。FayWork 判断能否联网时仍核对节点和地区许可，不能用时区代替出口证据。

Cage 可以在[出口网卡](https://github.com/Lee-xeo/Claude-Cage/blob/e39f2266d0bea55ace3db52ce59c878055c561f2/docs/guide/network.md)手动选择启用的 macOS、Windows 和 Linux VPN 隧道。自动模式不选这些隧道。手动选择后会同时核对[隧道身份和本地 IPv4](https://github.com/Lee-xeo/Claude-Cage/blob/e39f2266d0bea55ace3db52ce59c878055c561f2/internal/managedproxy/egress_interface.go)。接口断开时关闭外网，同名重建也可能需要重新选择。FayWork 当前固定代理节点，连接节点时使用宿主路由，没有指定 VPN 接口的入口。

Cage 的 [macOS 隧道识别](https://github.com/Lee-xeo/Claude-Cage/blob/e39f2266d0bea55ace3db52ce59c878055c561f2/internal/managedproxy/manual_egress_darwin.go)改用系统启动会话、接口编号和创建代次。VPN 正常收发数据也会更新接口变化时间，旧判断会让手选网卡误失效。旧设置升级后须重新确认一次。FayWork 的 [macOS 路由检查](https://github.com/ceenfay/product-faywork-avm/blob/da5d1e369a4868bd175513d9507506b7446d62da/internal/avmnet/route_darwin.go)与手选网卡是两项不同能力。复验时应区分正常传输、重建同名隧道和网关变化，分别记录能否继续使用原节点。

Cage 在[网络指南](https://github.com/Lee-xeo/Claude-Cage/blob/e39f2266d0bea55ace3db52ce59c878055c561f2/docs/guide/network.md)补充了固定出口的配置顺序。先连接 VPN，手选隧道和本地 IPv4，再应用最终节点。仅知道 VPN 出口 IP 不足以配置最终节点。手选隧道失效后需重新检查接口和出口。

Cage 采用首个有效的定位结果。若同一出口 IP 的设置检测与联网检查给出的国家或地区代码不同，且联网检查因地区规则失败，[诊断信息](https://github.com/Lee-xeo/Claude-Cage/blob/e39f2266d0bea55ace3db52ce59c878055c561f2/internal/workbench/safety.go)会列出[两次结果、来源和采样时间](https://github.com/Lee-xeo/Claude-Cage/blob/e39f2266d0bea55ace3db52ce59c878055c561f2/internal/workbench/location.go)。其中一次可能来自缓存。FayWork 应分别核对节点地址和地区证据。两次检测不一致时，要按上文的放行规则处理，不能只凭所选节点名称判定可联网。

Cage 的五个常规位置服务均不可用时，用户可以分别授权 [ipinfo.io 和 IP2Location.io](https://github.com/Lee-xeo/Claude-Cage/blob/e39f2266d0bea55ace3db52ce59c878055c561f2/internal/exitpolicy/location.go)。两项都默认关闭。启用后只经所选代理发送已测得的出口 IP，前者成功就不再查后者。两者仅支持国家或地区级判断，IP2Location 的时差也不能代替具体时区。FayWork 没有这两个备用开关，不能据此推断 VM 会向这两家发送出口信息。

## 0.2.7 的导入差异

Cage 增加了 [Shadowrocket 整段编码的 SOCKS5 链接](https://github.com/Lee-xeo/Claude-Cage/blob/e39f2266d0bea55ace3db52ce59c878055c561f2/internal/managedproxy/sharelink.go)和 [Quantumult X 的 VLESS WebSocket 配置](https://github.com/Lee-xeo/Claude-Cage/blob/e39f2266d0bea55ace3db52ce59c878055c561f2/internal/managedproxy/quantumult.go)。它能识别部分本机客户端保存的明文配置。只提供本机监听端口或不兼容私有格式时，[迁移指引](https://github.com/Lee-xeo/Claude-Cage/blob/e39f2266d0bea55ace3db52ce59c878055c561f2/docs/guide/network.md)要求另取可导出的节点资料。识别格式不保证线路可用。

FayWork 的节点只从用户选择的来源导入。支持 SOCKS5 连接并不保证能解析所有客户端的分享格式。升级测试应分别检查格式识别、节点锁定、VM 内的实际连接，以及解析失败后原节点与其他 VM 的绑定是否仍在。

## 私网授权

**哪些操作要重新登录。** Intel Mac 上用 AVM 0.3.2.111 和两个 Debian 13 客体核对了 12 项。私网默认关闭。A 手动断开后，开关机和迁盘试用仍保持断开。迁盘回退会清除身份。重新授权后，使用旧授权版本的 5 个请求均被拒绝。另一次迁盘确认后保留原身份。

克隆和加密备份恢复生成的新 VM 均未继承私网授权，原 VM 保留授权。快照回滚清除原身份，即使在回滚后另行授权，撤销回滚也不会保留两次授权中的任何一次。B 的身份保持不变，原终端应答 66 次。两台 VM 共 6 次启动和正常关机。使用合成身份和临时 APFS 卷，未绑定代理节点，未连接 Tailscale。实际登录、设备访问和端口连通仍需另验。

Cage 将[私网设备登录](https://github.com/Lee-xeo/Claude-Cage/blob/e39f2266d0bea55ace3db52ce59c878055c561f2/docs/guide/tailscale.md)保存在环境磁盘中。FayWork 的[设计和验收标准](https://github.com/ceenfay/product-faywork-app/issues/37)把设备身份留在宿主专用配置中。请勿用复制整个宿主配置目录的方式迁移 VM。

Cage 的[整盘恢复](https://github.com/Lee-xeo/Claude-Cage/blob/e39f2266d0bea55ace3db52ce59c878055c561f2/cmd/cage/disk_restore.go)在备份带有时区时会恢复地区设置。[账号映射](https://github.com/Lee-xeo/Claude-Cage/blob/e39f2266d0bea55ace3db52ce59c878055c561f2/internal/workbench/disk_accounts.go)会清除原代理节点绑定。请另行核对客体磁盘里的私网登录，不能据此认定旧设备已注销。

Cage 的[内置 Tailscale 面板](https://github.com/Lee-xeo/Claude-Cage/blob/e39f2266d0bea55ace3db52ce59c878055c561f2/internal/workbench/tailnet_plugin.go)在关闭 Claude 主机工具后仍可使用。管理操作继续检查可撤销的授权。这里的权限与[插件页面](04-agents-and-workbench.md#插件页面与工具授权)分开，关闭 Claude 的工具入口不会自动断开私网。FayWork 的设备与端口由目标 VM 的私网设置管理。

Cage 还支持切换到自建 Headscale、使用私网 HTTP 代理，或在添加公钥后经私网 SSH 登录环境。FayWork 的[私网功能](https://github.com/ceenfay/product-faywork-avm/blob/da5d1e369a4868bd175513d9507506b7446d62da/docs/avm-network.md)只向 VM 提供明确授权的设备和 TCP 端口。登录后不会开放从私网进入 VM 的 SSH 通道。

**版本范围**　FayWork 0.23.2.5 使用 AVM 0.3.2.80，没有私网入口。[FayWork 0.23.2.6](https://github.com/ceenfay/product-faywork-app/releases/tag/v0.23.2.6) 的桌面端与命令行使用 [AVM 0.3.2.93](https://github.com/ceenfay/product-faywork-avm/releases/tag/v0.3.2.93)。旧引擎不会显示私网管理入口。当前操作见[按设备授权私网访问](https://github.com/ceenfay/product-faywork-app/blob/c0e6f255baef212198451737f7e0fd414ea2a8da/docs/FAYWORK-ENVIRONMENTS.md#按设备授权私网访问)。

1. 启动目标 VM 并验证代理后，由用户显式登录。默认关闭。登录只建立这台 VM 的设备身份。
2. 对指定设备 ID 和 TCP 端口授权。VM 内使用当前分配的回环端口。服务不更改宿主路由和 DNS，不接受子网路由或出口节点。
3. 撤销某个端口会关闭该端口已建立的连接，其他有效授权可继续使用。代理暂停或失去许可会切断原有网络路径。手动断开后，重启仍保持断开。
4. 退出会移除本地授权。Tailscale 返回受理响应后，仍需在管理端核对设备是否删除。无节点密钥时客户端也可能回应成功，程序需核对当前登录及设备身份。
5. 正常重启、迁盘成功和迁盘复制阶段取消都保留原 VM 的登录。克隆、备份恢复、迁盘回退、快照回滚及撤销回滚都要重新授权。原 VM 的身份不会传给新副本。
6. 桌面端发起变更时，同时提交确认时读到的授权版本。如果 CLI 已经更换登录或变更授权，即使设备 ID 未变，AVM 也会拒绝旧请求。请刷新后重新确认。

在 Intel Mac 上用 AVM 0.3.2.93 做 99 次命令行调用，85 次成功，14 次按预期拒绝或取消。分别在磁盘写入中、磁盘写完但配置未完成、磁盘与配置均写完尚未切盘时取消。原盘、登录和授权都保留，另一台 VM 无法代为取消。手动断开后，在原盘、迁盘试用和确认迁盘三个阶段的 9 个模拟开停机检查点，仍保持断开且没有活动映射。使用合成身份，真实私网重连另验。

此前的 [AVM 0.3.2.89](https://github.com/ceenfay/product-faywork-avm/pull/13) 的 [Linux KVM 离线实测](https://github.com/ceenfay/product-faywork-avm/actions/runs/50654719909/job/156303926502)和 Intel Mac VZ 使用固定摘要的官方客户端和模拟对端。撤销 A 时 B 的连接继续。主动关闭管理通道后，Linux 在 39 毫秒内、Mac 在 86 毫秒内关闭原有连接并拒绝新连接。意外失联另有 15 秒的租约。并发请求只有一条生效，重放旧请求未恢复已撤销的端口。测试没有登录真实私网。要求上传数据平面审计日志或启用 Tailnet Lock 的组织仍需单独核对兼容性。

AVM 0.3.2.91 的源码测试使用合成登录，实际等待约 34 秒后观察到身份更新，两次重连都读到新值。退出 A 不影响 B。

在 Intel Mac 上用 AVM 0.3.2.93 和实际 Electron、预加载、IPC 与 Code 连续复验两轮。设备 ID 相同但登录已变时，旧确认失效。离线撤销只影响所选授权，退出后另一台 VM 保持原状。使用合成身份，未连接真实私网。

[AVM #14](https://github.com/ceenfay/product-faywork-avm/pull/14)修复了保存私网登录时意外退出留下临时文件的问题。在 0.3.2.89 上，注销、删除或回滚后，5 个中断场景各留下一份临时文件，未观察到旧授权重新生效。使用合成身份分别重放旧版和新版写入过程，两轮各 5 项均清除了能确认归属的文件。另一台 VM 的身份与授权保持不变。来源不明的文件保留，已确认归属但内容异常时会报告错误。

**私网工具如何避免碰到用户的 SSH 配置。** Cage 的[测试辅助函数](https://github.com/Lee-xeo/Claude-Cage/blob/9e6cb8c64b380ae10479b9f672264c1f0e11ca75/tools/tailnet/main_test.go)同时设置临时 `HOME` 和 `USERPROFILE`，先核对系统实际解析出的主目录，再允许测试写入。[Windows CI](https://github.com/Lee-xeo/Claude-Cage/blob/9e6cb8c64b380ae10479b9f672264c1f0e11ca75/scripts/ci-windows-build.ps1)也覆盖[切换控制服务器时保留原有 SSH 条目](https://github.com/Lee-xeo/Claude-Cage/blob/9e6cb8c64b380ae10479b9f672264c1f0e11ca75/tools/tailnet/control_url_test.go)。这批改动只涉及测试环境。FayWork 的私网登录与授权边界仍按上文验收。

## 停机与断网

使用 App 的早期候选与 AVM 0.3.2.100，已复核正常关机、挂载前启动失败与取消操作。超时后仍有可能存在运行中的 VM，请先检查[停机结果](01-vm-lifecycle.md#怎样创建和切换)。不要把切换环境、关闭窗口或关机超时当作已断网。需要先断开业务连接时，在对应环境暂停联网。代理绑定、地区复查和私网重新授权规则不变。Cage 的输入法及[手机重连](07-browser-collaboration.md#手机回到前台时可以恢复什么)更新未改变出口规则。

<details>
<summary>0.23.2.3 历史对比和早期方案</summary>

[对比目录与版本](README.md) · [浏览器运行位置](02-isolation.md) · [后续验收建议](06-priorities.md)

**产品目标。** VM 必须绑定代理才能联网。锁定最终代理节点的 IP，同时校验实际公网出口所在地区是否得到 Claude 和 ChatGPT 双方支持。公网 IP 或国家变化后仍满足条件就继续工作。未绑定、验证失败或手动暂停时保留离线工作能力。详见 [App #37](https://github.com/ceenfay/product-faywork-app/issues/37) 和 [AVM #1](https://github.com/ceenfay/product-faywork-avm/issues/1)。

**历史实现。** 下表记录 App `cd184566` 和 Cage `4dcedab2`。当时 App 仍有公网直连模式，代理模式只放行指定 IPv4 地址和 TCP 端口，应用须自行配置代理。下文的 AVM 目标尚待实现和验证。

## 每个阶段由谁负责

| 对比项 | FayWork | Claude-Cage |
| --- | --- | --- |
| 默认联网 | 新建表单默认选“公网”。工作账号可访问允许的公网 IPv4 目标 | 本机环境依赖受管代理。业务外网先关闭，通过关键检查后才获准联网 |
| 首次安装 | 即使选离线或代理，新 VM 仍先联网安装 Debian 系统工具。此时工作账号尚未创建。先应用离线规则，再建立工作账号并应用用户策略 | 镜像下载使用宿主网络，与业务代理分开。代理核心就绪后还要做环境检查 |
| 策略位置 | 管理连接在 VM 内应用 nftables 出站规则，保存到该 VM。普通工作账号不能借管理接口改规则 | 在受控虚拟网络和代理路径实施限制，联网检查与授权由控制服务管理 |
| 离线与切换 | 可在运行时切换公网、离线、指定代理。撤销放行时不保留旧的公网连接。保留必要的管理通信 | 可暂停外网，暂停会断开既有外部连接。用户手动暂停后需要主动恢复。部分 DNS 设置变更会重启环境 |
| 仅代理 | 只放行配置的 IPv4 地址和 TCP 端口。工具需自行配置代理，其他业务直连被拒绝 | 通过内置 Mihomo 和受管网络转发。代理不可用时不自动改走公网直连 |
| 地址与协议 | 公网模式允许 IPv4 TCP、UDP，拒绝私网及一组保留地址。指定 DNS 有单独规则，普通业务不放行 IPv6 | 本机模式默认经代理使用公网 IPv4 TCP，限制公网 UDP、IPv6、ICMP 及宿主和局域网直连 |
| 域名解析 | 公网默认用指定解析器和 DNS over TLS，可关闭 TLS。它不代表全机 DNS 只能走这一条路径 | 业务 DNS 可经代理使用 DoH，另区分节点域名解析、镜像下载和备用解析器 |
| 订阅与节点 | VM 管理器只收地址和端口，没有内置订阅、选节点、测速或中转链配置 | 支持导入 Clash/Mihomo 等配置、选择节点、测速和配置中转链 |
| 浏览器 | 宿主 Electron 经工作台的 SOCKS 通道访问 VM 网络。工具的上游代理设置不会自动传给所有浏览器请求 | VM 内浏览器参与实际出口采样，并与终端等路径的结果一起检查 |
| 故障与复检 | 规则能阻断未获准的目标。当前未对实际公网 IP 做周期核对，也不根据出口变化撤销联网许可 | 核对出口、DNS、浏览器等证据。发现不符合策略时暂停，无法确认时按联网许可有效期处理并复检 |
| 出口检测报错 | 管理窗口会报告网络设置失败的步骤和错误，尚无多服务公网出口检测报告 | 多项出口检测遇到相同原因时合并展示，保留受影响的服务名，诊断记录分开保存各次耗时和错误 |
| 私网 | 当前没有为受管 VM 提供 Tailscale 登录与设备管理入口 | 支持主动启用 Tailscale，在私网权限范围内使用服务 |

## Cage 如何检查出口

| 检查 | 能确认什么 | 还需核对什么 |
| --- | --- | --- |
| 导入配置 | 核心可解析节点参数 | Cage [区分节点参数错误与校验进程中断](https://github.com/Lee-xeo/Claude-Cage/blob/4dcedab296423102b83c7cd9737497b8739bf45d/internal/managedproxy/core.go#L150-L190)。即使[静态校验通过](https://github.com/Lee-xeo/Claude-Cage/blob/4dcedab296423102b83c7cd9737497b8739bf45d/docs/guide/network.md#L68)，仍需实际连接 |
| 连接节点 | 代理服务可达 | 需要验证未单独配置代理的程序、浏览器和业务 DNS 走了预期路径 |
| 检查出口 | 外部服务本次观察到的公网 IP | [最终节点](https://github.com/Lee-xeo/Claude-Cage/blob/4dcedab296423102b83c7cd9737497b8739bf45d/internal/controlapi/proxy.go#L11-L19)与[该节点允许的 IP 变化](https://github.com/Lee-xeo/Claude-Cage/blob/4dcedab296423102b83c7cd9737497b8739bf45d/docs/guide/network.md#L199-L209)是两项设置。同一节点可能使用动态地址，不同节点也可能共用公网 IP |
| 持续复检 | 当前证据是否仍在有效期内 | Cage 发现违规即暂停，探测超时则在原许可期内重试，到期仍无法确认就关闭外网。其地区限制和许可时长属于 Cage 产品策略 |

## FayWork 如何验证节点锁定

代理节点是 VM 连接的代理服务器，公网出口是目标网站看到的来源地址。A 锁定甲的服务器 IP 后，甲可以从多个公网地址转发请求。节点身份与实际出口地区要分别验证。

**地区规则。** 采用 [Anthropic 的地区政策](https://www.anthropic.com/legal/supported-regions)与 [OpenAI 的 ChatGPT 及 API 支持名单](https://help.openai.com/en/articles/7947663-chatgpt-and-openai-api-supported-countries-and-territories)的交集。2026-12-17 核对时，两方均有地区细则。规则需要记录来源、日期和版本，处理别名、属地及局部例外。遇到不能确认的例外区域不签发新许可。IP 定位只反映采样时的出口，不能证明每条连接的路径或用户、组织的服务使用资格。

| 情况 | 目标行为 | 验收依据 |
| --- | --- | --- |
| 新建 VM、旧版公网配置升级或代理未确认 | 保持离线，保留管理通道、已授权文件和 VM 自己的本地服务 | 核对首次启动和安装依赖的流量，代理生效前没有业务外联。旧版配置不会自动恢复直连 |
| A 应用甲，B 应用乙 | 受管路径、DNS、出口地区和隔离检查通过后分别放行 | 不给应用另设代理。对照两个代理的连接记录与 VM 出站记录，核实终端、Agent、插件、MCP、浏览器和下载各走自己的出口 |
| 甲的公网出口改变 | 两地均在共同支持范围内就继续，不锁定公网 IP 或国家。任一方不支持就立即切断 A 的业务外网 | 用可控样本模拟同国换 IP、美国变为日本、仅一方支持和地区例外。检查旧连接和新请求，B 的任务持续 |
| 订阅中出现同名节点或域名解析到新地址 | 保留锁定地址并提示重新确认，原地址失效时保持断网 | 测速和刷新不能直接更换最终节点。链式代理只能在明确授权的中转范围内切换，检查最终节点，不能仅凭首跳判定 |
| 代理、认证、网络路径失效或地区证据冲突 | 立即阻断受影响 VM 的业务外网。不得回退到公网、宿主 DNS 或其他最终节点 | 模拟进程退出、断线、旧检测迟到、主机换网和休眠唤醒，核对旧连接失效、受控复检和其他 VM 的正常运行 |
| 仅出口探测超时 | 首次检查失败不放行。运行中仅在原许可剩余时间内重试，不续期，到期断网 | 参考 Cage 的[许可时长](https://github.com/Lee-xeo/Claude-Cage/blob/4dcedab296423102b83c7cd9737497b8739bf45d/internal/cage/gate.go#L18-L23)和[超时判定](https://github.com/Lee-xeo/Claude-Cage/blob/4dcedab296423102b83c7cd9737497b8739bf45d/internal/cage/gate_probe.go#L136-L145)。最长 90 秒从上次有效授权计算 |
| 手动暂停或换节点 | 立即断开旧连接。手动暂停须主动恢复，换节点须验证新路径 | 重开客户端、自动重检、刷新订阅都不能解除手动暂停。新节点不可用时不退回旧节点 |

## 管控放在哪里

**手机连接和 VM 上网分别管控。** 电脑与手机在[发现其他中转](https://github.com/ceenfay/product-faywork-app/blob/9cb33eaff59bbee6c2273b1ca9ec30dcb2d1c9b0/packages/core/src/bridge-nodes.ts)时会拒绝公网中转推荐的本机或内网 IP。这个检查只管工作台连接，不会改变 AVM 给某台 VM 选定的代理节点。

当前 FayWork 由 [VM 内的防火墙](https://github.com/ceenfay/product-faywork-app/blob/cd1845665ef6f02138afb13f640808ebaca60243/packages/desktop/src/main/faywork/vm-egress.ts#L12-L37)限制目标。Cage 在[宿主虚拟网络](https://github.com/Lee-xeo/Claude-Cage/blob/4dcedab296423102b83c7cd9737497b8739bf45d/internal/vm/networkconfined.go#L15-L29)核对网络路径，由[宿主侧进程](https://github.com/Lee-xeo/Claude-Cage/blob/4dcedab296423102b83c7cd9737497b8739bf45d/internal/cage/gate.go#L18-L74)执行限时许可。agent-vm 也在[宿主侧加载网络策略](https://github.com/sylvinus/agent-vm/blob/59f7a38871203a7327c761383453b1443250ff91/internal/limaembed/limaembed.go#L45-L65)。

**AVM 的接入目标**

- **同一用户共用节点库。** 支持订阅、配置文件、分享链接、手填节点。参考 Cage [节点来源和选择](https://github.com/Lee-xeo/Claude-Cage/blob/4dcedab296423102b83c7cd9737497b8739bf45d/internal/managedproxy/store.go#L63-L97)，将选中节点、路径版本、锁定地址、联网许可和暂停状态按 VM 分开。凭据留在宿主，Desktop 和 CLI 共用 AVM。切换查看、退出客户端不改变已运行 VM 的策略。
- **从启动时约束虚拟网络。** 参考 Cage 的受管 Mihomo 和宿主侧检查，单独验证 VZ 与 QEMU。宿主下载引擎和镜像、准备节点解析，与 VM 内第一条外部请求分开处理。离线准备使用已校验的资源，不允许 VM 临时直连软件源。
- **默认公网范围。** 联网后允许普通公网网站，不设网站名单。业务 IPv4 TCP 和加密 DNS 走本 VM 的代理，未支持的公网 UDP、IPv6 和 ICMP 默认阻断。隔离宿主、局域网、其他 VM 和管理接口。私网能力单独授权。策略不修改宿主系统代理和 DNS，也不接管本机、WSL 或普通 SSH。
- **无界面也能管控。** 纯命令行用户无需启动 Desktop。运行工作命令可自动启动已停止的目标 VM，先落实网络策略。查询命令不唤醒 VM。新接入的[VM 浏览器](07-browser-collaboration.md)与终端使用同一受管出口。

## 一个容易误判的例子

以当前 App 的旧版验证流程为例，先在 VM A 的公网模式下确认一个 HTTPS 服务可访问。切到“指定代理出口”，用同一工具直连刚才的目标时被规则拒绝，同时能连接配置的代理端口。恢复公网后原目标再次可用。这组结果能说明 **A 对该目标的直连限制生效**。

再让未配置应用代理的工具访问同一服务，核对代理端确实收到请求，并在断开代理后重试。前一组测试只能证明限制目标生效，后一组才能检查透明转发和断线阻断。查一次公网 IP 无法证明任何一条连接必经指定节点。

## 已有证据和待验证项

- **已验证**　FayWork 双 VM 验收检查了公网 HTTPS、切离线后阻断、恢复公网、放行指定测试端点、拒绝其他公网直连，以及公网模式阻断一个已确认在线的宿主测试服务。
- **仍需验证**　上述端点是受控测试服务。尚未在真实代理下验证透明转发、业务 DNS、节点锁定、地区核验和故障阻断。VM 内的防火墙也不能证明在客机管理员或内核失守时仍能强制同一策略。
- **复核范围**　首次安装、日常运行、网络切换和断线恢复应分别检查。宿主下载资源和 VM 里的业务流量需要分开记录。

## 核对依据

- FayWork 的[默认配置](https://github.com/ceenfay/product-faywork-app/blob/cd1845665ef6f02138afb13f640808ebaca60243/packages/desktop/src/main/faywork/environment-control.ts#L49-L57)、[出站规则](https://github.com/ceenfay/product-faywork-app/blob/cd1845665ef6f02138afb13f640808ebaca60243/packages/desktop/src/main/faywork/vm-egress.ts)、[部署与 DNS](https://github.com/ceenfay/product-faywork-app/blob/cd1845665ef6f02138afb13f640808ebaca60243/packages/desktop/src/main/faywork/lima-vm.ts#L278-L291)、[初始化顺序](https://github.com/ceenfay/product-faywork-app/blob/cd1845665ef6f02138afb13f640808ebaca60243/docs/FAYWORK-ENVIRONMENTS.md#L33-L41)和[真实 VM 的网络检查](https://github.com/ceenfay/product-faywork-app/blob/cd1845665ef6f02138afb13f640808ebaca60243/scripts/probe-faywork-manager.mjs#L352-L398)。
- Cage 的[代理与出口检查](https://github.com/Lee-xeo/Claude-Cage/blob/4dcedab296423102b83c7cd9737497b8739bf45d/docs/guide/network.md)、[联网许可及复检](https://github.com/Lee-xeo/Claude-Cage/blob/4dcedab296423102b83c7cd9737497b8739bf45d/docs/guide/network.md#L211-L232)、[许可实现](https://github.com/Lee-xeo/Claude-Cage/blob/4dcedab296423102b83c7cd9737497b8739bf45d/internal/cage/gate.go)、[检测失败汇总](https://github.com/Lee-xeo/Claude-Cage/blob/4dcedab296423102b83c7cd9737497b8739bf45d/internal/cage/gate_probe.go#L164-L182)、[网络恢复](https://github.com/Lee-xeo/Claude-Cage/blob/4dcedab296423102b83c7cd9737497b8739bf45d/internal/workbench/network_recovery.go)和[私网](https://github.com/Lee-xeo/Claude-Cage/blob/4dcedab296423102b83c7cd9737497b8739bf45d/docs/guide/tailscale.md)。

</details>
