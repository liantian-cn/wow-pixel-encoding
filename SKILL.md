---
name: wow-pixel-encoding
description: 将 WoW 内置属性通过 Lua 显示为色块、进度条或图标的方法
---

独立示例复用 `PixelFrame.lua`，通过命名空间调用 `ns.CreatePixelFrame(title)`，返回 `frame`、`settings` 和色块纹理 `swatch`（Texture）；`N=16` 由框架负责。业务代码负责设置色块。示例按候选 ID 选择第一个法术书中的技能，默认忽略 GCD；剩余 0、10、30、120、245 秒分别对应灰度 255、155、115、25、0，节点间线性插值。通过标题拖动窗口。
