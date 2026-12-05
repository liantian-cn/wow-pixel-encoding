# 单位是否敌对

独立安装本目录，在窗口内切换目标（默认）或焦点，选择按角色保存；无需 ID。加载时可用 `/wpuitenemy` 显示窗口，关闭按钮按角色禁用插件。

单位存在时将 `UnitIsEnemy("player", unit)` 直接交给 `C_CurveUtil.EvaluateColorFromBoolean`：敌对白色，否则黑色；无单位为黑色。此判断不等同于 `UnitCanAttack`。异常像素应单独处理。

进入世界、所选单位切换以及所选单位或玩家的阵营、标志变化事件延后刷新；窗口切换单位时立即刷新并重绑事件，不做周期轮询。
