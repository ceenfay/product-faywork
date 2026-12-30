# 浏览器空间、旁观与接管

[对比基准](README.md) · [环境隔离](02-isolation.md) · [网络策略](03-network.md) · [验收进度](06-priorities.md)

## 一个工作台，两种操作方式

要在 VM A 里登录邮箱，先切到 A，再从右上角进入空间总览。点卡片放大为完整浏览器，完成登录。获得站点和任务授权的 Agent 可在 A 的其他普通空间使用站点允许共享的登录状态。切到 VM B 还要单独登录。查看 B 时，A 里的任务仍然运行。

| 在哪里 | 点右上角的浏览器按钮 | 如何继续 |
| --- | --- | --- |
| 工作台 | 工作台缩小淡出，显示当前环境的空间卡片 | 点击卡片或新建个人空间 |
| 全页浏览器 | 当前页面缩回对应卡片 | 选择另一空间，或在总览切换环境 |
| 空间总览 | 返回先前工作台 | 原有对话和其他工具继续保留 |

右上角入口取代旧边栏。浏览器工具栏、控制条和卡片跟随工作台主题，网页保留自己的外观。切换时可减少动态效果。详见[操作说明](https://github.com/ceenfay/product-faywork-app/blob/c0e6f255baef212198451737f7e0fd414ea2a8da/docs/FAYWORK-BROWSER.md)和[界面实现](https://github.com/ceenfay/product-faywork-app/blob/c0e6f255baef212198451737f7e0fd414ea2a8da/packages/desktop/src/renderer/src/components/BrowserSpaces.tsx)。

**动画和控制条复验。** 工作台缩小淡出。两个空间从卡片展开再缩回原卡片，6 段动画各 220 毫秒。浅色、深色、跟随系统、调色板和减少动效均已检查。控制条按空间记住位置，支持触摸拖动、方向键微调、Esc 取消拖动、双击或 Home 复位，在三种窗口尺寸下均未越界。

从浏览器返回原工作台，键盘焦点和草稿选区会恢复。在已测的环境切换中，原草稿没有收到后续输入。另需检查注册在整个窗口上的快捷键。切换过程中离开的空间也不会因动画完成而再次弹出。旁观断线时可读取重新打开的提示。用 Chromium 151 和模拟后端核对了键盘输入、无障碍树、正常动画与减少动态效果。

**在浏览器里收到用量提醒。** 从 [0.23.2.12](https://github.com/ceenfay/product-faywork-app/releases/tag/v0.23.2.12) 起，进入总览或浏览器空间时，工作台的[用量卡片](https://github.com/ceenfay/product-faywork-app/blob/606eb6a8c5166f38944ac7f2ae8e4a6cdb8bd626/packages/desktop/src/renderer/src/components/UsageBar.tsx)会收起。即使卡片被固定，也不会挡住浏览器。此时点击用量提醒，返回工作台后才会打开卡片。

## 谁能操作

**大倍率下也能停止。** [0.23.2.12](https://github.com/ceenfay/product-faywork-app/releases/tag/v0.23.2.12) 在窄窗口把任务名称、控制状态和操作分行显示。原样式在英文 301 × 201 视口中挤掉接管状态，继续放大会把停止按钮挤到窗口外。[回归测试](https://github.com/ceenfay/product-faywork-app/blob/606eb6a8c5166f38944ac7f2ae8e4a6cdb8bd626/packages/desktop/scripts/smoke-browser-spaces.mjs)同时检查中英文、键盘焦点和按钮中心点击。隐藏的 Electron 44.12.1 窗口用菜单缩放处理器实测两种语言和两种控制状态，各 19 档。最高 500% 时两种语言均能停止并返回个人空间。使用测试任务和画面，标签栏与地址栏仍占较多空间。

**后台空间新开标签后继续输入。** [0.23.2.12 的复现](https://github.com/ceenfay/product-faywork-app/actions/runs/52335068405/job/161863677087)中，切回 VM 里较早的个人页面时，已点中输入框，12 秒后标题仍未更新。0.23.2.13 在[控制连接](https://github.com/ceenfay/product-faywork-app/blob/beb45a7d33dd990df57bb8ffb14f07a2c958e2ba/packages/desktop/src/main/browser/browser-surface.ts)有效期间为[对应的 Chromium 页面](https://github.com/ceenfay/product-faywork-app/blob/beb45a7d33dd990df57bb8ffb14f07a2c958e2ba/packages/desktop/src/main/browser/guest-chromium.ts)保持输入焦点。旁观者不能借此输入。切换、交还或断线后拒绝旧连接的排队操作。

[Linux 双 VM 专项验证](https://github.com/ceenfay/product-faywork-app/actions/runs/52473302560/job/162329944604)用与合入提交相同的代码树运行两个真实来宾和隔离测试页。57 项通过，覆盖同一 VM 内两个 Agent 空间和一个个人空间。个人页输入、另一空间打开新标签后续写、接管后输入均核对了来宾画面和标题。Agent 操作由脚本驱动，未接入模型账号。

[0.23.2.13 的组件复验](https://github.com/ceenfay/product-faywork-app/issues/35#issuecomment-8184465271)另用真实 Chromium 和模拟传输核对工作台。[Linux](https://github.com/ceenfay/product-faywork-app/actions/runs/52507007798/job/162443018403) 上的 9 次输入都同步到页面和标签，另核对了 2 次旁观操作与 6 次已失效输入。[Apple Silicon](https://github.com/ceenfay/product-faywork-app/actions/runs/52503678141/job/162431713980) 上执行了浏览器空间、快捷键和收件箱交互。两次均使用临时配置，未实测实体键盘和系统缩放。

**交接时鼠标还按着。** [0.23.2.13 的复现](https://github.com/ceenfay/product-faywork-app/actions/runs/52533814934/job/162533804626)中，旧端按住鼠标后交出控制权，旧端迟到的抬键已被拦截，新端第一次滚动时页面仍认为鼠标按下。[修复候选](https://github.com/ceenfay/product-faywork-app/issues/69#issuecomment-8187401369)在交接时取消拖动、释放按键。[同一 Linux 机器复测](https://github.com/ceenfay/product-faywork-app/actions/runs/52530999517/job/162524180191)时，滚动恢复正常，交接本身未触发点击，接手者主动点击只生效一次。两轮均使用独立 Chromium 和模拟手机请求。修复随 [2026.12.1.1](https://github.com/ceenfay/product-faywork-app/releases/tag/v2026.12.1.1) 交付。[App #69](https://github.com/ceenfay/product-faywork-app/issues/69) 单独记录安装包的交接验证。

**窄窗口下的备用字体。** [Linux 复测](https://github.com/ceenfay/product-faywork-app/actions/runs/52348846063/job/161910948993)发现，180 × 120 的英文视口仍可能截断状态。0.23.2.13 调整了[浮窗换行](https://github.com/ceenfay/product-faywork-app/blob/beb45a7d33dd990df57bb8ffb14f07a2c958e2ba/packages/desktop/src/renderer/src/components/browser-spaces.css)。[交互检查](https://github.com/ceenfay/product-faywork-app/blob/beb45a7d33dd990df57bb8ffb14f07a2c958e2ba/packages/desktop/scripts/smoke-browser-spaces.mjs)覆盖中英文及备用字体，逐个确认按钮文字、键盘焦点和点击位置。

**隐藏看板的快捷键。** 复核 [0.23.2.8 的任务看板](https://github.com/ceenfay/product-faywork-app/blob/3e649149ec4742c2851e30d788e99eadd77c9bd0/packages/desktop/src/renderer/src/components/TaskBoard.tsx#L104-L115)时，从看板进入总览或旁观 Agent 空间，再按快速新建键，返回后能看到新建框。默认的 N 和改绑的 J 均可复现。没有创建任务，浏览器也没有收到输入。页面上的控件虽然失去焦点，挂在窗口上的快捷键监听仍可能响应。[App #35](https://github.com/ceenfay/product-faywork-app/issues/35) 同时跟踪浮窗操作和快捷键的归属。

**回到工作台再继续。** 从 [0.23.2.12](https://github.com/ceenfay/product-faywork-app/releases/tag/v0.23.2.12) 起，进入总览或浏览器空间后，[工作台的按键处理](https://github.com/ceenfay/product-faywork-app/blob/606eb6a8c5166f38944ac7f2ae8e4a6cdb8bd626/packages/desktop/src/renderer/src/workbench-input.ts)会暂停。快速新建、聊天搜索和切换差异文件不会误改后台页面。任务草稿保留，聊天和文件选区的评论框暂时收起，返回后可继续编辑。已开始的快捷键录制会取消，须重新开始。Intel Mac 上用实际工作台组件复核了鼠标和键盘切换。Windows、Linux 键位只做了模拟。

**旁观时整扇浏览器都锁定。** 用 App 合入提交 `c0e6f255` 和候选 `f94896e0` 的同一代码树复验。右上角打开 A 的三张空间卡片。进入 Agent 空间后，新建标签、关闭标签、地址栏和环境菜单都不会响应悬停、点击或焦点请求。网页也收不到输入。可拖动控制条，避免挡住正在看的内容。

**接管和交还。** 接管时丢弃 Agent 尚未返回的读取结果，隐藏预览，拒绝第二个客户端抢占。接管者能新开、操作和关闭共用该环境登录的标签。另一空间的 Agent 继续工作。切到 B 时，A 的旧画面、输入和断线事件不会影响 B。重新连接后仍需明确交还。停止任务后页面归本人操作。

这次在 Intel Mac 上使用无头 Chromium 151 和真实 React 组件，核对了 303 个应用源码文件。两个独立浏览器上下文分别使用测试登录。由脚本扮演 Agent，模拟环境状态、消息桥接和中文组合输入，文字只提交一次。未启动 VM 或 Electron 桌面，未测试系统输入法、外部账号和模型。

**新增控件会不会漏掉？** 同一组临时按钮和输入框强制开启了指针事件。旁观时，悬停、点击、滚轮、按键和模拟触摸都没有触发事件。接管后控件记录 19 个事件。交还后事件再次归零，输入内容仍然保留。三个阶段的操作都没有传给底下的网页。

同一空间全部标签同一时刻只有一个操作者。不同空间可并行。旁观时整块浏览器区域禁止人工输入，包括环境选择、标签栏、快捷键和网页。右上角切换按钮和可拖动控制条在边界外。接管后，FayWork 暂停该 Agent 经浏览器接口读写这组标签。处理完敏感内容后再显式交还。点「停止」会把空间转为个人空间并保留标签，同时尝试中断对应对话的当前轮次。其他空间和后续轮次不受影响。

浏览器与终端共用 VM 内的工作账号。空间控制权只约束 FayWork 浏览器接口，不能阻止同一账号下能执行任意命令的程序读取浏览器资料。处理不同敏感级别的资料时，请分别使用独立的环境。

执行端复查连接、空间、标签与控制权。切换后迟到的按键、截图或接管结果不能套用到另一个空间。已断线的 VM 页面要先重连。首次缺少浏览器时，先确认镜像和网络条件，再重试安装。手机通过桌面同意后可限时操作一个标签。授权范围和触控验证见 [App 操作说明](https://github.com/ceenfay/product-faywork-app/blob/c0e6f255baef212198451737f7e0fd414ea2a8da/docs/FAYWORK-BROWSER.md)。

手机接管静止页面时，连续两次收到相同图片，Android 可能只通知一次加载完成。FayWork [只在同一次授权内复用已经显示的图片](https://github.com/ceenfay/product-faywork-app/blob/c0e6f255baef212198451737f7e0fd414ea2a8da/packages/mobile/src/phone-browser.ts)。图片改变后仍等新图加载完成。[接管页面](https://github.com/ceenfay/product-faywork-app/blob/c0e6f255baef212198451737f7e0fd414ea2a8da/packages/mobile/src/screens/PhoneBrowserScreen.tsx)在重新授权时会重建输入框和触控区域。上一轮的输入、加载错误和结束按钮不再影响新页面。

**两部手机同时请求同一个空间时。** 在受控连接中，桌面只批准甲，乙和甲的另一条连接都拿不到画面。改为批准乙后，甲迟到的中文输入被拒绝。乙断线后即使同一设备重新连入，也必须重新授权。切到 B 后 A 的授权失效，原 Agent 仍暂停，明确交还才继续。此项使用真实的工作台、手机请求处理程序和 Chromium，未连接实体手机。

**Android 0.23.2.7 复测。** [Android 16 模拟器](https://github.com/ceenfay/product-faywork-app/actions/runs/51910496403/job/160494837702)完成三次授权，触摸命中测试页面。第 3、4、5 帧各读回预期草稿。测试输入法执行两次预编辑和一次提交，点击插入只写入 1 次中文内容。同一授权内重复图片收到确认，下一张不同图片能显示。桌面撤权、手机停止控制或按 Home 后，过期操作均被拒绝。恢复前台不会自动接管，明确交还后 Agent 才继续。使用测试页面和受控 Agent，真机与日常输入法仍待验。

[真实 Electron 初测](https://github.com/ceenfay/product-faywork-app/actions/runs/50301035999/job/155154832066)发现系统菜单能让隐藏工作台弹出环境管理窗口。[修复后](https://github.com/ceenfay/product-faywork-app/actions/runs/50303871133/job/155164493626)同一次菜单操作在工作台正常打开窗口，在旁观和接管时均未抢焦点。浏览器自身的环境菜单在接管后可用。另验窗口禁用期间到达的失败通知、浅色和深色主题、减少动态效果、拖动控制条、按空间记住位置与交还控制。触控通过模拟输入验证。

在 [Windows x64](https://github.com/ceenfay/product-faywork-app/actions/runs/50317503331/job/155211358298)、[Apple Silicon](https://github.com/ceenfay/product-faywork-app/actions/runs/50331648575/job/155260592310) 和 Intel Mac 上，用真实 Electron 菜单和预加载脚本分别验证了四次菜单操作。进入空间前、返回工作台后均能打开环境管理。旁观和接管期间，隐藏工作台都没有抢焦点。该测试用脚本提供页面画面与后端响应。

[Linux 实测](https://github.com/ceenfay/product-faywork-app/actions/runs/50256333748/job/155003715048)让个人空间保留输入草稿，两个 Agent 分别在后台填写表单和打开弹窗。Windows 和 Linux 的后台标签保留在原窗口中并保持隐藏，操作时网页仍能刷新。手机授权、中文输入、接管和拒绝过期输入使用的是隔离测试站点和手机客户端协议。

[Windows 初测](https://github.com/ceenfay/product-faywork-app/actions/runs/50260340859/job/155017171440)能找到后台链接，点击时却等不到画面刷新。[Windows 复测](https://github.com/ceenfay/product-faywork-app/actions/runs/50261878119/job/155022358314)和 [Apple Silicon](https://github.com/ceenfay/product-faywork-app/actions/runs/50260340859/job/155017171160)分别运行了隐藏窗口中的真实 Chromium 和工作台组件。两边都通过了后台操作、卡片展开和收起、旁观拦截、可拖动控制条和接管。组件验收使用模拟画面与消息，网络和登录隔离另由双 VM 检查。

合入后另做 13 项停止操作检查。A 和 B 并行时点 A 的「停止」，只有 A 的原轮次中断，两个标签保留，B 沿用原控制权完成 5 次输入。会话或轮次变化后的旧请求未误停新任务。接管后新增的第三个标签也能保留。使用实际 React 事件与合入代码的控制、权限和会话处理逻辑，页面、传输和 Agent 使用内存替身。

## 手机回到前台时可以恢复什么

**后台画面与操作权。** Cage 主线支持把 [Desktop 实例分屏或互换位置](https://github.com/Lee-xeo/Claude-Cage/blob/16d6f710e3f22d650c7717ae0aa7380f273b4d97/ui/src/desktop-layout.mjs#L69-L86)。已连接、当前聚焦的本地 Desktop 在窗口短暂被遮住时，可[保留连接一分钟](https://github.com/Lee-xeo/Claude-Cage/blob/16d6f710e3f22d650c7717ae0aa7380f273b4d97/ui/src/window-visibility.js#L43-L57)，此时[暂停画面并关闭输入](https://github.com/Lee-xeo/Claude-Cage/blob/16d6f710e3f22d650c7717ae0aa7380f273b4d97/ui/src/account-desktops.jsx#L710-L724)。普通浏览器在满足保留条件时只有两秒。账号浏览器的小范围重绘可[只取发生变化的行](https://github.com/Lee-xeo/Claude-Cage/blob/16d6f710e3f22d650c7717ae0aa7380f273b4d97/internal/workbench/browser_frames.py#L299-L333)。这些时长针对画面传输。FayWork 切到别的空间后，原空间中获授权的 Agent 可以继续工作，返回旁观时仍需明确接管。

**放大一个分屏后再隐藏窗口。** 在窗口仍可见时，Cage 可以保留其他分屏的连接。隐藏整个窗口后，[后台分屏会释放画面连接](https://github.com/Lee-xeo/Claude-Cage/blob/9e6cb8c64b380ae10479b9f672264c1f0e11ca75/ui/src/account-desktops.jsx#L710-L718)，只有满足保留条件的当前 Desktop 还有缓冲时间。[窗口测试](https://github.com/Lee-xeo/Claude-Cage/blob/9e6cb8c64b380ae10479b9f672264c1f0e11ca75/ui/scripts/desktop-tabs-smoke.mjs)分别检查其他画布已移除和当前画布仍保留。对照 FayWork，要分开检查画面传输、空间操作权和后台任务进度。

Cage 的[手机桌面连接](https://github.com/Lee-xeo/Claude-Cage/blob/e39f2266d0bea55ace3db52ce59c878055c561f2/internal/workbench/mobile_browser.go)在断开时记下配对方、解锁周期和之前的窗口。手机重新请求画面时，只有配对和授权仍有效、[原窗口仍可验证](https://github.com/Lee-xeo/Claude-Cage/blob/e39f2266d0bea55ace3db52ce59c878055c561f2/internal/cage/phone-desktop/view.py)，才恢复显示。它会核对窗口、进程启动时间和系统启动标识，重新签发输入凭据。原窗口已关闭、换成了别的窗口或授权失效，都不会代为启动 Claude Desktop。恢复完成前不接受旧输入。见[上游测试](https://github.com/Lee-xeo/Claude-Cage/blob/e39f2266d0bea55ace3db52ce59c878055c561f2/internal/workbench/mobile_desktop_resume_test.go)。

FayWork 的[手机浏览器](https://github.com/ceenfay/product-faywork-app/blob/c0e6f255baef212198451737f7e0fd414ea2a8da/packages/mobile/src/screens/PhoneBrowserScreen.tsx)操作桌面端明确授权的标签。重新连上电脑后仍要核对授权和目标。验证时让手机在控制 A 的过程中退到后台，再让电脑关闭 A、接管 A 或切到 B。旧画面和迟到的触控、输入法提交都不能作用于 B，过期的授权也不能复用。这项检查和[手机重连 SSH](04-agents-and-workbench.md#手机提醒与审批)分开验收。

### 桌面画面和浏览器控制权

Cage 的 Claude Desktop 会话从[客体显示设置](https://github.com/Lee-xeo/Claude-Cage/blob/662e4bbcba150de19569c1fbe5405ee43d410adb/internal/cage/claude-desktop-session.sh#L43-L50)读取分辨率，未配置时使用 1600 × 1000。启动时根据图形设备权限[选择渲染参数并按需开启账号调试日志](https://github.com/Lee-xeo/Claude-Cage/blob/662e4bbcba150de19569c1fbe5405ee43d410adb/internal/cage/claude-desktop-session.sh#L169-L186)。这些变化涉及客体桌面的画面与诊断。FayWork 的 Chromium 空间仍需分别验证标签焦点、输入归属和交还控制后的旧请求。

## 浏览器在哪里

**先核对画面来自哪里。** [窗口路由](https://github.com/ceenfay/product-faywork-app/blob/9cb33eaff59bbee6c2273b1ca9ec30dcb2d1c9b0/packages/desktop/src/main/environments/desktop-environments.ts)同时校验所属主机、当前连接和这次查看的标识。即便从 A 切到 B 再回 A，切走前请求的截图和迟到的操作都会被丢弃。断开不会把原来宾的页面转到本机。

**先区分进程和网络出口。** FayWork 选择受管 VM 时，Chromium 在 VM 内运行，工作台显示画面并转交操作。Cage 的账号浏览器可以运行在客体内。0.2.9 另有可选的 [Camoucat 主机插件](https://github.com/Lee-xeo/Claude-Cage/blob/e39f2266d0bea55ace3db52ce59c878055c561f2/internal/workbench/host_browser.go)，仅在本机桌面工作台可用。它基于 Firefox，进程运行在宿主。首次下载内核使用宿主网络，网页则经[当前环境允许的通道](https://github.com/Lee-xeo/Claude-Cage/blob/e39f2266d0bea55ace3db52ce59c878055c561f2/internal/cage/browser_proxy.go)访问，沿用环境的时区和语言。暂停或失去该通道后，网页无法回退直连。

Cage 主线在[估算画面滚动](https://github.com/Lee-xeo/Claude-Cage/blob/51ff5816c729d7085dfd7864fa215efef6744616/internal/workbench/browser_frames.py#L36-L68)时先用首像素排除不可能匹配的区域，减少视频播放时的逐行比较。另收窄[桌面会话](https://github.com/Lee-xeo/Claude-Cage/blob/51ff5816c729d7085dfd7864fa215efef6744616/internal/cage/claude-desktop-session.sh#L163-L166)和[Linux 账号桌面](https://github.com/Lee-xeo/Claude-Cage/blob/51ff5816c729d7085dfd7864fa215efef6744616/internal/workbench/linux-account-desktop.sh#L418-L420)的日志匹配范围。这些优化不改变浏览器进程的位置、登录资料归属或操作权限。

**切走和关闭的区别。** Camoucat 切走时暂停画面传输，网页仍可运行。关闭时结束进程并清理临时下载，需提前另存文件。[个人资料](https://github.com/Lee-xeo/Claude-Cage/blob/e39f2266d0bea55ace3db52ce59c878055c561f2/internal/hostbrowser/profile.go)按工作台配置分开，与账号浏览器的登录分离。停用或卸载插件仍保留登录。备份时需要同时保存工作台中的关联记录和系统用户目录下的资料。FayWork 的空间切换由当前环境和控制权决定，用户与 Agent 是否共享站点登录取决于环境及授权。

| 环境 | 进程、资料和下载 | 复核重点 |
| --- | --- | --- |
| FayWork 本机 | 使用 Electron 内置 Chromium。无需安装 Ego Lite。 | 跨空间共享只在授权范围内发生。插件资料独立。 |
| FayWork AVM | 浏览器在客体运行。宿主显示、输入和管理标签。下载默认保存在客体。 | 在客体核对实际进程和网络。文件跨界需明确选择。连接失败不得用宿主打开网页。 |
| 普通 SSH | [桌面内渲染](https://github.com/ceenfay/product-faywork-app/blob/9cb33eaff59bbee6c2273b1ca9ec30dcb2d1c9b0/docs/REMOTE.md)。普通网页通过目标服务器发出请求，服务器解析域名。下载先到桌面，再交给服务端。 | [浏览器分区](https://github.com/ceenfay/product-faywork-app/blob/9cb33eaff59bbee6c2273b1ca9ec30dcb2d1c9b0/packages/desktop/src/main/browser/browser-partitions.ts)按主机记录登录。插件标签页使用本机网络，登录也按主机分开。 |
| WSL | 后端在发行版内运行，浏览器由 Windows 桌面承载。[WSL 连接](https://github.com/ceenfay/product-faywork-app/blob/9cb33eaff59bbee6c2273b1ca9ec30dcb2d1c9b0/packages/desktop/src/main/wsl/wsl-link.ts)不启用 SSH 网页转发，普通标签使用[系统网络设置](https://github.com/ceenfay/product-faywork-app/blob/9cb33eaff59bbee6c2273b1ca9ec30dcb2d1c9b0/packages/desktop/src/main/browser/browser-host.ts)。 | 在[真实 WSL](https://github.com/ceenfay/product-faywork-app/issues/33) 复核登录、下载和网络。 |
| Cage | [本地 VM 的账号浏览器](https://github.com/Lee-xeo/Claude-Cage/blob/e39f2266d0bea55ace3db52ce59c878055c561f2/docs/guide/browser.md)默认用原生 Firefox ESR 153。启用 Google Chrome 插件并在运行中的本地 VM 安装应用后，可[统一改用 Chrome](https://github.com/Lee-xeo/Claude-Cage/blob/e39f2266d0bea55ace3db52ce59c878055c561f2/internal/workbench/browser_settings.go)。 | 选择对所有账号生效，已打开的窗口在关闭重开后才切换。各账号分别保留自己的浏览器资料，共用环境出口。手机浏览器使用独立会话。 |

Cage 从[侧栏](https://github.com/Lee-xeo/Claude-Cage/blob/e39f2266d0bea55ace3db52ce59c878055c561f2/ui/src/workspace-sidebar.jsx)进入账号浏览器。新建标签、地址栏、历史和网站数据由原生浏览器管理。[工作台画面](https://github.com/Lee-xeo/Claude-Cage/blob/e39f2266d0bea55ace3db52ce59c878055c561f2/ui/src/account-desktops.jsx)可向当前可见且有焦点的浏览器发送新建和关闭标签的快捷键。切到另一个账号时，原实例可继续运行。[容器环境](https://github.com/Lee-xeo/Claude-Cage/blob/e39f2266d0bea55ace3db52ce59c878055c561f2/docs/guide/accounts.md)不提供独立 Firefox 实例。

升级到原生 Firefox 沿用原账号的 Firefox 配置。更早的 Chromium 资料仍保留，登录和扩展不会自动转入 Firefox 或 Chrome。Firefox 和 Chrome 的资料也各自保存。FayWork 打开本机工作台和创建空间不要求先添加 Claude 账号。同一环境里的空间用于分开操作，独立登录要选择不同环境。

Cage 的[公共链接](https://github.com/Lee-xeo/Claude-Cage/blob/e39f2266d0bea55ace3db52ce59c878055c561f2/internal/workbench/account_browser.go)优先使用默认账号的浏览器。没有固定账号或其浏览器已移除时，按侧栏顺序选择可用账号。没有可用账号时，使用未绑定的浏览器。带账号的链接仍送到对应资料。[首次登录](#第一个账号如何使用原来的浏览器)可能接续尚未分配的浏览器。

Cage 从独立浏览器首次切到该账号的 Claude Desktop 时，会[重启显示会话](https://github.com/Lee-xeo/Claude-Cage/blob/e39f2266d0bea55ace3db52ce59c878055c561f2/internal/workbench/linux-account-desktop.sh)，应先保存网页中的输入。共用显示会话后，[切换窗口](https://github.com/Lee-xeo/Claude-Cage/blob/e39f2266d0bea55ace3db52ce59c878055c561f2/internal/cage/desktop-auth-browser.py)会将目标程序调到前台。[本地画面](https://github.com/Lee-xeo/Claude-Cage/blob/e39f2266d0bea55ace3db52ce59c878055c561f2/ui/src/account-desktops.jsx)在切换时可短暂保留最近两个后台账号的画面，隐藏时暂停索取新帧。独立浏览器无人查看时可以最小化。[内存吃紧时](https://github.com/Lee-xeo/Claude-Cage/blob/e39f2266d0bea55ace3db52ce59c878055c561f2/internal/workbench/desktop_visibility.go)，对隐藏至少两分钟的独立实例，每轮至多尝试为一个实例回收冷缓存。与 Desktop 共用显示的窗口不走这条路径。

Cage 0.2.8 的[这次更新](https://github.com/Lee-xeo/Claude-Cage/pull/1942)把短时复用扩展到与 Desktop 共用显示的本地账号。[本地切换](https://github.com/Lee-xeo/Claude-Cage/blob/e39f2266d0bea55ace3db52ce59c878055c561f2/ui/src/account-desktops.jsx)按实例和代次区分画面，最多暂留两个后台显示，每个自上次使用起至多 15 秒。切换时若账号列表还在读取，丢弃旧快照后再刷新。显示前仍要[确认目标窗口获得焦点](https://github.com/Lee-xeo/Claude-Cage/blob/e39f2266d0bea55ace3db52ce59c878055c561f2/internal/cage/desktop-auth-browser.py)。[滚动画面](https://github.com/Lee-xeo/Claude-Cage/blob/e39f2266d0bea55ace3db52ce59c878055c561f2/internal/workbench/browser_frames.py)尽量复用已移动的像素，只重绘变化区域。

FayWork 复验空间切换时要分开检查画面、焦点和操作权。看到上一帧不能恢复输入权限。旁观者仍应只能切换空间或明确接管，旧输入不能送进刚切入的空间。

[合入后双 VM](https://github.com/ceenfay/product-faywork-app/actions/runs/50734375593/job/156555283467)在接管页面后，从鼠标点击输入区到活动标签标题回显中文，A 为 133 毫秒，B 为 109 毫秒。[同一代码树的 PR 复验](https://github.com/ceenfay/product-faywork-app/actions/runs/50725020832/job/156525749143)分别为 148 和 684 毫秒。各环境每轮只取一次，[计时起止](https://github.com/ceenfay/product-faywork-app/blob/c0e6f255baef212198451737f7e0fd414ea2a8da/scripts/faywork-avm-browser.mjs#L340-L356)包含点击、输入和回传。样本不足以估计日常延迟。

[Linux 0.23.2.5 升级实测](https://github.com/ceenfay/product-faywork-app/actions/runs/50663375082/job/156330945616)使用旧版侧栏和独立窗口布局。升级后和再次启动时，Ctrl+L 都能打开空间总览，右上角保留单一入口，旧面板没有恢复。还验证了新建和关闭标签、同一资料下的第二个空间、返回工作台。

[Linux 0.23.2.3 升到 0.23.2.6](https://github.com/ceenfay/product-faywork-app/actions/runs/50770600187/job/156672059863)分别从旧侧栏和独立窗口布局开始。首次打开新版和再次启动时，常规与紧凑布局在两种窗口宽度下都只有一个右上角入口。原任务、聊天与站点设置保留。

从聊天、文件或端口进入 Agent 占用的标签时，浏览器整块进入旁观模式，原标签和操作权不变。测试插件打开同一网址时，在个人空间新开可操作的原生页面，不改变 Agent 的标签。此轮用本机工作台和测试会话，未接入真实模型。

**文件面板需手动重开。** 在同一次运行内，从浏览器返回工作台时，文件与端口面板的宽度和分区保持不变。两种旧布局在升级启动和再次冷启动后都没有自动展开文件面板。旧版也只在内存中保留展开状态。此处记录的是面板状态，测试文件仍可打开。

FayWork 的空间总览按当前查看的环境取数。切到其他环境或断线时须先遮蔽旧画面。评估画面复用时，先验证旧账号的预览不会闪回、后台 Agent 仍能完成操作，再比较滚动延迟、内存和首帧时间。

## 历史记录和文字输入

Cage 改由 [Firefox 或 Chrome](https://github.com/Lee-xeo/Claude-Cage/blob/e39f2266d0bea55ace3db52ce59c878055c561f2/docs/guide/browser.md)管理历史、网站数据和新保存的密码。浏览器星标属于当前账号，侧栏的 Cage 收藏夹在同一配置下共享。旧版工作台对地址建议和历史的过滤范围不能直接套用到原生浏览器。

FayWork 的[历史服务](https://github.com/ceenfay/product-faywork-app/blob/c0e6f255baef212198451737f7e0fd414ea2a8da/packages/core/src/browser-history.ts)按网址和打开者归并记录。在空间总览点环境旁的[时钟](https://github.com/ceenfay/product-faywork-app/blob/c0e6f255baef212198451737f7e0fd414ea2a8da/packages/desktop/src/renderer/src/components/BrowserHistory.tsx)，可按需显示 Agent 的页面、搜索和单条删除。点击记录会在个人空间打开，不会接管原来访问它的 Agent 空间。历史列表和地址建议使用本地图标，避免宿主请求客体访问过的网站。

工作台会跳过含账号密码、已知登录令牌和常见云存储下载签名的网址，也检查标题中出现的此类网址。新版后端在写入前检查，新版桌面端会从旧后端的结果中隐藏这些记录。旧库原件保留到用户主动清空或自然过期。网站自定义格式可能无法识别。这个范围限于工作台的历史和地址建议，不覆盖网页进程自己的资料、终端记录和聊天内容。

临时 SQLite 数据库和真实 RPC 处理程序验证了 A、B 各自的历史、查询、单条删除、重开和清空。浏览器宿主与传输使用模拟对象。18 条带敏感信息的旧记录没有占用正常记录的显示名额。接管后立即打开的新页面记到本人名下，交还后 Agent 的访问仍归 Agent。

确认清除会删除当前后端的全部浏览历史，包括已隐藏的 Agent 记录。暂不支持按空间或时段清除。用[浏览器回归脚本](https://github.com/ceenfay/product-faywork-app/blob/c0e6f255baef212198451737f7e0fd414ea2a8da/packages/desktop/scripts/smoke-browser-spaces.mjs)在 Chromium 151 和模拟后端中核对了等待、失败、过期搜索结果、清除提示和宿主的网络请求。

Cage 的[账号浏览器](https://github.com/Lee-xeo/Claude-Cage/blob/e39f2266d0bea55ace3db52ce59c878055c561f2/ui/src/desktop-text-input.mjs)会逐键发送一批可打印的 ASCII 字符，其他文字由当前显示会话的输入法提交，打字不改写同步剪贴板。FayWork 的[远程画面](https://github.com/ceenfay/product-faywork-app/blob/c0e6f255baef212198451737f7e0fd414ea2a8da/packages/desktop/src/renderer/src/components/BrowserStream.tsx)在组合输入结束后提交文字，[执行端](https://github.com/ceenfay/product-faywork-app/blob/c0e6f255baef212198451737f7e0fd414ea2a8da/packages/desktop/src/main/browser/browser-surface.ts)复查画面、标签与控制权，再向页面写入。

Cage 的[输入法桥接](https://github.com/Lee-xeo/Claude-Cage/blob/e39f2266d0bea55ace3db52ce59c878055c561f2/internal/cage/native-ime.py)让同一输入框的并发查询共用一次焦点探测。确认焦点后直接答复，切换输入框或失焦时结束旧请求。[账号浏览器](https://github.com/Lee-xeo/Claude-Cage/blob/e39f2266d0bea55ace3db52ce59c878055c561f2/ui/src/account-desktops.jsx)断线后释放旧画面的连接引用，重连时避免重复断开。

复核 FayWork 时要同时看输入延迟和输入归属。先在 A 开始中文预编辑，候选词尚未确认时切到 B，或由人接管 A。旧的确认、按键和重连回调都不能写到 B，也不能越过新操作者。重新连接后先核对所属环境、空间、标签和控制权，再允许输入。

**未选词就点「交还」会怎样？** 在 Intel Mac 用无头 Chromium 151 对照 0.23.2.7 和 [App #60](https://github.com/ceenfay/product-faywork-app/pull/60) 的代码，模拟中文预编辑。断线或切到 B 时，未确认的拼音被丢弃。直接点「交还」时，浏览器在交还前结束组合输入，将原始拼音写到 A 的表单一次。普通 Chromium 输入框也有相同行为，恢复操作的 Agent 可以看到这段文字。若不想保留，请先取消输入并核对页面，再交还控制权。不同系统输入法仍需分别复验。

在 Intel Mac 上使用两个独立无头 Chromium 151 进程与三个空间，连续四轮各通过 13 项输入检查。核对密码逐键输入和退格、密码不可复制、中文预编辑取消与确认、后台操作、交还和断线后的旧输入拒绝。浏览器画面来自真实页面，桥接替代了 Electron IPC。组合输入由 Chromium 调试协议产生。剪贴板用内存模拟，没有读取或改写系统剪贴板。

[Linux 真实 Electron 复验](https://github.com/ceenfay/product-faywork-app/actions/runs/50464394122/job/155711019168)在隔离的 Xvfb 会话中使用系统剪贴板。接管后，中英文文本只粘贴一次，密码框选区没有被复制。交还后，旁观者复制、粘贴和输入均未改动网页或剪贴板。通过 Chromium 调试协议测试预编辑取消及单次提交。网页来自容器内的本地站点。

[Linux 双虚拟机中文输入](https://github.com/ceenfay/product-faywork-app/actions/runs/50660335842/job/156321459611)使用 FayWork 0.23.2.5 源码、AVM 0.3.2.80、独立 X11 桌面和 IBus 拼音输入法。通过 Electron 在 A、B 的客体 Chromium 分别预编辑，按 Esc 取消后原稿不变。确认“你好”只写入一次。交还后旁观者不能改写页面，测试剪贴板也保持不变。键盘输入由程序驱动，未使用实体键盘。

复核[工作台控制权](https://github.com/ceenfay/product-faywork-app/blob/c0e6f255baef212198451737f7e0fd414ea2a8da/packages/core/src/browser-service.ts)、[客体 Chromium](https://github.com/ceenfay/product-faywork-app/blob/c0e6f255baef212198451737f7e0fd414ea2a8da/packages/desktop/src/main/browser/guest-chromium.ts)和[联测脚本](https://github.com/ceenfay/product-faywork-app/blob/c0e6f255baef212198451737f7e0fd414ea2a8da/scripts/faywork-avm-browser.mjs)。用测试站点复现同源登录、弹窗、下载、文件输入和断线后的旧标签拒绝。录得的输入耗时包含测试页面更新和画面状态同步，不能作为公网响应速度承诺。

Cage 0.2.7 在[Windows 原生输入](https://github.com/Lee-xeo/Claude-Cage/blob/e39f2266d0bea55ace3db52ce59c878055c561f2/desktop/windows/NativeInput.cs)和[远程输入](https://github.com/Lee-xeo/Claude-Cage/blob/e39f2266d0bea55ace3db52ce59c878055c561f2/ui/src/remote-input.js)中处理切换键盘布局时丢失的 Windows 键释放事件。FayWork 的后续实体键盘测试需覆盖切换布局后立即接管、交还和切换空间，确认旧修饰键状态不会影响其他空间。

Cage 0.2.8 对 [Windows 远程输入](https://github.com/Lee-xeo/Claude-Cage/blob/e39f2266d0bea55ace3db52ce59c878055c561f2/ui/src/remote-input.js)合并连续按键后的光标查询，避免重复移动候选框。输入 AltGr 组合产生的可打印 ASCII 字符时，[客体按键处理](https://github.com/Lee-xeo/Claude-Cage/blob/e39f2266d0bea55ace3db52ce59c878055c561f2/ui/src/guest-keys.mjs)暂时释放按住的修饰键，提交后恢复。复验 FayWork 时，除了核对字符，还要在交还空间后马上试一次快捷键，检查焦点和修饰键状态。

### 第一个账号如何使用原来的浏览器

Cage 在[首次建立 Claude 账号](https://github.com/Lee-xeo/Claude-Cage/blob/e39f2266d0bea55ace3db52ce59c878055c561f2/internal/workbench/account_browser.go)时，如果已有一台未绑定的浏览器，主动添加账号和自动发现 Code 或 Desktop 登录都可复用它。账号已经有独立浏览器资料或编号 Desktop 时不接管。另见[升级与自动发现测试](https://github.com/Lee-xeo/Claude-Cage/blob/e39f2266d0bea55ace3db52ce59c878055c561f2/internal/workbench/account_browser_test.go)。

Cage 从整盘备份恢复时保留[账号目录映射](https://github.com/Lee-xeo/Claude-Cage/blob/e39f2266d0bea55ace3db52ce59c878055c561f2/internal/workbench/disk_accounts.go)。目录仍在只说明可以找到资料。登录状态是否仍然有效，需要打开对应网站确认。

FayWork 以运行环境划分登录资料。在 VM A 打开的空间只在 A 内共享已授权的登录。同一个人在本机、A、B 登录时，不能据此合并浏览器。复核首次创建空间和恢复旧环境时，需同时检查登录状态、空间控制权和实际网络出口。

## 窗口切换时的授权与粘贴

Cage 的[独立浏览器回调](https://github.com/Lee-xeo/Claude-Cage/blob/e39f2266d0bea55ace3db52ce59c878055c561f2/internal/cage/guest-open.sh)保留发起登录的 Claude Desktop 进程信息。Windows [剪贴板读取](https://github.com/Lee-xeo/Claude-Cage/blob/e39f2266d0bea55ace3db52ce59c878055c561f2/desktop/windows/SharedClipboard.cs)移到后台线程，降低其他程序占用剪贴板时阻塞界面的风险。

Cage 还会[记录终端发起的登录](https://github.com/Lee-xeo/Claude-Cage/blob/e39f2266d0bea55ace3db52ce59c878055c561f2/internal/workbench/terminal_login_return.go)。收到授权结果时，[工作台](https://github.com/Lee-xeo/Claude-Cage/blob/e39f2266d0bea55ace3db52ce59c878055c561f2/ui/src/account-desktop-state.mjs)核对浏览器、原终端和本次请求。用户仍在对应浏览器时可返回原终端继续输入。若用户已切换页面、终端重开或暂停，旧请求不能抢回焦点。

在 FayWork 里，先让 A 发起登录或粘贴，再切到 B 或把 A 交给 Agent。应分别核对回调落点、输入焦点、延迟返回的内容以及空间控制权。等待期间若授权失效，不能把输入交给另一个空间。此场景还要实测 Windows 原生剪贴板。

## 浏览器启动和恢复

**导入登录后怎样选择浏览器。** Cage 的[启动程序](https://github.com/Lee-xeo/Claude-Cage/blob/e39f2266d0bea55ace3db52ce59c878055c561f2/internal/cage/desktop-auth-browser.py)按迁移资料选择 Firefox 或 Chrome。资料指定 Chrome，但账号所在环境没有安装时，会提示安装 Chrome。Chrome 首次启动可以恢复上次会话。网站仍可能要求重新验证。

**邮件中的登录链接回到哪里。** Cage 将账号浏览器与[对应的 Desktop 实例](https://github.com/Lee-xeo/Claude-Cage/blob/e39f2266d0bea55ace3db52ce59c878055c561f2/internal/workbench/desktop_registry.go)绑定。即使登录邮件从 Desktop 直接发出，也只允许[绑定浏览器](https://github.com/Lee-xeo/Claude-Cage/blob/e39f2266d0bea55ace3db52ce59c878055c561f2/internal/cage/desktop-files.py)交还指定登录链接。会话已变或浏览器不匹配时拒绝交还。FayWork 的浏览器按环境和空间区分控制权，跨环境登录返回仍需单独验收。

Cage 的 [Firefox 指南](https://github.com/Lee-xeo/Claude-Cage/blob/e39f2266d0bea55ace3db52ce59c878055c561f2/docs/guide/browser.md)沿用浏览器默认滚轮设置。[账号浏览器启动脚本](https://github.com/Lee-xeo/Claude-Cage/blob/e39f2266d0bea55ace3db52ce59c878055c561f2/internal/cage/desktop-auth-browser.py)默认延后崩溃会话恢复，保留用户明确选择的行为。[Firefox 配置](https://github.com/Lee-xeo/Claude-Cage/blob/e39f2266d0bea55ace3db52ce59c878055c561f2/internal/cage/firefox-profile.py)向交互和[自动化浏览器](https://github.com/Lee-xeo/Claude-Cage/blob/e39f2266d0bea55ace3db52ce59c878055c561f2/internal/cage/firefox.mjs)同步默认界面语言和网页语言偏好，保留用户另行设定的值。Stripe 设备检测页与配套脚本有两类浏览器防指纹规则例外。这项默认设置不改变 VM 的代理或地区准入，也不能证明实际支付可用。

FayWork 应在普通重启、浏览器异常退出和 VM 迁盘后三种情况下复核同一空间。检查登录资料归属、恢复后的标签与当前预览、滚动输入和焦点。已失效的控制权不能因页面恢复而重新授予。旁观时，鼠标、快捷键和输入法都不能向该空间输入。

<details>
<summary>0.23.2.3 历史对比和早期方案</summary>

[对比目录与版本](README.md) · [环境隔离](02-isolation.md) · [网络管控](03-network.md) · [优先级与验收](06-priorities.md)

**右上角的按钮先打开当前环境的全部空间。选一张卡片，整个工作区变成该空间的浏览器。在总览再点右上角，直接回工作台。** 人在 VM A 登录一次，A 内获授权的 Agent 可以在各自的空间使用这次登录。VM B 有自己的浏览器。切换视图不停止 A 的工作。本机原方案接入真实 Ego Lite，也在评估直接使用 Electron 内置 Chromium。两种方案都应满足下列交互目标。

## 当前实现

以下区分了浏览器进程、网页请求从哪里发出，以及哪个环境保存登录。核对了 FayWork 所基于的 [Antumi 1b75b5cb](https://github.com/flyhero/antumi/blob/1b75b5cb8e5332f00b49e68d7fa8f73dca30c901/docs/ARCHITECTURE.md#L1010-L1022) 和 [Antumi 082b7ddf](https://github.com/flyhero/antumi/tree/082b7ddfeb427c36e5496b53c3b7791b13c1872b) 的浏览器路径。后者包含[登录弹窗改进](https://github.com/flyhero/antumi/pull/557)，未合入这里的 FayWork 基准。

| 所选环境 | 后端与网页进程 | 页面如何联网 | 登录与下载 |
| --- | --- | --- | --- |
| Antumi 本机 | 后端和 Electron 内的 Chromium 都在本机 | 使用本机网络 | 登录存在 Antumi 的普通浏览器分区。文件下载到本机 |
| Antumi WSL | 后端在发行版中。浏览器仍在 Windows 桌面 | 发行版通过隧道控制桌面浏览器。网页实际联网存在下述待复现问题 | 普通页沿用同一桌面分区。下载在 Windows，后端可通过路径映射访问本机文件 |
| Antumi 普通 SSH | 后端在服务器。浏览器仍在本机 | 普通页经 SOCKS5 由服务器连接目标，包含服务器的 `localhost`。插件登录有独立分区，原版仍从本机联网 | 普通页沿用同一桌面分区。下载先到本机，再复制到远端。多台电脑连同一后端时，默认用最近连上的桌面浏览器 |
| FayWork 当前 VM | 后端在 VM。浏览器仍在宿主 Electron | 普通页和插件登录页各走本 VM 的通道 | 每台 VM 有独立的宿主分区。下载先到本机，再复制到 VM |
| Cage 本地 VM | Chromium 随 Linux 环境运行，有单独的系统账号 | 走所属环境的网络 | 浏览器资料在环境内。可以通过工作台操作页面和管理标签，下载或导出到宿主的文件另计 |

Antumi 的普通分区 `persist:antumi-browser` 位于该桌面应用自己的用户数据目录。同一安装实例切换本机、WSL 和 SSH 时可能延续同一次网页登录。系统另开的 Safari、Chrome、Ego Lite 各有自己的资料。用外部浏览器登录邮箱，不会自动让 Antumi 面板登录。

**WSL 待实机复核。** [WslLink](https://github.com/flyhero/antumi/blob/1b75b5cb8e5332f00b49e68d7fa8f73dca30c901/packages/desktop/src/main/wsl/wsl-link.ts#L8-L13) 继承了 [SOCKS 入口](https://github.com/flyhero/antumi/blob/1b75b5cb8e5332f00b49e68d7fa8f73dca30c901/packages/desktop/src/main/linux-backend/backend-link.ts#L108-L118)，[上层会取这个端口](https://github.com/flyhero/antumi/blob/1b75b5cb8e5332f00b49e68d7fa8f73dca30c901/packages/desktop/src/main/linux-backend/backend-session.ts#L93-L95)。WSL 创建连接时没有像 [SSH](https://github.com/flyhero/antumi/blob/1b75b5cb8e5332f00b49e68d7fa8f73dca30c901/packages/desktop/src/main/ssh/ssh-session.ts#L39-L42) 那样打开目标拨号能力，[隧道会拒绝未支持的连接](https://github.com/flyhero/antumi/blob/1b75b5cb8e5332f00b49e68d7fa8f73dca30c901/packages/protocol/src/node/stdio-tunnel.ts#L205-L217)。模拟传输中能连后端，网页得到 `ERR_CONNECTION_RESET`。暂不能据此断言 Windows 上所有 WSL 安装都会失败。

### 面板、独立窗口和聊天卡片

- Antumi 的[面板](https://github.com/flyhero/antumi/blob/1b75b5cb8e5332f00b49e68d7fa8f73dca30c901/packages/desktop/src/renderer/src/browser-state.ts#L168-L183)列出当前对话及用户自己的标签。拆出的窗口可以看所有对话的标签。两处由 [WindowSlot](https://github.com/flyhero/antumi/blob/1b75b5cb8e5332f00b49e68d7fa8f73dca30c901/packages/desktop/src/main/browser/window-slot.ts#L26-L34) 移动同一份原生网页视图，关面板保留标签。聊天里的[操作示意窗](https://github.com/flyhero/antumi/blob/1b75b5cb8e5332f00b49e68d7fa8f73dca30c901/packages/desktop/src/renderer/src/components/ChatBrowserWindow.tsx#L16-L26)只汇报进度，点“打开”才进入真页面。
- [浏览器按钮](https://github.com/flyhero/antumi/blob/1b75b5cb8e5332f00b49e68d7fa8f73dca30c901/packages/desktop/src/renderer/src/components/StatusBar.tsx#L185-L208)通常在右下角，数字为标签数。侧栏折叠且显示[紧凑标题栏](https://github.com/flyhero/antumi/blob/1b75b5cb8e5332f00b49e68d7fa8f73dca30c901/packages/desktop/src/renderer/src/components/TitleBar.tsx#L14-L27)时，整组工具移到右上。默认快捷键为 `⌘L` 或 `Ctrl+L`。
- 同一浏览器资料可以复用网站允许共享的 Cookie 和站点存储。当前输入框、未提交的页面状态和仅在单个标签生效的凭据未必共享。网站也可能要求重新验证。**有登录、获准访问网站、获准操作某张标签页是三件事。**

## FayWork 的交互目标

### 一个固定入口，三个全页视图

参考 [Ego Lite 空间总览](https://cdn.ego.app/assets/docs/space-page-v2.png)。同一窗口每次只显示一种视图。右上角的按钮位置始终不变，侧栏折叠或标签增多也不影响它。

| 当前视图 | 操作 | 结果 |
| --- | --- | --- |
| 工作台面板 | 点右上角「浏览器」 | 工作台以中心为基准缩小、淡出。背后露出当前环境的所有空间，每个空间一张卡片。工作台本身不占卡片 |
| 空间总览 | 点任意空间卡片 | 选中的预览从原位逐渐放大到整个工作区，恢复该空间的标签和当前页。其他卡片留在背景，工作台侧栏、对话和底栏都收起 |
| 浏览器 | 点右上角「切换空间」 | 正在看的浏览器缩回它在总览里的那张卡片。可选另一张卡片，也可重新进入刚才的空间 |
| 空间总览 | 不选卡片，再点右上角「返回面板」 | 无论从哪里进入总览，工作台都从中心放大、淡入，回到原任务。无需再次打开上一个空间 |

原型用数字表示当前环境的空间总数。卡片显示空间名称、预览和任务状态。刚看过的空间可以标出，但不会自动进入。新建空间的加号单独显示，不计入总数。切换视图只改变人看到的内容，后台任务新开标签不能抢走前台焦点。

### 旁观和操作分开

同一环境可以有多个正在工作的空间。**每个空间同时最多有一个操作者**，可以是人，也可以是一个 Agent。进入空间只改变查看对象。是否能复用邮箱登录、能否访问网站、谁能操作整个空间，分别判断。

| 人在做什么 | 允许的操作 | 其他空间 |
| --- | --- | --- |
| 在「我的空间」输入地址 | 人独占自己的空间，正常操作网页和标签 | Agent 1 整理邮件、Agent 2 核对账单。后台翻页、开关空间、弹窗和下载不能抢走系统指针、焦点、输入法或剪贴板。个人页面不展示后台的操作动画和任务内容 |
| 打开总览，再选「整理邮件」 | 只旁观 Agent 1。整个浏览器窗口不接收人的输入，移到加号上没有提示，环境菜单也打不开。可点「切换空间」回总览，再选择其他空间或环境 | Agent 2 继续工作。另一个 Agent 也不能通过新建标签绕开空间占用 |
| 点「接管」后再离开 | 等原操作者停止读取和操作，再启用人的输入。锁定整个空间，遮住总览预览，保留当前标签、页面和输入。只有人点「交还」才恢复原 Agent | 已占用的空间不能被后台回收。其他空间继续工作 |
| 点「停止」 | 终止这个任务，页面和标签留给人。重新运行需要明确操作 | 其他任务不受影响 |

**在窗口边界统一控制输入。** 环境选择、标签栏、地址栏、网页和以后新增的浏览器控件放在同一个容器中。原型在 Agent 持有控制权时给整个容器设置 `inert`，保留页面更新和 Agent 动画。右上角「切换空间」和浮动控制条独立于这个容器。工作中可以接管或停止，等待站点授权时才显示「授权访问」。验收时临时加一个普通按钮和输入框，不写单独的权限判断，检查旁观时没有悬停提示、焦点或输入，接管后可用，交还后重新锁定。

**控制条挡住内容时可以移开。** 初始位置是网页底部中央。拖住左侧六点手柄或任务名即可移动，旁观和接管时都可用。拖动只改变控制条位置，在「接管」或「停止」上方松手也不能执行操作。双击拖动区复位，拖动中按 Esc 取消。键盘聚焦拖动区后，用方向键移动，按回车复位。原型按空间记住相对位置，窗口缩小或按钮变宽后仍保证控制条完整可见。

正式接入时，宿主还要在同一个控制权判断下处理原生网页视图、菜单和快捷键，以及发往 VM 的键鼠和输入法事件。`inert` 仅覆盖网页容器内的交互。独立原生视图和环境端的命令都须分别验收。

**空间的创建和关闭。** Agent 可在后台创建自己的任务空间，也可以关闭自己的临时空间。不能关闭人的空间、其他任务的空间或正在交接的空间。原型采用保守的收尾方式。在工作台点「汇总并结束」，任务交付结果后自动关闭未被人接手且无人查看的临时空间。正在查看或曾经接管过的页面保留给人。「重新运行」可在后台新建空间，新空间重新申请示例站点权限。这些收尾规则仍可调整。

**正式接入的边界。** [当前 App 的输入保护](https://github.com/ceenfay/product-faywork-app/blob/cd1845665ef6f02138afb13f640808ebaca60243/packages/core/src/browser-service.ts#L429-L448)按标签计算，最后一次人工输入后的保护时间为 5 秒。建议在每个运行环境用环境 ID 和空间 ID 确认唯一操作者，统一检查网页输入、读取、标签操作、弹窗和空间关闭。换手时先阻止旧操作，取消或等候在途操作结束，更新控制权版本，再允许新操作者发命令。拒绝迟到的旧命令。断线和重连期间保持暂停，直到核对完成。两个 Agent 同时申请同一空间时只能有一个成功，另一方需等待或新开自己的空间。原型只模拟所有权，仍需要真实并发测试。

### 动画怎么验收

参考 [Ego Lite 官方演示](https://github.com/citrolabs/ego-lite#demo)约第 14 至 16 秒的空间切换。原型里，工作台缩小和恢复约用 295、320 毫秒，浏览器展开和收起约用 410、365 毫秒。这是本轮试用参数，可以根据实际设备调整。

- **从哪张卡片出发，就回到哪张。** 在不同列、不同排各选一个空间，确认动画起止位置对准预览区域。总览滚动后保留位置。如窗口大小改变，按当前排版重新定位。缩放时保持网页文字的比例，右上角按钮始终可见、可点。
- **中途反向也要连贯。** 卡片刚展开时点右上角，从当时的大小缩回。工作台刚收起时再点，直接恢复工作台。动画结束后，旧页面不能遮挡操作或接收键盘输入。
- **切换环境立即清掉旧画面。** 动画过程中从 A 切到 B，也不能把 A 的浏览器缩到 B 的卡片里。接管中的卡片继续隐藏网页预览。系统启用「减弱动态效果」时直接切换，目的地与任务状态保持一致。
- **旁观时能看清谁在做什么。** 参考同一演示约第 16 至 23 秒。蓝色柔光沿整个浏览器左右和上下边缘交替流动，中央网页保持清晰。独立的指针标出正在读的内容，旁边标注动作。浮动控制条显示任务名、操作者、「接管」和「停止」。接管后动效立即消失。总览只在对应卡片里示意进度。减弱动效时保留状态文字与静态提示。

### 页面、登录与接管

1. **像普通浏览器一样操作。** 可以新建、切换、排序、关闭标签，输入地址、前进、后退、刷新、缩放、点击、滚动、中文输入、复制粘贴及处理登录弹窗。保留地址栏快捷键。切回总览和工作台都保留页面。用户明确关闭标签时才关闭对应的真实页面，并通知正在使用它的任务。
2. **登录一次，各做各的。** 本机若接入真实 Ego Lite，连接用户选定的资料。若采用内置 Chromium，则使用 FayWork 自己的本机资料，需要单独登录。A 和 B 各自运行浏览器、持有持久资料。人在 A 的“我的空间”登录邮箱后，获授权的 Agent 在 A 另开空间就可以使用该站登录，不必共享人的原标签。若要接着填同一份表单，须在同一空间显式交接。在 A 注销可能影响 A 的其他空间。
3. **接管有明确起止。** 建议用户在 Agent 空间点“接管”后，先暂停该空间的 Agent 操作和页面读取，再让人处理验证码等内容。只在用户点“交还”后恢复。登录期间遮住预览，避免将敏感输入写进对话和诊断。其他空间照常工作。返回总览或工作台、切换环境或等待几秒都不触发交还。
4. **切换与断线不串页。** 在总览或浏览器里从 A 切到 B，立即清掉 A 的缩略图、页面和输入目标，再显示 B 的空间总览。A 可以继续工作，切回 A 后选原空间即可恢复原页。断线时遮住预览并禁用输入，重连后核对环境、空间、标签和当前连接，丢弃旧输入。A 不可用时不得改用本机浏览器代开网址。

WSL 与普通 SSH 先记录上游现状。是否把浏览器进程也部署到这两类环境，尚未决定。不得默认把真实 Ego Lite 的个人登录开放给远端后端。

## 最少改动的接入建议

保留 Antumi 的 [`browser_*` 工具与对话授权](https://github.com/flyhero/antumi/blob/1b75b5cb8e5332f00b49e68d7fa8f73dca30c901/packages/core/src/browser-service.ts#L229-L275)、工作台、地址栏、标签栏和快捷键。沿用[按环境管理的连接](https://github.com/ceenfay/product-faywork-app/blob/cd1845665ef6f02138afb13f640808ebaca60243/packages/desktop/src/main/faywork/desktop-environments.ts#L41-L57)。把浏览器指令和页面显示分别交给对应环境处理，让上游的 Agent 适配器和对话逻辑继续沿用现有接口。

| 层次 | 本机 | VM A 或 B |
| --- | --- | --- |
| 浏览器与资料 | 通过真实 Ego Lite 的 [Profile 与 Space](https://github.com/citrolabs/ego-lite/blob/aa6659cf86bb3e0e16625baa1d5785bbad0e38f5/docs/native-bindings-api.md#L149-L165) 管理获授权的空间 | 建议在 Debian 内用独立浏览器账号运行持久 Chromium，资料保存在该 VM 里。迁盘保留原身份，克隆默认不带登录 |
| 标签与操作 | 通过 Ego Lite 的 TaskSpace、Page 接口管理标签。只关联明确授权的空间 | 由 VM 里的浏览器模块管理标签和实际页面。工作台发出新建、切换、关闭等命令，按 VM 回传的标签列表更新 |
| 画面与输入 | 需要验证真实 Ego Lite 的可交互嵌入及接管后显示。单帧预览只够做空间缩略图 | 借鉴 Cage 的专用虚拟显示与私有 SSH 通道。地址栏和标签栏在宿主，页面在 VM 渲染。键鼠、滚动、输入法传给当前页。Agent 操作后台标签不能抢走前台焦点 |
| 网络与文件 | 使用本机网络和本机文件 | 网页、登录弹窗、图标与下载走 A 或 B 自己的[网络策略](03-network.md)。建议默认下载到 VM。上传宿主文件、另存到宿主或共享项目时要显示目标和范围 |

**值得参考的 Cage 实现。** [专用浏览器账号和虚拟显示](https://github.com/Lee-xeo/Claude-Cage/blob/4dcedab296423102b83c7cd9737497b8739bf45d/internal/cage/guest-services.sh#L106-L148)运行在 VM 内，[工作台用当前环境的 SSH 连接传输 VNC 画面与输入](https://github.com/Lee-xeo/Claude-Cage/blob/4dcedab296423102b83c7cd9737497b8739bf45d/internal/workbench/vnc.go#L18-L36)。另一路[管理标签、导航和窗口大小](https://github.com/Lee-xeo/Claude-Cage/blob/4dcedab296423102b83c7cd9737497b8739bf45d/internal/workbench/browser_http.go#L13-L24)，在[提交中文输入前检查活动标签](https://github.com/Lee-xeo/Claude-Cage/blob/4dcedab296423102b83c7cd9737497b8739bf45d/internal/cage/browser-agent.mjs#L1109-L1121)。这几处可单独借鉴。多个 Agent 同时打开页面时还须验证焦点、弹窗和剪贴板归属。

**授权的实际范围。** Antumi 已有[按对话检查标签归属](https://github.com/flyhero/antumi/blob/1b75b5cb8e5332f00b49e68d7fa8f73dca30c901/packages/core/src/browser-service.ts#L601-L616)和[共享、撤销](https://github.com/flyhero/antumi/blob/1b75b5cb8e5332f00b49e68d7fa8f73dca30c901/packages/core/src/browser-service.ts#L368-L376)。站点审批主要限制浏览器的顶层导航，另有允许所有对话访问某站的设置。若 Agent 能直接读浏览器资料、调用任意调试命令或以同一身份执行命令，单靠标签过滤不能保证隔离。VM 应单独保护资料目录和控制通道。普通网页登录与[插件登录分区](https://github.com/ceenfay/product-faywork-app/blob/cd1845665ef6f02138afb13f640808ebaca60243/packages/desktop/src/main/browser/browser-host.ts#L315-L321)分别管理。

**真实 Ego Lite 的限制。** 官方列出的[平台是 macOS 和 Windows](https://github.com/citrolabs/ego-lite/blob/aa6659cf86bb3e0e16625baa1d5785bbad0e38f5/README.md#L41-L45)，Linux 仍在路线图中。[开源仓库与浏览器安装包分别提供](https://github.com/citrolabs/ego-lite/blob/aa6659cf86bb3e0e16625baa1d5785bbad0e38f5/README.md#L155-L157)。公开的控制接口未给出可直接装入 Electron 的网页视图。[交还用户后部分自动化接口会暂停](https://github.com/citrolabs/ego-lite/blob/aa6659cf86bb3e0e16625baa1d5785bbad0e38f5/docs/native-bindings-api.md#L55-L62)。本机需要独立验证用户接管时的显示和输入，不应在接管后继续通过 Agent 接口操作。VM 内的 Chromium 方案可以单独推进。

## 本轮验证与下一步

2026-12-17 在 macOS 使用回环测试站、临时浏览器数据与模拟登录验证。没有连接真实邮箱、模型或远程主机。

| 验证层次 | 观察到的结果 |
| --- | --- |
| 浏览器交互原型 | 在 Safari 看到 VM B 的三个空间和独立的新建入口。用 Electron 在 320 至 1440 像素的五种宽度验证了两条返回工作台的路径、切换空间、保留任务与标签、切换模拟环境和 13 个空间时的滚动定位。页面、登录和任务均为模拟数据，尚未接入正式 App |
| 原型动效 | macOS WebKit 实测工作台缩小、恢复以及不同卡片各自展开、收回。Electron 另测了不同窗口宽度、深浅色、动画中途反向、滚动后返回第 13 张卡片、切换环境清除旧画面以及减弱动态效果。真实 VM 画面传输时的流畅度仍待验证 |
| 双任务协作原型 | 在 macOS WebKit 和 Electron 中用两组模拟任务验证旁观动效、打开附件、接管、交还、停止和切换空间。Electron 另测了接管后离开超过 5 秒仍由人控制，后台任务完成并关闭临时空间时个人地址栏的焦点、输入和选择区保持不变。未接入真实 Agent、网页账号或 VM，未验证多客户端争用 |
| 原型窗口输入 | 在 Chromium 和 WebKit 复现旧版加号悬停提示、环境框可操作。新版在桌面和模拟触屏下验证了旁观、接管、交还和返回总览。测试时向窗口内临时加入按钮、输入框和可编辑文本，不设置单独的禁用逻辑。旁观时三者都收不到用户输入，接管后可以操作，交还后再次锁定 |
| 原型浮动控制条 | Chromium 和 WebKit 验证了拖到四角、取消与复位、接管与交还、切换空间、刷新后恢复，以及缩窄到 320 像素时的可见性。Chromium 另测了模拟触屏拖动和取消 |
| 真实 Ego Lite，两处测试空间 | 一处模拟登录，另一处新开同站已登录。各自输入框保留不同草稿。退出后另一处刷新也退出。取得预览图并验证中文输入 |
| Ego Lite 连续画面 | 本机接口收到首帧事件，但拒绝 `Page.screencastFrameAck` 的帧编号。上游已有[对应修复及测试](https://github.com/citrolabs/ego-lite/commit/701b19f845fd2b3047257fc4a344a33f218f4be7)。未升级本机，尚未验证连续显示、接管和实际面板嵌入 |
| 两个 Antumi 基准和当前 FayWork 的真实 Electron 与 core 浏览器模块 | 人先登录，两个获准对话在各自新页复用登录。拒绝第三个对话后其标签停在空白页。不能直接读取别人的标签。共享、撤销、接管、交还通过。使用可控时钟验证原有保护在最后输入 5 秒后解除，其他标签不受影响 |
| 真实隧道模块，模拟启动 WSL 和 SSH | 本机切到 SSH 后仍能使用原登录。SSH 代理请求成功。WSL 的后端连接成功，网页请求被重置。未在 Windows 真机确认 |
| 当前 FayWork，模拟两条 VM 通道 | 使用三个独立 Electron 分区。本机和 A 分别登录后 B 仍是访客，A 注销不影响本机。仅验证宿主分区行为，尚未在 VM 内启动浏览器 |

**下一步优先验证两件事。** 第一，在一台 VM 里运行 Chromium，人在宿主面板完成一次登录，授权两个空间各开新页，验证切换、接管、交还、中文输入、新建与关闭标签、下载及断线恢复。再加入第二台 VM 验证登录、同名 `localhost`、网络和后台任务互不影响。第二，本机单独验证 Ego Lite 在人接管前后能否保持可操作的真实页面。必须同时满足页面可操作和空间授权有效，才能把本机面板列为完成。

## 其他核对依据

- Antumi 的 [WSL 双向连接](https://github.com/flyhero/antumi/blob/1b75b5cb8e5332f00b49e68d7fa8f73dca30c901/docs/WSL.md#L59-L66)、[SSH 网页与下载路径](https://github.com/flyhero/antumi/blob/1b75b5cb8e5332f00b49e68d7fa8f73dca30c901/docs/REMOTE.md#L83-L93)、[多台电脑与同一服务器](https://github.com/flyhero/antumi/blob/1b75b5cb8e5332f00b49e68d7fa8f73dca30c901/docs/REMOTE.md#L101-L105)、[创建原生网页和自动化连接](https://github.com/flyhero/antumi/blob/1b75b5cb8e5332f00b49e68d7fa8f73dca30c901/packages/desktop/src/main/browser/browser-host.ts#L160-L183)。
- FayWork 的 [VM 浏览器初始化](https://github.com/ceenfay/product-faywork-app/blob/cd1845665ef6f02138afb13f640808ebaca60243/packages/desktop/src/main/index.ts#L1524-L1537)与[持久分区和 SOCKS 代理](https://github.com/ceenfay/product-faywork-app/blob/cd1845665ef6f02138afb13f640808ebaca60243/packages/desktop/src/main/browser/browser-host.ts#L103-L110)。
- Ego Lite 官方的[空间说明](https://lite.ego.app/document/en/docs/space)和[多份浏览器资料说明](https://lite.ego.app/document/en/docs/multiple-profiles)。

</details>
