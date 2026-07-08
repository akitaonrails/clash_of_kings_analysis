-- 登录后主界面入口注册 + 数据请求（从 guiCommon.onData_init_end 抽取）
-- 每个条目：{ -- 名称注释, condition?, action }
-- 新增活动/请求：在对应列表末尾追加一条即可
local DataInitIconRegister = {}

-- ============================================================
-- onData_init_end 中 if isCrossServerNow() == false 分支【之外】的入口图标（无条件执行）
-- ============================================================
local CROSS_SERVER_ICONS = {
    -- 世界争霸-匹配
    {
        action = function()
            require("game.worldCraft.match.MatchController").getInstance():createUIIcon()
        end,
    },
    -- 世界争霸-战斗
    {
        action = function()
            require("game.worldCraft.battle.WorldCraftController").getInstance():createUIIcon()
        end,
    },
    -- 巨龙S8
    {
        action = function()
            require("game.dragonBattle.S8.DragonBattleS8Controller").getInstance():createUIIcon()
        end,
    },
    -- 世界杯S4
    {
        action = function()
            require("game.dragonWorldCup.S4.DragonWorldCupS4Controller").getInstance():createUIIcon()
            require("game.dragonWorldCup.S4.DragonWorldCupS4Controller").getInstance():showRuleView()
        end,
    },
    -- 国战
    {
        action = function()
            require("game.NationalWar.NationalWarController").getInstance():createUIIcon()
        end,
    },
    -- 对战棋
    {
        action = function()
            require("game.GameChess.GameChessController").getInstance():checkIcon()
        end,
    },
    -- 天空战场
    {
        action = function()
            require("game.SkyBattlefield.SBFInnerController.SkyBattlefieldController").getInstance():createUIIcon()
            require("game.SkyBattlefield.SBFInnerController.SkyBattlefieldController").getInstance():createNpcIcon()
        end,
    },
    -- 天空战场-阵营
    {
        action = function()
            require("game.SkyBattlefield.SBFCamp.controler.SBFCController").getInstance():createUIIcon()
        end,
    },
    -- 新海域
    {
        action = function()
            require("game.seaWar.SW_Controller").getInstance():createUIIcon()
        end,
    },
    -- 领土战
    {
        action = function()
            require("game.territorialWar.TerritorialWarController")
            TerritorialWarController.getInstance():createUIIcon()
        end,
    },
    -- 决战暗影岛
    {
        action = function()
            require("game.NightArena.NA_Controller").getInstance():createUIIcon()
        end,
    },
    -- ActBoss
    {
        action = function()
            require("game.controller.ActBossController").getInstance():createUIIcon()
        end,
    },
    -- 天空阵营战
    {
        action = function()
            require("game.SkyBattlefield.SBFView.SBFIView.controler.SkyCampWarController").getInstance():checkIcon()
        end,
    },
    -- 竞猜
    {
        action = function()
            require("game.CommonPopup.QuizBet.QuizBetController").getInstance():createUIIcon()
        end,
    },
    -- 巨龙S13建筑buff
    {
        action = function()
            require("game.dragonBattle.S13.DragonBattleS13BuildBuffController").getInstance():createUIIcon()
        end,
    },
    -- 回归服邀请
    {
        action = function()
            require("game.activity.backserver.invite.BackServerInviteController").getInstance():checkIcon()
        end,
    },
    -- 回归服礼包
    {
        action = function()
            require("game.activity.backserver.gift.BackServerGiftController").getInstance():checkIcon()
        end,
    },
    -- 回归服活动
    {
        action = function()
            require("game.activity.backserver.act.BackServerActCtl").getInstance():checkIcon()
        end,
    },
    -- 回归服飞区
    {
        action = function()
            require("game.activity.backserver.act.BackServerActCtl").getInstance():checkChangeServerIcon()
        end,
    },
    -- 回归招募
    {
        action = function()
            require("game.activity.backserver.recruit.BackServerRecruitController").getInstance():checkIcon()
        end,
    },
    -- 魔宠排行榜
    {
        action = function()
            require("game.activity.NCPetRank.NCPetRankMgr").getInstance():tryCreateIcon()
        end,
    },
    -- 英雄集结
    {
        action = function()
            require("game.activity.HeroGather.HeroGatherController").getInstance():tryCreateIcon()
        end,
    },
    -- 等级限时礼包
    {
        condition = function()
            return require("game.LiBao.LevelLibaoTimeLimit.LevelLibaoTimeLimitMgr").getInstance():isOpen()
        end,
        action = function()
            require("game.LiBao.LevelLibaoTimeLimit.LevelLibaoTimeLimitMgr").getInstance():tryCreateIcon()
        end,
    },
    -- 夜城马戏团
    {
        action = function()
            require("game.NightCity.dockCity.NCCircusCtl").getInstance():checkTipIcon()
        end,
    },
    -- 七日签到
    {
        condition = function() return isFunOpenByKey("SevenDaySign_open") end,
        action = function()
            require("game.activity.seven_day_sign_in.SevenDaySignInCtl").getInstance():checkIcon()
        end,
    },
    -- 巨龙活跃任务
    {
        condition = function()
            return require("game.activity.GiantDragon.GiantDragonMgr").getInstance():checkOpen()
        end,
        action = function()
            require("game.activity.GiantDragon.GiantDragonMgr").getInstance():tryCreateIcon()
        end,
    },
    -- 新手变强
    {
        action = function()
            require("game.GuideGrow.GuideGrowCtl").getInstance():checkIcon()
        end,
    },
    -- BallGame
    {
        action = function()
            require("game.BallGame.BallGameCtl").getInstance():checkIcon()
        end,
    },
    -- 七日任务
    {
        action = function()
            require("game.SevenDayTask.SevenDayTaskController")
            SevenDayTaskController.getInstance():checkIcon()
        end,
    },
    -- 王国里程碑
    {
        action = function()
            require("game.KingdomMilepost.KingdomMilepostController")
            KingdomMilepostController.getInstance():checkIcon()
        end,
    },
    -- 回归活动
    {
        action = function()
            require("game.activity.ReturnAct.ReturnActCtl").getInstance():checkIcon()
        end,
    },
    -- 合服2022
    {
        action = function()
            require("game.activity.MergeServer2022.MergeServer2022Ctr").getInstance():checkIcon()
        end,
    },
    -- 新联盟Boss
    {
        action = function()
            require("game.allianceBossNew.NewAllianceBossController").getInstance():checkIcon()
        end,
    },
}

