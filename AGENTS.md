# 项目说明

- 项目用于展示 将 WoW 内置属性通过 Lua 显示为色块、进度条或图标的方法。
- 每一个`wow-pixel-`开头的子目录既展示一个动作的完成，是又是一个可用来debug的插件。


## 开发说明

- 参考现有的 `wow-pixel-spell-cooldown` 作为模板。
- 复用 `PixelFrame.lua`，并在 TOC 文件中先加载框架、后加载业务代码。
- 使用 `ns.CreatePixelFrame(title)` 创建窗口；`N=16` 由框架负责。
- 示例按候选 ID 选择第一个法术书中的技能，默认忽略 GCD；灰度由冷却剩余时间决定。
- 及时更新`AGENTS.md`和`SKILL.md`
