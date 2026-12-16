# 网络、代理与出口验证

[对比目录与版本](README.md) · [浏览器运行位置](02-isolation.md) · [后续验收建议](06-priorities.md)

**“指定代理出口”在两边的含义不同。** FayWork 可以限制 VM 只连一个代理地址，程序还要懂得如何使用它。Cage 还负责把业务流量送到所选节点，并检查外部服务看到的出口。代理服务器地址和最终公网 IP 可能不同。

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

## 一个容易误判的例子

先在 VM A 的公网模式下确认一个 HTTPS 服务可访问。切到“指定代理出口”，用同一工具直连刚才的目标时被规则拒绝，同时能连接配置的代理端口。恢复公网后原目标再次可用。这组结果能说明 **A 对该目标的直连限制生效**。

要判断最终从哪个公网 IP 出去，还需经真实代理访问外部服务，分别核对终端、浏览器和插件等路径。即便单次采样一致，也不能证明所有时刻和所有流量的出口一致。

## 已有证据和待验证项

- **已验证**　FayWork 双 VM 验收检查了公网 HTTPS、切离线后阻断、恢复公网、放行指定测试端点、拒绝其他公网直连，以及公网模式阻断一个已确认在线的宿主测试服务。
- **仍需验证**　上述代理端点是受控测试服务。尚未用真实代理链证明最终 IP、节点切换和浏览器各路径长期一致。VM 内的防火墙也不能证明在客体管理员或内核失守时仍能强制同一策略。
- **复核范围**　首次安装、日常运行、网络切换和断线恢复应分别检查。宿主下载资源和 VM 里的业务流量需要分开记录。

## 核对依据

- FayWork 的[默认配置](https://github.com/ceenfay/product-faywork-app/blob/cd1845665ef6f02138afb13f640808ebaca60243/packages/desktop/src/main/faywork/environment-control.ts#L49-L57)、[出站规则](https://github.com/ceenfay/product-faywork-app/blob/cd1845665ef6f02138afb13f640808ebaca60243/packages/desktop/src/main/faywork/vm-egress.ts)、[部署与 DNS](https://github.com/ceenfay/product-faywork-app/blob/cd1845665ef6f02138afb13f640808ebaca60243/packages/desktop/src/main/faywork/lima-vm.ts#L278-L291)、[初始化顺序](https://github.com/ceenfay/product-faywork-app/blob/cd1845665ef6f02138afb13f640808ebaca60243/docs/FAYWORK-ENVIRONMENTS.md#L33-L41)和[真实 VM 的网络检查](https://github.com/ceenfay/product-faywork-app/blob/cd1845665ef6f02138afb13f640808ebaca60243/scripts/probe-faywork-manager.mjs#L352-L398)。
- Cage 的[代理与出口检查](https://github.com/Lee-xeo/Claude-Cage/blob/cbdfc3c3dc8941629ca1637ecaea9d8dc1bf0024/docs/guide/network.md)、[联网许可及复检](https://github.com/Lee-xeo/Claude-Cage/blob/cbdfc3c3dc8941629ca1637ecaea9d8dc1bf0024/docs/guide/network.md#L211-L232)、[许可实现](https://github.com/Lee-xeo/Claude-Cage/blob/cbdfc3c3dc8941629ca1637ecaea9d8dc1bf0024/internal/cage/gate.go)、[检测失败汇总](https://github.com/Lee-xeo/Claude-Cage/blob/cbdfc3c3dc8941629ca1637ecaea9d8dc1bf0024/internal/cage/gate_probe.go#L164-L182)、[网络恢复](https://github.com/Lee-xeo/Claude-Cage/blob/cbdfc3c3dc8941629ca1637ecaea9d8dc1bf0024/internal/workbench/network_recovery.go)和[私网](https://github.com/Lee-xeo/Claude-Cage/blob/cbdfc3c3dc8941629ca1637ecaea9d8dc1bf0024/docs/guide/tailscale.md)。
