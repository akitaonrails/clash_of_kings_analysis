require ("utils.utils")

guiCommonGlobal = guiCommonGlobal or {}
local guiCommonLocal = {}

print("LUA_DEBUG = ? ", LUA_DEBUG)
if 1 == LUA_DEBUG then
    utils.requestServer = utils.debugRequestServer
end
function MyPrint( ... )
    if 1 == LUA_DEBUG then
    	print(...)
    end
end

function GlobalFunctionCallFromC(funcEntry, ...)
	if funcEntry == "check_pma_forblendfunc" then
		return require("game.controller.PmaHandlerMgr").check_pma_forblendfunc(...)
	elseif funcEntry == "check_pma_forshaderusage" then
		return require("game.controller.PmaHandlerMgr").check_pma_forshaderusage(...)
	elseif funcEntry == "preload_lua" then
		require("game.controller.PreloadLuaMgr").start(...)
	end

	return 0
end

myRequire = myRequire or function ( path )
	if 1 == LUA_DEBUG then
		package.loaded[path] = nil
	end
	return require(path)
end
-- 模仿C的函数建立get和set函数
function CC_SYNTHESIZE(owner, name, funName, defaultValue)
    local function get(self)
        return self[name] == nil and 0 or self[name]
    end

    local function set(self, data)
        self[name] = data
	end
	owner[name] = defaultValue
    owner["set"..funName] = set
    owner["get"..funName] = get
end

local __purge_ctrl_arr__ = {}

--this function need before initLib
function guiCommonGlobal.controllerAutoPurge( ins )
	if not table.findVar(__purge_ctrl_arr__,ins) then
		table.insert(__purge_ctrl_arr__,ins)
	end
end

require("game.utility.gameConst")
require("debugSign")
require("initLib")
require("game.utility.utilityFunc")
require("game.utility.gameCommonFunc")
require("guiCommon2")
utils.tryStartLuaDebug()

-- 随机数
math.randomseed(tostring(os.time()):reverse():sub(1, 7))
local Dprint = Dprint
local Drequire = Drequire
local table = table

Cocos_iPhoneXBottomSpace = GlobalConfig:call("shared"):getProperty("iPhoneXBottomSpace")

function __FILE__() return debug.getinfo(2, 'S').source end
function __LINE__() return debug.getinfo(2, 'l').currentline end
function __FUNC__() 
	--return "fire function: " .. debug.getinfo(2, "n").name
	return ""
end
------------------------------------------------------------------
------------------------------------------------------------------
------------------------------------------------------------------
local tmpEntry;
function guiCommonLocal.requestgamedo()


     local dic1 = CCDictionary:create()
     dic1:setObject(CCString:create("33"), "type")

     dic1:setObject(CCString:create("param"), "param")

    CCSafeNotificationCenter:call("postNotification", "SpecialNotice", dic1)

    local scheduler = cc.Director:getInstance():getScheduler()
    scheduler:unscheduleScriptEntry(tmpEntry)
 
end



function guiCommonLocal.gameDo()
	MyPrint("gameDo ... ")
	local ccud = cc.UserDefault:getInstance()

	ccud:setIntegerForKey("cn_force_pl", 1)
	ccud:flush()
	local analyticId = GlobalDataCtr.getAnalyticID();

	print("zhangyuemeng  game do"..analyticId)

 	tmpEntry = cc.Director:getInstance():getScheduler():scheduleScriptFunc( requestgamedo , 1.0, false)
end

function guiCommonLocal.onGetFuncOn()
	-- 获取实名认证消息，需要比较早的开启
	DataController.AntiAddictionController:getIdentifyInfo()
	FunOpenController:setBuildConfig()

	--皮肤缩放(装扮自定义)
	local SkinScaleMgrIns = require('game.skinScale.SkinScaleMgr').getInstance()
	if SkinScaleMgrIns:isOpen() then
		SkinScaleMgrIns:reqData()
	end

	-- 建筑菜单
	require("game.buildingBtns_v2021.FunBuildBtnsViewManager").getInstance():loadConfig()
end

function guiCommonLocal.onInitConfigData(dict)
	-- dict 过大，切莫直接转table
	DragonManager.initDragonDataConfig(dict)
	LiBaoController.getInstance():initConfigData(dict)
	EggController:getInstance():initConfigData(dict)

	-- 初始化文明类
	CivilizationController:initConfigData(dict)	

	--初始化装备
	EquipmentController:initConfigData(dict)
	CivFortressController:initConfigData(dict)
	CivFortress2Controller:initConfigData(dict)
	NeutralLandManager.initConfigData(dict)
	AllianceLegendManager:initConfigData(dict)
	NewKingdomWarController:initConfigData(dict)
	TreasureFamManager:initConfigData(dict)
	ToNewServerController.getInstance():initConfig(dict)
	--批量开启宝箱的最大值
	local treasure_box_max = dict:objectForKey("treasure_box_max")
	if treasure_box_max then 
		local tbl = dictToLuaTable(treasure_box_max)
		local maxNum = tonumber(tbl.k1)
		require("game.generalTreasureBox.GeneralTreasureBoxController").setMaxBatchOpenCount(maxNum)
		dump(maxNum,"maxNum++++++")
	end

	--批量开启宝箱的最大值
	local sign_monthly = dict:objectForKey("sign_monthly")
	if sign_monthly then 
		local tbl = dictToLuaTable(sign_monthly)
		-- dump(tbl, "sign_monthly")
		require('game.WelfareIntegrate.signIn.integrateSignInController').initItemConfig(tbl)
	end

	--鲜花榜2期
	local flower_charm = dict:valueForKey("flower_charm"):intValue()
	if flower_charm then 
		-- dump(flower_charm,"has flower_charm+++")
		require("game.player.FlowerDataController").initFlowerCharm(flower_charm)
	end

	--夺宝活动
	local win_super_gift = dict:objectForKey("win_super_gift")
	if win_super_gift then 
		DuoBaoActivityController:initItemConfig(win_super_gift)
	end
    MonthCardController.getInstance():initDataConfig(dict)
    FuMoController:initConfigData(dict)
    require("game.WelfareIntegrate.creatorHero.CreatorHeroController").getInstance():initConfigData(dict)
    require("game.activity.DiamonDiscount.DiamondDiscountController").getInstance():initConfigData(dict)
    require("game.FestivalActivities.FestivalActivitiesMakexxxController").getInstance():initConfigData(dict)
	--付费转服
	require("game.CommonPopup.ChangeServer.ChangeServerController").getInstance():initConfig(dict)
	--【Awen】流亡者之塔
	require("game.revive2.ReviveController").getInstance():initConfig(dict)
	--【Awen】功能开关
	FunOpenController:initConfig(dict)
	--【Awen】装备宝石
	require("game.equipment.gem.EquipmentGemController").getInstance():initConfig(dict)
	-- 怪物猎人
	require("game.WelfareIntegrate.teamHunt.integrateTeamHuntController").getInstance():initConfig(dict)
	-- 名城开关
	local DarkCivilizationCtr = require('game.darkCivilization.DarkCivilizationCtr')
	DarkCivilizationCtr:getInstance():parseEntrance(dict)
	--阵法配置
	local FormationTrainCtr = require('game.formationTrain.FormationTrainCtr')
	FormationTrainCtr:getInstance():parseAuctionDataConfig(dict)
	--骑士之剑
	require("game.swordOfKnight.SwordOfKnightController"):getInstance():parseServerConfig(dict)
	
	if isCrossServerNow() == false then
		--纪元
		require("game.Epoch.EpochController").getInstance():getEpochDataLogin()
	end

    require("game.WelfareIntegrate.StrongestLord_v2021.StrongestLordController_v2021").getInstance():checkOpen()

	if ArkhamFactoryController == nil then
		ArkhamFactoryController = require("game.ArkhamFactory.ArkhamFactoryController").new()
	end

end

-- 处理释放controller操作
function guiCommonLocal.onPurge_Controller(dict)
	MyPrint(__FUNC__())
	LuaCmdController.getInstance().data = {}
	LuaCmdController.purge()
	
	DataController.TimeEventController:purge()
	
	NpcController.purge()
	
	AvatarController.purge()

	ImperialSceneLuaManager.purge()

	HeroManager.purge()

	MagicManager.purge()
	
	OneKeyBuffManager.purge()

	LuaActivityController.purge()

	LiBaoController.getInstance():purge()

	HighTechController.purge()
	RecallController.purge()

	require("game.mirro.MirroSelectManager")
	MirroSelectManager.purge()

	UiCompoentControoller.purge()

	require("game.updateAnnouncement.UpdateAnnounceManager")
	UpdateAnnounceManager.purge()

	if nil ~= NDaysQuestController then
		NDaysQuestController.purge()
	end

	NeutralLandManager.purge()
	ActivityController.getInstance():purge()

	local firstPopController = require("game.activity.firstPop.firstPopController")
	firstPopController.purge()

	MonthCardController.purge()
	
	MergeServerManager.purge()
	DragonActiveSkillManager.purge()
	ToolController:purge()
	FavoriteListController.purge()
	FangJianBeiEffectMgr.purge()

	FortressController.purge()

	if QuickEquipmentController then
		QuickEquipmentController.purge()
	end
    require("game.QuickEquipment_v2020.QuickEquipmentController_v2020").purge()

	if AllianceBossController then
		AllianceBossController.purge()
	end

	-- if AllianceDailyController then
	-- 	AllianceDailyController.purge()
	-- end
	

	require("game.deviceAccount.DeviceAccountManager").purge()
	require("game.dailyActivity.DailyActivityManager").purge()
	require("game.dragonWorldCup.DragonWorldCupManager").purge()
	require("game.dragonWorldCup.S4.DragonWorldCupS4Controller"):purge()
	if DailyTaskController then
		DailyTaskController.purge()
	end
	GrowthFundController:purge()
	if GoldVowController then
		GoldVowController:purge()
	end

	require("game.crossThrone.CrossThroneManager"):purge()

	PlayerInfoController:purge()
	require("game.crown.CrownManager").purge()

	FeedBackController:purge()
	KnightController.purge()
	FunOpenController:purge()

	require("game.artillery.ArtilleryManager").purge()
	require("game.allianceTerritory.civiMiracle.CiviMiracleManager").purge()

	-- 【awen】清空英雄图鉴作用号数据
	require("game.hero.NewUI_v2.HeroBuffManager"):purge()
	-- 【awen】清空士兵进阶item数据
	require("game.army.ArmyController"):purge()
	-- 【awen】清空装扮图鉴作用号数据
	DressIntroductionController:purge()
	-- 【Awen】清空王者之路数据
	require('game.WelfareIntegrate.kingRoad.KingRoadController').getInstance():purge()
	-- 【Awen】清空新服战力排行榜数据
	require("game.WelfareIntegrate.powerRank.PowerRankController").getInstance():purge()
	-- 【Awen】清空新手士兵援助数据
	require("game.army.ArmyAidController").getInstance():purge()
	-- 【Awen】装备宝石
	require("game.equipment.gem.EquipmentGemController").getInstance():purge()
	-- 通用任务
	require("game.common.task.TaskCommonController").getInstance():purge()
	require("game.army.angel.AngelArmyController").getInstance():purge()

	require("game.crossThrone.CrossServerBattleManager"):purge()
	require("game.hero.HeroSkinManager").getInstance():purge()
	require("game.FestivalActivities.FestivalActivitiesController").getInstance():pureData()
	
	require("game.flyHint.FlyHintManager").getManager():purge()
	require("game.CommonPopup.RankActComponent.RankActDataController").getInstance():pureData()
	require("game.dragonBattle.DragonBattleOBController").getInstance():purge()
	DragonWarmUpManager:purge()
	UserSettingController.purge()
	-- ActBossControllerInst:purge()
	-- ActivityCalendarCtrlInst:purge()
	table.walk(__purge_ctrl_arr__,function ( v )
		local _ = v.purge and v:purge()
	end)
	ToNewServerController.getInstance().purge()
	require("game.WelfareIntegrate.signIn.integrateSignInController").purge()
	require("game.CommonPopup.ChangeServer.ChangeServerController").getInstance():purge()
	TournamentControllerInst:purge()
	require("game.PropaPopup.PropaPopupController").getInstance():purge()
	TacticalDepController.getInstance():purgeData()
	DataController.LuaEffectController:purge()
	DataController.ExtensionDataController:purge()
	require("game.workShop.AlchemyHouseController").getInstance():purge()
	require("game.Fortune.FortuneController").getInstance():purge()

	require("game.FestivalActivities.FestivalActivitiesBanquetController"):purge()
	require("game.activity.KingBiography.KingBiographyController"):purge()
	require("game.building.BuildUpgradeController").getInstance():purge()
	
	require("game.WelfareIntegrate.WelfareIntegrateMainController").purge()
	require("game.WelfareIntegrate.godGift.GodGiftController").getInstance():purge()
	require("game.setting.SoildersMarchSettingController").getInstance():purge()
	require("game.autoQueue.AutoQueueController").getInstance():purge()
	require("game.activity.NewServerBuff.NewServerBuffController").getInstance():purge()
	require("game.commercialDarts.CommercialController").getInstance():purge()
	require("game.TradeCaravan.TradeCaravanController").getInstance():purge()

	
	require("game.controller.BattleViewActiveBuffController").getInstance():purge()
	require("game.WelfareIntegrate.tiandaoBox.TiandaoBoxController").getInstance():purge()
	require("game.WelfareIntegrate.StrongestLord.StrongestLordController").getInstance():purge()
    require("game.WelfareIntegrate.StrongestLord_v2021.StrongestLordController_v2021").getInstance():purge()
	require("game.WelfareIntegrate.upgradeDirect.integrateUpDirectMgr").getInstance():purge()
	require('game.darkCivilization.DarkCivilizationCtr').purge()


	SkyBattlefieldMarchController.getInstance():purge()
	DataController.AntiAddictionController:purge()
	DataController.CiviMiracleDefenceController:purge()

	-- 开仓放粮
	require("game.OpenGranary.OpenGranaryController").getInstance():purge()
	--鲜花榜
	require("game.flower.FlowerController").getInstance():purge()
	--怀旧服
	GreenServerGlobalData:purge()
	GlobalDataCtr.purge()
	--阵法
	require('game.formationTrain.FormationTrainCtr'):getInstance():purge()
	-- 商城
	require("game.shop.ShopMallController").purge()
	--世界争霸
	require("game.worldCraft.match.MatchController").getInstance():purge()
	require("game.worldCraft.battle.WorldCraftController").getInstance():purge()
	--章节任务
	ChapterController:getInstance():purgeData()
	require("game.UIComponent.AllianceInviteTipsController").getInstance():purge()
	--海报数据
	require("game.blog.PosterViewController"):getInstance():purge()
	--清空联盟标记
	require("game.WorldMapView.AllianceMark.AllianceMarkController").getInstance():purge()
    
	require("game.callFriends_v2.CallFriendsMainController"):getInstance():purgeData()
	require("game.knightActivity.KnightActivityController"):getInstance():purge()

	require("game.knightActivity.knightLevel.KnightActLevelController"):getInstance():purge()
	--骑士之剑
	require("game.swordOfKnight.SwordOfKnightController"):getInstance():purge()
    
    require("game.MessageCenter.MessageCenterController").getInstance():purge()
    require("game.activity.MidAutumnFestival.MAFMainController").purge()
    require("game.civilization.CivilizedBusinessGroup.CivilizedBusinessGroupController").getInstance():purge()
    -- 停服公告
    require("game.CommonPopup.ServerStopNoticeController").getInstance():purge()
    -- 更新公告
	require("game.ServerUpdate.ServerUpdateController").getInstance():purge()
	-- 新手增益
    require("game.CommonPopup.ItemStatusController_v2021").getInstance():purge()
    require("game.Epoch.EpochController").getInstance():purge()
    -- 开拓之路
    require("game.ExploreRoad.ExploreRoadController").getInstance():purge()
	-- 永夜城
	NightCityController.getInstance():purge()
    -- 砍价王
    require("game.FestivalActivities.BargainKing.BargainKingController").getInstance():purge()

    -- 建筑菜单
    require("game.buildingBtns_v2021.FunBuildBtnsViewManager").getInstance():purge()

    -- 新手活动主界面控制类
    require("game.NewUserActivity.NewUserActivityMainController").purge()
    -- 新王者之路2021
    require("game.NewUserActivity.KingRoad_v2021.KingRoadController_v2021").getInstance():purge()
	-- 新龙语
	require("game.CommonPopup.DLSCode.ctr.DLSCodeController").getInstance():purge()
	-- 圣域之战
	require("game.holyland.ctrl.HolyLandController").getInstance():purge()
	-- 巨龙
	require("game.dragonBattle.S13.DragonBattleS13Controller").getInstance():purge()
	require("game.dragonBattle.DragonBattleCrystalController").getInstance():purge()
	require("game.dragonBattle.S11DBTerritorialWar.DBTerritorialWarController").getInstance():purge()
	require("game.dragonBattle.S11DBTerritorialWar.DBTerritorialWarCarriageController").getInstance():purge()
	-- lua 缓存数据清理
	CCCommonUtilsForLua:purge()

	require("game.Glory6.Glory6Manager").purge()
	-- 斋月Bp 清理数据
	require("game.RamadanTheme2024.RamadanTheme2024BPCtl").getInstance():purge()
	require("game.anniversary11.Anniversary11NewArmyCtl").getInstance():purge()
	require("game.anniversary11.Anniversary11Ctl").getInstance():purge()
	require("game.activity.PreferredGiftPack.PreferredGiftPackCtl").getInstance():purge()
	require("game.WelfareIntegrate.firstRecharge.FirstRechargeCtl").getInstance():purge()
	require("game.activity.ActivityPowerAdd.ActivityPowerAddCtl").getInstance():purge()
	require("game.kpiCenter.ActivityPage.kpiCenterActivityPageController").getInstance():purge()
	require("game.WorldCupCompetition.WorldCupCompetitionCtl").getInstance():purge()
	require("game.WelfareIntegrate.SelectedGift.SelectedGiftController").getInstance():purge()
	gNotifierCenter:purge()

	if ArkhamFactoryController ~= nil then
		ArkhamFactoryController:purge()
		ArkhamFactoryController = nil
	end

	if HeroPowerController then
		HeroPowerController.purge()
	end

	if AtkPowerController then
		AtkPowerController.purge()
	end

	return true
end 

--联盟签到
function guiCommonLocal.openAllianceSignHelpView()
	local lua_path = "game.allianceSignHelp.allianceSignHelpView"
    local view = Drequire(lua_path):create()
    PopupViewController:addPopupView(view)
end

--魔镜道具
function guiCommonLocal.onOpen_MirroSelectView()
	MyPrint(__FUNC__())
	local MirroSelectManager = require("game.mirro.MirroSelectManager")
	if MirroSelectManager == nil then
		return
	end

	if MirroSelectManager.mirroFindCount >= MirroSelectManager.mirroMaxUseTime then
		CCCommonUtilsForLua:call("flyText", getLang("104745"))
		return
	end

	local mainCityLv = FunBuildController:call("getMainCityLv")
	if mainCityLv < MirroSelectManager.getMinUnlockLevel() then
		CCCommonUtilsForLua:call("flyText", getLang("104744", tostring(MirroSelectManager.getMinUnlockLevel())))
		return
	end

	local lua_path = "game.mirro.MirroSelectView"
	package.loaded[lua_path] = nil
	require(lua_path)
	PopupViewController:addPopupView(MirroSelectView:create())
end

--中立地带选择矿区弹出框
function guiCommonLocal.onOpen_NeurtalSelectPopUpView(dict)
	MyPrint(__FUNC__())
	local lua_path = "game.NeutralLand.NeutralSelectPopUpView"
    package.loaded[lua_path] = nil
    require(lua_path)
    PopupViewController:addPopupView(NeutralSelectPopUpView:create(dict.serveId))
end

--中立地带积分排行榜
function guiCommonLocal.onOpen_WorldMineRankView(dict)
	MyPrint(__FUNC__())
    local WorldMineRankView = Drequire("game.city.WorldMineRankView")
    local view = WorldMineRankView:create()
    PopupViewController:addPopupInView(view, true)
end

--商队兑换
function guiCommonLocal.onOpen_MerchantExchangeView()
	MyPrint(__FUNC__())	
	local lua_path = "game.merchantExchange.MerchantExchangeView"
	package.loaded[lua_path] = nil
	require(lua_path)
	PopupViewController:addPopupView(MerchantExchangeView:create())
end

--博客
function guiCommonLocal.onOpen_BlogView()
	MyPrint(__FUNC__())
	local view = Drequire("game.blog.PosterMainView"):create(2)
    PopupViewController:addPopupInView(view)
end

--背包兑换
function guiCommonLocal.onOpen_BagExchangeView(dict)
	MyPrint(__FUNC__())
	local lua_path = "game.store.BagExchangeView"
	package.loaded[lua_path] = nil
	require(lua_path)
	local itemId = dict["itemId"]
	PopupViewController:addPopupInView(BagExchangeView:create(itemId))
end

--远征
function guiCommonLocal.onOpen_KingdomThroneQuestView()
	MyPrint(__FUNC__())
	local lua_path = "game.kingdomThrone.KingdomThroneQuestView"
	package.loaded[lua_path] = nil
	require(lua_path)
	PopupViewController:addPopupInView(KingdomThroneQuestView:create())
end

-- 英雄界面
function guiCommonLocal.onOpen_HeroMainView()
	MyPrint(__FUNC__())
	local lua_path = "game.hero.HeroMainView"
	package.loaded[lua_path] = nil
	require(lua_path)
	HeroMainView:create()
end


function guiCommonLocal.onOpen_HeroGraveView()
	MyPrint(__FUNC__())
	local HeroManager = require("game.hero.HeroManager")
	local flag = false
	for k,v in pairs(HeroManager.getHeroInfo()) do
		if v.state == HeroState.Dead then
			flag = true
			break
		end
	end
	if flag then
		local lua_path = "game.hero.HeroGraveView"
		package.loaded[lua_path] = nil
		require(lua_path)
		HeroGraveView:create("53500")
	else
		CCCommonUtilsForLua:call("flyHint", "", "", getLang("164934"))
	end
end


-- 英雄监狱界面
function guiCommonLocal.onOpen_HeroPrisonView()
	MyPrint(__FUNC__())
	local HeroManager = require("game.hero.HeroManager")
	local prisonInfo = HeroManager.getPrisonerInfo()
	if table_is_empty(prisonInfo) then
		CCCommonUtilsForLua:call("flyHint", "", "", getLang("164933"))
	else
		local lua_path = "game.hero.HeroPrisonView"
		package.loaded[lua_path] = nil
		require(lua_path)
		HeroPrisonView:create()
	end
end

