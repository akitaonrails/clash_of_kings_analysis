

WelfareIntegrateMainController = WelfareIntegrateMainController or {}

local tipCountTbl={}

local objController = {
    { file = "game.WelfareIntegrate.task.integrateTaskController",key="integrateTask", guideKey="LUA_UI_integrateTask", order=0 }, --【Awen】任务
    { file = "game.WelfareIntegrate.firstCharge.integrateFirstChargeController",key="integrateFirstCharge", guideKey="LUA_UI_integrateFirstCharge", order=0.1 }, --【Awen】首充礼包
    { file = "game.WelfareIntegrate.kingRoad.integrateKingRoadController",key="integrateKingRoad", guideKey="LUA_UI_integrateKingRoad", order=0.5 }, --【Awen】王者之路
    { file = "game.WelfareIntegrate.advancedRoad.integrateAdvancedRoadController",key="integrateAdvancedRoad", guideKey="LUA_UI_integrateAdvancedRoad", order=0.5 }, --【Awen】进阶之路
    -- { file = "game.WelfareIntegrate.honorRoad.integrateHonorRoadController",key="integrateHonorRoad", guideKey="LUA_UI_integrateHonorRoad", order=0.5 }, --【Awen】荣耀之路
    { file = "game.WelfareIntegrate.creatorHero.integrateCreatorHeroController",key="integrateCreatorHero" ,order=1}, --造物者英雄
    { file = "game.WelfareIntegrate.goldVowView.integrateGoldVowController",key="integrateGoldVow",order=2 }, -- 金币许愿
    { file = "game.WelfareIntegrate.newPlayerSignin.integrateNewPlayerSigninController",key="integrateNewPlayerSignin", guideKey = "LUA_UI_integrateNewPlayerSignin",order=5}, --新兵物资
    { file = "game.WelfareIntegrate.integrateNewbieTask.integrateNewbieTaskController",key="integrateNewbieTask",order=6 }, --新人庆典
    { file = "game.WelfareIntegrate.monthFundView.integrateMonthFundController",key="integrateMonthFund",order=7 }, -- 月基金
    { file = "game.WelfareIntegrate.signIn.integrateSignInController",key="integrateSignIn" ,order=8}, --签到 月签到
    { file = "game.WelfareIntegrate.monthCard.integrateMonthCardController", key = "integrateMonthCard",order=9},-- 月卡
    { file = "game.WelfareIntegrate.AnniversaryCelebrationSigned.AnniversaryCelebrationSignedController", key = "AnniversaryCelebrationSigned",order=9.5,singleton=true},-- 9461048 打卡迎周年 
    { file = "game.WelfareIntegrate.dragonGift.integrateDragonGiftController", key="integrateDragonGift",order=10}, --龙之馈礼  
    --[[请勿删除此注释,integrateDailyActive 由开关控制挪移 MoveDailyActiveCtrlInst]]
    { file = "game.WelfareIntegrate.dailyActive.integrateDailyActiveController",key="integrateDailyActive" ,order=11}, --每日奖励 
    { file = "game.WelfareIntegrate.dailyActive.integrateDailyActiveController2025",key="integrateDailyActive2025" ,order=11}, --新每日任务
    { file = "game.WelfareIntegrate.dailyRecharge.integrateDailyRechargeController",key="integrateDailyRecharge",order=12}, -- 每日好礼
    { file = "game.WelfareIntegrate.integrateGrowthFund.integrateGrowthFundController", key="integrateGrowthFund",order=13}, --成长基金 2906007
    { file = "game.WelfareIntegrate.integrateNewbornCastle.integrateNewbornCastleController",key="integrateNewbornCastle", guideKey="LUA_UI_integrateNewbornCastle",order=14}, -- 城堡升级 2906009     
    { file = "game.WelfareIntegrate.powerRank.integratePowerRankController",key="integratePowerRank", guideKey="LUA_UI_integratePowerRank",order=0.5}, --【Awen】傲视群雄-新服战力排行榜活动  
    { file = "game.activity.MergeServerActivity.integrateMergeServerController", key = "MergeServerActivity",order=0.5},-- 合服活动:作战任务 
    { file = "game.WelfareIntegrate.AnniversaryCelebrationSigned.FestivalSigned.FestivalSignedController", key = "FestivalSigned",order=8.1,singleton=true},-- 节日打卡
    -- { file = "game.WelfareIntegrate.specialGiftPackage.integrateSpeGiftPackController",key="integrateSpeGiftPack" } --特惠礼包 
    { file = "game.WelfareIntegrate.godGift.integrateGodGiftController", key = "integrateGodGift",order=8.2},-- 神之恩赐
    { file = "game.WelfareIntegrate.newServerGoldGift.integrateGoldGiftController",key="integrateGoldGift", guideKey="LUA_UI_integrateGoldGift", order=0.1, singleton=true}, -- 新服金币礼包
    { file = "game.WelfareIntegrate.tiandaoBox.TiandaoBoxController", key = "TiandaoBox", order = 0.4, singleton = true}, -- 天道宝箱
    { file = "game.WelfareIntegrate.integrateMultiGift.integrateMultiGiftMgr", key = "integrateMultiGiftMgr", order = 0.6, singleton = true}, -- 倍享好礼
    { file = "game.WelfareIntegrate.buyPackgeDaily.integrateBuyPackgeDailyController",key="integrateBuyPackgeDaily", order=7.1, singleton=true}, -- 日进斗金
    { file = "game.WelfareIntegrate.mustBuyDaily.integrateMustBuyDailyController",key="integrateMustBuyDaily", order=7.2, singleton=true}, -- 每日必买
    { file = "game.WelfareIntegrate.SignInGift.integrateSignInGiftController",key="integrateSignInGift", order=0.1, singleton=true}, -- 登录有礼
    { file = "game.WelfareIntegrate.dailyRechargeGreen.integrateDailyRechargeGreenController",key="integrateDailyRechargeGreen", order=0.1, singleton=true}, -- 每日礼包组
    { file = "game.WelfareIntegrate.integrateWeekReturn.integrateWeekReturnMgr",key="integrateWeekReturn", order=20, singleton=true}, -- 每周回馈
    { file = "game.WelfareIntegrate.integrateWorkFestival.integrateWorkFestivalMgr",key="integrateWorkFestival", order=20, singleton=true}, -- 劳动标兵
    { file = "game.WelfareIntegrate.StrongestLord.StrongestLordController", key = "StrongestLord", order = 0.4, singleton = true}, -- 最强领主
    { file = "game.WelfareIntegrate.DestinyChild.integrateDestinyChildController",key="integrateDestinyChild", order=0.1, singleton=true}, -- 命运之子
    { file = "game.WelfareIntegrate.teamHunt.integrateTeamHuntController",key="integrateTeamHunt", order=20, singleton=true}, -- 怪物猎人
    { file = "game.WelfareIntegrate.integrateSkinAct.integrateSkinActMgr",key="integrateSkinActView", order=20, singleton=true}, -- 皮肤活动
    { file = "game.WelfareIntegrate.MillionSoldiers.IntegrateMillionSoldiersController",key="IntegrateMillionSoldiers", order=0}, --  百万雄兵
    { file = "game.WelfareIntegrate.ThankfulGift.integrateThankfulGiftController",key="integrateThankfulGift", order=0.1, singleton=true}, -- 感恩有礼
    { file = "game.WelfareIntegrate.DragonBP.integrateDragonBPController",key="integrateDragonBP", order=0},--  巨龙bp
    { file = "game.WelfareIntegrate.FreyrShip.FreyrShipController", key = "FreyrShip", order = 5, singleton = true}, -- 神器活动-弗雷德
    { file = "game.WelfareIntegrate.BigRebate.integrateBigRebateController",key="integrateBigRebate", order=0.1, singleton=true}, -- 钜惠返利
    { file = "game.WelfareIntegrate.LuckyPlatinum.LuckyPlatinumController",key="integrateLuckyPlatinum", singleton=true, order=0.5 }, --白金币幸运抽奖
    { file = "game.WelfareIntegrate.FormationBuy.integrateFormationBuyController",key="integrateFormationBuy", order=0, singleton=true}, -- 阵法狂欢特惠
    { file = "game.WelfareIntegrate.EquipUpgradeBuy.integrateEquipUpgradeBuyController",key="integrateEquipUpgradeBuy", order=0.1, singleton=true}, -- 装备狂欢特惠
    { file = "game.WelfareIntegrate.shadowDragon.integrateShadowDragonMgr", key="shadowDragon", order = 1, singleton = true}, --影龙boss
    { file = "game.WelfareIntegrate.DragonCarnivalBuy.integrateDragonCarnivalBuyController",key="integrateDragonCarnivalBuy", order=0.2, singleton=true}, -- 龙魂狂欢特惠
    { file = "game.WelfareIntegrate.GemCarnivalBuy.integrateGemCarnivalBuyController",key="integrateGemCarnivalBuy", order=0.3, singleton=true}, -- 宝石狂欢特惠
    { file = "game.WelfareIntegrate.StrongestLord_v2021.StrongestLordController_v2021", key = "StrongestLord_v2021", order = 0.4, singleton = true}, -- 最强领主
    { file = "game.WelfareIntegrate.LuckyStreet.LuckyStreetMgr",key="integrateLuckyStreet", order=0.5, singleton=true}, -- 好运街
    { file = "game.WelfareIntegrate.LuckyPlatinumV2.LuckyPlatinumV2Mgr",key="integrateLuckyPlatinumV2", order=0.1, singleton=true}, -- 新白金币转盘
    { file = "game.WelfareIntegrate.CarnivalPictureBook.CarnivalPictureBookController", key = "CarnivalPictureBook",order=9.6,singleton=true},-- 狂欢绘本
    { file = "game.WelfareIntegrate.CarnivalSkin.CarnivalSkinMgr",key="integrateCarnivalSkin", order=0.6, singleton=true}, -- 狂欢皮肤解锁
    { file = "game.NewUserActivity.KingRoad_v2021.KingRoadController_v2021", key = "KingRoad_v2021", order = 0.5, singleton = true}, -- 王者之路2021
    { file = "game.WelfareIntegrate.monet.integrateMonetMgr", key = "monet", order = 1, singleton = true}, --孤独的旅行者·莫奈特
    { file = "game.FestivalActivities.HappyHitBall.FestivalActHappyHitBallCtr",key="happyHitBall", singleton=true, order=0.5 }, --欢乐碎碎球
    { file = "game.FestivalActivities.FestivalActRedPacketCtr",key="FestivalActRedPacket", singleton=true, order=1 }, --节日红包
    { file = "game.WelfareIntegrate.upgradeDirect.integrateUpDirectMgr", key = "upgradeDirect", order = 1, singleton = true}, --直升荣耀5
    { file = "game.WelfareIntegrate.PlanningWelfare.PlanningWelfareMgr",key="integratePlanningWelfare", singleton=true, order=1 }, --策划的福利
    { file = "game.BallGame.BallGameCtl",key="integrateBallGame", singleton=true, order=1 }, --小球游戏
    { file = "game.FestivalActivities.FestivalActivitiesMakexxxController",key="integrateMakexxx", singleton=true, order=1 }, --手抓饭
    { file = "game.WelfareIntegrate.RamadanShop.RamadanShopController", key="RamadanShop",order=0.1,singleton=true}, --斋月商店
    { file = "game.WelfareIntegrate.RamadanLamp.RamadanLampController",key="RamadanLamp",order=0.1,singleton=true},--斋月灯
    { file = "game.FestivalActivities.WriteLetters.FestivalActWriteLettersCtr",key="FestivalActWriteLetters", singleton=true, order=1 }, --写信
    { file = "game.FestivalActivities.FestivalActivitiesBattlePassController",key="FestivalActivitiesBattlePass",singleton=true,order=1 }, --月之祝福
    { file = "game.FestivalActivities.luckyDraw.FestivalLuckyDrawController",key="festivalLuckyDraw", singleton=true, order=0.5 }, --火鹰领主
    { file = "game.FestivalActivities.FestivalActivitiesVisitController",key="festivalVisit", singleton=true, order=0.5 }, --拜访活动
    { file = "game.FestivalActivities.FestivalActivitiesCallTreasureCtr",key="FestivalActivitiesCallTreasure", singleton=true, order=1 }, --雷霆召宝
    { file = "game.WelfareIntegrate.LotteryBloodRose.FestivalActLotteryBloodRoseController", key="lotteryBloodRose", singleton=true, order=0.1}, --血色蔷薇
    { file = "game.FestivalActivities.FiveAnniversary.FestivalActCoinFountainCtr",key="FestivalActCoinFountainNode", singleton=true, order=1 }, --金币喷泉
    { file = "game.FestivalActivities.FestivalActEasterEggsCtr",key="easterEggs", singleton=true, order=1 }, --彩蛋活动
    { file = "game.FestivalActivities.FiveAnniversary.FestivalActGiftWarNodeCtr",key="giftWar", singleton=true, order=1 }, --礼物大作战活动
    { file = "game.WelfareIntegrate.lordTask.LordTaskController", key="lordTask", singleton=true, order=1 }, --领主任务
    { file = "game.FestivalActivities.FestivalActCollectorCtr",key="FestivalActCollector", singleton=true, order=1 }, --收藏家
    { file = "game.WelfareIntegrate.LegendaryRoad.LegendaryRoadController",key="LegendaryRoadController", singleton=true, order=1 }, --传奇之路 8.2打开
    { file = "game.WelfareIntegrate.MineralDeposits.MineralDepositsController",key="MineralDepositsController", singleton=true, order=1 }, --宝藏 8.2打开
    { file = "game.activity.Worship.WorshipActivityController",key="WorshipActivityController", singleton=true, order=1 }, --拜神 8.2打开
    { file = "game.activity.NewYearDinner.NewYearDinnerController",key="integrateNewYearDinner", order=0.6, singleton=true}, -- 狂欢皮肤解锁
    { file = "game.KingsJourney.KingsJourneyCtl",key="KingsJourneyCtl", order=0.6, singleton=true}, -- 王之征程
    { file = "game.activity.ChristmasSock.ChristmasSockController",key="ChristmasSockController", singleton=true, order=1 }, --双旦活动
    { file = "game.FestivalActivities.FestivalLantern.FestivalLanternController", key = "FestivalLantern",order=1,singleton=true},-- 元宵花灯
    { file = "game.SkyCity.Shop.SkyCityShopClubController", key = "SkyCityShopClub",order=1,singleton=true},-- 家园申购商城
    { file = "game.WelfareIntegrate.SkyTree.SkyTreeController",key="SkyTree",order=0.1,singleton=true},--天空树
    { file = "game.FestivalActivities.HappyHitBallNew.FestivalActHappyHitBallCtrNew",key="happyHitBallNew", singleton=true, order=0.5 }, --欢乐碎碎球2
    { file = "game.WelfareIntegrate.KillBox.KillBoxController",key="KillBox",order=0.1,singleton=true},--杀敌宝箱
     { file = "game.activity.PropRecycling.PropRecyclingController",key="PropRecycling", order=0.6, singleton=true}, -- 道具回收
    { file = "game.WelfareIntegrate.ClashSettlement.ClashSettlementController",key="ClashSettlement", order=0.6, singleton=true}, -- 聚落之战
    { file = "game.anniversary11.StrongestLord.StrongestLordController2025",key="StrongestLord", order=0.6, singleton=true}, -- 最强领主
    { file = "game.WelfareIntegrate.MonsterHunting.MonsterHuntingController",key="MonsterHunting", order=0.6, singleton=true}, -- 怪物狩猎
    { file = "game.TradeCaravan.TradeCaravanController",key="TradeCaravan", order=0.6, singleton=true}, -- 怪物狩猎
    { file = "game.WelfareIntegrate.ChangeServer2025.ChangeServer2025Controller",key="ChangeServer2025", order=0.01, singleton=true}, -- 飞区2025
    { file = "game.activity.ActDropTask.ActDropTaskController",key="ActDropTask", order=0.6, singleton=true}, -- 日常掉落活动
    { file = "game.activity.NewServerRepay.NewServerRepayController",key="new_server_pay_total", order=0.6, singleton=true}, -- 新手累充
    { file = "game.allianceBossNew.NewAllianceBossController",key="ActNewBossController", order=0.6, singleton=true}, -- 新联盟boss活动
    { file = "game.WelfareIntegrate.firstRecharge.FirstRechargeCtl",key="FirstRechargeCtl", order=0.6, singleton=true}, -- 新怀旧首充
    { file = "game.GreenServerNewBp.GreenServerNewBpController",key="GreenServerNewBpController", order=0.6, singleton=true}, -- 怀旧服新成长基金
    { file = "game.WelfareIntegrate.extraQueueCharge.ExtraQueueChargeController",key="extraQueueCharge", order=0.1, singleton=true}, --额外队列活动
    { file = "game.activity.ActivityPowerAdd.ActivityPowerAddCtl",key="ActivityPowerAddCtl", order=0.6, singleton=true}, --怀旧服战力提升
    { file = "game.NewWorldNeural.NeuralActivityController",key="NeuralActivityController", order=0.6, singleton=true}, -- 新世界神经活动
    { file = "game.WelfareIntegrate.AchievementTask2026.AchievementTaskController", key="achievement_task", singleton=true, order=0.6 }, --怀旧服成就任务
    { file = "game.GatherMonsterAct.GatherMonsterActController", key="GatherMonsterActController", singleton=true, order=0.6}, -- 集结打怪活动
    { file = "game.WelfareIntegrate.SelectedGift.SelectedGiftController",key="SelectedGiftController", order=0.6, singleton=true,castle_level="999"}, -- 甄选心意礼
    { file = "game.activity.Heiqishi.HeiqishiCtl", key="HeiqishiCtl", singleton=true, order=0.6}, -- 黑骑士
    { file = "game.GreenServerNewBp.GreenServerBp2026Controller",key="GreenServerBp2026Controller", order=0.6, singleton=true}, -- 怀旧服王之征程BP
    { file = "game.GreenServerNewBp.GreenServerLoginBp2026Controller",key="GreenServerLoginBp2026Controller", order=0.6, singleton=true}, -- 怀旧服登录有礼BP
    { file = "game.GreenServerNewBp.GreenServerNewPlayerLoginBp2026Controller",key="GreenServerNewPlayerLoginBp2026Controller", order=0.6, singleton=true}, -- 怀旧服签到有礼BP
    { file = "game.WorldCupCompetition.WorldCupCompetitionCtl",key="WorldCupCompetitionCtl", order=0.6, singleton=true,castle_level="99999"}, -- 世界杯竞猜活动
    { file = "game.WelfareIntegrate.FightForThrone.FightForThroneController",key="FightForThrone", order=0.6, singleton=true}, -- 王座
    { file = "game.avatar.AvatarDuoBaoDrawController", key="AvatarDuoBaoDrawController", singleton=true, order=0.6}, -- 装扮夺宝
    { file = "game.GreenServerCard.GreenServerWeekCardController", key="GreenServerWeekCardController", singleton=true, order=0.6}, -- 周卡
    { file = "game.GreenServerCard.GreenServerMonthCardController", key="GreenServerMonthCardController", singleton=true, order=0.6}, -- 月卡
   
}   

