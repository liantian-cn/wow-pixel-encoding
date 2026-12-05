# 目标可驱散增益

将目录复制到游戏插件目录，启用后重载界面。拖动标题移动窗口，关闭按钮会禁用当前角色的插件。

固定检测敌对 target 的 HELPFUL|RAID_PLAYER_DISPELLABLE 光环，使用 UnitIsEnemy 门控。默认 Magic、Enrage。

窗口勾选 Magic、Poison、Disease、Curse、Stealth、Special、Enrage；全部取消时不匹配。筛选表达团队可驱散语义，白色不保证玩家本人当前能驱散。角色配置独立保存。

色块白色表示存在首个匹配光环，黑色表示不存在。原生光环容器管理光环更新；进入世界及适用的单位身份变化事件主动刷新。依赖 Blizzard_AuraContainer。示例不读取或比较光环秘密值。尺寸为 UI 单位，接入采样时需自行处理物理像素对齐和异常像素；客户端中仍需验收显示及状态转换。