-- 新版英雄列表入口
function guiCommonLocal.onOpen_NewHeroListView(dict)
	local lua_path = "game.hero.NewUI_v2.HeroListView"
	package.loaded[lua_path] = nil
	local view = require(lua_path):create(tonumber(dict.entrance))
	PopupViewController:call("addPopupInView", view)
end

-- 英雄扫荡入口
function guiCommonLocal.onOpen_NewHeroCleanView()
	local lua_path = "game.hero.NewHeroClean.HeroTowerCleanPopupView"
    package.loaded[lua_path] = nil
    local view = require(lua_path):create()
    PopupViewController:addPopupView(view)
end

-- 英雄技能页面
function guiCommonGlobal.onOpen_HeroSkillView(vm)
	local dataTbl = {}
	dataTbl.heroId = vm.heroId
	
    if CCCommonUtilsForLua:call("isFunOpenByKey", "star_up") then
        local view = myRequire("game.hero.NewUI_v2.HeroSkillView").create(vm.heroId, vm.page)
        PopupViewController:call("addPopupInView", view)
    else
        local lua_path = "game.hero.NewUI_v2.HeroSkillLayer"
        package.loaded[lua_path] = nil
        local view = require(lua_path):create(dataTbl)
        PopupViewController:addPopupInView(view)
    end
end

-- 英雄主页面
function guiCommonGlobal.onOpen_HeroMainView2(vm)
	local data =  
	{ 
		[1] = vm.heroId
	}
	--骑士之剑Icon
	CCLoadSprite:call("loadDynamicResourceByName", "SwordOfKnight_face")
	
	local lua_path = "game.hero.NewUI_v2.HeroMainView"
	local view = Drequire(lua_path):create(vm.heroId, data, false)
	PopupViewController:addPopupInView(view)
end

-- 城防界面
function guiCommonLocal.onOpen_LuaCityDefenseView(dict)
	MyPrint(__FUNC__())
	local lua_path = "game.cityDefense.LuaCityDefenseView"
	package.loaded[lua_path] = nil
	require(lua_path)
	LuaCityDefenseView:create(dict)
	return true
end

-- 建筑升星界面
function guiCommonLocal.onOpen_UpstarView(dict)
	MyPrint(__FUNC__())
	local lua_path = "game.buildingUpView.UpStarView"
	package.loaded[lua_path] = nil
	require(lua_path)
	UpStarView:create(dict)
	return true
end

-- 宝箱抽奖界面
function guiCommonLocal.onOpen_GeneralTreasureBoxView(dict)
	MyPrint(__FUNC__())
	local lua_path = "game.generalTreasureBox.GeneralTreasureBoxView"
	package.loaded[lua_path] = nil
	require(lua_path)
	GeneralTreasureBoxView:create(dict)
	return true
end

-- 宝箱抽奖界面
function guiCommonLocal.on_open_GeneralTreasureBoxView_from_luckyday(dict)
	MyPrint(__FUNC__())

	local itemId = dict["itemId"]
	local tinfo = ToolController:call("getToolInfoForLua", itemId)
	if nil == tinfo then
		return false
	end

	-- 
	if tinfo:call("getCNT") <= 0 then
		local ItemGetMethodView = Drequire("game.CommonPopup.ItemGetMethodView")
		local view = ItemGetMethodView:create(itemId)
		PopupViewController:call("addPopupView", view)
		return true
	else
		local lua_path = "game.generalTreasureBox.GeneralTreasureBoxView"
		package.loaded[lua_path] = nil
		require(lua_path)
		GeneralTreasureBoxView:create(dict)
		return true
	end
end

-- vip宝箱抽奖
function guiCommonLocal.onOpen_VipTreasureBoxView(dict)
	MyPrint(__FUNC__())
	local lua_path = "game.generalTreasureBox.VipTreasureBoxView"
	package.loaded[lua_path] = nil
	local vipBoxView = require(lua_path):create(dict)
	PopupViewController:addPopupInView(vipBoxView, false)
	return true
end

-- vip宝箱分享
function guiCommonLocal.onOpen_VipTreasureBoxShareView(dict)
	MyPrint(__FUNC__())
	local lua_path = "game.generalTreasureBox.VipTreasureBoxShareView"
	require(lua_path)
	VipTreasureBoxShareView:create(dict)
	return true
end

function guiCommonLocal.onOpen_ActivityBankView(dict)
	local lua_path = "game.activity.bank.ActivityBankView"
	package.loaded[lua_path] = nil
	local bank = Drequire(lua_path):create(dict)
	PopupViewController:addPopupInView(bank)
end

g_SerialOpenGoldBox100IsClicked = false --进入客户端第一次点击100连开，即type2
g_SerialOpenGoldBox500IsClicked = false --进入客户端第一次点击500连开，即type3
function guiCommonLocal.onOpen_ActivityGoldBox(dict)
	if isCrossServerNow() then
		LuaController:flyHint("", "", getLang("164891"))   --跨服状态,不能开启
		return
	end
	local lua_path = "game.CommonPopup.GoldBoxView"
    package.loaded[lua_path] = nil
    local view = require(lua_path):create("57153")
    local result = true
    if view == nil then
    	result = false
    else
	    PopupViewController:addPopupInView(view)
    end
    if dict then
	    dict:setObject(CCBool:create(result), "result")
	end
end

function guiCommonLocal.onOpen_GoldBoxEndRank()--黄金宝箱结束后排行榜
	local lua_path = "game.CommonPopup.GoldBoxEndRankView"
    package.loaded[lua_path] = nil
    local view = require(lua_path):create()
    PopupViewController:addPopupInView(view)
end

function guiCommonLocal.onOpen_ConsumeActivityView()
	ActivityController.getInstance():openActUI("57159")
end

function guiCommonLocal.onOpen_NuetralShop()
	local lua_path = "game.NeutralLand.NeutralShop.NeutralShopView"
    package.loaded[lua_path] = nil
    local view = require(lua_path):create()
    PopupViewController:addPopupInView(view)
end

function onPush_initLibao(dict)
	LiBaoController.getInstance():initLibaoData(dict)
end

function guiCommonLocal.on_objForLua_getCurActivityStageAndLeftTime( dict )
 	if nil == dict then
 		return
 	end

 	local obj = dict:objectForKey("obj")
 	if nil == obj then
 		return
 	end

 	if obj.getCurActivityStageAndLeftTime == nil then
 		return
 	end

 	local stage, left = obj:getCurActivityStageAndLeftTime()

 	if nil ~= stage and nil ~= left then
 		dict:setObject(CCString:create(tostring(stage)), "stage")
 		dict:setObject(CCString:create(tostring(left)), "left")
 	end
end

function guiCommonLocal.on_objForLua_getGameTickStr( dict )
	if nil == dict then
		return
	end

	local obj = dict:objectForKey("obj")
	if nil == obj then
		return
	end

	if nil == obj.getGameTickStr then
		return
	end

	local str = obj:getGameTickStr()

	if nil ~= str then
		dict:setObject(CCString:create(tostring(str)), "str")
	end
end

function guiCommonLocal.on_objForLua_requestActivityDetail( obj )
	if nil == obj or nil == obj.requestActivityDetail then
		return
	end
	obj:requestActivityDetail()
end

function guiCommonLocal.on_createActLuaObj( dict )
	MyPrint("on_createActLuaObj")
	if nil == dict then
		return
	end
	local params = dict:objectForKey("params")
	local obj = ActivityController.getInstance():createActObjByParams(params)
	if nil == obj then
		return
	end
	dict:setObject(obj, "obj")
	return
end

-- 英雄驻守
function guiCommonLocal.onOpen_HeroGarrisonView(dict)
	local lua_path = "game.hero.HeroGarrisonView"
	local bank = myRequire(lua_path):create(dict)
	PopupViewController:addPopupInView(bank)
end

-- 巨龙对战列表
function guiCommonLocal.onOpen_DragonBattleListView(dict)
	local lua_path = "game.dragonBattle.DragonBattleListView"
	package.loaded[lua_path] = nil
	local bank = require(lua_path):create(dict)
	PopupViewController:addPopupInView(bank)
end

-- 巨龙OB战报
function guiCommonLocal.onOpen_DragonOBReportView(dict)
	local lua_path = "game.dragonBattle.DragonOBReportView"
	package.loaded[lua_path] = nil
	local bank = require(lua_path):create(dict)
	PopupViewController:addPopupInView(bank)
end

-- 巨龙OB部队详情
function guiCommonLocal.onOpen_DragonOBTroopArmyView(dict)
	local lua_path = "game.dragonBattle.DragonBattleOBTroopArmyView"
	package.loaded[lua_path] = nil
	local view = require(lua_path):create(dict)
	PopupViewController:addPopupInView(view)
end

-- 巨龙s8三大建筑npc部队详情
function guiCommonLocal.onOpen_DragonNpcTroopArmyView(dict)
	local lua_path = "game.dragonBattle.S8.DragonBattleS8BuildingNpcTroopView"
	package.loaded[lua_path] = nil
	local view = require(lua_path):create(dict)
	PopupViewController:addPopupView(view)
end

-- 巨龙s8龙塔击杀记录
function guiCommonLocal.onOpen_DragonBattleS8TowerFightRecordView(dict)
	local lua_path = "game.dragonBattle.S8.DragonBattleS8TowerFightRecordView"
	package.loaded[lua_path] = nil
	local view = require(lua_path):create(dict)
	PopupViewController:addPopupView(view)
end

-- 巨龙领土战移动队列计数
function guiCommonLocal.onDragonBattleTW_GetSkyMarchNums(dict)
	local DBTerritorialWarCarriageController = require("game.dragonBattle.S11DBTerritorialWar.DBTerritorialWarCarriageController")
	local nums = DBTerritorialWarCarriageController.getInstance():getMarchNumbers()
	dict:setObject(CCString:create(tostring(nums)), "nums")
end

-- 屏蔽人物列表
function guiCommonLocal.onOpen_ShieldUnLockPage(dict)
	MyPrint(__FUNC__())
	local lua_path = "game.CommonPopup.ShieldUnlock.ShieldUnLockView"
	Drequire(lua_path)
	local view = ShieldUnLockView:create()
	PopupViewController:addPopupInView(view, true)
	return true
end

-- 语言选择
function guiCommonLocal.onOpen_LanguageChoosePage(dict)

	MyPrint(__FUNC__())
	-- traceback()
	
	local lua_path = "game.CommonPopup.LanguageSettingView"
	require(lua_path)
	LanguageSettingView:create(dict)
	return true
end

function guiCommonLocal.onOpen_SelectNetView(dict)
	MyPrint(__FUNC__())

	local lua_path = "game.CommonPopup.SelectNetView"
	-- package.loaded[lua_path] = nil
	local SelectNetView = require(lua_path)
	if (SelectNetView.USE_NEW_NET) then
		PopupViewController:addPopupInView(SelectNetView:create(dict))
	end
end

function guiCommonLocal.onOpen_MerchantView(dict)
	MyPrint(__FUNC__())
	local MerchantView = Drequire("game.CommonPopup.Merchant.MerchantView")
	local view = MerchantView:create(dict)
	PopupViewController:addPopupInView(view)
end

function guiCommonLocal.onOpen_EquipLongjingView(dict)
	-- MyPrint("onOpen_EquipLongjingView | begin")
	local page = dict["enterPage"] ~= nil and dict["enterPage"] or 1
    local useAnim = dict["useAnim"] ~= nil and true or false
    -- print("onOpen_EquipLongjingView page=", page, ", useAnim=", useAnim)
	local EquipLongjingView = Drequire("game.longjing.EquipLongjingView")

	local view = EquipLongjingView:create(page)
	-- MyPrint("onOpen_EquipLongjingView | create, inst=", view)
	if not useAnim then
		PopupViewController:addPopupInView(view)
	else
		PopupViewController:addPopupInView(view, true, useAnim)
	end

	-- MyPrint("onOpen_EquipLongjingView | end")
end

function guiCommonLocal.onOpen_MainCityView(dict)
	MyPrint("onOpen_MainCityView | begin")
	local lua_path = "game.city.MainCityView"
	local MainCityView = Drequire(lua_path)
	MyPrint("onOpen_MainCityView | require")
	-- 只显示对立榜，并且对立榜未开启
	if CCCommonUtilsForLua:isFunOpenByKey('resource_buff_UI_opt') and not CCCommonUtilsForLua:isFunOpenByKey('k_enemylist_switch') then
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("102192"))
		return
    end
	local FUN_BUILD_MAIN_CITY_ID = 400000000
	local view = MainCityView:create(FUN_BUILD_MAIN_CITY_ID)
	MyPrint("onOpen_MainCityView | create, inst=", view)
	PopupViewController:addPopupInView(view)

	MyPrint("onOpen_MainCityView | end")
end

function guiCommonLocal.onOpen_AllRankListPopUpView(dict)
	local view = Drequire("game.rank.NewAllRankListView"):create(2) -- 2019-10-25 hyp 切换到王国标签 2 = RankListTab.CURRENT_SERVER
	PopupViewController:addPopupInView(view)
end

function guiCommonLocal.onOpen_GeneralSkillListPopUpView(dict)
	Dprint("onOpen_GeneralSkillListPopUpView | begin")
	local GeneralSkillListPopUpView = Drequire("game.general.GeneralSkillListPopUpView")
	Dprint("onOpen_GeneralSkillListPopUpView | require")

	local info = dict["info"] --GeneralInfo* 默认：xxx.firstvalue
	local abilityId = dict["abilityId"] --str  默认："50000"
	local skillId = dict["skillId"] --str 默认：""

	if info == nil then
		local generals = GlobalData:call("shared"):getProperty("generals") --map!!
		if table.nums(generals) <= 0 then
			Dprint("onOpen_GeneralSkillListPopUpView | no general!")
			return
		end
		info = table.firstvalue(generals)
	end

	if abilityId == nil then
		abilityId = "50000"
	end

	if skillId == nil then
		skillId = ""
	end

	--最终调用的数据。
	local view = GeneralSkillListPopUpView:create(info, abilityId, skillId)
	Dprint("onOpen_GeneralSkillListPopUpView | create, inst=", view)
	PopupViewController:addPopupInView(view)
	Dprint("onOpen_GeneralSkillListPopUpView | end")
end

--许愿池
function guiCommonLocal.onOpen_SacrificePopUpView(dict)
	Dprint("onOpen_SacrificePopUpView | begin")
	local SacrificePopUpView = Drequire("game.sacrifice.SacrificePopUpView")
	Dprint("onOpen_SacrificePopUpView | require")

	local view = SacrificePopUpView:create()
	Dprint("onOpen_SacrificePopUpView | create, inst=", view)
	PopupViewController:addPopupInView(view)
	Dprint("onOpen_SacrificePopUpView | end")
end
function guiCommonLocal.onOpen_BankMainView(dict)
	-- Dprint("onOpen_BankMainView | begin")
	-- local BankMainView = Drequire("game.Bank.BankMainView")
	-- Dprint("onOpen_BankMainView | require")

	-- local view = BankMainView:create()
	-- Dprint("onOpen_BankMainView | create, inst=", view)
	-- PopupViewController:addPopupView(view)
	-- Dprint("onOpen_BankMainView | end")
	BankController:getInstance():openBankView()
end

function guiCommonLocal.onOpen_ArmedStateView(dict)
	if CCCommonUtilsForLua:isFunOpenByKey("arab_civilization") and CCCommonUtilsForLua:isFunOpenByKey("armedState_new") then
		local ArmedStateNewView = Drequire("game.MilitaryRank.ArmedStateNewView")
		local view = ArmedStateNewView:create()
		PopupViewController:addPopupInView(view)
	else
		local ArmedStateView = Drequire("game.MilitaryRank.ArmedStateView")
		local view = ArmedStateView:create()
		PopupViewController:addPopupInView(view)
	end
end

-- 热卖界面
function guiCommonLocal.onOpen_BigSellView(dict)
	local view = Drequire("game.LiBao.TimeRewardView"):create()
	PopupViewController:addPopupView(view)
	return true
end

-- 热卖界面
function guiCommonLocal.onOpen_GoldExchangeView(dict)
	local lua_path = "game.LiBao.LuaGoldExchangeView"
	package.loaded[lua_path] = nil
	require(lua_path)
	local view = LuaController:comFunc("getSaleViewContainer", 0)
	if nil ~= view then
		local path = dict["2"]
		local params = dict["3"]
		local retFlag = LuaGoldExchangeView:create(view,path,params)
		print("retFlag:"..tostring(retFlag))
		if nil ~= retFlag then
			return true
		end
	end	

	return false
end

-- 
function guiCommonLocal.onOpen_SocialActivityPage(dict)
	MyPrint(__FUNC__())
	local lua_path = "game.CommonPopup.SocialPopUpView"
	local SocialPopUpView = Drequire(lua_path)
	SocialPopUpView:create()
	return true
end

--
function onOpen_DragonEffectView( dict )
	MyPrint(__FUNC__())
	local lua_path = "lua_static.game.dragon.dragonEffectView"
	require(lua_path)
	PopupViewController:addPopupView(DragonEffectView:create())
	return true
end

function onOpen_DragonSkillView( dict )
	MyPrint(__FUNC__)
	local lua_path = "game.dragon.DragonSkillView"
	package.loaded[lua_path] = nil
	require(lua_path)
	PopupViewController:addPopupInView(DragonSkillView:create(dict))
	return true
end

function onOpen_DragonPreviewView( dict )
	local lua_path = "game.dragon.DragonPreviewView"
	package.loaded[lua_path] = nil
	require(lua_path)
	PopupViewController:addPopupInView(DragonPreviewView:create(dict))
	return true
end

-- -- 屏蔽刷新
-- function guiCommonLocal.onRefresh_ShieldUnLockPage(dict)
-- 	MyPrint(__FUNC__())
-- 	ShieldUnLockView:setDataList()
-- 	return true
-- end

function guiCommonLocal.onData_init_end(dict)
	dump("onData_init_end ")
	--处理英雄开关
	-- HeroManager.dealHeroSwitch()
	HeroManager.checkNextSkillSwitch()
	-- 判断是否有银行活动入口
	local ActivityBankController = require("game.activity.bank.ActivityBankController")
	ActivityBankController.getInvestBankState()


	TriggerEventUtils.triggerMonsterProGet( )

	-- 初始化特殊作用号
	CCCommonUtilsForLua.fixFuncCorrelationEffNum()

	functionOpenKeyInit()
	
	if CCCommonUtilsForLua:isFunOpenByKey("new_general_v1") then
		HeroManager.getHeroServerInfo()
	end

	-- 告知UI界面数据初始化完成（最起码是开关初始化完成）
	UiCompoentControoller.setInitData()

	-- 龙主动技能请求数据
	-- DragonActiveSkillManager.getInstance():startRequestData()
	CCSafeNotificationCenter:call("postNotification", "notify_data_init_end")

	--主动刷新一次章节数据 通过数据判断是新用户还是老用户 是否显示章节按钮
	ChapterController:getInstance():sendGetChapterList()
	CivFortressController:initDataEnd()

	local dict = CCDictionary:create() 
    dict:setObject(CCString:create("loadBattleWarDataFinish"), "name")
    LuaController:call("getNotifyInLua", dict)

	FeedBackController:init()
	TriggerEventUtils.loginFinish()

	if CCCommonUtilsForLua:isFunOpenByKey("new_go_battle") then
		require("game.setting.SoildersMarchSettingController").getInstance():reqData()
	end

	require("game.autoQueue.AutoQueueController").getInstance():reconnect()
	DressIntroductionController:setPullMsgInit()
	-- 王座国王大厅
	require('game.kingrights.KingRightsController').getInstance():reqData()

	-- 活动入口图标 + 登录后数据请求（与 DataInitIconRegister 四列表条件一致）
	-- 跨服外列表：CROSS_SERVER_ICONS / CROSS_SERVER_DATA_REQUESTS（无条件）
	-- 非跨服列表：SAME_SERVER_ICONS / SAME_SERVER_DATA_REQUESTS（__listCondition = not isCrossServerNow()）
	require("DataInitIconRegister").registerAll()


end

function guiCommonLocal.monthCardOrders(array, orders)
	
	if  orders == "MonthCardView" then 
		local param = {index = 2,subIndex = 2}
        require("game.kpiCenter.kpiCenterController").showMainView(param)
	else
		MonthCardController.getInstance():monthCardOrders(orders, array)
	end 

end

--------------ZT专用，嘿嘿，避免冲突 Start----------------------
function guiCommonLocal.onOpen_LuaLiBaoController(dict)
	LiBaoController.getInstance():getCurLiBaoMap(dict)
end

function guiCommonLocal.onPush_insertNewLibao(dict)
	LiBaoController.getInstance():insertNewLibao(dict)
end

function guiCommonLocal.onRefresh_LibaoItemData(dict)
	dump(" onRefresh_LibaoItemData ~~~~~~~")
	LiBaoController.getInstance():refreshLibaoItemData(dict)
end
function guiCommonLocal.onUpdate_LibaoItemData(dict)
	dump(" onUpdate_LibaoItemData ~~~~~~~")
	local tbl = dictToLuaTable(dict)
	LiBaoController.getInstance():updateLibaoItemData(tbl, false)
end
function guiCommonLocal.onDelete_LibaoItemData(dict)
	dump(" onDelete_LibaoItemData ~~~~~~~")
	-- local tbl = dictToLuaTable(dict)
	LiBaoController.getInstance():updateLibaoItemData(dict, true)
end

function guiCommonLocal.onNewRefreshExchangeData(dict)
	dump("onNewRefreshExchangeData ~~~~~")
	LiBaoController.getInstance():onNewRefreshExchangeData(dict)
end

function guiCommonLocal.onPush_GiftPopCount(dict )
	dump(dict)
	LiBaoController.getInstance():countPopupItem(dict)
end

function guiCommonLocal.open_SubscribeView(dict)
	require("game.LiBao.NewSubscribe.NewSubscribeMgr").getInstance():OpenView(dict)
end

function guiCommonLocal.open_randomLibao(dict)
	local lua_path = "game.LiBao.RandomLibao"
	package.loaded[lua_path] = nil
	local view = require(lua_path):create(dict)
	PopupViewController:addPopupView(view)
end

function guiCommonLocal.on_open_AvatarView( dict )
	local AvatarViewEx = Drequire("game.avatar.AvatarViewEx")
	local view = AvatarViewEx.create()
	-- 2019-10-16 hyp 跳转到装扮界面，增加可选参数（PAGE_TYPE），控制切换标签，默认切换到商城标签（和原来一样）
	-- PAGE_STORE = 0 跳转到装扮时切换到商城标签, PAGE_WARDROBE = 1 跳转到装扮时切换到装扮标签
	if dict and dict["PAGE_TYPE"] == "PAGE_WARDROBE" then
		view:changeToWardrobe()
	end
	PopupViewController:call("addPopupInView", view)
end

function guiCommonLocal.on_open_wish_act_view( ... )
	require("game.WishingAct.WishingActView")
	local view = WishingActView.create()
	PopupViewController:call("addPopupView", view)
