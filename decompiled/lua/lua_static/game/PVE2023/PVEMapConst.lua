

local PVEMapConst = PVEMapConst or {}

PVEMapConst.MAP_LAYER = {
    MAP_LAYER_CITY = 0,--地图层（建筑，怪物）
    MAP_LAYER_MIWU = 1,--迷雾层
    MAP_LAYER_PLAYER_POINT = 2,--玩家头像点在迷雾上层行军线下层
    MAP_LAYER_LINE = 3, --行军线层
    MAP_LAYER_PLAYER = 4, --行军头像层
    MAP_LAYER_TILE = 5,
    MAP_LAYER_GUI = 6,  --地图上的ui层
}

PVEMapConst.MarchType = {
    PVE_WORLD_MOVE = 76, -- pve战场移动
    PVE_WORLD_EXPLORE = 77, -- pve战场移动过去探索
    PVE_WORLD_FIGHT = 78, -- pve战场攻打
    PVE_TEAM_BATTLE = 79, -- pve战场发起集结
    PVE_TEAM_BATTLE_JOIN = 80, -- pve战场参与集结
    PVE_RECRUIT = 81, -- pve战场参与集结
    PVE_DONATE = 82, -- pve战场参与集结
    PVE_HEAL = 83, -- pve战场治疗
}
PVEMapConst.MarchState = {
      MARCH_STATE_START = 0, -- 出征、行军
      MARCH_STATE_OCCUPY = 1 , --1 占领、停留 战斗中
      MARCH_STATE_RETURN = 2,--2 返回
      MARCH_STATE_IDLE = 3, -- 3 初始化，空闲
      MARCH_STATE_NONE = -1---1 没有行军状态
}
PVEMapConst.HEAD_PIC = {
   PLAYER = {   --玩家自己
        kuang = "PVE_lv",--头像框
        di = "PVE_7",----头像底
        zhuizi = "PVE_lv1",--锥子
   },
   OTHER = {    --其他人
        kuang = "PVE_lan",
        di = "PVE_8",
        zhuizi = "PVE_lan1",
   },
}

PVEMapConst.EVENT_TYPE = {
   MINIGAME = 8,--小游戏
   REWARD = 4,--奖励
   MONSTER = 1,--怪物：按区域
   TROOP = 9,--兵力
   EMPTY = 10,--空事件
   MONSTERNEW = 11, --怪物：按角色等级刷怪
   DUNGEON = 12, -- 副本
}
--动态资源名字
PVEMapConst.RES = {"PVE2023_face","PVEHitBall_face","BallGame_face"}
PVEMapConst.BUILD_STATE = {
    IDLE = "0",--正常状态
    DONATE = "1", --需要捐献
    MONSTER = "2" --上边站着怪，需要攻打
}  

PVEMapConst.ARMY_TYPE_POS = {
    ccp(0, 160), ccp(190,0), ccp(0, -160), ccp(-190, 0)
}

PVEMapConst.MAP_SIZE = cc.size(500, 500)

PVEMapConst.TILE_SIZE = cc.size(128, 128)

PVEMapConst.TROOP_CHANGE = {
    TROOPS_ORIGIN_0 = 0, -- 默认
    TROOPS_ORIGIN_1 = 1, -- 道具
    TROOPS_ORIGIN_2 = 2, -- 治疗
    TROOPS_ORIGIN_3 = 3, -- 招募
    TROOPS_ORIGIN_4 = 4, -- 战斗
    TROOPS_ORIGIN_5 = 5, -- 救援
    TROOPS_ORIGIN_6 = 6, -- 被救
    TROOPS_ORIGIN_7 = 7, -- 探索
 }
PVEMapConst.POINT_EFFECT_CHANGE = {
    BLOOD = "1",--掉血
    PLAYER_REVISE = "2",--玩家复活
    BUILD_FINISH = "3",--建筑修建完成
}

PVEMapConst.BUILD_MOEULE_TYPE = {
    MODULE_TYPE_0_EVENT = 0, -- 默认模块
    MODULE_TYPE_1_EVENT = 1, -- 事件模块
    MODULE_TYPE_2_DONATE = 2, -- 捐献模块
    MODULE_TYPE_3_FIGHT = 3, -- 攻打模块
    MODULE_TYPE_4_HEAL = 4, -- 治疗模块
    MODULE_TYPE_5_RECRUIT = 5, -- 招募模块
    MODULE_TYPE_6_EXCHANGE = 6, -- 兑换模块
    MODULE_TYPE_7_REFRESH = 7, -- 刷新模块
    MODULE_TYPE_8_RELAX = 8, -- 休息模块
    MODULE_TYPE_9_TASK = 9, -- 任务模块
    MODULE_TYPE_10_ANYPAY = 10, -- 任意交付
    MODULE_TYPE_11_PAYITEM = 11, -- 交付
}


return PVEMapConst
