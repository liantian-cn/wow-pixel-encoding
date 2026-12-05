# 辅助战斗推荐图标

C_AssistedCombat.GetNextCastSpell(false) 返回推荐技能 ID；普通 nil 时隐藏图标，否则用 C_Spell.GetSpellTexture 显示。进入世界和法术书变化事件及每 0.1 秒刷新。不包含外部识图或技能 ID 推断。

## 使用

将本目录放入游戏插件目录并启用。窗口可拖动，关闭按钮会禁用当前角色的插件；输入 `/wpassistedcombaticon` 可显示窗口。配置按角色独立保存，不需要输入 ID。

色块仅为演示显示；游戏版本和秘密值限制可能影响 API 行为。
