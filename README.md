<div align="center">

# PlankHot Bash

**GNU Bash 最新版，多平台预编译可执行文件**

Android / ARM Linux / x86 Linux / macOS / iOS

</div>

基于官方 GNU Bash 5.3 + 官方补丁 bash53-001 ~ bash53-020（即 5.3.20），
从 ftp.gnu.org 官方源码在 GitHub Actions 上编译。功能不改，只在
`--version` 输出加 PlankHot 标识；上游版权与 GPL 许可原样保留。

```
$ ./plankhot-bash --version
PlankHot Bash (based on GNU bash), version 5.3.20(1)-release (...)
Copyright (C) 2025 Free Software Foundation, Inc.
License GPLv3+: GNU GPL version 3 or later
```

## 平台

| 包 | 架构 | 说明 |
|---|---|---|
| `plankhot-bash-5.3.20-android-arm64.tar.gz` | arm64 | musl 静态，Termux 里直接跑 |
| `plankhot-bash-5.3.20-linux-aarch64.tar.gz` | aarch64 | musl 静态 |
| `plankhot-bash-5.3.20-linux-x86_64.tar.gz` | x86_64 | musl 静态 |
| `plankhot-bash-5.3.20-macos-arm64.tar.gz` | arm64 | Apple Silicon |
| `plankhot-bash-5.3.20-macos-x86_64.tar.gz` | x86_64 | Intel Mac |
| `plankhot-bash-5.3.20-ios-arm64.tar.gz` | arm64 | 未签名，见下 |

下载见 [Releases](https://github.com/plank-bbbl/plankhot-bash/releases)，附 `SHA256SUMS.txt`。

## 用法

```bash
tar xzf plankhot-bash-5.3.20-<平台>.tar.gz
chmod +x plankhot-bash
./plankhot-bash
```

Termux：解压后 `./plankhot-bash` 即可；想当默认 shell 用 `chsh -s $PWD/plankhot-bash`（路径按实际）。

## iOS 说明

iOS 包是未签名的 arm64 可执行文件，**不能直接装到未越狱 iPhone 上当 App 跑**。
可用场景：越狱设备、或自签/侧载进支持自定义二进制的终端环境。
普通用户请用 App Store 的终端 App。

## 许可

GNU Bash 是自由软件，GPLv3+。本仓库的构建脚本同为 GPLv3 发布，
`LICENSE` 为 GPLv3 全文。源码：https://ftp.gnu.org/gnu/bash/