end

function guiCommonLocal.on_createSuitStoneView( dict )
	if nil == dict then
		return
	end
	require("game.equipment.SuitStoneView")
	local height = dict:objectForKey("height")
	height = tolua.cast(height, "CCInteger")
	height = height:getValue()
	local view = SuitStoneView.create(height)
	if nil ~= view then
		dict:setObject(view, "stoneView")
	end

	return
end

function guiCommonLocal.on_type_zero_tool_click( data )
	local id = data["id"]

	-- 活动id  锤子
	if id == 211276 then
		local tdata = {}
		-- ActivityController:call("shouActUIById", "57127")
		ActivityController.getInstance():shouActUIById("57127")
	else
	end
end

function guiCommonLocal.on_isSpeEffNumConditionOk( dict )
	if nil == dict then
		return
	end

	if nil == dict:objectForKey("num") then
		return
	end

	local num = dict:objectForKey("num"):getValue()

	local ret = CCCommonUtilsForLua.isSpeEffNumConditionOk(num)

	if ret == true then
		dict:setObject(CCString:create("1"), "ret")
	end
end

function guiCommonLocal.on_onClickFlySystem(params)
	MyPrint("on_onClickFlySystem")
	if nil == params then
		return
	end
	local data = dictToLuaTable(params)
	dump(data, "on_onClickFlySystem data")
	if nil == data then
		return
	end
	if nil == data.msgId then
		return
	end
	MyPrint("data.msgId ", data.msgId)

	if data.msgId == "9800111" or data.msgId == "9800113" then
		require("game.KpiFestival2020.NewYearDay2020.NewYearDay2020Mgr").getInstance():showMainView()
		return
	end
	
	if data.msgId == "140440" then
		if cc.UserDefault:getInstance():getStringForKey("ACTIVITY_GOLDBOX", "") ~= "1" then
			guiCommonLocal.onOpen_ActivityGoldBox()
		end
	elseif data.msgId == "176361" or data.msgId == "176362" then 
		ActivityController.getInstance():shouActUIById("57273") --夺宝活动
	elseif data.msgId == "176262" or data.msgId == "176256" or data.msgId == "176366" then
		local mainCityLv = FunBuildController:call("getMainCityLv") 
		if mainCityLv >= 6 then
			Drequire("game.dailyActivity.DailyActivityManager").gotoSystem("17") --拍卖行
		end
	elseif data.msgId == "149618" or data.msgId == "149627" then
		ActivityController:call("shouActUIById", "57158")
	elseif data.msgId == "169847" then -- 英雄转盘
	    local prlvPath = "game.hero.NewUI.HeroGetRotateView"
	    local view = Drequire(prlvPath)
	    PopupViewController:call("addPopupInView", view:create("89699","hero_type"))
	elseif data.msgId == "149622" then
		local obj = ActivityController:call("getActObj", "57158")
		MyPrint("hahahahah", obj, obj.centerPoint)
		if obj and obj.centerPoint and obj.centerPoint > 0 then
	  		LuaController:call("gotoWorldTile", obj.centerPoint)
	    end
	elseif data.msgId == "140542" then
		if cc.UserDefault:getInstance():getStringForKey("ACTIVITY_CONSUME", "") ~= "1" then
			guiCommonLocal.onOpen_ConsumeActivityView()
		end
	elseif data.msgId == "176342" then
		if CCCommonUtilsForLua:isFunOpenByKey("hotstore_new") then
			local view = Drequire("game.CommonPopup.Merchant.NewMerchant.NewMerchantView"):create()
    		PopupViewController:addPopupInView(view)
		else
			local MerchantView = Drequire("game.CommonPopup.Merchant.MerchantView")
			local view = MerchantView:create(dict)
			PopupViewController:addPopupInView(view)
		end
	elseif data.msgId == "103832" 
		or data.msgId == "103833" 
		or data.msgId == "103834"
		or data.msgId == "103891"
		or data.msgId == "103892"
		or data.msgId == "103893"
		or data.msgId == "115852"
		or data.msgId == "151311"
		or data.msgId == "151312"
		or data.msgId == "151313"
		or data.msgId == "151779"
		or data.msgId == "151780"
		or data.msgId == "151781"
		or data.msgId == "152361"
		or data.msgId == "152362"
		or data.msgId == "152363"
		or data.msgId == "152348"
		or data.msgId == "152349"
		or data.msgId == "152350"
		or data.msgId == "152380"
		or data.msgId == "152381"
		or data.msgId == "152382"
		or data.msgId == "152393"
		or data.msgId == "152394"
		or data.msgId == "152395"

		or data.msgId == "152487"
		or data.msgId == "152488"
		or data.msgId == "152489"
		or data.msgId == "152500"
		or data.msgId == "152501"
		or data.msgId == "152502"
		or data.msgId == "152513"
		or data.msgId == "152514"
		or data.msgId == "152515"
		or data.msgId == "3200144"
		or data.msgId == "45000375"
		or data.msgId == "45000376"
		then
      
		if data.para and data.para[1] then
			local pos = math.tonumber(data.para[1])
			PopupViewController:call("forceClearAll", true)
			if SceneController:call("getCurrentSceneId") == 11 then
	            local point = WorldController:call("getPointByIndex", tonumber(pos))
	            WorldMapView:call("gotoTilePoint", point)
	        else
	            SceneController:call("gotoScene", 11, false, true, tonumber(pos))
	        end
        end
    elseif  data.msgId == "670573" then

        local point =  cc.p(tonumber(data.para[1]),tonumber(data.para[2]))
        PopupViewController:call("forceClearAll", true)
        if SceneController:call("getCurrentSceneId") == 11 then
            local point = WorldController:call("getPointByIndex", tonumber(pos))
            WorldMapView:call("gotoTilePoint",point)
        else
            local index = WorldController:call("getIndexByPoint", point)
            SceneController:call("gotoScene", 11, false, true, tonumber(index))
        end
    elseif data.msgId == "175450"
        or data.msgId == "175451"
        or data.msgId == "175452"
        then
        if data.para and data.para[1] and data.para[2] then
        	local pos = math.tonumber(data.para[2])
        	local serverId = math.tonumber(data.para[1])
        	PopupViewController:call("forceClearAll", true)
        	local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
        	local playerServerId = playerInfo:getProperty("currentServerId")
        	playerServerId = math.tonumber(playerServerId)
			if SceneController:call("getCurrentSceneId") == 11 then
	            local point = WorldController:call("getPointByIndex", tonumber(pos))
	            if serverId~=playerServerId then
	            	WorldMapView:call("gotoTilePoint", point,serverId)
	            else
	            	WorldMapView:call("gotoTilePoint", point)
	            end
	        else
	        	if serverId~=playerServerId then
	        		playerInfo:setProperty("currentServerId", serverId)	        		
	        	end
	            SceneController:call("gotoScene", 11, false, true, tonumber(pos))
	        end
        end
	elseif data.msgId == "221058"
		or data.msgId == "221059"
		then
		if data.para and data.para[3] then
			local pos = math.tonumber(data.para[3])
			PopupViewController:call("forceClearAll", true)
			if SceneController:call("getCurrentSceneId") == 11 then
	            local point = WorldController:call("getPointByIndex", tonumber(pos))
	            WorldMapView:call("gotoTilePoint", point)
	        else
	            SceneController:call("gotoScene", 11, false, true, tonumber(pos))
	        end
        end
    elseif data.msgId == "112180" then 
    	local dict = CCDictionary:create()
	    dict:setObject(CCString:create("GeneralsPopupView"), "name")
	    dict:setObject(CCString:create(data.para[2]), "uid")
		LuaController:call("openPopViewInLua", dict)
	elseif data.msgId == "41576229" then
		if data.para[2] then
			require("game.commercialDarts.CommercialController").getInstance():jumpCamel(data.para[2])
		end
	elseif data.msgId == "9800258" then
		CCCommonUtilsForLua.jumpToTarget("117","integrateDestinyChild")
	elseif data.msgId == "9461531" then
		ActivityController.getInstance():shouActUIById("57584") --节日赠礼活动
	end
end

function guiCommonLocal.on_toolUseBtnClick( data )
	if nil == data then
		return
	end

	if ToolController:call("getInstance"):useToolInBag(data) then
		-- 统一放到ToolController里来处理
		return
	end
	local itemId = data["itemId"]
	local itemType = data["itemType"]
	local itemPara = data["para"]
	
	-- MyPrint("on_toolUseBtnClick"..itemId..":"..itemType)
	-- dump(itemPara, "itemPara+++")

	local JumpPageController = Drequire("game.JumpPageController")
	if itemPara and itemPara ~= "" then
		local paramsTbl = string.split(itemPara,";")
		local jumpParamTbl = {
						cmd = paramsTbl[1],
						actId = paramsTbl[2],
						mainViewId = paramsTbl[3],
						subViewId = paramsTbl[4],
						allParam = itemPara
						}
		if JumpPageController:jump2PageByCmd(jumpParamTbl) then
			return
		end
	end

	local paramsTbl = {}
	paramsTbl.itemId = itemId
	paramsTbl.itemType = itemType
	JumpPageController:jump2PageByItemInfo(paramsTbl)
	-- CCCommonUtilsForLua.onStoreBagItemClick(itemId, itemType)
end

function guiCommonLocal.on_toolAllUseBtnClick( data )
	MyPrint("on_toolAllUseBtnClick")
	if nil == data then
		return
	end
	local itemId = data["itemId"]
	MyPrint("itemId ", itemId)
end

function guiCommonLocal.on_act_obj_getDyResName( dict )
	local obj = dict:objectForKey("obj")
	dict:setObject(CCString:create(obj:getDyResName()), "resName")
	return
end

function guiCommonLocal.on_activity_getAdFrame(dict)
	MyPrint("on_activity_getAdFrame")
	if nil == dict then
		return
	end
	local obj = dict:objectForKey("obj")
	if nil == obj then
		return
	end
	if nil == obj.getAdFrame then
		return
	end
	local frame = obj:getAdFrame()
	if nil ~= frame then
		dict:setObject(frame, "frame")
	end
	return
end
function guiCommonLocal.on_activity_getIconFrame(dict)
	-- MyPrint("on_activity_getIconFrame")
	if nil == dict then
		return
	end
	local obj = dict:objectForKey("obj")
	if nil == obj then
		return
	end
	if nil == obj.getIconFrame then
		return
	end
	local frame = obj:getIconFrame()
	if nil ~= frame then
		dict:setObject(frame, "frame")
	end
	return
end

function guiCommonLocal.on_getKingThroneQianChengCnt( dict )
	MyPrint("on_getKingThroneQianChengCnt")
	if nil == dict then
		return 
	end
	local cnt = FortressController.getInstance():getKingThroneQianChengCnt()
	dict:setObject(CCString:create(tostring(cnt)), "ret")
	return
end

function guiCommonLocal.on_checkServerCanJoin( dict )
	MyPrint("on_checkServerCanJoin")
	if nil == dict then
		return
	end
	if nil == dict:objectForKey("serverId") then
		return
	end
	local serverId = dict:objectForKey("serverId"):getValue()
	require("game.fortress.FortressController")
	local ret = FortressController.getInstance():checkServerCanJoin(serverId)
	MyPrint("ret:::", ret)
	if ret then
		dict:setObject(CCString:create("1"), "ret")
	else
		dict:setObject(CCString:create("0"), "ret")
	end

	return
end


function guiCommonLocal.CanCollegeResearch(dict)
	local can = 1
	local buildId = FunBuildController:call("getMaxLvBuildByType", 403000)
	if buildId > 0 then
		local buildInfo = FunBuildController:call("getFunbuildForLua", buildId)
		if buildInfo then 
			local can = (buildInfo:getProperty("state") == FUN_BUILD_NORMAL) and 1 or 0
		end 
    end 
	dict:setObject(CCString:create(tostring(can)), "isCan")

	return 
end 


function guiCommonLocal.onPlayerEquipmentUI_New(dict)
	Dprint("dict")
	local view = Drequire("game.hero.NewUI_v2.NewEquipNewUseView_v2025"):create(dict)
    PopupViewController:addPopupInView(view)
end 

function guiCommonLocal.CanGemInlay(dict)
	local tbl = dictToLuaTable(dict)
	local id = tbl["id"]
	local subtype = CCCommonUtilsForLua:call("getPropByIdGroup", "gem",id, "subtype")
    
	if subtype == "" then 
		subtype = 0 
	end 
	 
	dict:setObject(CCString:create(tostring(subtype)), "isCan")

end 


function guiCommonLocal.IsDLSCodeRedView(dict)
	local isCan = 0
	if CCCommonUtilsForLua:isFunOpenByKey("dragon_spell") and CCCommonUtilsForLua:isFunOpenByKey("DLSCode_Red_Open") then
	  local isView =  require("game.CommonPopup.DLSCode.ctr.DLSCodeController").getInstance():isViewRed()
	  isCan =  isView and 1 or 0
	end  
   	dict:setObject(CCString:create(tostring(isCan)), "isCan")
end

function guiCommonLocal.openDLSCodeView(dict)
	
	 if CCCommonUtilsForLua:isFunOpenByKey("dragon_spell") and CCCommonUtilsForLua:isFunOpenByKey("DLSCode_Red_Open") then 
		 local view = Drequire("game.CommonPopup.DLSCode.ui.DLSCodeView"):create()
    	PopupViewController:call("addPopupInView", view)  
	 end 
 
end

function guiCommonLocal.on_CustomerServiceTips(dict)
	local onEnterLuaHandler = require("game.ImperialScene.ImperialSceneEnterHandler")
	onEnterLuaHandler["9990004"](ImperialScene:call("getInstance"))
end 
function guiCommonLocal.on_getKingThroneServerId( dict )
	if nil == dict then
		return
	end
	require("game.fortress.FortressController")
	local serverId = FortressController.getInstance():getKingThroneServerId()
	dict:setObject(CCString:create(tostring(serverId)), "serverId")
	return
end

function guiCommonLocal.on_jumpToTarget( data )
	local goType = data["goType"]
	local goItemId = data["goItemId"]
	CCCommonUtilsForLua.jumpToTarget(goType, goItemId)
end

function guiCommonLocal.on_open_StoneSelectView( data )
	if nil == data then
		return
	end
	require("game.equipment.StoneSelectView")
	local view = StoneSelectView.create(data["groupId"], data["posy"])
	PopupViewController:call("addPopupView", view)
end

function guiCommonLocal.on_open_PintuView( data )
	local id = data["id"]
	require("game.ThreeYearsActivity.ActivityPintuView")
    local view = ActivityPintuView.create(id)
    PopupViewController:call("addPopupView", view)
end

function guiCommonLocal.on_open_LuckyBagView( ... )
	ActivityTYController:getInstance():openActivityThreeYearPopupView()
end 

function guiCommonLocal.on_get_put_stone_id( dict )
	if nil == dict then
		return
	end

	local groupId = dict:objectForKey("groupId")
	groupId = tolua.cast(groupId, "CCInteger")
	groupId = groupId:getValue()
	local itemId = EquipmentController:call("getInstance"):getPutOnStoneByEquipGroupId(groupId)
	dict:setObject(CCInteger:create(tonumber(itemId)), "itemId")

	return
end

function guiCommonLocal.on_suit_detailview_onenter( ... )
	EquipmentController:call("getInstance"):clearCachedStonePutOnData()
	EquipmentController:call("getInstance"):clearCachedEquipPutOnData()
end

function guiCommonLocal.on_suit_detailview_onexit( ... )
	EquipmentController:call("getInstance"):clearCachedStonePutOnData()
	EquipmentController:call("getInstance"):clearCachedEquipPutOnData()
end

function guiCommonLocal.on_forge_suit_equip_with_stone( data )
	local groupId = data["groupId"]
	local uuid = data["uuid"]
	EquipmentController:call("getInstance"):startForgeSuitEquipWithStone(groupId, uuid)
end

function guiCommonLocal.onPush_ComponentEvent(ref)
	local eventType = ref:objectForKey("type"):getValue()

	if eventType == 1 then
		local node = ref:objectForKey("node")
		local layer = UiCompoentControoller.create(ref)
		node:addChild(layer)
	elseif eventType == 3 then
		local layer = UiCompoentControoller.getCompoentLayer()
		if layer then
			local tbl = dictToLuaTable(ref)
			layer.leftPosOffsetY = tbl.posOffsetY
		end
	else
		local layer = UiCompoentControoller.getCompoentLayer()
		if layer then
			-- 继续操作
			if eventType == 2 then
				local sceneId = ref:objectForKey("sceneId"):getValue()
				layer:onSceneChanged(sceneId)
				require("game.controller.SceneMgr").getInstance():getSceneChangeEvent():emit(sceneId)
			end
		end
	end
end

function guiCommonLocal.onOpen_SevenDayPayView()
	local lua_path = "game.LiBao.SevenDayPayView"
	package.loaded[lua_path] = nil
	local view = require(lua_path):create()
	PopupViewController:addPopupInView(view)
end

-- function guiCommonLocal.onPushServerAction(dict)
-- 	local tbl = dictToLuaTable(dict)
-- 	dump(tbl)
-- 	local SeverActionPush = require("game.controller.SeverActionPush")
-- 	SeverActionPush.getServerPush(tbl)
-- end

function guiCommonLocal.activityShowEnterView(dict)
	dump(tbl, "activityShowEnterView ~~~~~~~~")
	-- package.loaded["game.activity.firstPop.firstPopController"] = nil
	local firstPopCtr = require("game.activity.firstPop.firstPopController")
	firstPopCtr.getInstance():activityShowEnterView()
	dump(tbl, "activityShowEnterView ~~~~~~~~ ended ~~~~~")
end

function guiCommonLocal.onCreateGoldExchangeAdView(dict)
	-- 创建小的礼包弹窗
	local tbl = dictToLuaTable(dict)
    local path = "game.LiBao.LuaGoldExchangeAdView"
    package.loaded[path] = nil
    local advNode = require(path).new(tbl.show_type, tbl.isSmall)
    dict:setObject(advNode, tostring("advNode"))
end

function guiCommonLocal.onFireRepayEvent(dict, newKey)
	require("game.LiBao.Repay.RepayController")
	RepayController.getInstance():fireEvent(newKey, dict)
end

function guiCommonLocal.onShareCommonMsg(dict)
	local tbl = arrayToLuaTable(dict)
	dump(tbl, "onShareCommonMsg ~")
	local chat = require("game.controller.ChatSharedController")
	chat.touchMsg(tbl)
end

function guiCommonLocal.showLiBaoView(dict, newKey)
	if not LiBaoController.getInstance():getHasInitdata() then
		return
	end
	local tp = nil
	if newKey == "showGoldBuyPanel" then
		tp = 1
	elseif newKey == "showExchangePopup" then
		tp = 2
	end
	if tp then
	end
    LiBaoController.getInstance():showLiBaoView(newKey, dict)
end

function guiCommonLocal.showVipDetailView(dict)
	local vipView = Drequire("game.Vip.VipDetailView"):create()
	PopupViewController:addPopupInView(vipView)
end

-- 前往学院
function guiCommonLocal.showGotoScience()
	local buildId = FUN_BUILD_SCIENE
	local buildingKey = FunBuildController:call("getMaxLvBuildByType", buildId)
	PopupViewController:call("removeAllPopupView")
	if buildingKey <= 0 then
		local currentSceneId = SceneController:call("getCurrentSceneId")
		if currentSceneId ~= SCENE_ID_MAIN then
			SceneController:call("gotoScene", SCENE_ID_MAIN)
		end
		local scene = cc.Director:sharedDirector():getRunningScene()
		runTimeDelayFunc(scene,function ()
			CCCommonUtilsForLua:call("flyHint", "", "", getLang("108866"))
		end,2)
	else
		CCCommonUtilsForLua.jumpToTarget(1, buildId)
	end
end

function guiCommonLocal.open_GroupActivityView(data)
    local view = Drequire("game.activity.groupAct.groupActCell").create(data.id)
	PopupViewController:addPopupView(view)
end

function guiCommonLocal.onFireToolEvent(dict, newKey)
	ToolController:fireToolEvent(newKey, dict)
end

function guiCommonLocal.openFallsLibaoView()
	local view = Drequire("game.LiBao.LibaoFallsView").create()
	PopupViewController:addPopupInView(view)
end

function guiCommonLocal.openFavoriteListView()
	if CCCommonUtilsForLua:isFunOpenByKey("FavoriteList_v2")then
		local view = Drequire("game.WorldMapView.FavoriteListView_v2").create()
		PopupViewController:addPopupView(view)
	else
		local view = Drequire("game.WorldMapView.FavoriteListView").create()
		PopupViewController:addPopupInView(view)
	end
end

function guiCommonLocal.favoriteListMsg(dict, newKey)
    FavoriteListController.favoriteListMsg(newKey, dict)
end

function guiCommonLocal.openQuickEquipView(data)
    local QuickEquipmentController_v2020 = require("game.QuickEquipment_v2020.QuickEquipmentController_v2020")
    if QuickEquipmentController_v2020.getInstance():isUsingQuickEquipV2020() then
        QuickEquipmentController_v2020.getInstance():openUi()
    else
        QuickEquipmentController.getInstance():openUi()
    end
end

function guiCommonLocal.openAllianceDailyPlublishView(data)
	local view = Drequire("game.alliance.AllianceDailyPublishView"):create()
	PopupViewController:addPopupInView(view)
end

function guiCommonLocal.onUseHeroSkill(data)
	HeroManager.useHeroSkillBySaveData(data)
end

function guiCommonLocal.onDumpNumEffectDetail(dict)
	local params = dictToLuaTable(dict)
	DataController.LuaEffectController:dumpLuaEffectList(params)
end

function guiCommonLocal.onShowDebugInfoView(data)
	local view = Drequire("commonView.debugDialogInfoView"):create(data.show)
    PopupViewController:addPopupView(view)
end

function guiCommonLocal.onSynchronizePayCost(data)
	DataController.AntiAddictionController:SynchronizePayCost(data)
end

function guiCommonLocal.onSynGlobalDataInfo(dict, newKey)
    GlobalDataCtr.updateFireEvent(newKey, dict)
end

function guiCommonLocal.onSynAntiAddictEvent(dict, newKey)
    DataController.AntiAddictionController:updateFireEvent(newKey, dict)
end

function guiCommonLocal.onOpenPrivacyView(dict, newKey)
	local view = Drequire("game.privacy.PrivacyListView"):create()
    PopupViewController:addPopupInView(view)
end

function guiCommonLocal.onluaDataInit()
	DataController.initController()
end


function guiCommonLocal.onFactionKingdomEvent(dict, newKey)
	local view = Drequire("game.privacy.PrivacyListView"):create()
    PopupViewController:addPopupInView(view)
end

--------------ZT专用，嘿嘿，避免冲突 Ended----------------------