-- ============================================================
-- onData_init_end 中 if isCrossServerNow() == false 分支【之内】的入口图标
-- ============================================================
local SAME_SERVER_ICONS = {
    __listCondition = function() return not isCrossServerNow() end,
    -- 鲜花榜
    {
        action = function()
            require("game.flower.FlowerController").getInstance():checkIcon()
        end,
    },
    -- 商队排行榜
    {
        action = function()
            require("game.commercialDarts.CommercialController").getInstance():checkRankIcon()
        end,
    },
    -- 全民活动
    {
        action = function()
            require("game.activity.AllPeopleActivity.AllPeopleActCtr").getInstance():checkIcon()
        end,
    },
    -- 十大王国
    {
        action = function()
            require("game.TenKingdoms.TenKingdomsController").getInstance():checkIcon()
        end,
    },
    -- 厉兵秣马
    {
        action = function()
            require("game.troopsTranningRank.TroopsTranningRankController").getInstance():checkIcon()
        end,
    },
    -- 周年倒计时
    {
        action = function()
            require("game.SevenYearCountDown.SevenYearCountDownCtl").getInstance():checkIcon()
        end,
    },
    -- COK文化狂欢节
    {
        action = function()
            require("game.CulturalCarnival.CulturalCarnivalCtl").getInstance():checkIcon()
        end,
    },
    -- Act57661
    {
        action = function()
            require("game.activity.Act57661.Act57661Ctl").getInstance():checkIcon()
        end,
    },
    -- 敦煌主题导航
    {
        action = function()
            require("game.ThemeGuide.ThemeGuideCtl").getInstance():checkIcon()
        end,
    },
    -- 出街活动
    {
        action = function()
            require("game.SpringFestivalTheme.SpringFestivalThemeCtl").getInstance():checkIcon()
        end,
    },
    -- 敦煌boss
    {
        action = function()
            require("game.activity.DunHuangBoss.DHBossController").getInstance():createWroldIcon()
        end,
    },
    -- 双旦主题页2023
    {
        action = function()
            require("game.activity.ThemePage2023.ThemePage2023Ctl").getInstance():checkIcon()
        end,
    },
    -- 春节2023
    {
        action = function()
            require("game.SpringFestival2023.SpringFestival2023Ctl").getInstance():checkIcon()
        end,
    },
    -- 斋月主题2024
    {
        action = function()
            require("game.RamadanTheme2024.RamadanTheme2024Ctl").getInstance():checkIcon()
        end,
    },
    -- 十一周年新兵种A
    {
        action = function()
            require("game.anniversary11.Anniversary11NewArmyCtl").getInstance():checkIcon()
        end,
    },
    -- 十一周年B
    {
        action = function()
            require("game.anniversary11.Anniversary11Ctl").getInstance():checkIcon()
        end,
    },
    -- 臻选礼包
    {
        action = function()
            require("game.activity.PreferredGiftPack.PreferredGiftPackCtl").getInstance():checkIcon()
        end,
    },
    -- 新怀旧首充
    {
        action = function()
            require("game.WelfareIntegrate.firstRecharge.FirstRechargeCtl").getInstance():checkIcon()
        end,
    },
    -- 荣耀之路
    {
        action = function()
            require("game.activity.HonorRoad.HonorRoadController"):getInstance():checkIcon()
        end,
    },
    -- 怀旧服战力提升
    {
        action = function()
            require("game.activity.ActivityPowerAdd.ActivityPowerAddCtl").getInstance():checkIcon()
        end,
    },
    -- 世界杯竞赛
    {
        action = function()
            require("game.WorldCupCompetition.WorldCupCompetitionCtl").getInstance():checkIcon()
        end,
    },
    -- 臻选心意礼包
    {
        action = function()
            require("game.WelfareIntegrate.SelectedGift.SelectedGiftController").getInstance():checkIcon()
        end,
    },
    -- 怀旧里程碑
    {
        condition = function() return isFunOpenByKey("milestone_open") end,
        action = function()
            require("game.GreenMileStone.GreenMileStoneController").getInstance():checkIcon()
        end,
    },
    -- 腾讯问卷（重构后新增，归入非跨服分支）
    {
        condition = function() return isFunOpenByKey("txSurveyActivity_open") end,
        action = function()
            require("game.activity.TXSurveyActivity.TXSurveyActivityCtl").getInstance():checkIcon()
        end,
    },
    -- 限时礼包
    {
        action = function()
            require("game.LimitTimeGift.LimitTimeGiftController").getInstance():checkIcon()
        end,
    }
}

