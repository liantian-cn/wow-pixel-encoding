---
name: wow-pixel-encoding
description: 将 WoW 内置属性通过 Lua 显示为色块、进度条或图标的方法
---

每个目录都是可单独安装的插件，不依赖其他示例。按要观察的属性选择插件，在设置中填写当前角色的技能 ID。可通过标题拖动窗口。

| 想观察的属性 | 插件说明 |
| --- | --- |
| 技能冷却剩余时间（默认忽略 GCD） | [spell-cooldown](wow-pixel-spell-cooldown/readme.md) |
| 是否已学、当前是否可用、是否触发高亮 | [spell-known](wow-pixel-spell-known/readme.md)、[spell-usable](wow-pixel-spell-usable/readme.md)、[spell-overlay](wow-pixel-spell-overlay/readme.md) |
| 静态技能图标、技能对当前目标的射程判定 | [spell-icon](wow-pixel-spell-icon/readme.md)、[spell-range](wow-pixel-spell-range/readme.md) |
| 当前充能层数（单格或进度条） | [spell-charges-single-cell](wow-pixel-spell-charges-single-cell/readme.md)、[spell-charges-statusbar](wow-pixel-spell-charges-statusbar/readme.md) |
| 可施放次数（不是充能层数） | [spell-cast-count-single-cell](wow-pixel-spell-cast-count-single-cell/readme.md) |
| 下一层充能恢复时间（原始灰度） | [spell-recharge-time](wow-pixel-spell-recharge-time/readme.md) |

各插件复用 `PixelFrame.lua`，通过 `ns.CreatePixelFrame(title)` 获取 `frame`、`settings` 和色块纹理 `swatch`；`N=16` 由框架负责。技能选择和编码规则见各插件说明，不要把冷却插件的法术书筛选套用于静态图标等其他属性。
