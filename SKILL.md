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

### 队伍整板、生命与吸收

| 想观察的属性 | 业务 Lua |
| --- | --- |
| 队伍十项状态，每项四槽 | [队伍状态整板](wow-pixel-party-status/wow-pixel-party-status.lua) |
| 队伍施法目标，四格 | [队伍施法目标](wow-pixel-party-cast-target/wow-pixel-party-cast-target.lua)（区别于上面的玩家施法目标记录） |
| 生命百分比 | [生命百分比](wow-pixel-health-percent/wow-pixel-health-percent.lua) |
| 治疗吸收与伤害吸收阈值 | [治疗吸收阈值](wow-pixel-absorb-threshold-heal/wow-pixel-absorb-threshold-heal.lua)、[伤害吸收阈值](wow-pixel-absorb-threshold-damage/wow-pixel-absorb-threshold-damage.lua) |
| 队伍吸收数值条 | [治疗吸收](wow-pixel-party-absorb-valuebar-heal/wow-pixel-party-absorb-valuebar-heal.lua)、[伤害吸收](wow-pixel-party-absorb-valuebar-damage/wow-pixel-party-absorb-valuebar-damage.lua) |

### 队伍光环与姓名板

| 想观察的属性 | 业务 Lua |
| --- | --- |
| 队伍增益与可驱散光环 | [队伍增益](wow-pixel-party-auras-helpful/wow-pixel-party-auras-helpful.lua)、[队伍可驱散光环](wow-pixel-party-auras-dispellable/wow-pixel-party-auras-dispellable.lua) |
| 姓名板光环与范围计数 | [光环计数](wow-pixel-nameplate-aura-count/wow-pixel-nameplate-aura-count.lua)、[范围计数](wow-pixel-nameplate-range-count/wow-pixel-nameplate-range-count.lua) |

### 能量与职业资源

| 想观察的属性 | 业务 Lua |
| --- | --- |
| 能量数值与百分比 | [整数](wow-pixel-power-integer/wow-pixel-power-integer.lua)、[百分比](wow-pixel-power-percent/wow-pixel-power-percent.lua)、[主要能量](wow-pixel-primary-power/wow-pixel-primary-power.lua) |
| 符文与灵魂碎片片段 | [符文](wow-pixel-runes/wow-pixel-runes.lua)、[灵魂碎片片段](wow-pixel-soul-shard-fragments/wow-pixel-soul-shard-fragments.lua) |
| 专精资源 | [沸点](wow-pixel-spec-boiling-point/wow-pixel-spec-boiling-point.lua)、[防护圣骑士神圣军械](wow-pixel-spec-protection-holy-armaments/wow-pixel-spec-protection-holy-armaments.lua) |

### 遭遇战、物品与辅助战斗

| 想观察的属性 | 业务 Lua |
| --- | --- |
| 遭遇战进度与状态 | [是否进行中](wow-pixel-encounter-in-progress/wow-pixel-encounter-in-progress.lua)、[状态 ID](wow-pixel-encounter-state-id/wow-pixel-encounter-state-id.lua)、[状态施法时间](wow-pixel-encounter-state-cast-time/wow-pixel-encounter-state-cast-time.lua)、[状态目标](wow-pixel-encounter-state-target/wow-pixel-encounter-state-target.lua) |
| 物品冷却与可用就绪状态 | [冷却](wow-pixel-item-cooldown/wow-pixel-item-cooldown.lua)、[按槽位](wow-pixel-item-usable-ready-slot/wow-pixel-item-usable-ready-slot.lua)、[按物品 ID](wow-pixel-item-usable-ready-id/wow-pixel-item-usable-ready-id.lua) |
| 辅助战斗图标 | [辅助战斗图标](wow-pixel-assisted-combat-icon/wow-pixel-assisted-combat-icon.lua) |

### 单位状态（每个插件显示一个可切换单位）

| 想观察的属性 | 业务 Lua | 单位 |
| --- | --- | --- |
| 是否存活、是否处于战斗中 | [存活](wow-pixel-unit-alive/wow-pixel-unit-alive.lua)、[战斗状态](wow-pixel-unit-combat/wow-pixel-unit-combat.lua) | 默认玩家，可切目标或焦点 |
| 单位是否存在 | [存在性](wow-pixel-unit-exists/wow-pixel-unit-exists.lua) | 默认目标，可切焦点 |
| 玩家与单位的关系 | [可协助](wow-pixel-unit-can-assist/wow-pixel-unit-can-assist.lua)、[可攻击](wow-pixel-unit-can-attack/wow-pixel-unit-can-attack.lua)、[敌对](wow-pixel-unit-enemy/wow-pixel-unit-enemy.lua) | 默认目标，可切焦点；三者独立判断 |

### 输入与玩家状态

| 想观察的属性 | 业务 Lua |
| --- | --- |
| 键盘焦点 | [键盘焦点](wow-pixel-keyboard-focus/wow-pixel-keyboard-focus.lua) |
| 玩家蓄力与移动 | [蓄力](wow-pixel-player-empowering/wow-pixel-player-empowering.lua)、[移动](wow-pixel-player-moving/wow-pixel-player-moving.lua) |
| 玩家队伍、宠物与职责 | [队伍](wow-pixel-player-group/wow-pixel-player-group.lua)、[宠物](wow-pixel-player-pet/wow-pixel-player-pet.lua)、[职责](wow-pixel-player-role/wow-pixel-player-role.lua) |
| 玩家目标与载具 | [自身为目标](wow-pixel-player-self-target/wow-pixel-player-self-target.lua)、[法术瞄准](wow-pixel-player-targeting-spell/wow-pixel-player-targeting-spell.lua)、[载具](wow-pixel-player-vehicle/wow-pixel-player-vehicle.lua) |

选择规则随属性而异：冷却示例从法术书筛选候选技能，指定光环则将整组 ID 交给原生容器匹配，不要求角色学会技能。可单独安装所需插件，按同目录的 `readme.md` 配置和验证。