function guiCommonLocal.onOpen_ChangeServerPage(dict)
	dump(dict, " open_ChangeServerPage ~~~~~~~")
	local lua_path = "game.CommonPopup.ChangeServer.ChangeServerDescView"
	package.loaded[lua_path] = nil
	local view = require(lua_path):create(dict)
	PopupViewController:addPopupInView(view)
end

function guiCommonLocal.onOpen_SelectAccountView(dict)
    dump(dict, " open_SelectAccountView ~~~~~~~")
    local lua_path = "game.CommonPopup.SelectAccount"
    require(lua_path)
    PopupViewController:addPopupView(SelectAccountView:create(dict))

end

--打开elex账号切换界面。
function guiCommonLocal.onOpen_ElexSelectAccountView(dict)
    dump(dict, " onOpen_ElexSelectAccountView ~~~~~~~")
    local lua_path = "game.CommonPopup.ElexSelectAccountView"
    local ElexSelectAccountView = Drequire(lua_path)
    PopupViewController:addPopupView(ElexSelectAccountView:create(dict))

end

function guiCommonLocal.on_use_item_to_other( data )
	if nil == data then
		return
	end

	local uid = data["uid"]
	local itemId = data["itemId"]
	TriggerEventUtils.useItemToTarget(uid, itemId)
end

function guiCommonLocal.onOpen_DPlinkActivityNoteView(ref)
	MyPrint("-------onOpen_DPlinkActivityNoteView---")
	if nil == ref then
		MyPrint("-------param is nill---")
		return
	end

	local dict = tolua.cast(ref, "CCDictionary")
	local params = dictToLuaTable(dict)

	dump(params,"-------onOpen_DPlinkActivityNoteView param---")
	if nil == params then
		MyPrint("--params is nil--")
		return
	end

	for key, value in pairs(params) do      
    	MyPrint("key" .. key)  
	end  
	
	if nil == params["reward"] then
		MyPrint("---not find reward key!!")
		return
	end
	
	if nil == params["name"] then
		MyPrint("--- not find  name key !!!!")
		return
	end

	local lua_path = "game.CommonPopup.DPlinkActivityNoteView"
	package.loaded[lua_path] = nil
	local view = require(lua_path):create(params["name"],params["reward"])
	view:call("setExcluded",true)
	PopupViewController:addPopupInView(view)
end

function guiCommonLocal.open_QuestMainView(ref)
	local view = Drequire("game.quest.QuestMainView"):create()
	PopupViewController:addPopupInView(view, true, false, false, true)
end

function guiCommonLocal.open_TreasureView(ref)
	require "game.brotherhood.TreasureView"
	local view = TreasureView:create()
	PopupViewController:addPopupInView(view)
end

function guiCommonLocal.open_FriendsView(ref)
	local FriendsView = Drequire "game.brotherhood.FriendsView"
	local view = FriendsView:create()
	PopupViewController:addPopupInView(view)
end

function guiCommonLocal.open_AchievementView(ref)
	local openType = 0
	if (ref) then
		openType = ref:valueForKey("openType"):intValue()
	end
	if isFunOpenByKey('new_WallOfHonor') then
		local view = nil
		if openType == 1 then
			--印记
			view = Drequire('game.role.newHonor.MedalList'):create()
		else
			view = Drequire('game.role.newHonor.HonorView'):create()
		end
		PopupViewController:call("addPopupInView", view)
	else
		require "game.role.WallOfHonor"
		local view = WallOfHonor:create(openType)
		PopupViewController:call("addPopupInView", view)
	end
end

function guiCommonLocal.open_GiveFlowerView(ref)
	if not ref then return end
	
	local uid = ref:valueForKey("uid"):getCString()
	local name = ref:valueForKey("name"):getCString()
	local abbr = ref:valueForKey("abbr"):getCString()
	local pic = ref:valueForKey("pic"):getCString()
	local picVer = ref:valueForKey("pic"):intValue()
	local flowerNum = ref:valueForKey("flowerNum"):intValue()
	local serverId = ref:valueForKey("serverId"):intValue()
	local view = myRequire("game.player.GiveFlowerView"):create(uid, name, abbr, pic, picVer, flowerNum, serverId)
	PopupViewController:call("addPopupInView", view)
end

function guiCommonLocal.open_PlayerFlowerView(ref)
	-- local view = require("game.player.PlayerFlowerView"):create()
	-- PopupViewController:call("addPopupInView", view)


	local view = myRequire("game.player.PlayerFlowerView"):create()
	PopupViewController:call("addPopupInView", view)


end

function guiCommonLocal.open_ChangeNickNameView(ref)
	if not ref then return end
	local uuid = ref:valueForKey("uuid"):getCString()
	local guide = false
	if ref:valueForKey("guide") then
		guide = ref:valueForKey("guide"):boolValue()
	end
	if not guide and CCCommonUtilsForLua:isFunOpenByKey("MGPB_lord_name_628") then
		CCCommonUtilsForLua:call("flyHint", "", "", getLang("9711104"))
		return
	end
	local view = Drequire("game.role.ChangeNickNameView"):create(uuid, guide)
	PopupViewController:addPopupView(view)
end

function guiCommonLocal.open_DailyActiveView(ref)
	if CCCommonUtilsForLua:isFunOpenByKey("new_daily_active_switch2025") then
		local view = Drequire("game.NewDailyActive2025.NewDailyActiveFrameView2025"):create()
		PopupViewController:addPopupInView(view)
        return
    end
    if CCCommonUtilsForLua:isFunOpenByKey("new_daily_active_switch") then
		local view = Drequire("game.NewDailyActive.NewDailyActiveFrameView"):create()
		PopupViewController:addPopupInView(view)
	else
		local view = Drequire("game.Tavern.DailyActiveView"):create()
		PopupViewController:addPopupInView(view)
	end
end

function guiCommonLocal.open_AssociationEntryView()
	MyPrint("open_AssociationEntryView")
	local view = Drequire("game.association.AssociationEntryView"):create()
	PopupViewController:addPopupInView(view)
end

function guiCommonLocal.open_ToolCreateView()
	MyPrint("open_ToolCreateView")
	local view = require("game.equipment.ToolCreateView"):create()
	PopupViewController:addPopupView(view)
end

function guiCommonLocal.open_ItemStatusView(dict)
    if CCCommonUtilsForLua:isFunOpenByKey("new_player_20210104_show") then
        -- 新手增益
        local view = Drequire("game.CommonPopup.ItemStatusView_v2021"):create(dict)
        PopupViewController:addPopupInView(view)
    else
        local view = Drequire("game.CommonPopup.ItemStatusView"):create(dict)
        PopupViewController:addPopupInView(view)
    end
end

function guiCommonLocal.open_UseItemStatusView(ref)
	if not ref then return end

	local _type = ref:valueForKey("type"):intValue()
	local title = ref:valueForKey("title"):getCString()
	local description = ref:valueForKey("description"):getCString()
	local statusFlag = ref:valueForKey("statusFlag"):boolValue()

	local view = require("game.CommonPopup.UseItemStatusView"):create(_type, title, description, statusFlag)
	PopupViewController:addPopupInView(view)
end

function guiCommonLocal.open_UseToolView(ref)
	if not ref then return end

	local _type = ref:valueForKey("type"):getCString()
	local dict = nil
	if (ref:objectForKey("dict")) then 
		dict = ref:objectForKey("dict")
	end
	local title = ""
	if ref:valueForKey("title") then
		title = ref:valueForKey("title"):getCString()
	end
	MyPrint("open_UseToolView", _type, dict, title)
	local view = Drequire("game.CommonPopup.UseToolView"):create(_type, dict, title)
	PopupViewController:addPopupInView(view)
end

function guiCommonLocal.open_UseResToolView(ref)
	if not ref then return end

	local resType = ref:valueForKey("resType"):intValue()
	local showIndex = false
	if ref:valueForKey("showIndex") then
		showIndex = ref:valueForKey("showIndex"):intValue() > 0
	end
	local view = Drequire("game.CommonPopup.UseResToolView"):create(resType, showIndex)
	PopupViewController:addPopupInView(view)
end

function guiCommonLocal.open_KnightListView(ref)
	local methodName = CCCommonUtilsForLua:isFunOpenByKey("new_dragon_words") == true and "KnightListViewNew" or "KnightListView"
	local view = Drequire("game.CommonPopup.Knight."..methodName):create()
	PopupViewController:addPopupInView(view)
end

function guiCommonLocal.open_BedgeComposeView(ref)
	if not ref then return end

	local _type = ref:valueForKey("type"):intValue()
	local view = myRequire("game.CommonPopup.Knight.BedgeComposeView"):create(_type)
	PopupViewController:addPopupInView(view)
end

function guiCommonLocal.open_AllianceScienceView()
	local view = require("game.alliance.AllianceScienceView"):create()
	PopupViewController:addPopupInView(view)
end

function guiCommonLocal.open_AllianceScienceDonateView(ref)
	if not ref then return end

	local scienceId = ref:valueForKey("scienceId"):intValue()
	MyPrint("scienceId", scienceId)
	local view = require("game.alliance.AllianceScienceDonateView"):create(scienceId)
	view:setFromTreeCell()
	PopupViewController:addPopupView(view)
end

function guiCommonLocal.open_AllianceHelpView()
	local lua_path = "game.alliance.AllianceHelpView"
	package.loaded[lua_path] = nil
	local view = require("game.alliance.AllianceHelpView"):create()
	PopupViewController:addPopupInView(view)
end

function guiCommonLocal.open_Manual()
	local view = require("game.manual.ManualMainView"):create()
	PopupViewController:addPopupInView(view)
end

function guiCommonLocal.isManualVisible(ref)
	local open = require("game.manual.ManualManager"):isManualVisible()
	ref:setObject(CCString:create(tostring(open)), "manual")
end

function guiCommonLocal.isManualShowInMainCity(ref)
	local open = require("game.manual.ManualManager"):isManualShowInMainCity()
	ref:setObject(CCString:create(tostring(open)), "manual")
end

function guiCommonLocal.open_DeviceAccountView()
	-- if 1 == LUA_DEBUG then
		local view = Drequire("game.deviceAccount.DeviceAccount_v2_View"):create()
		PopupViewController:addPopupInView(view)
	-- else
	-- 	if CCCommonUtilsForLua:isFunOpenByKey("role_on") then
	-- 		local lua_path = "game.deviceAccount.DeviceAccountView"
	-- 		package.loaded[lua_path] = nil
	-- 		local view = require("game.deviceAccount.DeviceAccountView"):create()
	-- 		PopupViewController:addPopupInView(view)
	-- 	else
	-- 		local analyticId = GlobalDataCtr.getAnalyticID()
	-- 		if analyticId == "cn1" then
	-- 			local view = Drequire("game.deviceAccount.DeviceAccount_v2_View"):create()
	-- 			PopupViewController:addPopupInView(view)
	-- 		end
	-- 	end
	-- end
end

function guiCommonLocal.open_SearchView()
	local lua_path = "game.setting.SearchView"
	package.loaded[lua_path] = nil
	local view = require("game.setting.SearchView"):create()
	PopupViewController:addPopupInView(view)
end

function guiCommonLocal.openDailyActivityView()
	local lua_path = "game.dailyActivity.DailyActivityView"
	package.loaded[lua_path] = nil
	local view = require(lua_path):create()
	PopupViewController:addPopupInView(view)
end

function guiCommonLocal.onDailyActiveEvent(dict,newKey)
	local newDailyActiveController2025 = require('game.NewDailyActive2025.NewDailyActiveController2025')
	newDailyActiveController2025.getInstance():fireEventRef(newKey,dict)
end

function guiCommonLocal.Glory6IsFunOpenByKey(reciever)
	-- MyPrint("Glory6IsFunOpenByKey")

	if not reciever then return end

	local funKey = reciever:valueForKey("funKey"):getCString()
	local funOn = require("game.Glory6.Glory6Manager").isFunOpenByKey(funKey)
	reciever:setObject(CCString:create(tostring(funOn)), "funOn")
end

function guiCommonLocal.isGloryNeedUnlock(ref)
	local uuid = ref:valueForKey("uuid"):getCString()
	local need = require("game.Glory6.Glory6Manager").isNeedUnlock(uuid)
	ref:setObject(CCString:create(tostring(need)), "isNeedUnlock")
end


function guiCommonLocal.openGlory6StrengthenView()
	MyPrint("openGlory6StrengthenView guicommon")
	local lua_path = "game.Glory6.Glory6StrengthenView"
	package.loaded[lua_path] = nil
	local view = require(lua_path):create()
	PopupViewController:addPopupInView(view)
end

function guiCommonLocal.openGlory6UnlockView(ref)
	if not ref then return end

	local uuid = ref:valueForKey("uuid"):getCString()
	local unlockType = ref:valueForKey("unlockType"):intValue()

	local lua_path = "game.Glory6.Glory6UnlockView"
	package.loaded[lua_path] = nil
	local view = require(lua_path):create(uuid, unlockType)
	PopupViewController:addPopupInView(view)
end

function guiCommonLocal.openGlory6NewArmyTrainView(ref)
	MyPrint("openGlory6NewArmyTrainView")
	if not ref then return end

	local lua_path = "game.Glory6.Glory6NewArmyTrainView"
	package.loaded[lua_path] = nil
	local buildingKey = ref:valueForKey("buildingKey"):intValue()
	local view = require(lua_path):create(buildingKey)
	PopupViewController:addPopupInView(view)
end

function guiCommonLocal.openGlory6NewArmyCureView(ref)
	MyPrint("openGlory6NewArmyCureView")
	if not ref then return end

	local lua_path = "game.Glory6.Glory6NewArmyCureView"
	package.loaded[lua_path] = nil
	local buildingKey = ref:valueForKey("buildingKey"):intValue()
	local view = require(lua_path):create(buildingKey)
	PopupViewController:addPopupInView(view)
end

function guiCommonLocal.Glory6CancelCure()
	MyPrint("Glory6CancelCure")
	require("game.Glory6.Glory6Manager").cancelCure()
end

function guiCommonLocal.Glory6CureComplete(ref)
	if not ref then return end

	local uuid = ref:valueForKey("uuid"):getCString()
	require("game.Glory6.Glory6Manager").cureComplete(uuid)
end

function guiCommonLocal.Glory6UpdateWeakInClient()
	require("game.Glory6.Glory6Manager").updateWeakInClient()
end

function guiCommonLocal.Glory6FinishCureNewArmy()
	MyPrint("Glory6FinishCureNewArmy")
	require("game.Glory6.Glory6Manager").finishCureNewArmy()
end

function guiCommonLocal.Glory6GetTotalCure(ref)
	MyPrint("Glory6GetTotalCure")
	if not ref then return end

	local totalCure = require("game.Glory6.Glory6Manager").getTotalCure()
	ref:setObject(CCString:create(tostring(totalCure)), "totalCure")
end

function guiCommonLocal.Glory6GetNewArmsTotalUpkeep(ref)
	-- MyPrint("Glory6GetNewArmsTotalUpkeep")

	if not ref then return end

	local totalUpkeep = require("game.Glory6.Glory6Manager").getNewArmsTotalUpkeep()
	ref:setObject(CCString:create(tostring(totalUpkeep)), "totalUpkeep")
end

function guiCommonLocal.Glory6GetWeakArmyMsg(ref)
	MyPrint("Glory6GetWeakArmyMsg")
	if not ref then return end

	local weakMsg = require("game.Glory6.Glory6Manager").getArmyWeakMsg()
	ref:setObject(CCString:create(weakMsg), "weakMsg")
end

function guiCommonLocal.openGlory6IntroductionView()
	local lua_path = "game.Glory6.Glory6Introduction.Glory6IntroductionView"
	package.loaded[lua_path] = nil
	local view = require(lua_path):create()
	PopupViewController:addPopupView(view)
end

function guiCommonLocal.on_open_ActivityView( data )
	MyPrint("on_open_ActivityView")
	dump(data, "data")
	local id = data["id"]
	if nil == id then
		return
	end
	id = tostring(id)
	ActivityView = nil
	package.loaded["game.CommonPopup.ActivityView"] = nil
	require("game.CommonPopup.ActivityView")
	local view = ActivityView:create(id)
	PopupViewController:call("addPopupInView", view)
end

function guiCommonLocal.on_open_ActivityViewPlus( data )
	MyPrint("on_open_ActivityViewPlus")

	-- if true then
	-- 	myRequire("game.CommonPopup.TestView")
	-- 	local view = TestView.create()
	-- 	PopupViewController:call("addPopupInView", view)
	-- 	return
	-- end

	dump(data, "data")
	local id = data["id"]
	if nil == id then
		return
	end
	id = tostring(id)
	myRequire("game.CommonPopup.ActivityViewPlus")
	local view = ActivityViewPlus.create(id)
	PopupViewController:call("addPopupView", view)
end

function guiCommonLocal.on_isLeftSceneOpened( dict )
	if nil == dict then
		return
	end
	local open = ImperialSceneLuaManager.getInstance():isLeftSceneOpened()
	if open ~= true then
		open = false
	end
	dict:setObject(CCBool:create(open), "open")
end

function guiCommonLocal.onOpen_NewTroopsView( dict )
	local lua_path = "game.soldier.NewTroopsView"
	--package.loaded[lua_path] = nil
	
	-- [awen-junyu] 加入口类型，0:普通编队  1:联盟编队
	local _type = 0
	if dict then
		_type = dict['type'] or 0
	end

	local view = Drequire(lua_path):create(_type)
	PopupViewController:addPopupInView(view)
end

function guiCommonLocal.onOpen_SoldierMoreInfoView(dict)
	
    local lua_path = "game.soldier.SoldierInfoView"
	if CCCommonUtilsForLua:call("isFunOpenByKey", "SoldierRecruitment_NewUi") then 
		lua_path = "game.soldier.SoldierInfoView_v2025"
	end 
	require(lua_path)
	dict = tolua.cast(dict, "CCDictionary")
	local m_info = tolua.cast(dict:objectForKey("m_info"),"ArmyInfo")
	local m_buildingId = tolua.cast(dict:objectForKey("m_buildingId"),"CCInteger"):getValue()
	local m_armyIds = dictToLuaTable(tolua.cast(dict:objectForKey("m_armyIds"),"CCDictionary"))
	-- print("m_buildingId == "..m_buildingId)
	local sortTab = {}
	for k,v in pairs(m_armyIds) do
		sortTab[tonumber(k)] = v
		-- print("m_armyIds ,k,v == ",k,v)
	end
	m_armyIds = sortTab
	local view = SoldierMoreInfoView:create(m_info,m_buildingId,m_armyIds)
	PopupViewController:call("getInstance"):call("addPopupView",view);
end

function guiCommonLocal.onOpen_SoldierInfoView(dict)
	
	local lua_path = "game.soldier.SoldierInfoView"
	if CCCommonUtilsForLua:call("isFunOpenByKey", "SoldierRecruitment_NewUi") then 
		lua_path = "game.soldier.SoldierInfoView_v2025"
	end 
    
	local view = nil 
	dict = tolua.cast(dict, "CCDictionary")
	local m_info = tolua.cast(dict:objectForKey("m_info"),"ArmyInfo")
	local m_buildingId = tolua.cast(dict:objectForKey("m_buildingId"),"CCInteger"):getValue()

	if CCCommonUtilsForLua:call("isFunOpenByKey", "SoldierRecruitment_NewUi") then 
		view = SoldierInfoView_v2025:create(m_info,m_buildingId)
	else 
		 view = SoldierInfoView:create(m_info,m_buildingId)
	end 
	PopupViewController:call("getInstance"):call("addPopupView",view);
end

function guiCommonLocal.on_open_ComposeMaterialView( data )
	if nil == data then
		return
	end

	local ids = data.ids
	if nil == ids then
		return
	end
	local view = myRequire("game.CommonPopup.ComposeMaterialView").create(ids)
	PopupViewController:call("addPopupView", view)
end

function guiCommonLocal.on_open_DragonSkillComposeSuccess(data)
     if nil == data then
         return
     end

     data.quiz = 1
     local view = Drequire("game.NewDragon.NewDragon_V2.DragonSkillComposeSuccess"):create(data)
     PopupViewController:call("addPopupView", view)
    
end

function guiCommonLocal.open_ChangeFlagView(dict)
	local view = myRequire("game.general.ChangeFlagView").create()
	if view then
		PopupViewController:call("addPopupView", view)
	end
end

function guiCommonLocal.showHolylandReport(data)
	 --CCSafeNotificationCenter:postNotification("mail.push")
end

function guiCommonLocal.update_AllianceInviteTips(data)
	local mailID = data and data["mailID"] or nil
	local allianceName = data and data["allianceName"] or nil
	local ins = require("game.UIComponent.AllianceInviteTipsController").getInstance()
	if mailID then
		-- 显示当前传入的邀请
		ins:setCurrentInvite(mailID, allianceName)
		ins:updateInviteTips()
	else
		-- 显示已经存储的邀请
		ins:updateInviteTips()
	end
end

-- 开拓之路
function guiCommonLocal.getExploreRoadLimit(dict)
    require("game.ExploreRoad.ExploreRoadController").getInstance():getExploreRoadLimit(dict)
end

-- 纪元
function guiCommonLocal.getEpochLimit(dict)
    require("game.Epoch.EpochController").getInstance():getEpochLimit(dict)
end

-- 黑曜石
function guiCommonLocal.openSuitStoneView(params)
    local itemId = params and params.itemId or nil
    local view = Drequire("game.equipment.SuitStoneView_v2021"):create(itemId)
    PopupViewController:addPopupInView(view)
end

function guiCommonLocal.onFunBuildBtnsView(dict, newKey)
    require("game.buildingBtns_v2021.FunBuildBtnsViewManager").getInstance():fireFunBuildEvent(dict, newKey)
end

function guiCommonLocal.onNewGuidEvent(dict, newKey)
    UiCompoentControoller.fireGuideEvent(dict, newKey)