-- ============================================================
-- onData_init_end 中 if isCrossServerNow() == false 分支【之外】的数据请求（无条件执行）
-- ============================================================
local CROSS_SERVER_DATA_REQUESTS = {
    -- 阵法
    {
        condition = function() return isFunOpenByKey("formation_train") end,
        action = function()
            local FormationTrainCtr = require('game.formationTrain.FormationTrainCtr')
            FormationTrainCtr:getInstance():getCmdManager():reqFormationTrainBag()
        end,
    },
    -- 商旅
    {
        action = function()
            require("game.commercialDarts.CommercialController").getInstance():syncQueueData()
        end,
    },
    -- 呼朋唤友
    {
        action = function()
            require("game.callFriends_v2.CallFriendsMainController"):getInstance():initData()
        end,
    },
    -- 天空战场押镖
    {
        action = function()
            SkyBattlefieldMarchController.getInstance():syncQueueData()
        end,
    },
    -- 新镖车
    {
        action = function()
            require("game.TradeCaravan.TradeCaravanController").getInstance():syncQueueData()
        end,
    },
    -- 骑士活动
    {
        action = function()
            require("game.knightActivity.KnightActivityController"):getInstance():initData()
        end,
    },
    -- 英雄信物
    {
        condition = function() return HeroBadgeController:getInstance():isOpenBadge() end,
        action = function()
            HeroBadgeController:getInstance():getCmdManager():reqBadgeList()
        end,
    },
    -- 宠物
    {
        condition = function() return NCPetController:getInstance():isOpen() end,
        action = function()
            NCPetController:getInstance():getCmdManager():reqList()
        end,
    },
    -- 装扮自定义免费活动
    {
        action = function()
            local skinScaleFreeIns = require("game.activity.SkinScaleFree.SkinScaleFreeMgr").getInstance()
            if skinScaleFreeIns:isOpen() and ActivityController.getInstance():isActivityOpenWithTime(skinScaleFreeIns:getActId()) then
                skinScaleFreeIns:reqData()
            end
        end,
    },
    -- 实名认证推送
    {
        action = function()
            DataController.AntiAddictionController:onAntiPushMsgCheck()
        end,
    },
    -- 新上礼包提示
    {
        action = function()
            local reminderMgrIns = require("game.LiBao.NewLibaoReminder.NewLibaoReminderMgr").getInstance()
            if reminderMgrIns:isOpen() then
                reminderMgrIns:reqData()
            end
        end,
    },
    -- 赛事中心每日奖励
    {
        action = function()
            require("game.EventCenter.EventCenterController").getInstance():reqDailyBoxData()
        end,
    },
    -- 圣地
    {
        action = function()
            require("game.holyland.ctrl.HolyLandController").getInstance():loadRes()
        end,
    },
    -- 圣器
    {
        condition = function() return RelicController:getInstance():isOpen() end,
        action = function()
            RelicController:getInstance():getCmdManager():reqGetRelicList()
        end,
    },
    -- 王国集结节点
    {
        action = function()
            UiCompoentControoller.tryAddKingdomMassNode()
        end,
    },
    -- 阵营初始化
    {
        action = function()
            require('game.NewWorld.FactionController').getInstance():doAfterInit()
        end,
    },
    -- 新世界地图
    {
        action = function()
            require("game.NewWorld.NewWorldMapMgr").getInstance():doAfterInit()
        end,
    },
    -- 战书
    {
        action = function()
            if BattleBookCtl.getInstance():isOpen() then
                BattleBookCtl.getInstance():reqData(function()
                    BattleBookCtl.getInstance():startGuide()
                end)
            end
        end,
    },
    -- 巨龙S10
    {
        action = function()
            require("game.dragonBattle.S10.DragonBattleS10Controller").getInstance():initData()
        end,
    },
    -- PVE2023 服数据
    {
        condition = function() return isInPve2023ServerNow() end,
        action = function()
            PveEquipmentMgr.getInstance():getEquipCommod():reqData()
            PveEquipmentMgr.getInstance():getEquipCommod():reqWearEquipmentData()
            PveReportMgr.getInstance():getBattleReportCommod():reqFightReportList()
            PVEDataCtl:getPlayerInfoByCmd()
            PveReportMgr.getInstance():getDailyRecordCommod():reqDailyRecord()
            PveTaskMgr.getInstance():requestAllData()
        end,
    },
    -- 附魔新
    {
        condition = function() return FuMoNewMgr.getInstance():getFuMoNewQuery():checkOpen() end,
        action = function()
            FuMoNewMgr.getInstance():getFuMoNewCommod():reqSkinEffectNew()
        end,
    },
    -- PVE 入口
    {
        condition = function() return PveEntranceMgr.getInstance():getEntranceQuery():checkOpen() end,
        action = function()
            PveTaskMgr.getInstance():requestAllData()
            PveEntranceMgr.getInstance():getEntranceCommod():reqData()
        end,
    },
    -- 圣地关卡
    {
        condition = function() return CCCommonUtilsForLua:isFunOpenByKey("holyland_switch") end,
        action = function()
            if table.isNilOrEmpty(HolyLandController:getInstance():getStageData()) then
                HolyLandController:getInstance():getCmdManager():reqStageData(1)
            end
        end,
    },
    -- 新神器
    {
        condition = function() return CCCommonUtilsForLua:isFunOpenByKey('magic_weapon') end,
        action = function()
            require("game.MagicWeapon.MagicWeaponController").getInstance():requireInitData()
        end,
    },
}

