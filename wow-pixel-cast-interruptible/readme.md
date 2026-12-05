# 施法可打断状态

独立安装本目录，在窗口内切换目标（默认）或焦点，选择按角色保存；无需技能 ID。
加载时可用 `/wpcastinterruptible` 显示窗口。

单位存在且正在施法或引导时，`notInterruptible` 真为黑、假为白；无单位、空闲或普通 nil 为黑。使用 `delayTime` 和 `isEmpowered` 哨兵判断施法状态，秘密布尔值直接交给 `C_CurveUtil.EvaluateColorFromBoolean`，不对其取反或分支。

进入世界、单位改变和施法事件在下一帧刷新，并每 0.1 秒兜底刷新。白色表示可打断，黑色表示条件不成立；异常像素应单独处理。窗口关闭按钮按角色禁用插件。