end 
function guiCommonLocal.onInitBanDeleteUidView(dict)
	local function _beginNewgame()
        if CCCommonUtilsForLua:call("fbIsLogin") == true then
			FBUtiliesInLua:call("fbLogout")
			cc.UserDefault:getInstance():setIntegerForKey("fun_build_main_level", 0)
		end
		cc.UserDefault:getInstance():setStringForKey("account_uuid", "")
		cc.UserDefault:getInstance():setStringForKey("server_id", "")
		cc.UserDefault:getInstance():setStringForKey("game_uid", "")
		cc.UserDefault:getInstance():setStringForKey("buildcode", "")
		if (CCCommonUtilsForLua:call("getIsUseDES")) then
			DESUserDefault:call("setValueForKey", "account_uuid", "")
			DESUserDefault:call("setValueForKey", "game_uid", "")
			DESUserDefault:call("setValueForKey", "buildcode", "")		
		end
		cc.UserDefault:getInstance():setStringForKey("account_ip", "")
		cc.UserDefault:getInstance():setStringForKey("account_zone", "")
		cc.UserDefault:getInstance():setIntegerForKey("account_port", 0)
		
		cc.UserDefault:getInstance():setBoolForKey("TASK_TIPS_ON", true)
		cc.UserDefault:getInstance():setStringForKey("Guide_Fake", "")
		cc.UserDefault:getInstance():setStringForKey("Equp_Guide", "")
		
		--请求创建新号做下标记
		GlobalDataCtr.setGreenServerCache(self.greenType == GREEN_SERVER)
		CCUserDefault:sharedUserDefault():setIntegerForKey("new_account_green", self.greenType)
		cc.UserDefault:getInstance():flush()
		
		CCDeviceForLua:call("cancelNotice", -1)

		GameController:call("reloadGame")
    end

	local function exit ()
        GameController:call("quitGame")
    end

	local function _onshowNewGameYesNo()
		local dialog = YesNoDialog:call("show", getLang("163015"), cc.CallFunc:create(_beginNewgame))
    	dialog:call("showCancelButton")
		dialog:call("setYesButtonTitle", getLang("105260"))
		dialog:call("setNoButtonTitle", getLang("105690"))
	end

    YesNoDialog:call("showYesNoFun",getLang("671899"), cc.CallFunc:create(exit),getLang("E100089"), cc.CallFunc:create(_onshowNewGameYesNo), getLang("105263"))
end

function guiCommonLocal.postHostpitalEffect(ref)
	if not ref then return end
	local total = ref:valueForKey("total"):intValue()
	CatchErrorController.getInstance():postHostpitalEffect(total)
end

function guiCommonLocal.openMarchFormationSaveView(ref)
	local view = Drequire('game.CommonPopup.MarchFormationSaveView'):create()
	PopupViewController:addPopupView(view)
end

function guiCommonLocal.addRoleInfoAbilityInfoNode(dict)
	local param = {
		parent = dict:objectForKey("parent"),
		m_info = dict:objectForKey("m_info"),
	}
	Drequire("game.RoleInfo.RoleInfoAbilityInfoNode"):create(param)
end

function guiCommonLocal.addEquipmentBagViewFilterNode(dict)
	local param = {
		parent = dict:objectForKey("parent")
	}
	Drequire("game.equipment.gem.EquipmentBagViewFilterNode"):create(param)
end

function guiCommonLocal.plotPlayOverScript(dict)
	CCSafeNotificationCenter:postNotification("plotPlayOverScript")
end

function guiCommonLocal.showPlotNewUi(dict)
	local plotId = dict:valueForKey("dialogs"):getCString()
	local view =  Drequire("game.VisualStorySystem.PlotNewUiView"):create(plotId)
	dict:setObject(view, "node")
end
function guiCommonLocal.arrowOverScript(dict)
	CCSafeNotificationCenter:postNotification("arrowOverScript")
end

function guiCommonLocal.areaOverScript(dict)
	CCSafeNotificationCenter:postNotification("areaOverScript")
end

function guiCommonLocal.showAllUINamesScript(dict)
	LuaScriptGuideController:getInstance().debugUINames = dict
	CCSafeNotificationCenter:postNotification("showAllUINamesDebug")
end

function guiCommonLocal.loginScriptArray(dict)
	LuaScriptGuideController:getInstance():setDataWithServer( dictToLuaTable(dict) )
end
------------------------------------------------------------------
-------- 在这里不断的增加处理函数吧 ----------------
------------------------------------------------------------------

-- 初始化数据
function guiCommonLocal.on_init_data(ref )
	MyPrint("on_init_data_")
	if ref == nil then
		return
	end
	
	initFunOnInClient()
	local dict = tolua.cast(ref, "CCDictionary")
	local dataConfig = nil
	if dict then
		dataConfig = dict:objectForKey("dataConfig")
		dataConfig = tolua.cast(dataConfig, "CCDictionary")
	end
	ImperialSceneLuaManager.getInstance():initData(dict, dataConfig)
	HeroManager.initHeroInfoFromXML()
	HeroManager.initHeroInfo(dict)
	HeroManager.initPrisonerInfo(dict)

	-- 魔法学院
	MagicManager.initMagicDataConfigData(dict, dataConfig)

	OneKeyBuffManager.initBuffDataConfigData(dataConfig)

	HighTechController.getInstance():initServerData(dict)
	HeroManager.initHeroDataConfigData(dict, dataConfig)
	
	--联盟累充
	RechargeLegendController:initRechargeLegendConfigData(dataConfig)
	RecallController.getInstance():initServerData(dict)

	local MirroSelectManager = require("game.mirro.MirroSelectManager")
	MirroSelectManager.initMirroConfig(dict, dataConfig)

	local UpdateAnnounceManager = require("game.updateAnnouncement.UpdateAnnounceManager")
	UpdateAnnounceManager.initConfig(dict)

	local AssociationManager = require("game.association.AssociationManager")
	AssociationManager.initAssoConfig(dict, dataConfig)
	
	require("game.manual.ManualManager"):initConfig(dataConfig)
	--荣耀6
	require("game.Glory6.Glory6Manager").initConfig(dict, dataConfig)

	NewbeeCastleController = require("game.activity.NewbeeCastle.NewbeeCastleController").new()

	NeutralLandManager.initData(dict, dataConfig)
	MergeServerManager.initData(dict, dataConfig)
	FortressController.getInstance():parseConfig(dataConfig)
	ArenaController.getInstance():initData(dict, dataConfig)
	require("game.resBattleNew.NewResBattleData"):parse(dataConfig)
	require("game.dailyActivity.DailyActivityManager").initConfig(dataConfig)
	require("game.dragonWorldCup.DragonWorldCupManager").initConfig()
	require("game.dragonWorldCup.S4.DragonWorldCupS4Controller"):initConfig(dict)

	DragonActiveSkillManager.getInstance():initData(dataConfig)
	GrowthFundController:initData(dict)	
	require("game.LiBao.NewGrowthFundController").getInstance():initData(dict)	
	GoldVowController:initData(dict)
	NewRecallController:initData(dict)
	require("game.CommonPopup.MonthFundView.MonthFundController").getInstance():initConfigData(dict)
	
	require("game.crossThrone.CrossThroneManager"):initConfig(dataConfig)
	require("game.crown.CrownManager").initConfig(dict)
	require("game.artillery.ArtilleryManager").initConfig(dict)
	require("game.allianceTerritory.civiMiracle.CiviMiracleManager").initConfig(dict)
	require("game.flower.FlowerController").getInstance():initData(dict)
	require("game.power.PowerCtrl").getInstance():updateNewPower(dict)

	-- 【awen】设置英雄图鉴item数据
	require("game.hero.NewUI_v2.HeroBuffManager"):initConfig(dataConfig)
	-- 【awen】设置士兵进阶item数据
	require("game.army.ArmyController"):initConfig(dict, dataConfig)
	-- 【awen】设置一键换装item数据
    QuickEquipmentController.getInstance():initConfig(dataConfig)
    require("game.QuickEquipment_v2020.QuickEquipmentController_v2020").getInstance():initConfig(dataConfig)
	-- 【Awen】技能面板item数据
	require("game.controller.NewActiveSkillController"):initConfig(dataConfig)
	-- 【Awen】英雄试炼扫荡
	require("game.hero.NewHeroClean.HeroTowerCleanController").getInstance():initConfig(dataConfig)
	-- 【Awen】领主死斗
	require("game.fightDeath.FightDeathController").getInstance():initConfig(dataConfig)
	-- 流亡者之塔
	require("game.revive2.ReviveController").getInstance():reqInfo(true)
	-- 建筑功能
	require("game.army.angel.AngelArmyController").getInstance():initConfig(dataConfig)

	local KingdomTeamInfo = dict:objectForKey("KingdomTeamInfo")
    if KingdomTeamInfo ~= nil then
    	KingdomTeamInfo = dictToLuaTable(KingdomTeamInfo)
        UiCompoentControoller.kingdomBattleTeam(KingdomTeamInfo)
    end
	UiCompoentControoller.initCampBattleTeam(dict)
    require("game.controller.ShareController").getInstance():initConfigData(dict)

	require("game.activity.FourthAnniversary.FourthAnniversaryBlessData").getInstance():initConfig(dataConfig)

	require("game.activity.MidAutumnFestival.MAFJadeRabbitController").getInstance():initConfigData(dataConfig)
	-- 银行理财数据
	require("game.Bank_new.BankController").getInstance():initDeposit(dict)
	--联盟标记
	require("game.WorldMapView.AllianceMark.AllianceMarkController").getInstance():initConfigData(dataConfig)
	-- 急速杀怪
	local killMonsterBuffInfo = dict:objectForKey("killMonsterBuffObj")
	if killMonsterBuffInfo ~= nil then
        CCSafeNotificationCenter:postNotification("MSG_kill_monster_buff", killMonsterBuffInfo)
	end
	COSDataController.getInstance():initConfigData(dict, dataConfig)
	--付费转服
	require("game.CommonPopup.ChangeServer.ChangeServerController").getInstance():initData(dict)

	UserSettingController.parseData(dict)
	require("game.NewWorldNeural.NewWorldNeuralController").getInstance():syncMsgShowFromLoginDict(dict)
	TournamentControllerInst:initData(dict)
	PinnacleControllerInst:initData(dict)
	require("game.PropaPopup.PropaPopupController").getInstance():initData(dict)
	--【Awen】首充配置
	require("game.WelfareIntegrate.firstCharge.FirstChargeController").getInstance():initConfig(dict)
	--个人运势
	require("game.Fortune.FortuneController").getInstance():initData(dict)
	--神之恩赐
	require("game.WelfareIntegrate.godGift.GodGiftController").getInstance():initData(dict)
    ---登陆同步活动 联盟宴会小红点数据
	local banquetLogin = dict:objectForKey("banquetLogin")
    if banquetLogin then
       local data = dictToLuaTable(banquetLogin)
       require("game.FestivalActivities.FestivalActivitiesBanquetController"):getInstance():setLoginData(data)
	end
	---登陆同步活动小红点
	local autumn_notice = dict:objectForKey("autumn_notice")
    if autumn_notice then
       local data = dictToLuaTable(autumn_notice)
       require("game.FestivalActivities.moonCakeDay.FestivalActMakeMoonCakeCtr"):getInstance():refreshRedpoint(data)
	end

	-- 名城开关
	local DarkCivilizationCtr = require('game.darkCivilization.DarkCivilizationCtr')
	DarkCivilizationCtr:getInstance():parseEntrance(dict)

	--怀旧服相关配置
	local greenServerObj = dict:objectForKey("greenServerObj")
	if greenServerObj then
		local data = dictToLuaTable(greenServerObj)
		GreenServerGlobalData:initConfigData(data)
	end	
	--阵法配置
	local FormationTrainCtr = require('game.formationTrain.FormationTrainCtr')
	FormationTrainCtr:getInstance():parseDataConfig(dataConfig)
	
	--世界争霸
	require("game.worldCraft.match.MatchController").getInstance():initData(dict)
	require("game.worldCraft.battle.WorldCraftController").getInstance():initData(dict)

	--骑士之剑
	require("game.swordOfKnight.SwordOfKnightController"):getInstance():parseServerConfig(dataConfig)

	-- 新服buff功能
	if CCCommonUtilsForLua:isFunOpenByKey("new_server_buff") then
		require("game.activity.NewServerBuff.NewServerBuffController").getInstance():reqDataToCreateIcon()
	end
    ---登陆同步王者归来是否是新服
    local luckyReturnNewServer = dict:objectForKey("luckyReturnNewServer")
	if luckyReturnNewServer then
		local data = dictToLuaTable(luckyReturnNewServer)
		ToNewServerController.getInstance().getInstance():refreshNewServer(data)
    end
    
    -- 停服公告
    local stopServerNoticeInfo = dict:objectForKey("stopServerNoticeInfo")
    if stopServerNoticeInfo then
        require("game.CommonPopup.ServerStopNoticeController").getInstance():receiveNotice(dictToLuaTable(stopServerNoticeInfo))
    end

    -- 新手增益
    require("game.CommonPopup.ItemStatusController_v2021").getInstance():initConfig(dataConfig)
	
	-- h5校验码
	local h5_login_check = dict:objectForKey("h5_login_check")
	if h5_login_check then
		require("game.activity.web.WebActivityManager").getInstance():setParams(dict:valueForKey("h5_login_check"):getCString())
	end

	-- 英雄信物
	HeroBadgeController:getInstance():parseServerConfig(dict)

	-- 永夜城
	NightCityController.getInstance():initData(dict)

	-- 永夜英雄领取
	require('game.NightCity.control.NCHeroGetController'):getInstance():parseServerData(dict)
    require('game.NightCity.nightPet.NCPetGuide.NCPetGuideCtl').getInstance():parseServerData(dict)

	-- 贤者赐福活动
	require('game.HighTech.SagaBless.SagaBlessController'):getInstance():parseServerData(dict)
    --外来文明
	ForeignCiviTechController:initServerData(dict)
    --伊欧德来袭活动 大事件开启
    local yieldBossEvent = dict:objectForKey("yieldBossEvent")
    if yieldBossEvent then
       local guideId = dict:valueForKey("yieldBossEvent"):getCString()
       if guideId ~= "" then
          require("game.activity.BossAttack.BossAttackCtl").getInstance():setStartGuide(guideId)
       end
    end

	-- 回归服
	if dict:objectForKey("inRegressionServer") then
		GlobalDataCtr.setRegressionServerCache( dict:valueForKey("inRegressionServer"):getCString()  == "1")
	end

	--回归服 转入开启时间
	if dict:objectForKey("enterStartTime") then
		local time = dict:valueForKey("enterStartTime"):getCString()
		require("game.activity.backserver.invite.BackServerInviteController").getInstance().enterStartTime = tonumber(dict:valueForKey("enterStartTime"):getCString())/1000
	end

	--回归服活动，回归服的回归了礼物活动
	if dict:valueForKey("regressionServerId"):getCString() ~= "" then 
		local regressionServerId = dict:valueForKey("regressionServerId"):getCString()
		local regressionRewardId = dict:valueForKey("regressionRewardId"):getCString()
		require("game.activity.backserver.gift.BackServerGiftController").getInstance():setData(regressionServerId, regressionRewardId)
	end
	
	require("game.NewWorld.FactionController").getInstance():initData(dict)

	GlobalDataCtr.initConfigData(dict, dataConfig)
    require("game.activity.ReturnAct.ReturnActCtl").getInstance():handleLoginData(dict)
	require("game.seaWar.SW_Controller").getInstance():initData(dict)

	TutorialBossController:getInstance():parseServerConfig(dict)
	FireEagleBossController:getInstance():parseServerConfig(dict)
    local pveEvent = dict:objectForKey("pveEvent")
    if pveEvent then
       local pveEventTbl = dictToLuaTable(pveEvent)
       require("game.PVE2023.PVEExplore.PVEExploreCtl").getInstance():pushPVEExploreResult(pveEventTbl)
    end
	local pveMeditationReward = dict:objectForKey("pveMeditationReward")
	if pveMeditationReward then
		local tbl = dictToLuaTable(pveMeditationReward)
		PVEDataCtl:updatePVEReward(tbl)
	end
	local openSize = dict:objectForKey("openSize")
	if openSize then
		PVEDataCtl:setOpenSize(dict:valueForKey('openSize'):intValue())
	end
	ActivityConditionSystem:getInstance():parseActivityData(dict)

	--新赐福相关
	if dict:objectForKey("inSageActi") and dict:objectForKey("inAncestorActi") then
		local ActCtl = require("game.civilization.BlessingNew.ActivityBlessingCtl").getInstance()
		ActCtl:parseActivityData(dict)
	end

	-- 活动预告数据
	if dict:objectForKey("activity_preview") then
		local previewData = dict:objectForKey("activity_preview")
		local data = dictToLuaTable(previewData)
		local ActivityPreviewController = require("game.activity.ActivityPreview.ActivityPreviewController").getInstance()
		ActivityPreviewController:pushPreviewTimeData(data)
	end

	-- 荣耀之路数据
	if dict:objectForKey("SingleHonorWay") then
		local activityData = dict:objectForKey("SingleHonorWay")
		local data = dictToLuaTable(activityData)
		local HonorRoadController = require("game.activity.HonorRoad.HonorRoadController").getInstance()
		HonorRoadController:getActOpenData(data)
	end

	if dict:objectForKey("achievementTaskOpen") then
 		local achievementTaskOpen = dict:objectForKey("achievementTaskOpen")
		local data = dict:valueForKey("achievementTaskOpen"):getCString()
		local AchievementTaskController = require("game.WelfareIntegrate.AchievementTask2026.AchievementTaskController").getInstance()
		AchievementTaskController:setActOpenStatus(data)
	end
end

function guiCommonLocal.on_init_preEnterGame_data( ... )
	MyPrint("on_init_preEnterGame_data")

	NpcController.getInstance():initNpcDyResource()
	ToolController:call("getInstance"):initInLua()
end

function guiCommonLocal.on_ImperialScene_init( ref )
	-- MyPrint("on_ImperialScene_init")
	if ref == nil then
		return
	end
	-- local scene = tolua.cast(ref, "ImperialScene")
	ref:initInLua()
end

function guiCommonLocal.on_show_avatar_ground(dict)
	if nil == dict then
		return
	end

	local name = dict:valueForKey("name"):getCString()
	MyPrint("on_show_avatar_ground", name)
	local ret = false
	-- if CCCommonUtilsForLua:call("isTmpZipFileExist",name) == false 
	-- 	and cc.FileUtils:getInstance():isFileExist(cc.FileUtils:getInstance():getWritablePath() .. "lua/" .. string.format(name) .. "/avatarGroundPlus.lua") == true
	-- 	then
	-- 	require (string.format(name) .. ".avatarGroundPlus")
	-- 	if nil ~= avatarGround and nil ~= avatarGround[name] and nil ~= avatarGround[name].create then
	-- 		ret = avatarGround[name]:create()
	-- 	end
	-- end

	ret = Drequire("game.ImperialScene.AvatarGround"):create(name)

	dict:setObject(CCBool:create(ret), "ret")

	return
end

function guiCommonLocal.on_int_UIComponent_in_lua( ui )
	MyPrint("on_int_UIComponent_in_lua")
	if nil == ui then
		return
	end
	if nil == ui.initInLua then
		return
	end

	ui:initInLua()
end

function guiCommonLocal.on_UI_monster_pro_touched(monsterPro)
	if nil == monsterPro then
		return
	end
	if nil == monsterPro.onTouched then
		return
	end
	monsterPro:onTouched()
end

function guiCommonLocal.on_world_createCity( info )
	if nil == info then
		return
	end
	local scene = WorldMapView:call("instance")
	if nil == scene then
		return
	end
	scene:createCityInLua(info)
end
function guiCommonLocal.on_holyworld_createCity( info )
	if nil == info then
		return
	end
	local scene = HolyLandMapView:call("instance")
	if nil == scene then
		return
	end
	scene:createCityInLua(info)
end

function guiCommonLocal.on_holyworld_enter(info)
	HolyLandController:getInstance():getCmdManager():reqStageData(0)
end

function guiCommonLocal.on_world_releaseCity( info )
	if nil == info then
		return
	end
	local scene = WorldMapView:call("instance")
	if nil == scene then
		return
	end
	scene:releaseCityInLua(info)
end

function guiCommonLocal.on_set_lua_debug_flag( data )
	if nil ~= data["debug"] then
		LUA_DEBUG = data["debug"]
	end
end

function guiCommonLocal.on_end_CD_queue( dict )
	MyPrint("on_end_CD_queue")

	QueueController:call("getInstance"):endCDQueue(dict)
end

function guiCommonLocal.on_end_finish_queue( dict )
	MyPrint("on_end_finish_queue")

	QueueController:call("getInstance"):endFinishQueue(dict)
end

function guiCommonLocal.on_end_cancel_queue( dict )
	MyPrint("on_end_cancel_queue")

	QueueController:call("getInstance"):endCancelQueue(dict)
end

function guiCommonLocal.on_open_HighTechBookView( ... )
	-- myRequire("game.MergeServer.MergeServerView")
	-- local view = MergeServerView:create()
	-- PopupViewController:call("addPopupInView", view)

	MyPrint("on_open_HighTechBookView")
	local HighTechBookView = Drequire("game.HighTech.HighTechView")
	local view = HighTechBookView.create()
	PopupViewController:call("addPopupInView", view)
end

function guiCommonLocal.on_retUseTool( dict )
	CCSafeNotificationCenter:postNotification("msg.use.tool", dict)
	local ctl = require("game.SkyCity.Bag.SkyCityBagController").getInstance()
	ctl:tryPlayBoxAnim(dict)
end

function guiCommonLocal.on_open_ActivityUI( data )
	if nil == data then
		return
	end

	local id = data["id"]
	if id == nil or "" == id then
		return
	end

	ActivityController.getInstance():openActUI(id)
end

function guiCommonLocal.on_get_act_monster_pro(dict)
	if nil == dict then
		return
	end

	dict:setObject(CCString:create(tostring(LuaActivityController.getInstance().actValue)), "nowCnt")
	dict:setObject(CCString:create(tostring(LuaActivityController.getInstance().actMaxValue)), "totalCnt")
	
end



function guiCommonLocal.on_getUsePower( dict )
	MyPrint("on_getUsePower")
end

function guiCommonLocal.on_check_isRecallOpen( dict )
	if nil == dict then
		return false
	end
	local b = RecallController.getInstance():isRecallOpen()
	dict:setObject(CCBool:create(b), "open")
	return true
end

function guiCommonLocal.on_check_isShouldShowRecallPop( dict )
	if nil == dict then
		return false
	end

	local b = RecallController.getInstance():isCanRwdToday() 
	dict:setObject(CCBool:create(b), "show")
	return true
end

function guiCommonLocal.on_open_RecallView( ... )
	MyPrint("on_open_RecallView")

	local obj = ActivityController:call("getActObj", "57150")
	local rate = 1
	if nil ~= obj then
		rate = math.random(0, 1)
	end
	MyPrint("rate::::", rate)
	local mainCityLv = FunBuildController:call("getMainCityLv")
	if mainCityLv < 16 then
		rate = 1
	end
	if rate > 0.5 then
		require("game.recall.RecallView")
		local view = RecallView.create()
		PopupViewController:call("addPopupView", view)
	else
		ActivityController.getInstance():shouActUIById("57150")
	end
end

function guiCommonLocal.on_open_ProtectorPlaceNoticeView( data )
	MyPrint("on_open_ProtectorPlaceNoticeView")
	local id = data["defensorId"]
	local index = data["index"]
	local itemId = data["itemId"]

	if 1 == LUA_DEBUG then
		package.loaded["game.protector.ProtectorPlaceNoticeView"] = nil
	end
	require("game.protector.ProtectorPlaceNoticeView")
	PopupViewController:call("addPopupView", ProtectorPlaceNoticeView.create(id, index, itemId))