-- ============================================================
-- onData_init_end 中 if isCrossServerNow() == false 分支【之内】的数据请求
-- ============================================================
local SAME_SERVER_DATA_REQUESTS = {
    __listCondition = function() return not isCrossServerNow() end,
    -- 神之恩赐
    {
        condition = function() return CCCommonUtilsForLua:isFunOpenByKey("god_blessing") end,
        action = function()
            require("game.WelfareIntegrate.godGift.GodGiftController").getInstance():reqData()
        end,
    },
    -- 天道宝箱
    {
        condition = function() return CCCommonUtilsForLua:isFunOpenByKey("god_treasure_bow") end,
        action = function()
            local instance = require("game.WelfareIntegrate.tiandaoBox.TiandaoBoxController").getInstance()
            if instance:isOpen() then
                instance:sendGetViewCmd()
            end
        end,
    },
    -- 百万雄兵
    {
        condition = function() return CCCommonUtilsForLua:isFunOpenByKey("million_soldiers") end,
        action = function()
            require("game.WelfareIntegrate.MillionSoldiers.MillionSoldiersController").getInstance():reqData()
        end,
    },
    -- 远征结果登陆领奖提示
    {
        action = function()
            require("game.fortress.FortressController").getInstance():loginFirstPop()
        end,
    },
    -- 周年礼包多倍激活
    {
        condition = function()
            return ActivityController.getInstance():isActivityOpenWithTime("57615")
        end,
        action = function()
            require('game.activity.LibaoMultiple.LibaoMultipleMgr').getInstance():reqData()
        end,
    },
    -- 漫游东大路
    {
        action = function()
            local EastRoadCtl = require("game.EastRoad.EastRoadCtl").getInstance()
            if EastRoadCtl:isOpen() then
                EastRoadCtl:reqData(function()
                    EastRoadCtl:playFireWork()
                end)
            end
        end,
    },
    -- 直升升级
    {
        action = function()
            require("game.WelfareIntegrate.upgradeDirect.integrateUpDirectMgr").getInstance():requestData()
        end,
    },
    -- 更新公告
    {
        action = function()
            require("game.ServerUpdate.ServerUpdateController").getInstance():delayReqUpdate()
        end,
    },
    -- 王座重建
    {
        action = function()
            require("game.activity.ThroneRebuild.ThroneRebuildMgr").getInstance():tryReqData()
        end,
    },
    -- 领主任务
    {
        action = function()
            LordTaskController:getInstance():reqData()
        end,
    },
    -- 新版总览
    {
        action = function()
            local OverviewController = require("game.CommonPopup.OverviewNew.OverviewController")
            if OverviewController:checkIsOpen() then
                OverviewController:requestServerData()
            end
        end,
    },
    -- 怀旧里程碑
    {
        condition = function() return isFunOpenByKey("milestone_open") end,
        action = function()
            require("game.GreenMileStone.GreenMileStoneController").getInstance():requestData()
        end,
    },
}

-- ============================================================
-- 统一注册入口
-- ============================================================
local function runEntries(list, tag)
    if list.__listCondition and not list.__listCondition() then
        return
    end
    for _, entry in ipairs(list) do
        if type(entry) == "table" and entry.action then
            local ok, err = pcall(function()
                if entry.condition and not entry.condition() then
                    return
                end
                entry.action()
            end)
            if not ok then
                dump(string.format("[DataInitIconRegister] %s failed: %s", tag, tostring(err)))
            end
        end
    end
end

function DataInitIconRegister.registerAll()
    runEntries(CROSS_SERVER_ICONS, "cross_icons")
    runEntries(SAME_SERVER_ICONS, "same_icons")
    runEntries(CROSS_SERVER_DATA_REQUESTS, "cross_data")
    runEntries(SAME_SERVER_DATA_REQUESTS, "same_data")
end

return DataInitIconRegister
