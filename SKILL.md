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

### 光环（每个链接都是一个固定单位的独立插件）

| 想观察的属性 | 玩家 | 目标 | 焦点 |
| --- | --- | --- | --- |
| 指定增益是否存在 | [玩家来源](wow-pixel-aura-presence-player/wow-pixel-aura-presence-player.lua) | [可协助单位，任意来源](wow-pixel-aura-presence-target-helpful/wow-pixel-aura-presence-target-helpful.lua) | [可协助单位，任意来源](wow-pixel-aura-presence-focus-helpful/wow-pixel-aura-presence-focus-helpful.lua) |
| 不可协助单位上的指定玩家来源减益 | — | [目标](wow-pixel-aura-presence-target-harmful/wow-pixel-aura-presence-target-harmful.lua) | [焦点](wow-pixel-aura-presence-focus-harmful/wow-pixel-aura-presence-focus-harmful.lua) |
| 指定光环层数（单格灰度） | [增益](wow-pixel-aura-stacks-single-cell-player/wow-pixel-aura-stacks-single-cell-player.lua) | [减益](wow-pixel-aura-stacks-single-cell-target/wow-pixel-aura-stacks-single-cell-target.lua) | [减益](wow-pixel-aura-stacks-single-cell-focus/wow-pixel-aura-stacks-single-cell-focus.lua) |
| 指定光环层数（条宽，上限可调） | [增益](wow-pixel-aura-stacks-statusbar-player/wow-pixel-aura-stacks-statusbar-player.lua) | [减益](wow-pixel-aura-stacks-statusbar-target/wow-pixel-aura-stacks-statusbar-target.lua) | [减益](wow-pixel-aura-stacks-statusbar-focus/wow-pixel-aura-stacks-statusbar-focus.lua) |
| 按类型筛选可驱散光环 | [有害效果](wow-pixel-aura-dispellable-player/wow-pixel-aura-dispellable-player.lua) | [敌方增益](wow-pixel-aura-dispellable-target/wow-pixel-aura-dispellable-target.lua) | [敌方增益](wow-pixel-aura-dispellable-focus/wow-pixel-aura-dispellable-focus.lua) |
| 其他玩家增益属性 | [指定增益剩余时间](wow-pixel-aura-duration/wow-pixel-aura-duration.lua)、[是否有大型防御增益](wow-pixel-aura-big-defensive/wow-pixel-aura-big-defensive.lua) | — | — |

### 单位施法与引导（不需要技能 ID）

| 想观察的属性 | 业务 Lua |
| --- | --- |
| 已经施放的比例，或剩余／已过秒数 | [进度灰度](wow-pixel-cast-progress/wow-pixel-cast-progress.lua)、[秒数灰度](wow-pixel-cast-time/wow-pixel-cast-time.lua) |
| 当前读条图标或是否可打断 | [图标](wow-pixel-cast-icon/wow-pixel-cast-icon.lua)、[可打断性](wow-pixel-cast-interruptible/wow-pixel-cast-interruptible.lua) |
| 玩家发送施法时的队伍／团队目标 | [短时目标记录](wow-pixel-cast-target/wow-pixel-cast-target.lua)（不是持续跟踪当前读条目标） |

选择规则随属性而异：冷却示例从法术书筛选候选技能，指定光环则将整组 ID 交给原生容器匹配，不要求角色学会技能。可单独安装所需插件，按同目录的 `readme.md` 配置和验证。
