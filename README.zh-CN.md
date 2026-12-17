<p align="center"><img src="docs/icon.png" width="120" alt="Keykin 橘猫"></p>
<h1 align="center">Keykin</h1>
<p align="center">Mac 桌面上住了一只橘猫。你敲键盘，它就开演。</p>
<p align="center">
  <strong><a href="https://keykin.defiabell.com/">在线试玩</a></strong> ·
  <strong><a href="https://github.com/Defiabell/keykin/releases">下载 Mac 测试版</a></strong> ·
  <a href="README.md">English</a>
</p>
<p align="center">
  <a href="https://github.com/Defiabell/keykin/actions/workflows/build.yml"><img alt="macOS 构建与测试" src="https://github.com/Defiabell/keykin/actions/workflows/build.yml/badge.svg?branch=main"></a>
  <a href="LICENSE"><img alt="MIT 许可" src="https://img.shields.io/badge/license-MIT-35785b"></a>
</p>

![橘猫穿上喷射机甲，又种出一朵向日葵](docs/solo.gif)

## 挑个场景

依次按 **A、L、空格** 看一段完整小剧场。手机上可以点[试玩页](https://keykin.defiabell.com/)的按钮。网页只响应页面内操作，不使用麦克风。

| 场景 | A | L | 空格 |
| --- | --- | --- | --- |
| [机甲猫](https://keykin.defiabell.com/#mecha) | 掌心蓄能 | 展开双翼 | 喷射升空，翻身落地 |
| [种花猫](https://keykin.defiabell.com/#garden) | 播种 | 浇水 | 闻花打喷嚏 |
| [碰拳](https://keykin.defiabell.com/#box) | 橘猫出拳 | 小狗反击 | 双双倒地 |
| [咒语反弹](https://keykin.defiabell.com/#spell) | 发射魔法 | 球拍反弹 | 卷走巫师帽 |
| [竹剑开花](https://keykin.defiabell.com/#bamboo) | 举剑格挡 | 跳起闪避 | 竹剑长出新叶 |

![橘猫与斗牛犬、乌鸦、白兔的三场对决](docs/duels.gif)

## 安装到 Mac

需要 macOS 14 或更新版本，支持 Apple 芯片和 Intel。

1. 打开[发布页](https://github.com/Defiabell/keykin/releases)，展开 **Assets**，下载文件名以 **macOS-universal.zip** 结尾的安装包。测试版采用临时签名，**未经 Apple 公证**。若 macOS 阻止打开，可以[从源码构建](#从源码构建)。
2. 解压后将 **Keykin.app** 移到「应用程序」再打开。点击角色轮换动作，按住拖动可调整位置。
3. 点击菜单栏的**猫头**（2.4 版是爪印）切换场景、调整尺寸、演示动作或退出。想在其他应用里打字时触发动作，选择「开启全局按键互动」，再到「系统设置 → 隐私与安全性 → 输入监控」中允许 Keykin。若系统提示，请退出并重新打开。

左右两侧的字母键会触发不同动作。回车或快速连击八次也能触发第三组动作。开麦时打字，按键动作优先。

## 隐私与常见问题

Mac 应用离线运行，偏好设置保存在本机，不收集使用统计。键盘与麦克风联动可以分别开关。

- **能点，打字却没反应？** 全局按键互动默认关闭。开启后，应用只通过只读监听将物理按键编号映射为动作，不读取输入文字，也不记录按键。安全输入期间可能暂停响应，请在普通文本框中测试。重新编译后若失效，请复查输入监控权限。
- **会议静音后还在动？** macOS 14.2 及以上默认开启麦克风联动。Keykin 只检查 Core Audio 的输入活动状态，不录音。静音会议和虚拟设备仍可能占用音频输入。可在菜单中关闭「麦克风联动」。
- **拖不动或找不到角色？** 请关闭「鼠标穿透」，或选择「回到主屏右下角」。

## 从源码构建

安装 Apple 命令行工具或 Xcode 后，在仓库根目录运行以下命令。

```sh
./build.sh --test
open build/Keykin.app
```

自测覆盖五个场景和模拟的键盘、麦克风互动，无需授权输入监控。打包、签名和自定义动画见[贡献指南](CONTRIBUTING.md)。

[反馈问题或提议新场景](https://github.com/Defiabell/keykin/issues/new/choose) · 源码和随附美术采用 [MIT 许可](LICENSE)。角色美术由 AI 生成并整理成逐帧动画。