function WelfareIntegrateMainController.purge()
    for k, v in pairs(objController) do
        v.last_inst = nil
    end
    WelfareIntegrateMainController.hasInitCtr = false
end

function WelfareIntegrateMainController.sorControllerst( )
    if not WelfareIntegrateMainController.hasAdjusted then
        WelfareIntegrateMainController.hasAdjusted = true

        if MoveDailyActiveCtrlInst:getMoveFlag() then
            local _,idx = table.find(objController,function ( cur )
                return cur.key == "integrateDailyActive"
            end)
            table.remove(objController,idx)
        end
    end

    if not WelfareIntegrateMainController.hasSorted then 
        WelfareIntegrateMainController.hasSorted = true
        table.sort( objController, function( a,b )
            return a.order < b.order
        end )
       -- dump(objController, "sorControllerst+++1")
    end
end

function WelfareIntegrateMainController.loadLocalOrder()
    local xmlData = CCCommonUtilsForLua:getGroupByKey("daily_order")
    if not table.isNilOrEmpty( xmlData ) then
        for k,v in pairs(objController) do
            local obj = xmlData[v.key]
            if obj then
                v.order = atoi(obj.order)
                if obj.tag then
                    v.tag = obj.tag
                end
                if obj.castle_level then
                    v.castle_level = obj.castle_level
                end
            end
        end
    end
