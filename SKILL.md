---
name: wow-pixel-encoding
description: 将 WoW 内置属性通过 Lua 显示为色块、进度条或图标的方法
---

**按要观察的属性查业务 Lua。** 重点看它如何选择技能、调用 WoW API、处理秘密值，以及何时刷新、怎样把结果编码成画面。`PixelFrame.lua` 只提供演示窗口，借鉴这些逻辑不需要复制它。

| 想观察的属性 | 业务 Lua |
| --- | --- |
| 技能冷却剩余时间（默认忽略 GCD） | [冷却灰度](wow-pixel-spell-cooldown/wow-pixel-spell-cooldown.lua) |
| 技能状态 | [是否已学](wow-pixel-spell-known/wow-pixel-spell-known.lua)、[当前是否可用](wow-pixel-spell-usable/wow-pixel-spell-usable.lua)、[是否触发高亮](wow-pixel-spell-overlay/wow-pixel-spell-overlay.lua) |
| 技能图标与射程 | [静态图标](wow-pixel-spell-icon/wow-pixel-spell-icon.lua)、[当前目标是否在射程内](wow-pixel-spell-range/wow-pixel-spell-range.lua) |
| 当前充能层数 | [单格编码](wow-pixel-spell-charges-single-cell/wow-pixel-spell-charges-single-cell.lua)、[进度条](wow-pixel-spell-charges-statusbar/wow-pixel-spell-charges-statusbar.lua) |
| 可施放次数（不是充能层数） | [次数单格编码](wow-pixel-spell-cast-count-single-cell/wow-pixel-spell-cast-count-single-cell.lua) |
| 下一层充能恢复时间 | [恢复时间原始灰度](wow-pixel-spell-recharge-time/wow-pixel-spell-recharge-time.lua) |

选择规则随属性而异：例如冷却示例从法术书筛选候选技能，静态图标则可直接按 ID 读取，不要求角色学会该技能。需要在游戏里验证时，可单独安装对应插件，按同目录的 `readme.md` 配置当前角色的技能 ID。
