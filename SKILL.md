---
name: wow-pixel-encoding
description: 将 WoW 内置属性通过 Lua 显示为色块、进度条或图标的方法
---

独立示例复用 `PixelFrame.lua`，通过命名空间调用 `ns.CreatePixelFrame(n, title)`，返回 `frame`、`settings` 和色块纹理 `swatch`（Texture）。业务代码负责设置色块；本轮固定显示中灰色，不获取冷却信息。通过标题拖动窗口。