end

function WelfareIntegrateMainController.initAvailableCtrlTbl()
    local BlockFuncController = require("game.controller.BlockFuncController").getInstance()
    local function callBack(data)
        local ctrl = data.last_inst
        if not ctrl then
            ctrl = data.singleton and require(data.file).getInstance() or require(data.file).new()
            data.last_inst = ctrl
        end
    end

    local function finishCallBack()
        WelfareIntegrateMainController.hasInitCtr = true
        CCSafeNotificationCenter:postNotification("integrate_cell_refresh_tip_count_in_main_view") 
    end

    BlockFuncController:addBlockFunc("initAvailableCtrl", callBack, {tblData = objController, finishFunc = finishCallBack})
end

function WelfareIntegrateMainController.getAvailableCtrlTbl( fromType )
    if not WelfareIntegrateMainController.hasLoadLocalOrder then 
        WelfareIntegrateMainController.hasLoadLocalOrder = true
        WelfareIntegrateMainController.loadLocalOrder()
    end
    local previewCtrl = require("game.activity.ActivityPreview.ActivityPreviewController").getInstance()
    -- 【Awen】将“城堡升级”提前到王者之路后面
    if CCCommonUtilsForLua:isFunOpenByKey("new_story_guide") then
        for k, v in pairs(objController or {}) do
            if v.key == "integrateNewbornCastle" then
                v.order = 0.8
                break
            end
        end
    end

    WelfareIntegrateMainController.sorControllerst()

    local function welfareTipSortKeys(ctrl, tipRaw)
        local sortNum = 0
        if type(tipRaw) == "number" then
            sortNum = tipRaw
        elseif type(tipRaw) == "string" and tipRaw ~= "" and string.find(tipRaw, ".png") then
            sortNum = 1
        else
            sortNum = tonumber(tipRaw) or 0
        end
        local tipsFlag = sortNum > 0 and 1 or 0
        local lowPri = ctrl and ctrl.isIntegrateTipsDotOnly and ctrl:isIntegrateTipsDotOnly() and tipsFlag > 0
        return sortNum, tipsFlag, lowPri
    end

    local ctrlTbl = {}
    for i, ctrlPath in pairs(objController) do
        local ctrl = ctrlPath.last_inst
        if not ctrl then
            ctrl = ctrlPath.singleton and require(ctrlPath.file).getInstance() or require(ctrlPath.file).new()
            ctrlPath.last_inst = ctrl
        end
        local showState = FunOpenController:isShow(ctrlPath.key)
        if CCCommonUtilsForLua:isFunOpenByKey("quest_group_mode") and GlobalDataCtr.checkIsGreenServer() then
            if fromType == 1 then
                showState = showState and ctrlPath.tag == "1"
            else
                showState = showState and ctrlPath.tag ~= "1"
            end
        end
        -- 判断城堡等级
        if not string.isNilOrEmpty(ctrlPath.castle_level) then
            local castle_level = atoi(ctrlPath.castle_level)
            local mainCityLv = FunBuildController:call("getMainCityLv")
            showState = showState and mainCityLv >= castle_level
        end
        if ctrl.checkOpen and ctrl:checkOpen() then
            if showState then
                local num = #ctrlTbl + 1
                local tipRaw = ctrl.getTipsCount and ctrl:getTipsCount()
                local tipsSortNum, tipsCount, tipsLowPriority = welfareTipSortKeys(ctrl, tipRaw)
                ctrlTbl[num] = {
                    ctrl = ctrl, beSelect = false, index = num, key = ctrlPath.key, guideKey = ctrlPath.guideKey
                    , tipsCount = tipsCount
                    , tipsSortNum = tipsSortNum
                    , tipsLowPriority = tipsLowPriority
                    , unlock = FunOpenController:isUnlock(ctrlPath.key) and 1 or 0
                    ,isPreview = false, tag = ctrlPath.tag
                }
            end
        else
            if ctrl.activityId then -- 判断是否开启预告界面
                local isOpenPreview = previewCtrl:isOpenPreview(ctrl.activityId,ctrl)
                if isOpenPreview and showState then
                    local num = #ctrlTbl + 1
                    local tipRaw = previewCtrl:getPreRedDotNum(ctrl.activityId)
                    local tipsSortNum, tipsCount, tipsLowPriority = welfareTipSortKeys(ctrl, tipRaw)
                    ctrlTbl[num] = {
                        ctrl = ctrl, beSelect = false, index = num, key = ctrlPath.key, guideKey = ctrlPath.guideKey
                        , tipsCount = tipsCount
                        , tipsSortNum = tipsSortNum
                        , tipsLowPriority = tipsLowPriority
                        , unlock = FunOpenController:isUnlock(ctrlPath.key) and 1 or 0
                        ,isPreview = true, tag = ctrlPath.tag
                    }
                end
            end
        end
    end

    table.sort(ctrlTbl, function(a, b)
        local unlock1 = a.unlock
        local unlock2 = b.unlock
        if unlock1 ~= unlock2 then
            return unlock1 > unlock2
        else
            local count1 = a.tipsCount
            local count2 = b.tipsCount
            if count1 ~= count2 then
                return count1 > count2
            else
                local s1 = a.tipsSortNum or 0
                local s2 = b.tipsSortNum or 0
                if s1 ~= s2 then
                    return s1 > s2
                end
                local low1 = a.tipsLowPriority
                local low2 = b.tipsLowPriority
                if low1 ~= low2 then
                    return (not low1) and low2
                end
                return a.index < b.index
            end
        end
    end)
    
    for k, v in ipairs(ctrlTbl) do
        v.index = k
    end
    return ctrlTbl
