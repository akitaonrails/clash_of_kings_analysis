--@Description: 骑士活动中用到的常量数据
--@Author: HanXiaoQiang
--@Date: 2020-04-21 14:41:13
--@LastEditTime: 2020-05-28 19:26:20

local KnightActConstData = KnightActConstData or {}

KnightActConstData.mainFunKey = "knight_arena" --骑士活动总开关
KnightActConstData.rankViewFunKey = "knight_arena_rank" --骑士系统排行榜开关
KnightActConstData.rankShowPeople = "knight_arena_rank_total" --骑士排行榜中是否显示总数/上期通过人数

--前端配置表
KnightActConstData.XMLConfig = {
    circle = "knight_activity_circle" --骑士活动流程表
    ,subActivity = "knight_activity_sub" --各个具体子活动配置表
    ,soldier = "knight_activity_soldier" --战斗士兵配置
    ,level = "knight_level" --骑士等级配置
    ,level_achie = "knight_arena_achievement" --骑士成就
}

--协议类
KnightActConstData.COMMAND = {
    reqKnightBase = "knightArena.openMain" --骑士活动基础数据请求协议
    ,getdailyReward = "knightArena.getDailyReward"
    ,openPanel = "knightArena.openPanel" --打开子活动积分面板请求数据
    ,changeMilitaryProp = "knightArena.refreshSettings" --调整英雄龙阵法
    ,getProgressRwd = "knightArena.rewardProcess"--获取进度条奖励
    ,getInviteTeamData = "knightArena.enterTeam" --进入/创建小队
    ,openInviteList = "" --获取可邀请人列表
    ,joinTeam = "knightArena.joinTeam" --加入已创建的小队
    ,quitTeam = "knightArena.quitTeam" --退出小队
    ,dismissTeam = "knightArena.dismissTeam" --解散队伍
    ,startMatch = "knightArena.startMatch" --开始匹配
    ,cancelMatch = "knightArena.cancelMatch" --取消匹配
    ,reqFightData = "knightArena.getFightResult" -- 请求比赛结果
    ,reqExchangePos = "knightArena.raiseExchange" --发起交换位置协议
    ,doExchangePos = "knightArena.doExchange" --应答交换位置协议
    ,doReadyForFight = "knightArena.readyForFight" --做好战斗准备
    ,reqLevelBase = "knightArena.openKnightPanel" --骑士等级基础信息
    ,getAchieRewward = "knightArena.getKnightMedalReward" --领取成就奖励
    ,getRankData = "knightArena.getRankInfo" --排行榜数据协议
}

--后端推送
KnightActConstData.PUSH = {
    TeamInfo = "push.knight.arena.team.info" --返回的数据和进入匹配队伍返回的数据一样，用于某些情况下给其他玩家发推送
    ,Kicked = "push.knight.arena.kicked" --组队作战中被踢出小队
    ,exchangePos = "push.knight.arena.invite.exchange" --请求交换位置的推送
    ,syncPos = "push.knight.arena.exchanged" --同步交换位置
}

--通知类
KnightActConstData.NOTIFI = {
    openKnightActInfoView = "msg.KnightActivityController.openKnightActInfoView" --打开骑士活动界面
    ,updateKnightBase = "msg.KnightActivityController.updateBaseData" --骑士活动流程数据变更刷新
    ,updatePanelData = "msg.KnightActivity.updatePanelData"--子活动积分面板数据更新
    ,updateMilitaryView = "KnightActMilitaryInfoView.updateTableView"--更新军事配置界面
    ,updateInviteView = "msg.TeamBattleManager.updateInviteView" --更新组队邀请界面
    ,updateInviteListView = "msg.TeamBattleManager.updateInviteListView"--获取邀请人列表信息
    ,teamKicked = "mag.TeamBattleManager.team.kicked" --退出小队或者被踢出小队
    ,closeMatchingView = "msg.TeamBattleManager.closeMatchingView" --关闭匹配界面
    ,matchResult = "msg.TeamBattleManager.matchResult" --匹配结果推送
    ,battleViewUpdate = "msg.KnightTeamBattleView.updateView" --更新战斗轮次数据
    ,showExchangeLayer = "msg.KnightTeamBattleView.showExchangeLayer" --位置交换处理界面
    ,battlePlayerUpdate = "msg.KnightTeamBattleView.updatePlayerInfo" --玩家位置调整后的推送
    ,updateLevelView = "msg.KnightActLevelView.update" --更新骑士等级界面
    ,updateRedDotNum = "msg.KnightActivity.redDot" --更新小红点显示
    ,getRankData = "msg.KnightActRankView.getRankData" --获取到排行榜数据    
}

--骑士活动流程状态
KnightActConstData.ActState={
    NotOpen = 0     --未开启     
    ,Running = 1    --进行中
    ,Prepare = 2    --准备中
}

--子活动类型对应数据类
KnightActConstData.ActType2File = {
     [1] = "game.knightActivity.task.KnightTaskController" --任务
    ,[2] = "game.knightActivity.massCamp.MassCampController" --击败超级营地
    ,[3] = "game.knightActivity.answerActivity.KnightQAController" --答题
    ,[4] ="game.knightActivity.teamBattle.BU.TeamBattleController_BU" --步兵乱斗场
    ,[5] ="game.knightActivity.teamBattle.QI.TeamBattleController_QI" --骑兵乱斗场
    ,[6] ="game.knightActivity.teamBattle.GONG.TeamBattleController_GONG" --弓兵乱斗场
    ,[7] ="game.knightActivity.teamBattle.CHE.TeamBattleController_CHE" --车兵乱斗场
}

--动态资源
KnightActConstData.dynamicRes = {
    main = "KnightActivity"
    ,honour = "KnightActivity_honour"
    ,battleMap = "KnightActivity_battle"
}
--聊天消息邀请key
KnightActConstData.inviteMessageKey = "knightTeamInviteKey"

KnightActConstData.FightState = {
    --状态 0 未开始 1 已经结束 2 正在进行 3 已组队 4 正在匹配 5 正在进行战斗 6 战斗已经结束
    FIGHT_STATE_NOT_OPEN = 0
    ,FIGHT_STATE_END = 1
    ,FIGHT_STATE_OPENING = 2
    ,FIGHT_STATE_HAS_TEAM = 3
    ,FIGHT_STATE_MATCHING = 4
    ,FIGHT_STATE_FIGHTING = 5
    ,FIGHT_STATE_FIGHT_END = 6
}

return KnightActConstData