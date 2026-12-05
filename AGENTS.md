# 项目说明

- 项目用于展示 将 WoW 内置属性通过 Lua 显示为色块、进度条或图标的方法。
- 每一个`wow-pixel-`开头的子目录既展示一个动作的完成，是又是一个可用来debug的插件。


## 开发说明

- 参考现有的 `wow-pixel-spell-cooldown` 作为模板。
- 复用 `PixelFrame.lua`，并在 TOC 文件中先加载框架、后加载业务代码。
- 及时更新`AGENTS.md`和`SKILL.md`