end

function WelfareIntegrateMainController.getAllCtrlers()
    if not WelfareIntegrateMainController.hasLoadLocalOrder then 
        WelfareIntegrateMainController.hasLoadLocalOrder = true
        WelfareIntegrateMainController.loadLocalOrder()
    end

    WelfareIntegrateMainController.sorControllerst()
    return objController
end

function WelfareIntegrateMainController.getCtrlerByKey(key)
    for _, v in pairs(objController or {}) do
        if v.key == key then
            return v.last_inst
        end
    end

    return nil
end

function WelfareIntegrateMainController.setCellCurrentTipCount(idx, tipCount)
	tipCountTbl[idx]=tipCount
end

function WelfareIntegrateMainController.hasTipCount()
    -- dump(tipCountTbl, "WelfareIntegrateMainController.hasTipCount")
    for k,v in pairs(tipCountTbl) do 
        if v ~= nil and v > 0 then 
            return true
        end
    end
    return false
end

-- 处理C++调用
function WelfareIntegrateMainController:fireEventRef( key, dict )
	-- Dprint('WelfareIntegrateMainController:fireEvenntRef key='..key)
    if key == "totalTipCount" then
		local _count = 0
        if WelfareIntegrateMainController.hasInitCtr == true then
            local previewCtrl = require("game.activity.ActivityPreview.ActivityPreviewController").getInstance()
            for k,v in pairs(self.getAvailableCtrlTbl() or {}) do 
                if v.ctrl and FunOpenController:isUnlock(v.key) then
                    local preCnt = 0
                    local cnt = 0
                    --local preOpen = previewCtrl:isOpenPreview(v.ctrl.activityId,v.ctrl)
                    if v.isPreview then
                       preCnt = atoi(previewCtrl:getPreRedDotNum(v.ctrl.activityId))
                       _count = _count + preCnt
                    else
                        if v.ctrl.getTipsCount then
                            cnt = atoi(v.ctrl:getTipsCount())
                        end
                        if cnt then
                            _count = _count + cnt
                        end
                    end
                end
            end
        else
            WelfareIntegrateMainController.initAvailableCtrlTbl()
        end
		dict:setObject(CCString:create(tostring(_count)), "count")
	end
end

return WelfareIntegrateMainController