end

function guiCommonLocal.on_createDefensorBounder( dict )
	if nil == dict then
		return
	end
	local range = dict:objectForKey("range"):getValue()

	if 1 == LUA_DEBUG then
		package.loaded["game.protector.ProtectorWorldItems"] = nil
	end
	require("game.protector.ProtectorWorldItems")
	local node = ProtectorRange.new(range)
	dict:setObject(node, "rangeNode")
end

function guiCommonLocal.on_lua_cmd_back( dict )
	-- MyPrint("on_lua_cmd_back")
	LuaCmdController.getInstance():onGetCmdBack(dict)
end

function guiCommonLocal.onOpen_ItemGetMethodView(dict)
	if dict == nil then
		return false
	end
	dump(dict, "onOpen_ItemGetMethodView")
	local itemId = tostring(dict.itemId)
	local ItemGetMethodView = Drequire("game.CommonPopup.ItemGetMethodView")
	local view = ItemGetMethodView:create(itemId)
	PopupViewController:call("addPopupView", view)
end

function guiCommonLocal.push_ScriptGuide(dict)
	if dict == nil then
		return false
	end
	local event = tostring(dict.event)
	local softGuide = dict.softGuide == true or dict.softGuide == "1" or dict.softGuide == 1
	LuaScriptGuideController:getInstance():push(event, softGuide)
end



function guiCommonLocal.register_ScriptGuideDynamicData(dict)
	if dict == nil then
		return false
	end
	local key = tostring(dict.key)
	if key == "" then
		return false
	end
	local value = dict.value
	if type(value) == "string" then
		value = tonumber(value) or value
	end
	
	local dataMgr = LuaScriptGuideController:getInstance().sys.dataPoolMgr
	-- C++ 统一入口只传值，包成 closure 供 getDynamicData 调用
	dataMgr:registerDynamicDataHool(key, "C++:" .. key, function() return value end)
	return true
end

function guiCommonLocal.guideSoftAbortScript(dict)
	CCSafeNotificationCenter:postNotification("guideSoftAbortScript")
end

function guiCommonLocal.onOpen_UpdateAnnounceView(dict)
	if dict == nil then
		return false
	end
	local UpdateAnnounceManager = require("game.updateAnnouncement.UpdateAnnounceManager")
	if UpdateAnnounceManager.haveUnshowAnnounce(dict) == false then
		return false
	end
	
	local lua_path = "game.updateAnnouncement.UpdateAnnounceView"
	package.loaded[lua_path] = nil
	require(lua_path)
	local view = UpdateAnnounceView:create(dict)
	PopupViewController:call("addPopupView", view)
end

function guiCommonLocal.on_open_armed_item_shop_enter_view( ... )
	local view = myRequire("game.MilitaryRank.ArmedItemsShopEnterView").create()
	PopupViewController:call("addPopupInView", view)
end

function guiCommonLocal.onOpen_CommonChangeNameView(dict)
	if dict == nil then
		return false
	end

	local lua_path = "game.CommonPopup.CommonChangeNameView"
	package.loaded[lua_path] = nil
	require(lua_path)
	local view = CommonChangeNameView:create(dict)
	PopupViewController:call("addPopupView", view)
end

function guiCommonLocal.onOpen_NewPlayerSignInRewardView()
	local lua_path = "game.CommonPopup.NewPlayerSignInRewardView"
	package.loaded[lua_path] = nil
	require(lua_path)
	local view = NewPlayerSignInRewardView:create()
	PopupViewController:call("addPopupInView", view)
end

function guiCommonLocal.onOpen_NeutralLandMinimapIntroView()
	local lua_path = "game.NeutralLand.NeutralLandMinimapIntroView"
	package.loaded[lua_path] = nil
	require(lua_path)
	local view = NeutralLandMinimapIntroView:create()
	PopupViewController:call("addPopupView", view)
end

function guiCommonLocal.onOpen_FindResTileView()
	local lua_path = "game.WorldMapView.FindResTileViewV4_41"
	local FindResTileView = Drequire(lua_path)
	local view = FindResTileView:create()
	PopupViewController:call("addPopupView", view)
end

function guiCommonLocal.onOpen_TipsWithPicView(dict)
	if dict == nil then
		return false
	end

	local lua_path = "game.WorldMapView.TipsWithPicView"
	package.loaded[lua_path] = nil
	require(lua_path)
	local vType = tostring(dict.type)
	local view = TipsWithPicView:create(vType)
	PopupViewController:call("addPopupView", view)
end

function guiCommonLocal.onOpen_OccupyMailPopupView(dict)
	local lua_path = "game.Mail.OccupyMailPopupView"
	package.loaded[lua_path] = nil
	local mailUid = dict:objectForKey("mailUid")
	mailUid = tolua.cast(mailUid, "CCString")
	mailUid = mailUid:getCString()
	local view = require(lua_path):create(mailUid)
	if nil ~= view then
		dict:setObject(view, "view")
	end
end

function guiCommonLocal.on_getFortressStageName( dict )
	if nil == dict then
		return
	end
	local stage = dict:valueForKey("stage"):intValue()
	require("game.fortress.FortressController")
	local name = FortressController.getInstance():getFortressStageName(stage)
	dict:setObject(CCString:create(name), "name")
	return
end

function guiCommonLocal.on_open_jubaoview( data )
	local uid = ""
	local name = ""
	if nil ~= data then
		uid = data.uid
		name = data.name
	end
	local view = myRequire("game.setting.ReportCheatingView").create(name, uid)
	PopupViewController:call("addPopupView", view)
end

function guiCommonLocal.open_InnerCityiew(data)
	local uid = data.uid
	local view = Drequire("game.SkyCity.InnerCity.SkyInnerCityView"):create(1, uid)
	PopupViewController:addPopupInView(view)
end

function guiCommonLocal.on_open_NDaysView( ... )
	local view = myRequire("game.activity.ndays.NDaysQuestView").create()
	PopupViewController:call("addPopupInView", view)
end

function guiCommonLocal.on_isInNewThroneBattle( dict )
	if nil == dict then
		return
	end
	require("game.fortress.FortressController")
	local stage = FortressController.getInstance():getCurStage()
	if stage == 8 then
		dict:setObject(CCString:create("1"), "ret")
	else
		dict:setObject(CCString:create("0"), "ret")
	end
	return
end

function guiCommonLocal.on_canJoinWKActivity( dict )
	if nil == dict then
		return 
	end
	if FortressController.getInstance():canJoinWKActivity() then
		dict:setObject(CCString:create("1"), "ret")
	else
		dict:setObject(CCString:create("0"), "ret")
	end
	return
end

function guiCommonLocal.on_open_UseSkillPopUpView( open_page )
	MyPrint("on_open_UseSkillPopUpView")
	-- local view = myRequire("game.general.UseSkillPopUpView").create()
	-- PopupViewController:call("addPopupView", view)
	local view = nil
	if CCCommonUtilsForLua:isFunOpenByKey("new_activeskill_panel_switch") then
		if open_page then
			open_page = tolua.cast(open_page, "CCString"):getCString()
			view = myRequire("game.CommonPopup.NewActiveSkillView").create({open_page = open_page})
		else
			view = myRequire("game.CommonPopup.NewActiveSkillView").create()
		end
	else
		view = myRequire("game.CommonPopup.ActiveSkillView").create()
	end
	PopupViewController:call("addPopupView", view)
end

function guiCommonLocal.on_getHealEff( dict )
	if nil == dict then
		return 
	end
	local eff = FortressController.getInstance().m_healEff
	dict:setObject(CCString:create(tostring(eff)), "ret")
	return
end

function guiCommonLocal.on_getMaxAllot( dict )
	if nil == dict then
		return 
	end
	local max = FortressController.getInstance().m_maxAllot
	dict:setObject(CCString:create(tostring(max)), "ret")
	return
end

function guiCommonLocal.on_getOpenLevel( dict )
	if nil == dict then
		return
	end
	local level = FortressController.getInstance().openLevel
	dict:setObject(CCString:create(tostring(level)), "ret")
	return
end

function guiCommonLocal.on_open_FortressSellView( dict )
	local stage = FortressController.getInstance():getCurStage()
	if stage <= 2 then
		myRequire("game.CommonPopup.ActivityViewPlus")
		local view = ActivityViewPlus.create("57155")
		PopupViewController:call("addPopupView", view)
	else
		local view = myRequire("game.fortress.FortressSellView").create()
		PopupViewController:call("addPopupInView", view)
	end
end

function guiCommonLocal.onOpen_ExploreMailPopupView(dict)
	local lua_path = "game.Mail.ExploreMailPopupView"
	package.loaded[lua_path] = nil
	local mailUid = dict:objectForKey("mailUid")
	mailUid = tolua.cast(mailUid, "CCString")
	mailUid = mailUid:getCString()
	local view = require(lua_path):create(mailUid)
	if nil ~= view then
		dict:setObject(view, "view")
	end
end

function guiCommonLocal.on_get_res_new_battle_point( dict )
	if nil == dict then
		return
	end
	local obj = ActivityController:call("getActObj", "57158")
	if nil == obj then
		return
	end
	local point = obj.centerPoint
	dict:setObject(CCString:create(tostring(point)), "point")
end

function guiCommonLocal.onOpen_AnnounceMailPopupView(dict)
	local lua_path = "game.Mail.AnnounceMailPopupView"
	package.loaded[lua_path] = nil
	local mailUid = dict:objectForKey("mailUid")
	mailUid = tolua.cast(mailUid, "CCString")
	mailUid = mailUid:getCString()
	local view = require(lua_path):create(mailUid)
	if nil ~= view then
		dict:setObject(view, "view")
	end
end

function guiCommonLocal.onOpen_DetectMailPopupView(dict)
	local lua_path = "game.Mail.DetectMailPopupView"
	--package.loaded[lua_path] = nil
	local mailUid = dict:objectForKey("mailUid")
	mailUid = tolua.cast(mailUid, "CCString")
	mailUid = mailUid:getCString()
	local view = Drequire(lua_path):create(mailUid)
	if nil ~= view then
		dict:setObject(view, "view")
	end
end

function guiCommonLocal.onOpen_CivFortressRobMailPopupView(dict)
   local lua_path = "game.Mail.CivFortressRobMailPopupView"
    --package.loaded[lua_path] = nil
    local mailUid = dict:objectForKey("mailUid")
    mailUid = tolua.cast(mailUid, "CCString")
    mailUid = mailUid:getCString()
    dump(mailUid,"Drequire(lua_path):create(mailUid)0000")
    local view = Drequire(lua_path):create(mailUid)
    dump(view,"Drequire(lua_path):create(mailUid)")
    if nil ~= view then
       dict:setObject(view, "view")
    end
end

function guiCommonLocal.on_getSystemShowContent(dict)
	if nil == dict then
		return
	end
	local showContent = dict:objectForKey("showContent")
	showContent = tolua.cast(showContent, "CCString")
    showContent = showContent:getCString()

	local tmpVec = string.split(showContent, "|")
	local showContentStr = _lang(showContent)

	if string.find(showContent, "133099|") then
		local name = HeiqishiNewSkinController:call("getInstance"):call("getActName")
        showContentStr = getLang(tmpVec[1],name,tmpVec[2],name,name,name)
	end
	local pos1, pos2 = string.find(showContent, "182252|")
	if pos1 then
        showContentStr = _lang(tmpVec[1])
		local len = string.len(showContent)
    	local rewardId = string.sub(showContent, pos2+1, len)
		dict:setObject(CCString:create(rewardId), "rewardIdStr")
	end
	if string.find(showContent, "53002665|") then
		local HeiqishiCtl = require("game.activity.Heiqishi.HeiqishiCtl").getInstance()
		if tmpVec[4] then
			local str = HeiqishiCtl:getDifficultStrByNum(tmpVec[4])
			tmpVec[4] = str
			local newContents = table.concat(tmpVec,"|")
			showContentStr = _lang(newContents)
			dict:setObject(CCString:create(newContents), "updContents")
		end
	end

	dict:setObject(CCString:create(showContentStr), "showContentStr")
	return
end

function guiCommonLocal.onOpen_InnerSettingView()
	local lua_path = "game.setting.InnerSettingView"
	-- package.loaded[lua_path] = nil
	local view = Drequire(lua_path):create()
	PopupViewController:call("addPopupInView", view)
end

function guiCommonLocal.onOpen_DragonList_New(dict)
    local view = Drequire("game.NewDragon.NewDragon_V2.DragonListNewView"):create()
	PopupViewController:call("addPopupInView", view)
end

function guiCommonLocal.onOpen_DragonPreview_New(dict)
	local DragonPreview_New = Drequire("game.NewDragon.DragonPreview_New")
	local view = DragonPreview_New:create(dict)
	PopupViewController:call("addPopupInView", view)
end

function guiCommonLocal.open_BattleView(dict)
	local view = Drequire("game.CommonPopup.BattleView"):create(dict)
	if view ~= nil then
		PopupViewController:call("addPopupInView", view)
	end
end

-- 添加军事能力节点
function guiCommonLocal.addRoleMilitaryInfoNode(dict)
	local node = dict:objectForKey("node")
	local size = node:getContentSize()
	dump(size, "addRoleMilitaryInfoNode")
	local view = Drequire("game.RoleInfo.RoleMilitaryInfoView"):create(size)
	--view:setPosition(cc.p(size.width/2,size.height/2))
	node:addChild(view)
end

-- 打开行军线菜单
function guiCommonLocal.onOpen_WorldMarchLineTileView(dict)
	if dict == nil then
		return false
	end

	-- 通过 WorldMapView addPopupView6 添加
	Drequire("game.WorldMapView.WorldMarchLineTileView"):create(dict.marchUuid, cc.p(dict.clickPointX, dict.clickPointY))
end

function guiCommonLocal.onQuickUseGoodsView(dict)
	if dict == nil then
		return false
	end

	local playerUid = dict.playerUid
	local callback = function(playerUid, itemId)
		local info = ToolController:call("getToolInfoByIdForLua", itemId)
		WorldController:call("sendAllianceShieldCommand", playerUid, tostring(info:getProperty("uuid")))
	end
	local view = Drequire("game.CommonPopup.QuickUseGoodsView"):create(playerUid, callback)
	if view ~= nil then
		PopupViewController:call("addPopupView", view)
	end
end

function guiCommonLocal.onOpen_PushSettingView()
	local view = Drequire("game.setting.PushSettingView"):create()
	PopupViewController:call("addPopupInView", view)
end

function guiCommonLocal.onChangeFlagByRegCountryCOK(dict)
	if dict == nil then
		return 
	end

	local bannerObj = dict:objectForKey("banner")
    bannerObj = tolua.cast(bannerObj, "CCString")
	local newBanner = CCCommonUtilsForLua:changeFlagByRegCountryCOK(bannerObj:getCString())
	dict:setObject(CCString:create(newBanner), "newBanner")
end

function guiCommonLocal.onLuaXmlEvent()
	luaXmlController:updateLuaPath()
end

function guiCommonLocal.openBuildUpgradeViewLua(dict)
	local data = dictToLuaTable(dict)
	local buildKey = data.buildId

	if CCCommonUtilsForLua:isFunOpenByKey("building_opt_upgrade") then
        local params = {buildId=buildKey}
        local view = Drequire("game.building.BuildUpgradeViewLua"):create(params)
        PopupViewController:addPopupInView(view)
    else
        local dict = CCDictionary:create()
        dict:setObject(CCString:create("BuildUpgradeView"), "name")
        dict:setObject(CCString:create(tostring(buildKey)), "buildId")
        LuaController:call("openPopViewInLua", dict)
    end
end

function guiCommonLocal.on_open_BuildMoreInfoViewLua(dict)
	local data = dictToLuaTable(dict)
	local params = {buildId=data.buildId}
	local view = Drequire("game.building.BuildMoreInfoViewLua"):create(params)
	PopupViewController:addPopupView(view)
end

function guiCommonLocal.checkLuaFunBuildNode(dict)
	NCFunBuildController:getInstance():dealFunBuildDetailNode(dict)
end

function guiCommonLocal.onTimeGainExplainEvent(dict, newKey)
	local timeGainExplainCtrl = require("game.gainExplain.TimeGainExplainController").getInstance()
	timeGainExplainCtrl:fireEvent(newKey, dict)
end

-- 国王礼包
function guiCommonLocal.onOpenKingGiftView(params)
    local m_serverId = params and params.m_serverId or nil
    local view = Drequire("game.King.KingsGiftView"):create(m_serverId)
    PopupViewController:addPopupInView(view)
end

-- 纷争战场C接口
function guiCommonLocal.onFireFactionEvent(dict, newKey)
	local factionCtrl = require("game.NewWorld.FactionController").getInstance()
	factionCtrl:fireEvent(newKey, dict)
end

-- 联盟新玩法邮件
function guiCommonLocal.onAllianceMethodEvent(dict, newKey)
	local TerritoryBuildController = require('game.AlliancePlayMethod.buildingCtl.TerritoryMailController')
	TerritoryBuildController:fireEventRef(newKey,dict)
end

-- pve装备 统一处理c调用
function guiCommonLocal.onFirePveEquipment(dict, newKey)
	local equipCommond = PveEquipmentMgr.getInstance():getEquipCommod()
	equipCommond:fireEvent(newKey, dict)
end

function guiCommonLocal.onSkyCityEvent(dict, newKey)
	if newKey == "checkDecorationId" then
		local id = dict:valueForKey("id"):getCString()
		local config = luaXmlController:getGroupByKey("luaxml_sky_city_decoration")
		if config[id] ~= nil then
			dict:setObject(CCBool:create(true), "isDecoration")
		else
			dict:setObject(CCBool:create(false), "isDecoration")
		end
	end
end

-- luaXmlController 统一处理c调用
function guiCommonLocal.onFireLuaXml(dict, newKey)
    luaXmlController:fireEvent(newKey, dict)
end

function guiCommonLocal.openLiveVideoConfirmView()
	local key = "Live_Video" .. GlobalDataCtr.getUuid()
	local isShow = cc.UserDefault:getInstance():getStringForKey(key, "")
	local function callback()
		CCCommonUtilsForLua:call("startiOS10NativeLive")
	end
	if string.isNilOrEmpty(isShow) then
		local params = {strTip = getLang('52247077'), 
		strCheckIsNotShowToday = key,
		onOkChkCallback = callback}
		local view = Drequire("game.activity.GoldDigTreasure.GoldDigTreasureConfirm"):create(params)
		view.ui.m_btnCancel:setVisible(false)
		view.ui.m_btnOK:setPositionX(0)
		view.ui.m_shareLab:setString(getLang('52247078'))
		view.ui.m_finishShareNode:setPositionX(150)
		view.ui.m_labelContent:setPositionY(250)
		PopupViewController:addPopupView(view)
	else
		callback()
	end	
end

function guiCommonLocal.createWorldBossNode(dict)
	Drequire('game.activity.TutorialBoss.IFWorldBossNode')
	AddWorldBossNode(dict)
end
function guiCommonLocal.push_allianceResLine(dict) --联盟协议
	local infoArr  = arrayToLuaTable(dict)
	local  ATLCtl = require("game.AlliancePlayMethod.AllianceTransportLineManager").getInstance()
	ATLCtl:cleanAndCreateLine(infoArr)
	
end 
function guiCommonLocal.moveplayerSelf(dict)

	-- if isCrossServerNow() then return end
	-- if CCCommonUtilsForLua:isFunOpenByKey("nine_firework") == false then return end
	if dict.type == "0" then 
		local palyerSelfSpineKey =  "palyerSelfSpineKey_"..dict.index
		local world = WorldMapView:call("instance")
		local spine = world:call("getCityBatchNode"):removeChildByName(palyerSelfSpineKey)
	end 
	
	
end 
function guiCommonLocal.createPlayerSelf(dict) --联盟协议
	         

		if CCCommonUtilsForLua:isFunOpenByKey("nine_firework") == false then return end
	    
		local isView =  cc.UserDefault:getInstance():getBoolForKey("OFF_FIREWORKS", false)
		if   isView  then return end 

		local world = WorldMapView:call("instance")
		local cityNode =  world:call("getCityBatchNode"):getChildByName("city_"..dict.cityIndex)
        
		local palyerSelfSpineKey =  "palyerSelfSpineKey"
			 
		if cityNode then 
			cityNode:removeChildByName(palyerSelfSpineKey)
			local pos = WorldController:call("getPointByIndex", tonumber(dict.cityIndex))
			local curP = WorldController:call("getViewPointByTilePoint", pos)

			local rootPath = CCFileUtils:sharedFileUtils():getWritablePath() .. "dresource/"
			local json = rootPath .. "sk_9thFireworks.json"
			local atlas = rootPath .. "sk_9thFireworks.atlas"	
			if cc.FileUtils:getInstance():isFileExist(atlas) and cc.FileUtils:getInstance():isFileExist(json) then
				local animationObj = IFSkeletonAnimation:call("create", json, atlas)		
				animationObj:setAnimation(0, "animation", true)
			--	animationObj:setScale(5)
				animationObj:setName(palyerSelfSpineKey)
				animationObj:setPosition(ccp(curP.x,curP.y + 300))
			--	world:call("getCityBatchNode"):addChild(animationObj,tonumber(dict.cityIndex))
				cityNode:addChild(animationObj,1000)
			end	
		end 

end 

--新手村 打开大地图
function guiCommonLocal.openBeginnerStoryMap()
	dump("打开大地图")
	BeginnerStoryMgr:openMap()
end

function guiCommonLocal.open_BeginnerStoryAlliance()
	dump("打开假联盟")
	BeginnerStoryMgr:openAlliance()
end

function guiCommonLocal.open_BeginnerStoryChat()
	BeginnerStoryMgr:open_BeginnerStoryChat()
end

function guiCommonLocal.open_BeginnerStoryMail()
	BeginnerStoryMgr:open_BeginnerStoryMail()
end

function guiCommonLocal.open_BeginnerStoryDaily()
	BeginnerStoryMgr:open_BeginnerStoryDaily()
end

function guiCommonLocal.open_BeginnerStoryBag()
	BeginnerStoryMgr:open_BeginnerStoryBag()
end

function guiCommonLocal.checkBuildingCanShowMenu(dict)
	BeginnerStoryMgr:checkBuildingCanShowMenu(dict)
end

function guiCommonLocal.BeginnerStory_DoActionComplate(dict)
	if dict == nil then
		BeginnerStoryMgr:DoActionComplate()
		return 
	end

	local buildingId = dict:objectForKey("buildingId")
    buildingId = tolua.cast(buildingId, "CCString")
	buildingId = buildingId:getCString()
	BeginnerStoryMgr:DoActionComplate(buildingId)
end

