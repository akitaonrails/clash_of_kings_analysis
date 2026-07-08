

local BattleBookConst = BattleBookConst or {}
BattleBookConst.ARMY_ICON = {"zhanjishu_dunicon","Icon_army_type3","Icon_army_type5","Icon_army_type7"}
BattleBookConst.ARMY_SELECT_ICON = {"zhanjishu_bu","zhanjishu_qi","zhanjishu_gong","zhanjishu_che"}
BattleBookConst.BALL_SCALE = {1,0.9,0.7,0.7,0.9,1.3}
BattleBookConst.BALL_POS_DU = {270,180,130,50,0}
BattleBookConst.AR = 220
BattleBookConst.BR = 135
--战技书穿戴类型
BattleBookConst.WEARTYPE = {
    NOT = 0,--未穿戴
    HERO = 1,--英雄穿戴
    ZHENFA = 2,--替换阵法
}

BattleBookConst.WEARTYPE_ORIGIN = {
    NOT = 0,--未穿戴
    HERO = 1,--英雄穿戴
    MARCH = 2,--行军穿戴
    DEF_CITY = 3,--守城
}
--战技书兵种类型
BattleBookConst.ARMYTYPE = {
    BU = 1,
    QI = 2,
    GONG = 3,
    CHE = 4,
}
--技能类型
BattleBookConst.SKILLTYPE = {
    BASE = "1",--基础
    UPGRADE = "2",--进阶
}
BattleBookConst.ATTRCELL = {
    BOOK = 1,--当前战技书全部技能球当前等级属性预览
    BALL= 2, --技能球全部等级属性预览
}
return BattleBookConst