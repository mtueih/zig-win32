<div align="right">

[English](README.md) | **简体中文**

</div>

# zig-win32

Windows Win32 API 的 Zig 绑定。

本仓库是由 [`zig-win32-generator`](https://github.com/mtueih/zig-win32-generator)
生成的分发快照，包含生成的 Zig package、来源记录、一个消费者示例，以及由分发仓库
自行维护的仓库文件。绑定是低层投影：Win32 的命名空间、类型、调用约定和显式布局都被
原样保留，不添加任何高层抽象。

## 快照信息

| 事实 | 取值 |
| --- | --- |
| 绑定版本 | `0.1.0` |
| win32metadata | `71.0.52-preview`（nupkg 的 SHA-256 记录在 manifest 中） |
| Zig | `>= 0.17.0` — 即 `build.zig.zon` 中的下限；快照由 `0.17.1` 生成并验证，作为来源信息记录在 manifest 中 |
| 覆盖面 | 342 个命名空间 · 18,372 个函数 · 17,995 个结构 · 7,987 个 COM 接口 · 89,309 个常量 |

完整的来源三元组——metadata 版本、生成器 commit、IR 哈希与 Zig 锁定——记录在
[win32-manifest.json](win32-manifest.json) 中；生成统计与诊断见
[GENERATION_REPORT.txt](GENERATION_REPORT.txt)。

## 使用

用 `zig fetch` 把包加入你的 `build.zig.zon`：它会解析发布 tag、把它固定到具体
commit，并自动写入哈希，无需手写：

```console
$ zig fetch --save=win32 git+https://github.com/mtueih/zig-win32.git?ref=v0.1.0
```

依赖项在 `build.zig.zon` 中会变成：

```zig
.dependencies = .{
    .win32 = .{
        .url = "git+https://github.com/mtueih/zig-win32.git?ref=v0.1.0#47188ff29deecca076205c6aedc581161124f8a2",
        .hash = "win32-0.1.0-AQAAAC2FqQXc5F5PDgeJkdq3igcs9I6ltfB5ITV_8YGZ",
    },
},
```

URL 里的 commit 让 tag 变得不可变：即使 tag 被移动，你构建到的内容也不会变，
而哈希仍然锁定确切的文件内容。升级到新版本时，用新 tag 再跑一次
`zig fetch --save=win32` 即可。

如果更愿意手工粘贴依赖，tarball 形式同样可用，且得到相同的哈希：

```zig
.dependencies = .{
    .win32 = .{
        .url = "https://github.com/mtueih/zig-win32/archive/refs/tags/v0.1.0.tar.gz",
        .hash = "win32-0.1.0-AQAAAC2FqQXc5F5PDgeJkdq3igcs9I6ltfB5ITV_8YGZ",
    },
},
```

然后在构建脚本和源码中按名字导入：

```zig
// build.zig
const win32 = b.dependency("win32", .{});
exe.root_module.addImport("win32", win32.module("win32"));
```

```zig
// 你的源码
const win32 = @import("win32");

const pid = win32.system.threading.GetCurrentProcessId();
const style = win32.ui.windows_and_messaging.MESSAGEBOX_STYLE.MB_YESNO;
const ok = win32.macros.SUCCEEDED(win32.system.com.CoInitializeEx(null, .{}));
```

可运行的端到端消费者见 [examples/hello_world.zig](examples/hello_world.zig)。
命名约定、链接模型与验证范围见 [docs/COMPATIBILITY.md](docs/COMPATIBILITY.md)。

## 环境要求

- Windows。
- Zig `0.17.0` 或更新。快照由 Zig `0.17.1` 生成并验证（作为来源信息记录在
  [win32-manifest.json](win32-manifest.json) 中）；同一副版本线内的补丁版本视为兼容，
  comptime 布局断言会在实际构建它的编译器上重新验证 ABI。更旧的编译器会被
  `build.zig` 拒绝。

## 验证

| 命令 | 证明什么 |
| --- | --- |
| `zig build check` | 整个生成树可编译，且每一个预测的尺寸、对齐和字段偏移都被编译器作为 comptime 事实接受。 |
| `zig build check -Dcheck-target=<triple>` | 对 `x86-windows-gnu` 与 `aarch64-windows-gnu` 执行同样的检查。 |
| `zig build test` | 上面的检查，加上运行期辅助与 SDK 宏语义的可执行测试。 |
| `zig build example` | 一个真实消费者程序基于公开模块完成构建与链接。 |

布局断言是其中的关键：一个字段偏移与 Windows ABI 不一致的绑定会在这里编译失败，
而不是在你的程序里破坏内存。它们证明了什么、没有证明什么，在
[docs/COMPATIBILITY.md](docs/COMPATIBILITY.md) 中如实说明。

## Package 结构

```text
src/root.zig               package 根入口（生成）：所有命名空间与布局断言
src/win32/                 生成的命名空间模块，每个 SDK 领域一个文件
src/win32/*_layout_assertions.zig   comptime ABI 事实，每次检查都会求值
src/zig.zig                运行期辅助：HRESULT、COLORREF、严格的 GUID 解析（手写）
src/macros.zig             SDK 宏词汇：SUCCEEDED、MAKEINTRESOURCE 等（手写）
examples/hello_world.zig   可运行的消费者
build.zig, build.zig.zon   package 清单与验证步骤
win32-manifest.json        来源信息与精确 Zig 锁定
GENERATION_REPORT.txt      快照统计与诊断
```

不要手工编辑 `src/win32/` 或 `src/root.zig` 下的任何文件：它们全部由机械生成，手工
修改会在下一次发布时丢失。绑定有误应在生成器中修复；本仓库只承载其结果。

## 仓库文件

- [CONTRIBUTING.md](CONTRIBUTING.md) — 什么改动属于这里，以及如何验证
- [docs/COMPATIBILITY.md](docs/COMPATIBILITY.md) — 验证范围、链接模型、命名规则
- [CHANGELOG.md](CHANGELOG.md) — 带来源信息的快照历史
- [SECURITY.md](SECURITY.md) — 如何把 ABI 缺陷当作漏洞报告
- [.github/RELEASE.md](.github/RELEASE.md) — 手工发布手册

## 许可证

ISC，见 [LICENSE](LICENSE)。绑定是对 MIT 许可的
[`win32metadata`](https://github.com/microsoft/win32metadata) 的机械投影；由此产生的
署名义务记录在 [THIRD-PARTY-NOTICES.md](THIRD-PARTY-NOTICES.md)。

本项目是社区项目，与 Microsoft 无隶属关系，也未获得其背书或支持。Win32、Windows 及
绑定所源自的 metadata 是 Microsoft Corporation 的商标。生成输出未经 Microsoft 审核。