function guiCommonLocal.BeginnerStory_DoAction(dict)
	if dict == nil then
		BeginnerStoryMgr:DoActionComplate()
		return 
	end

	local targetIndex = dict:objectForKey("targetIndex")
    targetIndex = tolua.cast(targetIndex, "CCInteger")
	targetIndex = targetIndex:getValue()

	local typeValue = dict:objectForKey("type")
	typeValue = tolua.cast(typeValue, "CCInteger")
	typeValue = typeValue:getValue()

	BeginnerStoryMgr:doAction(typeValue, targetIndex)
end

function guiCommonLocal.BeginnerStory_GotoCity(dict)
	BeginnerStoryMgr:checkGotoCity(dict)
end

function guiCommonLocal.BeginnerStory_GotoWorld(dict)
	BeginnerStoryMgr:checkGotoWorld(dict)
end

-- 战力验证C接口
function guiCommonLocal.onFirePowerVerifyEvent(dict, newKey)
	CombatPowerVerificationMgr.getInstance():fireEvent(newKey, dict)
end

function guiCommonLocal.ActivityPowerAddSetTime(dict)
	local data = dictToLuaTable(dict)
	require("game.activity.ActivityPowerAdd.ActivityPowerAddCtl").getInstance():updateActTime(data)
end

function guiCommonLocal.GreenServerNewPlayerLoginBp2026SetTime(dict)
	local data = dictToLuaTable(dict)
	require("game.GreenServerNewBp.GreenServerNewPlayerLoginBp2026Controller").getInstance():updateActTime(data)
end

function guiCommonLocal.GreenServerLoginBp2026SetTime(dict)
	local data = dictToLuaTable(dict)
	require("game.GreenServerNewBp.GreenServerLoginBp2026Controller").getInstance():updateActTime(data)
end

function guiCommonLocal.GreenServerBp2026SetTime(dict)
	local data = dictToLuaTable(dict)
	require("game.GreenServerNewBp.GreenServerBp2026Controller").getInstance():updateActTime(data)
end

function guiCommonLocal.SkyBattlefieldLoginData(dict)
	
	-- local  myCampId =  dict.myCampId
    -- local  currentStage =  dict.currentStage
    -- local  _dict = dict.dict
	local data = dictToLuaTable(dict:objectForKey("skyObj"))
	local SkyBattlefieldController = require("game.SkyBattlefield.SBFInnerController.SkyBattlefieldController").getInstance()
	local SBFCampCtrl = require("game.SkyBattlefield.SBFCamp.controler.SBFCController")

	SkyBattlefieldController.myCampId =   tonumber(data.campId)
	SkyBattlefieldController.currentStage =  tonumber(data.stage)
	SkyBattlefieldController.myDirection = tonumber(data.type)
	SkyBattlefieldController.atkBossNum = tonumber(data.atkBossNum)
	--SkyBattlefieldController.freeMoveNum = tonumber(data.freeMoveNum)
	
	SkyBattlefieldController:setSkyBuildData(data.sky_build_data)
	SkyBattlefieldController:setCampData(data.serverCampData)
	SBFCampCtrl:refreshTaskRed(data)
    SkyBattlefieldController:initFinish()
	local  getDirection = function() 
		return SkyBattlefieldController.myDirection
	end 
	local dataMgr = LuaScriptGuideController:getInstance().sys.dataPoolMgr
	dataMgr:registerDynamicDataHool("dy_skybattle_camp", "天空战场玩家阵营的朝向", getDirection)
	--local warCtl =  require("game.SkyBattlefield.SBFView.SBFIView.controler.SkyCampWarController").getInstance()
	--warCtl:reqSkyCampWar()
end


function guiCommonLocal.SkyBattlefieldOpenMassView(dict)
	local warCtl =  require("game.SkyBattlefield.SBFView.SBFIView.controler.SkyCampWarController").getInstance()
	warCtl:openSkyCampWarView()
end


function guiCommonLocal.GetBossAssembleNums(dict)
	local SkyBattlefieldController = require("game.SkyBattlefield.SBFInnerController.SkyBattlefieldController").getInstance()
	local nums =  SkyBattlefieldController.atkBossNum 
	dict:setObject(CCString:create(tostring(nums)), "nums")
end 

function guiCommonLocal.GetFreeMoveNum(dict)
	local SkyBattlefieldController = require("game.SkyBattlefield.SBFInnerController.SkyBattlefieldController").getInstance()
	local nums =  1
	--SkyBattlefieldController.freeMoveNum 
	dict:setObject(CCString:create(tostring(nums)), "nums")
end 

function guiCommonLocal.GetSkyMarchNums(dict) --获得天空战场相关行军队列
    
	local nums = SBFMController.getInstance():getMarchNumbers()
	dict:setObject(CCString:create(tostring(nums)), "nums")

end 

function guiCommonLocal.GetSkyCityIsMove(dict) --获得天空战场相关行军队列
    
	local nums = SBFMController.getInstance():GetSkyCityIsMove()
	dict:setObject(CCString:create(tostring(nums)), "nums")

end 

function guiCommonLocal.OpenSkyBossAssembleView(dict)
    local tbl = dictToLuaTable(dict)
	local ctl = require("game.SkyBattlefield.SBFView.SBFIView.controler.SkyCampWarController").getInstance()
	ctl:OpenSkyBossAssembleView(tbl)
end 

function guiCommonLocal.OpenPlayerAssembleView(dict)

	local targetIndex = dict:objectForKey("index")
    targetIndex = tolua.cast(targetIndex, "CCInteger")
	targetIndex = targetIndex:getValue()
     
	local data = {}
	data.type = WorldCityType.CityTile
	data.index = targetIndex
	data.config =  {}
	local view = Drequire("game.SkyBattlefield.SBFView.SBFIView.ui.SkyAssembleView"):create(1,data)
	PopupViewController:addPopupView(view)

end 


local _NeutralOpCtl = function()
	return require("game.NewWorldNeural.NewWorldNeuralController").getInstance()
end

function guiCommonLocal.NeutralOp_PopMaiInfo(dict)
	_NeutralOpCtl():onNeutralOpPopMaiInfo(dict)
end

function guiCommonLocal.NeutralOp_MaiTips(dict)
	_NeutralOpCtl():onNeutralOpMaiTips(dict)
end

function guiCommonLocal.NeutralOp_MaiInfo(dict)
	_NeutralOpCtl():onNeutralOpMaiInfo(dict)
end

function guiCommonLocal.NeutralOp_MailEncamp(dict)
	_NeutralOpCtl():onNeutralOpMailEncamp(dict)
end

function guiCommonLocal.SkyBattlefieldPopMaiInfo(dict)
	local data = dictToLuaTable(dict)
    
	local SkyBattlefieldController = require("game.SkyBattlefield.SBFInnerController.SkyBattlefieldController").getInstance()
	local nameText,contentText =  SkyBattlefieldController:getPopMaiInfo(data)

	dict:setObject(CCString:create(nameText),"nameText")
end 


function guiCommonLocal.open_SkyCampView(dict)
    
	SBFCampCtrl.getInstance():reqCampDetail(0)
end 




function guiCommonLocal.SkyBattlefieldPlayerTile(dict)
	local data = dictToLuaTable(dict)
    
	if data.position == 2 then
		dict:setObject(CCString:create("sky_icon_2.png"),"icon")
		dict:setObject(CCString:create("52661081"),"name")
	elseif  data.position == 1 then
		dict:setObject(CCString:create("sky_icon_1.png"),"icon")
		dict:setObject(CCString:create("110026"),"name")
	end 
	Dprint("")
	-- local SkyBattlefieldController = require("game.SkyBattlefield.SBFInnerController.SkyBattlefieldController").getInstance()
	-- local icon,name =  SkyBattlefieldController:getPlayerTileInfo(data)

	-- dict:setObject(CCString:create(icon),"icon")
	-- dict:setObject(CCString:create(name),"name")

end 
function guiCommonLocal.SkyBattlefieldMaiTips(dict)
    
	local data = dictToLuaTable(dict)
    
	local SkyBattlefieldController = require("game.SkyBattlefield.SBFInnerController.SkyBattlefieldController").getInstance()
	local nameText,contentText =  SkyBattlefieldController:getMaiTips(data)

	dict:setObject(CCString:create(nameText),"nameText")
	dict:setObject(CCString:create(contentText),"contentText")


end 


function guiCommonLocal.SkyBattlefieldMailEncamp(dict)
    
	local data = dictToLuaTable(dict)
    
	
    local SkyBattlefieldController = require("game.SkyBattlefield.SBFInnerController.SkyBattlefieldController").getInstance()
	local name = SkyBattlefieldController:getbuildName(data.pointType,data.option_build_id)
	local  nameText = getLang("108766",name)
	
	local pos =  WorldController:call('getPointByIndex', data.pointId)
	local  contentText = getLang("105538",name,pos.x,pos.y)

	dict:setObject(CCString:create(nameText),"nameText")
	dict:setObject(CCString:create(contentText),"contentText")


end 

function guiCommonLocal.SkyBattlefieldMaiInfo(dict)
    
	local data = dictToLuaTable(dict)
    
	local SkyBattlefieldController = require("game.SkyBattlefield.SBFInnerController.SkyBattlefieldController").getInstance()
	local nameText,contentText =  SkyBattlefieldController:getMailInfo(data)

	dict:setObject(CCString:create(nameText),"nameText")
	dict:setObject(CCString:create(contentText),"contentText")


end 

function guiCommonLocal.SkyBattlefield_ShareInfo(dict)
	-- local data = dictToLuaTable(dict)
	-- ChatController:call("getInstance"):call("sendCountryOldChatFromStandalone", ChannelMsgType.CHANNEL_TYPE_BATTLE_CAMP, ChatType.CHAT_TYPE_ALLIANCE_RALLY, msg, dialog, dialogExtraStr, attachmentId)
end

function guiCommonLocal.ChangeSkyAppointOfficer(dict)
	require("game.SkyBattlefield.SBFCamp.controler.SBFCController").getInstance():refreshAppointOfficer(dict)
end


function guiCommonLocal.GetUrbanAreas(dict)
	
	Dprint("")
	-- local SkyBattlefieldController = require("game.SkyBattlefield.SBFInnerController.SkyBattlefieldController").getInstance()

	-- local arr = SkyBattlefieldController:getUrbanAreas()

	-- local dic1 = CCDictionary:create()
	-- for  _,value in pairs(arr.outAreas) do 
	-- 	Dprint("")
	-- 	local _dic = CCDictionary:create()
	-- 	-- _dic:set
	-- 	_dic:setObject(CCString:create(tostring(value.x.min)), "xMin")
	-- 	_dic:setObject(CCString:create(tostring (value.x.max)), "xMax")
	-- 	_dic:setObject(CCString:create(tostring (value.y.min)), "yMin")
	-- 	_dic:setObject(CCString:create(tostring (value.y.max)), "yMax")
	-- 	-- local 
	-- 	dic1:setObject(_dic,_)
	-- end 

	-- dict:setObject(dic1,"outer_data")
end 

function guiCommonLocal.onFireOLeEvent(dict, newKey)
	if newKey == "checkOutlandId" then
		local id = dict:valueForKey("id"):getCString()
		local model = OLegendItemController:getInstance():getItemModle()
		local config = model:getItemConfig(id)
		local state = not table.isNilOrEmpty(config)
		dict:setObject(CCBool:create(state), "isOutlandItem")
	end
end

function guiCommonLocal.InitSkyCityClubShopTimeInfo(dict)
	local data = dictToLuaTable(dict)
	local ctl = require("game.SkyCity.Shop.SkyCityShopClubController").getInstance()
	ctl:setTimeData(data)
end

function guiCommonLocal.showAlchemyWorkBubble(dict)
	require('game.workShop.Alchemy2024.AlchemyWorkShopRedDotMgr').getInstance():_checkActHasRedDots('_alchemyWorkHouseRwd')
end

function guiCommonLocal.getTradeCaravanMailData(dict)
	local data = dictToLuaTable(dict)
	local ctrl = require("game.TradeCaravan.TradeCaravanController").getInstance()
	if ctrl.m_mail[data.id] then
		dict:setObject(CCString:create(ctrl.m_mail[data.id].name), "nameText")
		dict:setObject(CCString:create(ctrl.m_mail[data.id].color),"colorText")
	end
end

function guiCommonLocal.openAllianceHelpViewNew(dict)
	local view = Drequire("game.alliance.AllianceHelp.AllianceHelpViewNew"):create()
	PopupViewController:addPopupInView(view)
end

------------------------------------------------------------------
-- all function *MUST* defined forward!!!
-- 增加的一个事件映射表。
local g_fireEventTable = 
{
	-- system
	["purge_controller"] = guiCommonLocal.onPurge_Controller,
	["lua_cmd_back"] = guiCommonLocal.on_lua_cmd_back, 
	-- 队列相关
	["end_CD_queue"] = guiCommonLocal.on_end_CD_queue,
	["end_finish_queue"] = guiCommonLocal.on_end_finish_queue,
	["end_cancel_queue"] = guiCommonLocal.on_end_cancel_queue,
	-- open ui
	["openAllianceSignHelpView"] = guiCommonLocal.openAllianceSignHelpView,
	["open_LuaCityDefenseView"] = guiCommonLocal.onOpen_LuaCityDefenseView,
	["open_UpstarView"] = guiCommonLocal.onOpen_UpstarView,
	["open_GeneralTreasureBoxView"] = guiCommonLocal.onOpen_GeneralTreasureBoxView,
	["open_GeneralTreasureBoxView_from_luckyday"] = guiCommonLocal.on_open_GeneralTreasureBoxView_from_luckyday,
	["open_VipTreasureBoxView"] = guiCommonLocal.onOpen_VipTreasureBoxView,
	["open_VipTreasureBoxShareView"] = guiCommonLocal.onOpen_VipTreasureBoxShareView,
	["open_BigSellView"] = guiCommonLocal.onOpen_BigSellView,
	["open_GoldExchangeView"] = guiCommonLocal.onOpen_GoldExchangeView,
	["open_ActivityBankView"] = guiCommonLocal.onOpen_ActivityBankView,
	["open_ActivityGoldBox"] = guiCommonLocal.onOpen_ActivityGoldBox,
	["open_GoldBoxEndRank"] = guiCommonLocal.onOpen_GoldBoxEndRank,
	["open_ConsumeActivityView"] = guiCommonLocal.onOpen_ConsumeActivityView,
	["open_NuetralShop"] = guiCommonLocal.onOpen_NuetralShop,
	["open_ActivityView"] = guiCommonLocal.on_open_ActivityView,
	["open_ActivityViewPlus"] = guiCommonLocal.on_open_ActivityViewPlus,
	["open_HighTechBookView"] = guiCommonLocal.on_open_HighTechBookView,
	["open_wish_act_view"] = guiCommonLocal.on_open_wish_act_view,
	["open_ShieldUnLockPage"] = guiCommonLocal.onOpen_ShieldUnLockPage,
	["open_LanguageChoosePage"] = guiCommonLocal.onOpen_LanguageChoosePage,
    ["open_SocialActivityPage"] = guiCommonLocal.onOpen_SocialActivityPage,
    ["open_ChangeServerPage"] = guiCommonLocal.onOpen_ChangeServerPage,
    ["onOpen_SelectAccountView"] = guiCommonLocal.onOpen_SelectAccountView,
    ["onOpen_ElexSelectAccountView"] = guiCommonLocal.onOpen_ElexSelectAccountView,
    ["use_item_to_other"] = guiCommonLocal.on_use_item_to_other,-- 对他人使用物品
    ["open_SelectNetView"] = guiCommonLocal.onOpen_SelectNetView,
    ["open_MerchantView"] = guiCommonLocal.onOpen_MerchantView,
    ["open_EquipLongjingView"] = guiCommonLocal.onOpen_EquipLongjingView,
    ["open_MainCityView"] = guiCommonLocal.onOpen_MainCityView,
    ["open_PintuView"] = guiCommonLocal.on_open_PintuView,
    ["open_LuckyBagView"] = guiCommonLocal.on_open_LuckyBagView,
    ["open_AllRankListPopUpView"] = guiCommonLocal.onOpen_AllRankListPopUpView,
    ["open_GeneralSkillListPopUpView"] = guiCommonLocal.onOpen_GeneralSkillListPopUpView,
    ["open_SacrificePopUpView"] = guiCommonLocal.onOpen_SacrificePopUpView,
    ["open_ArmedStateView"] = guiCommonLocal.onOpen_ArmedStateView,
    
    ["open_armed_item_shop_enter_view"] = guiCommonLocal.on_open_armed_item_shop_enter_view,
    ["open_AvatarView"] = guiCommonLocal.on_open_AvatarView,
	["Open_DPlinkActivityNoteView"] = guiCommonLocal.onOpen_DPlinkActivityNoteView,
	
--------------SHP专用，嘿嘿，避免冲突 Start----------------------
	["open_QuestMainView"] = guiCommonLocal.open_QuestMainView,
	["open_TreasureView"] = guiCommonLocal.open_TreasureView,
	["open_FriendsView"] = guiCommonLocal.open_FriendsView,
	["open_AchievementView"] = guiCommonLocal.open_AchievementView,
	["open_GiveFlowerView"] = guiCommonLocal.open_GiveFlowerView,
	["open_PlayerFlowerView"] = guiCommonLocal.open_PlayerFlowerView,
	["open_ChangeNickNameView"] = guiCommonLocal.open_ChangeNickNameView,
	["open_DailyActiveView"] = guiCommonLocal.open_DailyActiveView,
	["open_AssociationEntryView"] = guiCommonLocal.open_AssociationEntryView,
	["open_ToolCreateView"] = guiCommonLocal.open_ToolCreateView,
	["open_ItemStatusView"] = guiCommonLocal.open_ItemStatusView,
	["open_UseItemStatusView"] = guiCommonLocal.open_UseItemStatusView,
	["open_UseToolView"] = guiCommonLocal.open_UseToolView,
	["open_UseResToolView"] = guiCommonLocal.open_UseResToolView,
	["open_KnightListView"] = guiCommonLocal.open_KnightListView,
	["open_BedgeComposeView"] = guiCommonLocal.open_BedgeComposeView,
	["open_AllianceScienceView"] = guiCommonLocal.open_AllianceScienceView,
	["open_AllianceScienceDonateView"] = guiCommonLocal.open_AllianceScienceDonateView,
	["open_AllianceHelpView"] = guiCommonLocal.open_AllianceHelpView,
	["isManualShowInMainCity"] = guiCommonLocal.isManualShowInMainCity,
	["isManualVisible"] = guiCommonLocal.isManualVisible,
	["open_Manual"] = guiCommonLocal.open_Manual,
	["open_DeviceAccountView"] = guiCommonLocal.open_DeviceAccountView,
	["open_SearchView"] = guiCommonLocal.open_SearchView,
	["openDailyActivityView"] = guiCommonLocal.openDailyActivityView,
	["onDailyActiveEvent"] = guiCommonLocal.onDailyActiveEvent,

	--------荣耀6相关---------
	["Glory6IsFunOpenByKey"] = guiCommonLocal.Glory6IsFunOpenByKey,
	["isGloryNeedUnlock"] = guiCommonLocal.isGloryNeedUnlock,
	["openGlory6UnlockView"] = guiCommonLocal.openGlory6UnlockView,
	["openGlory6StrengthenView"] = guiCommonLocal.openGlory6StrengthenView,
	["openGlory6NewArmyTrainView"] = guiCommonLocal.openGlory6NewArmyTrainView,
	["openGlory6NewArmyCureView"] = guiCommonLocal.openGlory6NewArmyCureView,
	["Glory6CancelCure"] = guiCommonLocal.Glory6CancelCure,
	["Glory6CureComplete"] = guiCommonLocal.Glory6CureComplete,
	["Glory6UpdateWeakInClient"] = guiCommonLocal.Glory6UpdateWeakInClient,
	["Glory6FinishCureNewArmy"] = guiCommonLocal.Glory6FinishCureNewArmy,
	["Glory6GetTotalCure"] = guiCommonLocal.Glory6GetTotalCure,
	["Glory6GetWeakArmyMsg"] = guiCommonLocal.Glory6GetWeakArmyMsg,
	["Glory6GetNewArmsTotalUpkeep"] = guiCommonLocal.Glory6GetNewArmsTotalUpkeep,
	["openGlory6IntroductionView"] = guiCommonLocal.openGlory6IntroductionView,
--------------SHP专用，嘿嘿，避免冲突 End----------------------

--------------ZT专用，嘿嘿，避免冲突 Start----------------------
	["open_LuaLiBaoController"] = guiCommonLocal.onOpen_LuaLiBaoController,
	["push_insertNewLibao"] = guiCommonLocal.onPush_insertNewLibao,
	["push_GiftPopCount"] = guiCommonLocal.onPush_GiftPopCount,
	["push_initLibao"] = guiCommonLocal.onPush_initLibao,
	["onOpen_SubscribeView"] = guiCommonLocal.open_SubscribeView,
	["onOpen_randomLibao"] = guiCommonLocal.open_randomLibao,
	["push_ComponentEvent"] = guiCommonLocal.onPush_ComponentEvent,
	["onOpen_SevenDayPayView"] = guiCommonLocal.onOpen_SevenDayPayView,

	-- ["onPushServerAction"] = guiCommonLocal.onPushServerAction,
	["onRefreshLibaoItemData"] = guiCommonLocal.onRefresh_LibaoItemData,
	["onUpdateLibaoItemData"] = guiCommonLocal.onUpdate_LibaoItemData,
	["onDeleteLibaoItemData"] = guiCommonLocal.onDelete_LibaoItemData,
	["activityShowEnterView"] = guiCommonLocal.activityShowEnterView,
	["onNewRefreshExchangeData"] = guiCommonLocal.onNewRefreshExchangeData,

	["onCreateGoldExchangeAdView"] = guiCommonLocal.onCreateGoldExchangeAdView,

	["onFireRepayEvent"] = guiCommonLocal.onFireRepayEvent,

	["onShareCommonMsg"] = guiCommonLocal.onShareCommonMsg,
	["monthCardOrders"] = guiCommonLocal.monthCardOrders,

	["showLiBaoView"] = guiCommonLocal.showLiBaoView,

	["showVipDetailView"] = guiCommonLocal.showVipDetailView,
	["showGotoScience"] = guiCommonLocal.showGotoScience,

	["open_GroupActivityView"] = guiCommonLocal.open_GroupActivityView,

	["onFireToolEvent"] = guiCommonLocal.onFireToolEvent,
	["openFallsLibaoView"] = guiCommonLocal.openFallsLibaoView,

	["openFavoriteListView"] = guiCommonLocal.openFavoriteListView,
	["favoriteListMsg"] = guiCommonLocal.favoriteListMsg,

	["openAllianceDailyPlublishView"] = guiCommonLocal.openAllianceDailyPlublishView,

	["openQuickEquipView"] = guiCommonLocal.openQuickEquipView,
	["onUseHeroSkill"] = guiCommonLocal.onUseHeroSkill,
	["onDumpNumEffectDetail"] = guiCommonLocal.onDumpNumEffectDetail,
	
	["onShowDebugInfoView"] = guiCommonLocal.onShowDebugInfoView,
	["SynchronizePayCost"] = guiCommonLocal.onSynchronizePayCost,
	["onSynGlobalDataInfo"] = guiCommonLocal.onSynGlobalDataInfo,
	["onSynAntiAddictEvent"] = guiCommonLocal.onSynAntiAddictEvent,
	["onFireFactionEvent"] = guiCommonLocal.onFireFactionEvent,

	["onAllianceMethodEvent"] = guiCommonLocal.onAllianceMethodEvent,

	["onFirePveEquipment"] = guiCommonLocal.onFirePveEquipment,
    ["onFireLuaXml"] = guiCommonLocal.onFireLuaXml,
	["onOpenPrivacyView"] = guiCommonLocal.onOpenPrivacyView,

	["onFactionKingdomEvent"] = guiCommonLocal.onFactionKingdomEvent,

	["onSkyCityEvent"] = guiCommonLocal.onSkyCityEvent,
	
--------------ZT专用，嘿嘿，避免冲突 End----------------------
	-- 获取开关后的通知，用于一些需要比较早处理的逻辑
	["onGetFuncOn"] = guiCommonLocal.onGetFuncOn,
	-- 配置数据初始化
	["initConfigData"] = guiCommonLocal.onInitConfigData,
	-- 初始化数据 注意 这个消息会被多次收到 因为消息拆分的缘故
	["init_data"] = guiCommonLocal.on_init_data,
	-- 初始化要进入游戏的数据（以后和非解析网络数据的处理都放到这里）
	["init_preEnterGame_data"] = guiCommonLocal.on_init_preEnterGame_data,
	-- 初始化完成后的静态lua处理
	["data_init_end"] = guiCommonLocal.onData_init_end,
	-- 主城相关
	["ImperialScene_init"] = guiCommonLocal.on_ImperialScene_init,
	["show_avatar_ground"] = guiCommonLocal.on_show_avatar_ground,
	["isLeftSceneOpened"] = guiCommonLocal.on_isLeftSceneOpened,
	-- 世界相关
	["world_createCity"] = guiCommonLocal.on_world_createCity,
	["world_releaseCity"] = guiCommonLocal.on_world_releaseCity,
	-- 主ui
	["int_UIComponent_in_lua"] = guiCommonLocal.on_int_UIComponent_in_lua,
	["UI_monster_pro_touched"] = guiCommonLocal.on_UI_monster_pro_touched,
	-- 告知lua是不是debug
	["set_lua_debug_flag"] = guiCommonLocal.on_set_lua_debug_flag,
	-- 套装
	["createSuitStoneView"] = guiCommonLocal.on_createSuitStoneView,
	["open_StoneSelectView"] = guiCommonLocal.on_open_StoneSelectView,
	["get_put_stone_id"] = guiCommonLocal.on_get_put_stone_id,
	["suit_detailview_onenter"] = guiCommonLocal.on_suit_detailview_onenter,
	["suit_detailview_onexit"] = guiCommonLocal.on_suit_detailview_onexit,
	["forge_suit_equip_with_stone"] = guiCommonLocal.on_forge_suit_equip_with_stone,
	--英雄相关
	["open_HeroGarrisonView"] = guiCommonLocal.onOpen_HeroGarrisonView,
	["open_HeroMainView"] = guiCommonLocal.onOpen_HeroMainView,
	["open_HeroGraveView"] = guiCommonLocal.onOpen_HeroGraveView,
	["open_HeroPrisonView"] = guiCommonLocal.onOpen_HeroPrisonView,
	["open_NewHeroListView"] = guiCommonLocal.onOpen_NewHeroListView,
	["open_NewHeroCleanView"] = guiCommonLocal.onOpen_NewHeroCleanView,
	["open_HeroSkillView"] = guiCommonGlobal.onOpen_HeroSkillView,
	["onOpen_HeroMainView2"] = guiCommonGlobal.onOpen_HeroMainView2,
	-- 龙相关
	["open_DragonEffectView"] = guiCommonLocal.onOpen_DragonEffectView,
	["open_DragonSkillView"] = guiCommonLocal.onOpen_DragonSkillView,
	["open_DragonPreviewView"] = guiCommonLocal.onOpen_DragonPreviewView,
	["open_UseSkillPopUpView"] = guiCommonLocal.on_open_UseSkillPopUpView,
	-- -- refresh
	-- ["refresh_ShieldUnLockPage"] = guiCommonLocal.onRefresh_ShieldUnLockPage,
	-- 巨龙对战
	["open_DragonBattleListView"] = guiCommonLocal.onOpen_DragonBattleListView,
	-- 巨龙OB战报
	["open_DragonOBReportView"] = guiCommonLocal.onOpen_DragonOBReportView,
	-- 巨龙OB部队详情
	["open_DragonOBTroopArmyView"] = guiCommonLocal.onOpen_DragonOBTroopArmyView,
	-- 巨龙s8三大建筑npc部队详情
	["open_DragonNpcTroopArmyView"] = guiCommonLocal.onOpen_DragonNpcTroopArmyView,
	-- 巨龙s8龙塔击杀记录
	["open_DragonBattleS8TowerFightRecordView"] = guiCommonLocal.onOpen_DragonBattleS8TowerFightRecordView,
	["onDragonBattleTW_GetSkyMarchNums"] = guiCommonLocal.onDragonBattleTW_GetSkyMarchNums,
	-- 背包点击 
	["type_zero_tool_click"] = guiCommonLocal.on_type_zero_tool_click,
	["toolUseBtnClick"] = guiCommonLocal.on_toolUseBtnClick,
	["toolAllUseBtnClick"] = guiCommonLocal.on_toolAllUseBtnClick,
	-- 活动相关
	["objForLua_getCurActivityStageAndLeftTime"] = guiCommonLocal.on_objForLua_getCurActivityStageAndLeftTime,
	["objForLua_getGameTickStr"] = guiCommonLocal.on_objForLua_getGameTickStr,
	["objForLua_requestActivityDetail"] = guiCommonLocal.on_objForLua_requestActivityDetail,
	["createActLuaObj"] = guiCommonLocal.on_createActLuaObj,
	["open_ActivityUI"] = guiCommonLocal.on_open_ActivityUI,
	-- monsterpro
	["get_act_monster_pro"] = guiCommonLocal.on_get_act_monster_pro,
	["get_res_new_battle_point"] = guiCommonLocal.on_get_res_new_battle_point,
	-- 召回是否开启
	["check_isRecallOpen"] = guiCommonLocal.on_check_isRecallOpen,
	-- 是否应该谈召回界面
	["check_isShouldShowRecallPop"] = guiCommonLocal.on_check_isShouldShowRecallPop,
	-- 打开召回界面 
	["open_RecallView"] = guiCommonLocal.on_open_RecallView,
	-- 打开召唤着放置界面
	["open_ProtectorPlaceNoticeView"] = guiCommonLocal.on_open_ProtectorPlaceNoticeView,
	-- 创建召唤着的边界
	["createDefensorBounder"] = guiCommonLocal.on_createDefensorBounder,
	-- 新远征
	["getKingThroneQianChengCnt"] = guiCommonLocal.on_getKingThroneQianChengCnt,
	["checkServerCanJoin"] = guiCommonLocal.on_checkServerCanJoin,
	["getKingThroneServerId"] = guiCommonLocal.on_getKingThroneServerId,
	["getFortressStageName"] = guiCommonLocal.on_getFortressStageName,
	["isInNewThroneBattle"] = guiCommonLocal.on_isInNewThroneBattle,
	["canJoinWKActivity"] = guiCommonLocal.on_canJoinWKActivity,
	["getHealEff"] = guiCommonLocal.on_getHealEff,
	["getMaxAllot"] = guiCommonLocal.on_getMaxAllot,
	["getOpenLevel"] = guiCommonLocal.on_getOpenLevel,
	["open_FortressSellView"] = guiCommonLocal.on_open_FortressSellView,
	--  跳转
	["jumpToTarget"] = guiCommonLocal.on_jumpToTarget,
	["isSpeEffNumConditionOk"] = guiCommonLocal.on_isSpeEffNumConditionOk,
	["onClickFlySystem"] = guiCommonLocal.on_onClickFlySystem,
	-- 活动相关资源名字获取
	["act_obj_getDyResName"] = guiCommonLocal.on_act_obj_getDyResName,
	-- 活动小图标 广告图 frame获取
	["activity_getAdFrame"] = guiCommonLocal.on_activity_getAdFrame,
	["activity_getIconFrame"] = guiCommonLocal.on_activity_getIconFrame,
	-- 打开n日目标界面
	["open_NDaysView"] = guiCommonLocal.on_open_NDaysView,
	--魔镜
	["open_MirroSelectView"] = guiCommonLocal.onOpen_MirroSelectView,
	--中立地带选择矿区弹出框
	["open_NeurtalSelectPopUpView"] = guiCommonLocal.onOpen_NeurtalSelectPopUpView,
	--中立地带积分排行榜
	["open_WorldMineRankView"] = guiCommonLocal.onOpen_WorldMineRankView,
	--王国远征任务
	["open_KingdomThroneQuestView"] = guiCommonLocal.onOpen_KingdomThroneQuestView,
	--博客
	["open_BlogView"] = guiCommonLocal.onOpen_BlogView,
	--城外商队兑换
	["open_MerchantExchangeView"] = guiCommonLocal.onOpen_MerchantExchangeView,
	--背包兑换
	["open_BagExchangeView"] = guiCommonLocal.onOpen_BagExchangeView,
	--通用获得更多途径面板
	["open_ItemGetMethodView"] = guiCommonLocal.onOpen_ItemGetMethodView,
	--游戏内更新公告面板
	["open_UpdateAnnounceView"] = guiCommonLocal.onOpen_UpdateAnnounceView,
	--军队界面
	["open_NewTroopsView"] = guiCommonLocal.onOpen_NewTroopsView,
	["open_SoldierMoreInfoView"] = guiCommonLocal.onOpen_SoldierMoreInfoView,
	["open_SoldierInfoView"] = guiCommonLocal.onOpen_SoldierInfoView,
	-- 打开道具合成界面
	["open_ComposeMaterialView"] = guiCommonLocal.on_open_ComposeMaterialView,
     --龙技能道具合成成功界面
    ["open_DragonSkillComposeSuccess"] = guiCommonLocal.on_open_DragonSkillComposeSuccess,
	-- 使用道具
	["retUseTool"] = guiCommonLocal.on_retUseTool,
	
	-- 获取使用体力 
	["getUsePower"] = guiCommonLocal.on_getUsePower,
	--通用改名面板
	["open_CommonChangeNameView"] = guiCommonLocal.onOpen_CommonChangeNameView,
	--新版新手签到奖励面板
	["open_NewPlayerSignInRewardView"] = guiCommonLocal.onOpen_NewPlayerSignInRewardView,
	--中立地带缩略图说明面板
	["open_NeutralLandMinimapIntroView"] = guiCommonLocal.onOpen_NeutralLandMinimapIntroView,
	-- 打开举报面板
	["open_jubaoview"] = guiCommonLocal.on_open_jubaoview,
	-- 打开内城装饰
	["open_InnerCityiew"] = guiCommonLocal.open_InnerCityiew,

	--世界里查找资源田面板
	["open_FindResTileView"] = guiCommonLocal.onOpen_FindResTileView,
	--银行功能
	["open_BankMainView"] = guiCommonLocal.onOpen_BankMainView,
	--世界资源田等玩法介绍
	["open_TipsWithPicView"] = guiCommonLocal.onOpen_TipsWithPicView,
	--占领邮件
	["open_OccupMailPopupview"] = guiCommonLocal.onOpen_OccupyMailPopupView,
	--遗迹探索邮件
	["open_ExploreMailPopupView"] = guiCommonLocal.onOpen_ExploreMailPopupView,
	--更新公告邮件
	["open_AnnounceMailPopupView"] = guiCommonLocal.onOpen_AnnounceMailPopupView,
	--侦查邮件
	["open_DetectMailPopupView"] = guiCommonLocal.onOpen_DetectMailPopupView,
    --文明堡垒 掠夺邮件
    ["open_CivFortressRobMailPopupView"] = guiCommonLocal.onOpen_CivFortressRobMailPopupView,
	--系统邮件内容处理
    ["get_SystemShowContent"] = guiCommonLocal.on_getSystemShowContent,
	--设置面板
	["open_InnerSettingView"] = guiCommonLocal.onOpen_InnerSettingView,
	--龙系统新UI
	["open_DragonList_New"] = guiCommonLocal.onOpen_DragonList_New,
	["open_DragonPreview_New"] = guiCommonLocal.onOpen_DragonPreview_New,

	-- 出征界面转lua
	["open_BattleView"] = guiCommonLocal.open_BattleView,

	["addRoleMilitaryInfoNode"] = guiCommonLocal.addRoleMilitaryInfoNode, -- 添加军事能力节点

	-- 打开行军线菜单
	["open_WorldMarchLineTileView"] = guiCommonLocal.onOpen_WorldMarchLineTileView,

	["onQuickUseGoodsView"] = guiCommonLocal.onQuickUseGoodsView,

	-- 更换国旗
	["open_ChangeFlagView"] = guiCommonLocal.open_ChangeFlagView,

	["update_AllianceInviteTips"] = guiCommonLocal.update_AllianceInviteTips,

	["showHolylandReport"] = guiCommonLocal.showHolylandReport,

	["open_PushSettingView"] = guiCommonLocal.onOpen_PushSettingView,

	-- 大陆港澳台旗帜特殊处理
	["changeFlagByRegCountryCOK"] = guiCommonLocal.onChangeFlagByRegCountryCOK,

	["luaDataInit"] = guiCommonLocal.onluaDataInit,

	["onLuaXmlEvent"] = guiCommonLocal.onLuaXmlEvent,

    -- 开拓之路
	["getExploreRoadLimit"] = guiCommonLocal.getExploreRoadLimit,
	
	-- 建筑升级
	["openBuildUpgradeViewLua"] = guiCommonLocal.openBuildUpgradeViewLua,
	-- 建筑详情
	["open_BuildMoreInfoViewLua"] = guiCommonLocal.on_open_BuildMoreInfoViewLua,
	["checkLuaFunBuildNode"] = guiCommonLocal.checkLuaFunBuildNode,
	-- 打开原始时间增益
	["onTimeGainExplainEvent"] = guiCommonLocal.onTimeGainExplainEvent,

    -- 纪元
    ["getEpochLimit"] = guiCommonLocal.getEpochLimit,

    --黑曜石
    ["openSuitStoneView"] = guiCommonLocal.openSuitStoneView,
    
    --建筑菜单
    ["onFunBuildBtnsView"] = guiCommonLocal.onFunBuildBtnsView,
	-- 删除账号的的提醒
	["init.ban.deleteUid"]= guiCommonLocal.onInitBanDeleteUidView,
	-- 国王礼包
	["openKingGiftView"]= guiCommonLocal.onOpenKingGiftView,

	-- 开始直播确认
	["openLiveVideoConfirmView"] = guiCommonLocal.openLiveVideoConfirmView,

	-- 世界boss
	["createWorldBossNode"] = guiCommonLocal.createWorldBossNode,

	-- 医院负数打点
	["postHostpitalEffect"] = guiCommonLocal.postHostpitalEffect,

	-- 预设编队保存队列
	["openMarchFormationSaveView"] = guiCommonLocal.openMarchFormationSaveView,

	["addRoleInfoAbilityInfoNode"] = guiCommonLocal.addRoleInfoAbilityInfoNode,

	["addEquipmentBagViewFilterNode"] = guiCommonLocal.addEquipmentBagViewFilterNode,

	["plot_play_over_script"] = guiCommonLocal.plotPlayOverScript,
	["arrow_over_script"] = guiCommonLocal.arrowOverScript,
	["area_over_script"] = guiCommonLocal.areaOverScript,
	["guide_soft_abort_script"] = guiCommonLocal.guideSoftAbortScript,
	["showAllUINames"] = guiCommonLocal.showAllUINamesScript,
	["loginScriptArray"] = guiCommonLocal.loginScriptArray,
	["show_plot_new_ui"] = guiCommonLocal.showPlotNewUi,
	-- 脚本系统
	["push_ScriptGuide"] = guiCommonLocal.push_ScriptGuide,
	["register_ScriptGuideDynamicData"] = guiCommonLocal.register_ScriptGuideDynamicData,

	["push_allianceResLine"] =  guiCommonLocal.push_allianceResLine,

	["create.playerSelf.tiled"] = guiCommonLocal.createPlayerSelf,
	["move.playerSelf.tiled"] = guiCommonLocal.moveplayerSelf,

	--新手村 打开大地图
	["open_BeginnerStoryMap"] = guiCommonLocal.openBeginnerStoryMap,
	["open_BeginnerStoryAlliance"] = guiCommonLocal.open_BeginnerStoryAlliance,
	["open_BeginnerStoryMail"] = guiCommonLocal.open_BeginnerStoryMail,
	["open_BeginnerStoryChat"] = guiCommonLocal.open_BeginnerStoryChat,
	["open_BeginnerStoryDaily"] = guiCommonLocal.open_BeginnerStoryDaily,
	["open_BeginnerStoryBag"] = guiCommonLocal.open_BeginnerStoryBag,
	["checkBuildingCanShowMenu"] = guiCommonLocal.checkBuildingCanShowMenu,
	["BeginnerStory_DoActionComplate"] = guiCommonLocal.BeginnerStory_DoActionComplate,
	["BeginnerStory_DoAction"] = guiCommonLocal.BeginnerStory_DoAction,
	["BeginnerStory_GotoCity"] = guiCommonLocal.BeginnerStory_GotoCity,
	["BeginnerStory_GotoWorld"] = guiCommonLocal.BeginnerStory_GotoWorld,
	-- 战力验证
	["onFirePowerVerifyEvent"] = guiCommonLocal.onFirePowerVerifyEvent,
	--战力增加奖励活动
	["ActivityPowerAdd_powerImprove"] =  guiCommonLocal.ActivityPowerAddSetTime,
	["GreenServerNewPlayerLoginBp2026_newPlayerLoginInfo"] =  guiCommonLocal.GreenServerNewPlayerLoginBp2026SetTime,
	["GreenServerLoginBp2026_playerLoginInfo"] =  guiCommonLocal.GreenServerLoginBp2026SetTime,
	["GreenServerBp2026_buildBPInfo"] =  guiCommonLocal.GreenServerBp2026SetTime,

	--天空战场本地事件
	["SkyBattlefield_LoginData"] =  guiCommonLocal.SkyBattlefieldLoginData,
	["SkyBattlefield_OpenMassView"] =  guiCommonLocal.SkyBattlefieldOpenMassView,

	["SkyBattlefield_GetUrbanAreas"] =  guiCommonLocal.GetUrbanAreas,
     
	["SkyBattlefield_GetBossAssembleNums"] =  guiCommonLocal.GetBossAssembleNums,

	--["SkyBattlefield_GetFreeMoveNum"] =  guiCommonLocal.GetFreeMoveNum,
    
	["SkyBattlefield_OpenBossAssembleView"] =  guiCommonLocal.OpenSkyBossAssembleView,
    
	["SkyBattlefield_GetSkyMarchNums"] =  guiCommonLocal.GetSkyMarchNums,

	["SkyBattlefield_GetSkyCityIsMove"] =  guiCommonLocal.GetSkyCityIsMove,

	["SkyBattlefield_OpenPlayerAssembleView"] =  guiCommonLocal.OpenPlayerAssembleView,
    
	["SkyBattlefield_MaiInfo"] =  guiCommonLocal.SkyBattlefieldMaiInfo,

	["SkyBattlefield_ShareInfo"] =  guiCommonLocal.SkyBattlefield_ShareInfo,

	["SkyBattlefield_MailEncamp"] =  guiCommonLocal.SkyBattlefieldMailEncamp,

	["SkyBattlefield_MaiTips"] =  guiCommonLocal.SkyBattlefieldMaiTips,

	["SkyBattlefield_PlayerTile"] =  guiCommonLocal.SkyBattlefieldPlayerTile,
	
	["SkyBattlefield_PopMaiInfo"] =  guiCommonLocal.SkyBattlefieldPopMaiInfo,

	["NeutralOp_PopMaiInfo"] = guiCommonLocal.NeutralOp_PopMaiInfo,
	["NeutralOp_MaiTips"] = guiCommonLocal.NeutralOp_MaiTips,
	["NeutralOp_MaiInfo"] = guiCommonLocal.NeutralOp_MaiInfo,
	["NeutralOp_MailEncamp"] = guiCommonLocal.NeutralOp_MailEncamp,
    
	["open_SkyCampView"] =  guiCommonLocal.open_SkyCampView,

	---------------异界传奇---------------
	["onFireOLeEvent"] =  guiCommonLocal.onFireOLeEvent,
	---------------天空家园推送---------------
	["InitSkyCityClubShopTimeInfo"] = guiCommonLocal.InitSkyCityClubShopTimeInfo,
	---------------作坊---------------
	["showAlchemyWorkBubble"] = guiCommonLocal.showAlchemyWorkBubble,
	---------------系统活动数据------------------
	["loginActivityData"] = guiCommonLocal.loginActivityData,

	-------------------------
	["CustomerServiceTips"] = guiCommonLocal.on_CustomerServiceTips,

	--------------------学院研究判断--------------------
	["CanCollegeResearch"] = guiCommonLocal.CanCollegeResearch,



	["holyworld_createCity"] = guiCommonLocal.on_holyworld_createCity,

	["holyworld_enter"] = guiCommonLocal.on_holyworld_enter,

	----------------------新PlayerUI推送-------------------------------
	["onPlayerEquipmentUI_New"] =  guiCommonLocal.onPlayerEquipmentUI_New,

	----------------------宝石判断是否可镶嵌-------------------------------
	["CanGemInlay"] = guiCommonLocal.CanGemInlay,

	------------------------龙语秘典气泡-----------------------
    ["IsDLSCodeRedView"] = guiCommonLocal.IsDLSCodeRedView,
	["openDLSCodeView"] = guiCommonLocal.openDLSCodeView,

	------------------------新押镖战报-----------------------
	["getTradeCaravanMailData"] = guiCommonLocal.getTradeCaravanMailData,

	------------------------新联盟帮助-----------------------
	["open_AllianceHelpViewNew"] = guiCommonLocal.openAllianceHelpViewNew,
    
	 ["onNewGuidEvent"] = guiCommonLocal.onNewGuidEvent,
}

function onFireEvent(eventID, data, newKey)
	if g_fireEventTable[eventID] then
		g_fireEventTable[eventID](data, newKey)
	end

	if nil ~= onFireEvent2 then
		onFireEvent2(eventID, data, newKey)
	end

	if nil ~= onFireDynamicEvent then
		onFireDynamicEvent(eventID, data)
	end

end
