guiCommonGlobal = guiCommonGlobal or {}
local guiCommonLocal = {}

function getInLuaEffectValueByNum( num )
	-- MyPrint("getInLuaEffectValueByNum ", num)
	local ret = 0
	local luaEffCtr = DataController.LuaEffectController
	local effectEnum = luaEffCtr.effectEnum
	luaEffCtr.saveGameEffTbl = {}
	-- 龙系统
	luaEffCtr.saveGameEffTbl[effectEnum.DragonSkill] = DragonActiveSkillManager.getInstance():getEffectValueByNum(num)
	luaEffCtr.saveGameEffTbl[effectEnum.Civilization] = CivilizationController:getEffectValueByNum(num)
	-- 文明星盘
	luaEffCtr.saveGameEffTbl[effectEnum.CiviMiracle] = require("game.allianceTerritory.civiMiracle.CiviMiracleManager").getEffectValueByNum(num)
	-- 宠物
	luaEffCtr.saveGameEffTbl[effectEnum.NightPet] = NCPetController:getInstance():getEffectValueByNum(num)
		
	--[[
		以下均加入到LuaEffectController.effectTbl中
		--奇迹／方尖碑
		luaEffCtr.saveGameEffTbl[effectEnum.Fangjianbei] = FangJianBeiEffectMgr.getInstance():getEffectValueByNum(num)
		--领主王冠
		luaEffCtr.saveGameEffTbl[effectEnum.Crown] = require("game.crown.CrownManager").getEffectValueByNum(num)
		--图鉴属性
		luaEffCtr.saveGameEffTbl[effectEnum.DressIntroduction] = DressIntroductionController:getEffectValueByNum(num)

		-- 英雄
		luaEffCtr.saveGameEffTbl[effectEnum.HeroDress] = require('game.hero.NewUI_v2.HeroBuffManager'):getEffectValueByNum(num)	-- 英雄图鉴	
		-- 士兵进阶
		luaEffCtr.saveGameEffTbl[effectEnum.SoilderUp] = require('game.army.ArmyController'):getEffectValueByNum(num)
		-- 魔法学院
		luaEffCtr.saveGameEffTbl[effectEnum.Magic] = require("game.magic.MagicManager").getEffectValueByNum(num)
		-- 月卡等级
		luaEffCtr.saveGameEffTbl[effectEnum.MonthCard] = MonthCardController.getInstance():getEffectValueByNum(num)
		-- 竞技场
		luaEffCtr.saveGameEffTbl[effectEnum.Tournament] = TournamentControllerInst:getEffectValueByNum(num)
	]]	
	--想再加作用号系统的请加到下面这个控制类中,扩展并维护
	ret = ret + luaEffCtr:getEffectValueByNum(num)

	for _, num in pairs(luaEffCtr.saveGameEffTbl) do
		ret = ret + num
	end
	return ret
end

function guiCommonLocal.setAnalyticId(dict, id)
	GlobalDataCtr.analyticID = id;
	print("setAnalyticId:", GlobalDataCtr.getAnalyticID())
end


function guiCommonLocal.oninitCrownTableView( dict )
	require("game.crown.CrownManager").initCrownEntranceTableView(dict)
end

function guiCommonLocal.on_open_SubEquipSelectView( data )
	if nil == data then
		return
	end
	myRequire("game.equipment.SubEquipSelectView")
	local view = SubEquipSelectView.create(data["groupId"], data["posy"])
	PopupViewController:call("addPopupView", view)
end

function guiCommonLocal.on_put_allianceBoss( data )
	-- body
	if nil == data then
		return
	end

	require("game.allianceBoss.AllianceBossController")
	AllianceBossController.getInstance():startOpenBoss(data.bossId or "", data.index or 1)
end

function guiCommonLocal.on_get_put_equip_id( dict )
	if nil == dict then
		return
	end

	local groupId = dict:objectForKey("groupId")
	groupId = tolua.cast(groupId, "CCInteger")
	groupId = groupId:getValue()
	local uuid = EquipmentController:call("getInstance"):getPutOnEquipByEquipGroupId(groupId)
	dict:setObject(CCString:create(uuid), "uuid")

	return
end

function guiCommonLocal.on_requestActValueAndTime(data)
	if nil == data then
		return
	end
	LuaActivityController.getInstance():requestServerActValue(data.key)
	return
end


function guiCommonLocal.on_get_act_key_value( dict )
	if nil == dict then
		return
	end

	local key = dict:valueForKey("key"):getCString()
	local value = LuaActivityController.getInstance():getValueByKey(key)
	if value ~= nil then
		dict:setObject(CCString:create(tostring(value)), "value")
	end
end

function guiCommonLocal.dumpDictionary(param)
	local tbl = dictToLuaTable(param)
	dump(tbl, "dumpDictionary", 10)
end

function guiCommonLocal.dumpArray(param)
	local tbl = arrayToLuaTable(param)
	dump(tbl, "dumpArray", 10)
end

function guiCommonLocal.OneKeyBuffMainView()
	local view = Drequire("game.OneKeyBuff.OneKeyBuffMainView"):create()
	PopupViewController:addPopupInView(view)
end

function guiCommonLocal.openWebActivityView(data)
	local param = nil
	if data ~=nil then
		param = data["key"]
		if param == "ScoreMall" then
			require("game.ScoreMall.ScoreMallMgr").getInstance():OpenView()
			return
		end
	end
	local view = Drequire("game.activity.web.WebActivityView"):create(nil, param)
	PopupViewController:addPopupInView(view)
end

function guiCommonLocal.openMailSurvey(data)
	if not data then return end
	local surveyId = data["surveyId"] or ""
	local url = data["url"] or ""
	if surveyId == "" or url == "" then return end
	local TXSurveyManager = require("game.TXSurvey.TXSurveyManager")
	TXSurveyManager.openRaw(surveyId, url)
end

function guiCommonLocal.openDragonBattleRecordView(param)
	local parentView = PopupViewController:call("getCurrentPopupView")
	local view = Drequire("game.dragonBattle.DragonBattleRecordView"):create(param)
	if parentView then
		view:setInOtherView()
		parentView:addChild(view)
	else
		PopupViewController:addPopupView(view)
	end
end

function guiCommonLocal.openDragonBattleComparisonView()
	local view = Drequire("game.dragonBattle.DragonBattleDataComparisonView"):create()
	PopupViewController:addPopupView(view)
end

function guiCommonLocal.openCrossThroneTowerDetailsView(vm)
	if vm and vm.buildId and vm.cityIndex then
		local detailsView = Drequire("game.crossThrone.CrossThroneTowerDetailsView"):create(vm.buildId, vm.cityIndex)
    	PopupViewController:addPopupInView(detailsView)
	end
end

function guiCommonLocal.webActivityInterface(param)
	require("game.activity.web.WebActivityManager").interface(param)
end

function guiCommonLocal.openArtillerySelectView(vm)
	local view = Drequire("game.artillery.ArtillerySelectView"):create(vm)
	PopupViewController:addPopupView(view)
end

function guiCommonLocal.openArtilleryProduceView(vm)
	local view = Drequire("game.artillery.ArtilleryProduceView"):create(vm.buildingKey)
	PopupViewController:addPopupInView(view) 
end

function guiCommonLocal.ArtilleryInterface(param)
	require("game.artillery.ArtilleryManager").operate(param)
end

function guiCommonLocal.openPlayerSearchListView(vm)
	local dataTbl = {}
	dataTbl.item = "212054"
	dataTbl.data = {}
	dataTbl.data[1] =  {
		name = vm.name,
		uid = vm.uid,
	}
	local view = Drequire("game.Spy.PlayerSearchListView"):create(dataTbl, true)
	PopupViewController:addPopupView(view)
end

function guiCommonLocal.openCiviMiraclePopupView(vm)
	local view = Drequire("game.allianceTerritory.civiMiracle.CiviMiraclePopupView"):create(vm.id, vm.index)
	PopupViewController:addPopupView(view)
end

function guiCommonLocal.openTerrioryShelterPlaceView(vm)
	local view = Drequire("game.allianceTerritory.Shelter.TerrioryShelterPlaceView"):create(vm)
	PopupViewController:addPopupView(view)
end

function guiCommonLocal.openTerrioryStatuePlaceView(vm)
	local view = Drequire("game.allianceTerritory.Statue.TerrioryStatuePlaceView"):create(vm)
	PopupViewController:addPopupView(view)
end

function guiCommonLocal.openTerrioryDinnerPlaceView(vm)
	local view = Drequire('game.activity.NewYearDinner.TerrioryDinnerPlaceView'):create(vm)
	PopupViewController:addPopupInView(view)
end

function guiCommonLocal.openTerrioryVillagePlaceView(vm)
	local view = Drequire('game.AlliancePlayMethod.TerrioryPlaceView.TerrioryVillagePlaceView'):create(vm)
	PopupViewController:addPopupView(view)
end

function guiCommonLocal.openTerrioryStonePlaceView(vm)
	local view = Drequire('game.AlliancePlayMethod.TerrioryPlaceView.TerrioryStonePlaceView'):create(vm)
	PopupViewController:addPopupView(view)
end

function guiCommonLocal.openNeverlandRanchPlaceView(vm)
	local view = Drequire('game.AlliancePlayMethod.TerrioryPlaceView.TerrioryNeverlaRanchPlaceView'):create(vm)
	PopupViewController:addPopupView(view)
end
function guiCommonLocal.openTerrioryManorPlaceView(vm)
	local view = Drequire('game.AlliancePlayMethod.TerrioryPlaceView.TerrioryManorPlaceView'):create(vm)
	PopupViewController:addPopupInView(view)
end

function guiCommonLocal.openTerriorySmallTownPlaceView(vm)
	local view = Drequire('game.AlliancePlayMethod.TerrioryPlaceView.TerriorySmallTownPlaceView'):create(vm)
	PopupViewController:addPopupInView(view)
end

function guiCommonLocal.checkAllianceBuildingFunOpen(dict)
	if nil == dict then
		return
	end

	local funName = dict:valueForKey("funName"):getCString()
	local funType = atoi(dict:valueForKey("funType"):getCString())
	local isOpen = require("game.allianceTerritory.AllianceTerritoryController").getInstance():getFunStatusByName(funType, funName)
	local funOpen = isOpen and 1 or 0
	dict:setObject(CCString:create(tostring(funOpen)), "funOpen")
end

function guiCommonLocal.ReqCiviMiracleCancel(vm)
	Drequire("game.allianceTerritory.civiMiracle.CiviMiracleCmdHelper").destoryMiracle(vm.uid, vm.point)
end

function guiCommonLocal.ReqShelterCancel(vm)
	Drequire("game.allianceTerritory.AllianceTerritoryController"):cancelTerritoryBuilding(vm.uid, vm.point)
end

function guiCommonLocal.ReqTransportCancel(vm)
	local TerritoryBuildController = require('game.AlliancePlayMethod.buildingCtl.TerritoryBuildController')
	TerritoryBuildController:reqBuildCancel(vm.point,vm.uid)
end

function guiCommonLocal.isCiviMiracleExist(dict)
	require("game.allianceTerritory.civiMiracle.CiviMiracleManager").isCiviMiracleExist(dict)
end

function guiCommonLocal.openCiviMiracleFunctionView()
	local view = Drequire("game.allianceTerritory.civiMiracle.CiviMiracleFunctionView"):create()
    if view then
    	PopupViewController:addPopupInView(view)
    end
end

function guiCommonLocal.shareCiviMiracleBuild(vm)
	require("game.allianceTerritory.civiMiracle.CiviMiracleManager").shareCiviMiracleBuild(vm)
end

function guiCommonLocal.shareCiviMiracleHelp(vm)
	require("game.allianceTerritory.civiMiracle.CiviMiracleManager").shareCiviMiracleHelp(vm)
end

function guiCommonLocal.getCiviMiraclePic(dict)
	require("game.allianceTerritory.civiMiracle.CiviMiracleManager").getCiviMiraclePic(dict)
end

function guiCommonLocal.getQIJISHIFreeTimes(dict)
	require("game.allianceTerritory.civiMiracle.CiviMiracleManager").getQIJISHIFreeTimes(dict)
end 

function guiCommonLocal.getCiviMiracleFreeTimes(dict)
	require("game.allianceTerritory.civiMiracle.CiviMiracleManager").getCiviMiracleFreeTimes(dict)
end 

function guiCommonLocal.checkIsBuySpecialMonthCard(dict)
	MonthCardController.getInstance():checkIsBuySpecialMonthCard(dict)
end 

function guiCommonLocal.showCiviMiracleAni(vm)
	if CCLoadSprite:call("loadDynamicResourceByName", "CiviMiracle_face") 
			and CCLoadSprite:call("loadDynamicResourceByName", "CiviMiracleStar_face") 
				and CCLoadSprite:call("loadDynamicResourceByName", "CiviMiracleAni_face") then
		local view = Drequire("game.allianceTerritory.civiMiracle.CiviMiracleAniView"):create(vm.aniType)
		if view then PopupViewController:addPopupView(view) end
	end
end

function guiCommonLocal.openRpActiveView(vm)
	local view = Drequire("game.equipment.NewEquip.NewEquipActiveView"):create(vm.uuid)
	if view then
    	PopupViewController:addPopupView(view)
    end
end

function guiCommonLocal.onAccessCSData(dict)
	require("game.crossThrone.CrossServerBattleManager"):initData(dict)
end

function guiCommonLocal.canTipsEventShow(dict)
	require("game.tipsEvent.TipsEventManager"):canTipsEventShow(dict)
end

function guiCommonLocal.tipsEventGoto(dict)
	require("game.tipsEvent.TipsEventManager"):tipsEventGoto(dict)
end

function guiCommonLocal.activeHeroSkin(dict)
	local data = dictToLuaTable(dict)
	require("game.hero.HeroSkinManager").getInstance():activeSkin(data)
end

--【Awen】英雄换装
function guiCommonLocal.onHeroSkinEvent(data, key)
	require("game.hero.HeroSkinManager").getInstance():fireCommonEvent(key, data)
end

function guiCommonLocal.hero_start_put_monster(data)
	HeroManager.startPutMonster(data)
end

function guiCommonLocal.addSafeArea()
	NeutralLandManager.addSafeArea()
end

function guiCommonLocal.openCommonInfoViewNew(dict)
	local title = dict:objectForKey("title"):getCString()
	local info = dict:objectForKey("info"):getCString()
    local params = {
		title = getLang(title),
		info = getLang(info)
	}
    local view = Drequire("game.DressIntroduction.CommonInfoViewNew"):create(params)
    PopupViewController:addPopupView(view)
end

function guiCommonLocal.openCountryStarRankView()
	local param = {type = 1, title = getLang("623985")}
	local view = Drequire("game.rank.CountryStarRankView"):create(param)
	PopupViewController:addPopupView(view)
end

function guiCommonLocal.openAllianceDonateRankNewView()
	local view = Drequire("game.alliance.AllianceDonate.AllianceDonateRankNewView"):create()
	PopupViewController:addPopupView(view)
end

function guiCommonLocal.openDragonBattleRewardView()
	local view = Drequire("game.dragonBattle.DragonBattleRewardView"):create()
	if view then
		PopupViewController:addPopupInView(view)
	end
end

function guiCommonLocal.openDragonBattleUpdateView()
	local params = {}
    params.info = getLang("10200394")
    params.title =  getLang("10200500")
    local view = Drequire("game.DressIntroduction.CommonInfoViewNew"):create(params)
    PopupViewController:addPopupView(view)
end

function guiCommonLocal.openDragonPlayoffUpdateView()
    local view = Drequire("game.dragonBattle.DragonPlayoffRecordView"):create()
    PopupViewController:addPopupView(view)
end

function guiCommonLocal.openDragonBattlePlayOffRewardView()
	local view = Drequire("game.dragonBattle.DragonBattlePlayOffRewardView"):create()
	if view then 
		PopupViewController:addPopupInView(view) 
	end
end

function guiCommonLocal.openDragonBattlePlayOffRewardViewNew()
	local view = Drequire("game.dragonBattle.DragonBattlePlayOffRewardViewNew"):create()
	if view then 
		PopupViewController:addPopupInView(view) 
	end
end

-- 巨龙冠军场选时间
function guiCommonLocal.openDragonBattleS8ChooseGroupView()
	local view = Drequire("game.dragonBattle.S8.DragonBattleS8ChooseGroupView"):create()
	if view then 
		PopupViewController:addPopupView(view) 
	end
end

-- 巨龙冠军场界面
function guiCommonLocal.openDragonBattleS8ChampionView(dict)
	local page = dict:objectForKey("page"):getValue()
	local rank = dict:objectForKey("rank"):getValue()
	require("game.dragonBattle.S8.DragonBattleS8Controller").getInstance():requestChampionInfo(page, nil, rank)
end

-- 巨龙s8抽签动画界面
function guiCommonLocal.openDragonBattleS8LotView()
	local view = Drequire("game.dragonBattle.S8.DragonBattleS8LotView"):create()
	if view then 
		PopupViewController:addPopupView(view) 
	end
end

-- 巨龙榜界面
function guiCommonLocal.openDragonBattleS8RankView()
	local view = Drequire("game.dragonBattle.S8.DragonBattleS8RankView"):create()
	if view then 
		PopupViewController:addPopupInView(view) 
	end
end

-- 巨龙对战信息界面lua
function guiCommonLocal.openAgainstInfoLuaView()
	local view = Drequire("game.dragonBattle.S8.AgainstInfoLuaView"):create()
	if view then 
		PopupViewController:addPopupView(view)
	end
end

-- 巨龙荣耀榜界面
function guiCommonLocal.openDragonBattleS8GloryRankView()
    local view = Drequire("game.dragonBattle.S8.DragonBattleS8GloryRankView"):create()
    if view then
        PopupViewController:addPopupInView(view)
    end
end

-- 巨龙小黄书
function guiCommonLocal.openDragonStatisticsView()
    local view = Drequire("game.dragonBattle.S11.DragonStatisticsViewLua"):create()
	if view then 
		PopupViewController:addPopupInView(view)
	end
end

-- 巨龙战役结算
function guiCommonLocal.openDragonPrizeGetView(param)
	if not param then return end
	local tbl = dictToLuaTable(param)
    local view = Drequire("game.dragonBattle.DragonPrizeGetViewLua"):create(tbl)
	PopupViewController:addPopupView(view)
end

-- 巨龙战役建筑提示页
function guiCommonLocal.openDragonTileTipView(dict)
	local tbl = dictToLuaTable(dict)
    local params = {text=tbl.tips,fontSize=24,color=cc.c3b(84, 55, 0),tips=tbl.m_blessTowerEffect}
	local view = Drequire("game.dragonBattle.DragonTileTipsView"):create(params)
    if view then
        PopupViewController:addPopupView(view)
    end
end

function guiCommonLocal.onDragonBattle13Event(dict, key)
	local serverType = GlobalData:call("shared"):getProperty("serverType")
	if serverType == ServerType.SERVER_DRAGON_BATTLE 
		or serverType == ServerType.SERVER_DRAGON_BATTLE_GLOBAL
		or serverType == ServerType.SERVER_DRAGON_BATTLE_TERRITORIAL_WAR 
		or serverType == ServerType.SERVER_DRAGON_BATTLE_TERRITORIAL_WAR_TEST then
		require("game.dragonBattle.S13.DragonBattleS13Controller").getInstance():fireCommonEvent(dict, key)
		require("game.dragonBattle.DragonBattleCrystalController").getInstance():fireCommonEvent(dict, key)--晶矿
		return
	end
end

function guiCommonLocal.onDragonBattleBuffEvent(dict, key)
	local serverType = GlobalData:call("shared"):getProperty("serverType")
	if serverType == ServerType.SERVER_DRAGON_BATTLE or serverType == ServerType.SERVER_DRAGON_BATTLE_GLOBAL then
		require("game.dragonBattle.S13.DragonBattleS13BuildBuffController").getInstance():fireCommonEvent(dict, key)
		return
	end
end

function guiCommonLocal.onPushDrangonBattleOccupy(dict)
	require("game.dragonBattle.S13.DragonBattleS13Controller").getInstance():onDBOccupy(dict)
end

function guiCommonLocal.onPushDBBuildOwnerChange(dict)
	require("game.dragonBattle.S13.DragonBattleS13Controller").getInstance():onDBBuildOwnerChange(dict)
end

-- 巨龙建筑修复
function guiCommonLocal.openDBS13RepairDetailView(data)
	local view = Drequire("game.dragonBattle.S13.DBS13RepairDetailView"):create(data)
    if view then
        PopupViewController:addPopupInView(view)
    end
end

-- 巨龙建筑UI添加
function guiCommonLocal.onAddDBS13BuildExtNode(dict)
	local serverType = GlobalData:call("shared"):getProperty("serverType")
	if serverType == ServerType.SERVER_DRAGON_BATTLE 
	or serverType == ServerType.SERVER_DRAGON_BATTLE_GLOBAL then
        local cityType = dict:objectForKey("cityType"):getCString()
		local param = {
			parent = dict:objectForKey("parent"),
			index = dict:objectForKey("index"):getCString(),
			cityType = dict:objectForKey("cityType"):getCString(),
		}
		if tonumber(cityType) == WorldCityType.CityTile then
			if dict:objectForKey("uid") then
				param["uid"] = dict:objectForKey("uid"):getCString()
				param["allianceId"] = dict:objectForKey("allianceId"):getCString()
			end
			Drequire("game.dragonBattle.S13.DragonBattles13CityTileExtNode"):create(param)
		else
			if dict:objectForKey("hasNpc") then
				param["hasNpc"] = dict:objectForKey("hasNpc"):getCString()
			end
			Drequire("game.dragonBattle.S13.DragonBattles13BuildExtNode"):create(param)
		end
    end
end

-- 建筑按钮
function guiCommonLocal.onBuildingBtn(data, key)
	require("game.buildingBtns.BuildingBtnManager").getInstance():fireCommonEvent(key, data)
end

function guiCommonLocal.onImperialSceneStageEvent(data, key)
	require("game.ImperialScene.ImperialSceneStageManager").getInstance():fireEvent(key, data)
end


function guiCommonLocal.addLuaFlyHint(dict)
	require("game.flyHint.FlyHintManager").getManager():enQueue(dict)
end

function guiCommonLocal.getConfigHeight(dict)
	require("game.Mail.MailConfigManager").getManager():getConfigHeight(dict)
end

function guiCommonLocal.getConfigNode(dict)
	require("game.Mail.MailConfigManager").getManager():getConfigNode(dict)
end

function guiCommonLocal.openAllianceResourceView()
	local view = Drequire("game.alliance.AllianceResourceView"):create()
    PopupViewController:addPopupInView(view)
end

function guiCommonLocal.openAlliancePropertyView()
    local view = Drequire("game.alliance.AlliancePropertyView"):create()
    PopupViewController:addPopupInView(view)
end

function guiCommonLocal.openDragonMinimapView()
	local serverType = PlayerInfoController:getServerType()
	if serverType == ServerType.SERVER_DRAGON_BATTLE_TERRITORIAL_WAR then
		local view = Drequire("game.dragonBattle.S11DBTerritorialWar.minimap.DBTWOBMinimapView"):create()
    	PopupViewController:addPopupInView(view)
	else
		local view = Drequire("game.dragonBattle.DragonBattleMiniMapView"):create()
   		PopupViewController:addPopupInView(view)
	end
end

function guiCommonLocal.openTerritorialWarMinimapView()
	CCSafeNotificationCenter:postNotification("MSG_BATTLE_LOG_VIEW_PAUSE")
	local view = Drequire("game.territorialWar.minimap.TerritorialWarMinimapView"):create()
    PopupViewController:addPopupInView(view)
end

function guiCommonLocal.openDragonBattleTWMinimapView() 
	CCSafeNotificationCenter:postNotification("MSG_DBBATTLE_LOG_VIEW_PAUSE")
	local view = Drequire("game.dragonBattle.S11DBTerritorialWar.minimap.DBTerritorialWarMinimapView"):create()
	PopupViewController:addPopupInView(view)
end

local DBTerritorialWarCarriageController = require("game.dragonBattle.S11DBTerritorialWar.DBTerritorialWarCarriageController")
function guiCommonLocal.onDragonBattleTWCarrMarch(dict) 
	local data = dictToLuaTable(dict)
	DBTerritorialWarCarriageController.getInstance():addAttackQueueOne(data.params, true)
end

function guiCommonLocal.onDragonBattleTWCarrMarchCancle(dict) 
	local data = dictToLuaTable(dict)
	DBTerritorialWarCarriageController.getInstance():updAttackQueueCancle(data)
end

function guiCommonLocal.onDragonBattleTWCarrMarchWin(dict) 
	local data = dictToLuaTable(dict)
	DBTerritorialWarCarriageController.getInstance():updAttackQueueWin(data)
end

function guiCommonLocal.onDragonBattleTWCarrMarchLose(dict) 
	local data = dictToLuaTable(dict)
	DBTerritorialWarCarriageController.getInstance():updAttackQueueLose(data)
end

function guiCommonLocal.onDragonBattleTWCarrSpeedUp(dict) 
	local data = dictToLuaTable(dict)
	DBTerritorialWarCarriageController.getInstance():updAttackQueueSpeedUp(data)
end

function guiCommonLocal.onDragonBattleTWCarrMarchDel(dict) 
	local data = dictToLuaTable(dict)
	DBTerritorialWarCarriageController.getInstance():updAttackQueueDel(data)
end

function guiCommonLocal.onDragonBattleTWAttackChange(dict)
	if dict then
		local list = arrayToLuaTable(dict)
		local temp = {}
		for index, value in ipairs(list) do
			if value.carriageInfo or atoi(value.tType) == WorldCityType.DB_TERRITORIAL_WAR_CARRIAGE_POINT then
				table.insert(temp, value)
			end
		end
		DBTerritorialWarCarriageController.getInstance():addAttackQueue(temp)
	end
end

function guiCommonLocal.onDragonBattleTWCarrUnion(dict) 
	local data = dictToLuaTable(dict)
	DBTerritorialWarCarriageController.getInstance():dragonBattleTWCarrUnion(data)
end

function guiCommonLocal.onAllianceWarEvent(dict,key)
	local ctrl = require("game.allianceBossNew.NewAllianceBossController").getInstance()
    local config = ctrl:territoryConfigById(tostring(1))
	if config then

	end
	 dict:setObject(CCString:create("60"), "maxCount")
end

function guiCommonLocal.onNewAllianceBossEvent(dict,key)
	local ctrl = require("game.allianceBossNew.NewAllianceBossController").getInstance()
	if dict then
		local bossId = atoi(dict:valueForKey("bossId"):getCString())
		local config = ctrl:getBossConfigById(tostring(bossId))
		if config and config.target_image then
			 dict:setObject(CCString:create(config.target_image..".png"), "pic")
		end
		if config and config.rally_limit then
			 dict:setObject(CCString:create(config.rally_limit), "maxCount")
		end
		if key == "getBossMorale" then
			local config = ctrl:territoryConfigByBossId(tostring(bossId))
			if config and config.morale_damage_bonus then
				dict:setObject(CCString:create(config.morale_damage_bonus), "morale_damage_bonus")
			end
		elseif key == "getTerritoryCondition" then 
			local index = atoi(dict:valueForKey("index"):getCString())
			local config = ctrl:territoryConfigByIndex(index)
			if config and config.condition1 and config.condition2 then
				dict:setObject(CCString:create(config.condition1), "condition1")
				dict:setObject(CCString:create(config.condition2), "condition2")
			end
		end
		
	end
    
	
end


function guiCommonLocal.onDragonBattleTWEvent(dict, key) 
	require("game.dragonBattle.S11DBTerritorialWar.DBTerritorialWarController")
	DBTerritorialWarController.getInstance():fireCommonEvent(dict, key)
end

function guiCommonLocal.openSeaWarMinimapView()
	local view = Drequire("game.seaWar.SeaWarMiniMapView"):create()
    PopupViewController:addPopupInView(view)
end

function guiCommonGlobal.openNationalWarBossView(dict)
	if dict then
		local index = atoi(dict:valueForKey("index"):getCString())
		local view = Drequire("game.NationalWar.WorldBoss.MainInfoView"):create(index)
		if view then PopupViewController:addPopupInView(view) end
	else
	end
end

function guiCommonGlobal.openSeaWarBossView(dict)
	if dict then
		local index = atoi(dict:valueForKey("index"):getCString())
		local luaType = atoi(dict:valueForKey("luaType"):getCString())
		local view = Drequire("game.seaWar.boss.SeaWarBossPopUp"):create(index, luaType)
		if view then PopupViewController:addPopupView(view) end
	end
end

function guiCommonGlobal.openSeaWarAddAttactTimesView(dict)
	if dict then
		local params = {
			saEcCount = atoi(dict:valueForKey("saEcCount"):getCString()),
			saEcMax = atoi(dict:valueForKey("saEcMax"):getCString()),
			saEcItem = dict:valueForKey("saEcItem"):getCString(),
			typeStr = dict:valueForKey("typeStr"):getCString(),
			type = 1
		}
		local view = Drequire("game.seaWar.boss.SeaWarAttactTimesGetView"):create(params)
		PopupViewController:addPopupView(view)
	end
end

function guiCommonGlobal.openFortuneMainView(dict)
	local view = Drequire("game.Fortune.FortuneMainView"):create()
	if view then
		PopupViewController:addPopupInView(view)
	end
end

function guiCommonGlobal.getFortuneToday(receiver)
	require("game.Fortune.FortuneController").getInstance():getFortuneToday(receiver)
end

function guiCommonGlobal.openFortuneExplain(vm)
	require("game.Fortune.FortuneController").getInstance():openExplain(vm.fortune)
end

function guiCommonGlobal.openRegressionBuffActive(vm)
	local tipStr = require("game.activity.backserver.act.BackServerActCtl"):getInstance():getBuffInfo("para7", getLang("364025"))
	local view = Drequire("game.FestivalActivities.FestivalActivitiesExplainView"):create(tipStr)
	PopupViewController:addPopupView(view)
end

function guiCommonGlobal.showCityStyleView(vm)
	if vm and vm.style then
    	require("game.civilization.CityStyle.CityStyleMgr").getInstance():showStyleView(vm.style)
	end
end


function guiCommonGlobal.handleClickCommonMessage(vm)
	require("game.controller.ChatSharedController").handleClickCommonMessage(vm.param)
end

function guiCommonGlobal.openSuperDefenseView(vm)
	local view = Drequire("game.CommonPopup.SuperDefenseView").new(vm)
    PopupViewController:addPopupView(view)
end

function guiCommonLocal.on_get_act_key_time( dict )

	if nil == dict then
		return
	end

	local key = dict:valueForKey("key"):getCString()
	local time = LuaActivityController.getInstance():getTimeByKey(key)
	if time ~= nil then
		dict:setObject(CCString:create(tostring(time)), "time")
	end
end

function guiCommonLocal.on_get_29_boss_resetTime( dict )
	if nil == dict then
		return
	end
	local key = "S$long_worldboss_icedragon_count"
	local time = LuaActivityController.getInstance():getTimeByKey(key)
	local refreshInterval = LuaActivityController.getInstance():getRealRefreshIntervalByKey(key)
	if nil == time or "" == time or "0" == time then
		return
	end
	local now = GlobalData:call("getTimeStamp")
	time = tonumber(time) / 1000
	if time > now then
		dict:setObject(CCString:create(tostring(time)), "time")
		return
	end
	if refreshInterval == nil or refreshInterval == 0 then
		return
	end

	local add = now - time
	local mod = add % refreshInterval
	dict:setObject(CCString:create(tostring(now + refreshInterval - mod)), "time")
	return
end

function guiCommonLocal.open_DailyTaskCommand()
	-- MyPrint("open_DailyTaskCommand")
	-- package.loaded["game.command.OpenDailyTaskCommand"] = nil
	-- local cmd = require("game.command.OpenDailyTaskCommand").create(1)
	-- cmd:send()
end

function guiCommonLocal.open_DailyTaskView()
	package.loaded["game.command.OpenDailyTaskCommand"] = nil
	local cmd = require("game.command.OpenDailyTaskCommand").create(2)
	cmd:send()
end

function guiCommonLocal.on_clickchatmsg( argList )
	if nil == argList then
		return
	end
	if argList:count() <= 0 then
		return
	end
	local id = argList:objectAtIndex(0):getCString()
	if id == "57153" then
		onFireEvent("open_ActivityGoldBox")
	elseif id == "57159" then
		onFireEvent("open_ConsumeActivityView")
	elseif id == "9450292" then
		-- 9450292=大家快来给{0}送鲜花吧！
		if argList:count() ~= 2 then
			return
		end
		local uid = argList:objectAtIndex(1):getCString()
		if uid == GlobalData:call("getPlayerInfo"):getProperty("uid") or uid == "" then
			onFireEvent("open_PlayerFlowerView")
		else
			local dict = CCDictionary:create() 
 		    dict:setObject(CCString:create("GeneralsPopupView"), "name")
 		    dict:setObject(argList:objectAtIndex(1), "uid")
 		    LuaController:call("openPopViewInLua", dict)
		end
	end
end

function guiCommonLocal.on_get_libao_data(  )
	-- 服务器新排序机制
	LiBaoController.getInstance():getExchangeDataRefersh()
end

function guiCommonLocal.funNoFinishIconFlag(dict)
	local flag = DailyTaskController.getInstance():getNoFinishIconFlag()
	dict:setObject(CCBool:create(flag), "ret")
end

function guiCommonLocal.on_createTotemBounder( dict )
	if nil == dict then
		return
	end
	local range = dict:objectForKey("range"):getValue()
	
	local node = myRequire("game.Totem.TotemRange").new(range)
	dict:setObject(node, "rangeNode")
end

function guiCommonLocal.open_NewEquipListView(ref)
	if not ref then return end
	local forgeControl = require('game.equipment.newUI.forge.EquipForgeController'):getInstance()
    if forgeControl:isOpen() then
        -- 跳转新的锻造
        forgeControl:openMainView()
        return
    end
	local WeapType = ref:valueForKey("WeapType"):intValue()
	local view = require("game.equipment.NewEquip.NewEquipListView"):create(WeapType)
	PopupViewController:addPopupInView(view)
end

function guiCommonLocal.open_NewSuitListView(  )
    if isFunOpenByKey("EquipmentAndObsidian_v2021") then
        local view = Drequire("game.equipment.NewEquip.NewSuitListView_v2021"):create()
        PopupViewController:addPopupInView(view)
    else
        local view = Drequire("game.equipment.NewEquip.NewSuitListView"):create()
        PopupViewController:addPopupInView(view)
    end
end

function guiCommonLocal.open_NewEquipView(  )
	CCCommonUtilsForLua.jumpToTarget( 7, "34" )
end

function guiCommonLocal.open_RaceSettingView()
    --【Awen】是否使用新选文明界面
    if CCCommonUtilsForLua:isFunOpenByKey("new_civilization_choose") then
        local view = Drequire("game.civilization.race2.RaceSettingView2"):create()
        PopupViewController:call("addPopupView", view)
    else
		local view = Drequire("game.civilization.raceSetting.RaceSettingView_new"):create()
		PopupViewController:addPopupView(view)
	end
end

function guiCommonLocal.onGetCivilizationBuildCCBName( dict )
	local ccbName = CivilizationController:getBuildingCCBName()
	dict:setObject(CCString:create(ccbName), "ccbName")
end

function guiCommonLocal.open_ChangeNickNameView_fromchat_1(ref)
	if not ref then return end
	local uuid = ref:valueForKey("uuid"):getCString()
	local guide = false
	if ref:valueForKey("guide") then
		guide = ref:valueForKey("guide"):boolValue()
	end
	local view = require("game.role.ChangeNickNameView"):create(uuid, guide)
	view:call("setCallbackNative" , true)
	view:call("setCallbackViewName" , "ChangeNickNameView")
	PopupViewController:addPopupView(view)
end

function guiCommonLocal.on_open_alliance_boss(  )
	PopupViewController:call("addPopupInView", myRequire("game.allianceBoss.AllianceBossView").create()) 
end

function guiCommonLocal.onOpenAllianceDarkCiv(  )
	local DarkCivListView = Drequire('game.darkCivilization.DarkCivListView')
	local view = DarkCivListView:create(2)
    PopupViewController:addPopupView(view)
end

function guiCommonLocal.open_ChangeNickNameView_fromchat_0(ref)
	if not ref then return end
	local uuid = ref:valueForKey("uuid"):getCString()
	local guide = false
	if ref:valueForKey("guide") then
		guide = ref:valueForKey("guide"):boolValue()
	end
	local view = require("game.role.ChangeNickNameView"):create(uuid, guide)
	view:call("setCallbackNative" , false)
	view:call("setCallbackViewName" , "ChangeNickNameView")
	PopupViewController:addPopupView(view)
end

function guiCommonLocal.open_DmmGoldInfoView(dict)
	local view = Drequire("game.CommonPopup.DmmGoldInfoView"):create(dict)
	PopupViewController:addPopupInView(view)
end

function guiCommonLocal.setAntiAddictionData(dict)
	local isAddict = false
	local isAuth = true
	local realName = 0
	local dc = DataController

	if dict then
		local pf = dict["platform"]
		if pf ~= nil then
			if "android" == pf then
				if dict["isAddict"] ~= nil then
					isAddict = dict["isAddict"]
				end
				if dict["isAuth"] ~= nil then
					isAuth = dict["isAuth"]
				end
				dc.isAddict = isAddict
				dc.isAuth = isAuth
			elseif "ios" == pf then
				if dict["realName"] ~= nil then
					realName = tonumber(dict["realName"])
				end
				dc.realName = realName
			end
		end
	end
	-- print("AntiAddictionData: isAddict/isAuth/realName=", isAddict, isAuth, realName)
end

function guiCommonLocal.setLoginDataInfo(dict, newKey)
	if newKey == "lordInfo" then
		local obj = dict:objectForKey("init_time")
		if obj then
			ToNewServerController.getInstance():setInitTime(obj:getCString())
		end
		-- 印记信息
		Drequire('game.role.newHonor.AchievementController'):getInstance():parseLoginData(dict)
	end
end

--------------ZT专用，嘿嘿，避免冲突 Start----------------------
function guiCommonLocal.onNewbeeCastleEvent(data, newKey)
	-- if NewbeeCastleController == nil then
	-- 	NewbeeCastleController = Drequire("game.activity.NewbeeCastle.NewbeeCastleController").new()
	-- end
	NewbeeCastleController:fireCommonEvent(newKey, data)
end

function guiCommonLocal.onPayUserRewardEvent(data, newKey)
	if UserRewardController == nil then
		UserRewardController = Drequire("game.activity.UserReward.UserRewardController").new()
	end
	UserRewardController:fireCommonEvent(newKey, data)
end

function guiCommonLocal.onShowRechargeFeedBack(data)
	if data then
		local isDirectExchange = data:objectForKey("isDirectExchange"):getValue()
		if isDirectExchange then
			YesNoDialog:call("show", getLang("E100076"))
			return
		end
	end
    local view = Drequire("game.LiBao.RechargeFeedBack.RechargeFeedBackView").create(data)
    if view then
    	PopupViewController:call("addPopupView", view)
    else
	    local view = Drequire("game.LiBao.RechargeFeedBack.RechargeFeedBackDefaultView").create(data)
	    PopupViewController:call("addPopupView", view)
	end
end

function guiCommonLocal.onNewRecallEvent(data, newKey)
	NewRecallController:fireCommonEvent(newKey, data)
end

function guiCommonLocal.onCivilizationEvent(data, newKey)
	CivilizationController:fireCommonEvent(newKey, data)
end

function guiCommonLocal.onGetPrestigeDonateTipsTime(dict)
	local donateTime = CivilizationController:getPrestigeDonateTime()
	dict:setObject(CCString:create(donateTime), "donateTime")
	return donateTime
end

function guiCommonLocal.onCreateDragonFeature(dict)
	local NewDragonFunc = Drequire("game.NewDragon.NewDragonFunc")
	local DragonSkinManager = Drequire("game.NewDragon.DragonSkin.DragonSkinManager")
	local data = dictToLuaTable(dict)	
	local dragon3dModel
	if data.skinId and data.skinId ~= "" then
		dragon3dModel = DragonSkinManager:getSkinSpineModel(data.skinId,data.width,data.actionName,data.pro)
	else
		dragon3dModel = NewDragonFunc.getDragonTexture(data.baseId, data.actionName, data.width, data.pro)
	end
	
	if dragon3dModel then
		dict:setObject(dragon3dModel, "3dModel")
	end
	return dragon3dModel
end

function guiCommonLocal.onGetDragonAvatarFeature(dict)
	local DragonSkinManager = Drequire("game.NewDragon.DragonSkin.DragonSkinManager")
	DragonSkinManager:setSkinBaseInfo(dict)
end

function guiCommonLocal.open_luckyDay_View(dict)
	local luckyType = dict.luckyType

	if luckyType == 10 then
		-- 龙升级幸运日
		local dragonInfo = DragonController:call("getActiveDragonInfo")
		if nil == dragonInfo then
			--跳转到龙列表
			local view = Drequire("game.NewDragon.NewDragon_V2.DragonListNewView"):create()			
			PopupViewController:call("addPopupInView", view)
			return
		end
		if CCCommonUtilsForLua:isFunOpenByKey("dragon_new_ui_switch") then
			local view = Drequire("game.NewDragon.NewDragon_V2.DragonListNewView"):create()			
			PopupViewController:call("addPopupInView", view)
			if nil ~= view then					
				local dragonView = view:openDragonViewByUuid(dragonInfo:call("getUuid"),dragonInfo:call("getBaseId"))
				if nil ~= dragonView then
					dragonView:onClickInformation()
				end
			end
		else
			local view = Drequire("game.NewDragon.DragonCave_New"):create({uuid = dragonInfo:call("getUuid")})
			if nil ~= view then
				view:onClickInformation()
			end
			PopupViewController:call("addPopupInView", view)
		end
	elseif luckyType == 11 then
		--阵法演练（抽卡）
		CCCommonUtilsForLua.jumpToTarget("7","68")
	end
end

function guiCommonLocal.onGetWorldCupBuildConfig(dict)
	local tbl = dictToLuaTable(dict)
	if tbl.mapKey == "clash_civilization" then
		local factionCtr = require("game.NewWorld.FactionController").getInstance()
		local index = factionCtr:getIndexByPoint(tbl.pointId)
		local strPic = factionCtr:getIconByIndex(index)
		dict:setObject(CCString:create(strPic), "pic")
	else
		local config = require("game.dragonWorldCup.S4.DragonWorldCupS4Controller").getInstance():getBuildConfig()
		local type = tbl.type
		local pic = config[atoi(type)] and config[atoi(type)].pic or ""
		dict:setObject(CCString:create(pic), "pic")
	end
end

function guiCommonLocal.onCivFortressEvent(dict, newKey)
	CivFortressController:fireCommonEvent(newKey, dict)
end

-- 【Awen】文明堡垒分城
function guiCommonLocal.onCivFortress2Event(dict, newKey)
	CivFortress2Controller:fireCommonEvent(newKey, dict)
end

function guiCommonLocal.onWorldControllerEvent(dict, newKey)
	LuaWorldController:fireCommonEvent(newKey, dict)
end

function guiCommonLocal.onActivityPageController(dict, newKey)
	ActivityPageController:fireCommonEvent(newKey, dict)
end

function guiCommonLocal.onPlayerInfoController(dict, newKey)
	PlayerInfoController:fireCommonEvent(newKey, dict)
end

function guiCommonLocal.onPVEDataCtl(dict, newKey)
	PVEDataCtl:fireCommonEvent(newKey, dict)
end

function guiCommonLocal.onAvatarCommonEvent(dict, newKey)
	require("game.avatar.AvatarController")
	AvatarController:getInstance():fireCommonEvent(newKey, dict)
end

function guiCommonLocal.onNewLoadingEvent(dict)
	local parent = dict:objectForKey("loadingLayer")
	local loadingui_id = dict:objectForKey("loadingui_id"):getCString()
	local result = Drequire("game.loading.newLoadingView"):create(parent, loadingui_id)
	if not result then
		local civType = math.random(0, 3)
		local view = Drequire("game.loading.loadingViewDefaultView")
		return view:create(parent)
	end
end

function guiCommonLocal.onChangeBattleSceneLoadingEvent(dict)
	local parent = dict:objectForKey("loadingLayer")
	local change_type = tonumber(dict:objectForKey("change_type"):getCString())
	local result = Drequire("game.NationalWar.CommonBattleFieldChangeSceneView"):create(parent, change_type)
end

function guiCommonLocal.openCrossBattleStatusView(dict)
	local uid = ""
	if dict and dict.uid then
		uid = dict.uid
	end
	local view = Drequire("game.role.RoleCrossbattleStatusView").create(uid)
	PopupViewController:call("addPopupView", view)
end

function guiCommonLocal.openMilitaryCapabilityView(dict)
	local uid = ""
	if dict and dict.uid then
		uid = dict.uid
	end
	local view = Drequire("game.role.RoleMilitaryCapabilityView").create(uid)
	PopupViewController:call("addPopupView", view)
end
--战斗力构成说明
function guiCommonLocal.openShowFightView(dict)
    local uid = ""
    if dict and dict.uid then
        uid = dict.uid
    end
    local view = Drequire("game.FestivalActivities.FestivalActivitiesExplainView"):create(getLang("683844"))
    PopupViewController:addPopupView(view)
end

function guiCommonLocal.getUserSettingSwitch(dict)
	local switchKey = dict:objectForKey("switchKey"):getCString()

	-- local result = Drequire("game.setting.UserSettingController").getUserSettingByKey(switchKey)
	local result = UserSettingController.getUserSettingByKey(switchKey)
	local value = result and "1" or "0"
	dict:setObject(CCString:create(value), "result")
end

function guiCommonLocal.onActivityDataEvent(dict, newKey)
	ActivityController.getInstance():fireActivityEvent(newKey, dict)
end

function guiCommonLocal.createBuildQueueLineCell(dict, newKey)
	local tbl = dictToLuaTable(dict)
	local node = Drequire("game.buildQueue.BuildQueueLineCell"):create(tbl.buildType or 0)
	if node then
		dict:setObject(node,"cellNode")
	end
end

--------------ZT专用，嘿嘿，避免冲突 Ended----------------------
	
function guiCommonLocal.open_FlowerRank( )
    local prlvPath = "game.rank.PlayerRankListView"
    local PlayerRankListView = Drequire(prlvPath)
    PopupViewController:call("addPopupInView", PlayerRankListView:create(7))
end 

function guiCommonLocal.open_HeroGetRotate( )
    local prlvPath = "game.hero.NewUI.HeroGetRotateView"
    local view = Drequire(prlvPath)
    PopupViewController:call("addPopupInView", view:create("89699","hero_type"))
end 

-- 英雄抽卡
function guiCommonLocal.onHeroLuckDraw(dict, newKey)
    HeroLuckDrawController:fireCommonEvent(newKey, dict)
end

--龙商店
function guiCommonLocal.open_DragonShop( )
    local prlvPath = "game.dragon.DragonShopView"
    local view = Drequire(prlvPath)
    PopupViewController:call("addPopupInView", view:create())
end 

function guiCommonLocal.ActivityListView_New()

	local build_id = SPE_BUILD_HD

	if isFunOpenByKey("special_building_unlock") then
		local levelLimit = atoi(CCCommonUtilsForLua:call("getPropByIdGroup","special_building",tostring(build_id),"open"))
		if levelLimit > 0 and FunBuildController:call("getMainCityLv") < levelLimit then
			 CCCommonUtilsForLua:call("flyHint","","", getLang("169900", CC_ITOA(levelLimit)))
			return
		end
	end
	
	if CCCommonUtilsForLua:isFunOpenByKey("battlefield_activity_merge") then
		local view = Drequire("game.activityCenter.ActivityAndCrossServerView"):create(0)
		PopupViewController:call("addPopupInView", view)
	else
		local view = Drequire("game.activityCenter.ActivityListView_New"):create()
		PopupViewController:call("addPopupInView", view)
    end
end

--------------SHP专用，嘿嘿，避免冲突 Start----------------------
function guiCommonLocal.openDragonGlobalManagerView()
	local managerView = require("game.dragonWorldCup.DragonWorldCupManagerView"):create(true)
	PopupViewController:addPopupInView(managerView)
end

function guiCommonLocal.openDragonWorldCupHallOfFameView()
	local lua_path = "game.dragonWorldCup.hallOfFame.DragonWorldCupHallOfFameView"
	package.loaded[lua_path] = nil
	local view = require(lua_path):create()
	PopupViewController:addPopupInView(view)
end

function guiCommonLocal.openNewDragonVictoryView(param)
	if not param then return end

	local marchData = dictToLuaTable(param)
	local lua_path = "game.dragonWorldCup.DragonWorldCupVictoryView"
	package.loaded[lua_path] = nil
	local view = require(lua_path):create(marchData)
	PopupViewController:addPopupView(view, false, false)
end

function guiCommonLocal.openDragonWorldCupRuleView()
	local view = Drequire("game.dragonWorldCup.S4.Against.S4RuleView").new()
	PopupViewController:addPopupView(view)
end

function guiCommonLocal.openChooseItemView(ref)
	if not ref then return end

	local str = tolua.cast(ref, "CCString")
	if str then
		local itemId = tonumber(str:getCString())
		if CCCommonUtilsForLua:isFunOpenByKey("optional_box_2") then
			local lua_path = "game.CommonPopup.NewSelectInNView"
			local view = Drequire(lua_path):create(itemId)
			PopupViewController:addPopupView(view)
		else
			local lua_path = "game.CommonPopup.SelectInNView"
			local view = Drequire(lua_path):create(itemId)
			PopupViewController:addPopupView(view)
		end
	end
end

function guiCommonLocal.openRewardBoxShowView(ref)
	if not ref then return end

	local str = tolua.cast(ref, "CCString")
	if str then
		local itemId = tonumber(str:getCString())

		local lua_path = "game.CommonPopup.RewardBoxShowView"
		--package.loaded[lua_path] = nil
		local view = Drequire(lua_path):create(itemId)
		PopupViewController:addPopupView(view)
	end
end

function guiCommonLocal.openCrossThroneEntryView()
	local view = Drequire("game.crossThrone.CrossThroneEntryView"):create()
	if view then
		PopupViewController:addPopupInView(view)
	end
end

function guiCommonLocal.openCrossThroneWorldView()
	local worldView = Drequire("game.crossThrone.CrossThroneWorldView"):create()
	if worldView then
		PopupViewController:addPopupInView(worldView)
	end
end

function guiCommonLocal.openCrossThroneBuffView(ref)
	if not ref then return end

	local battleType = ref:valueForKey("battleType"):intValue()
	local buffView = Drequire("game.crossThrone.CrossThroneBuffView").new(battleType)
	PopupViewController:addPopupInView(buffView)
end

function guiCommonLocal.reqCrossThroneBattleRank()
	require("game.crossThrone.CrossThroneManager"):requestBattleRankData()
end

function guiCommonLocal.openCrossThroneHonorView()
	if DynamicResourceController2:call("checkDynamicResource", "crossThrone_face") then
		CCLoadSprite:call("loadDynamicResourceByName", "crossThrone_face")
		local view = Drequire("game.crossThrone.CrossThroneHonorView"):create()
		if view then
			PopupViewController:addPopupInView(view)
		end
	else
		CCCommonUtilsForLua:call("flyHint", "", "", getLang("E100091"))
	end
end

function guiCommonLocal.openExpeditionDonateView()
	local view = Drequire("game.fortress.donate.ExpeditionDonateView"):create()
	if view then
		PopupViewController:addPopupInView(view)
	end
end

--跨服王座操作
function guiCommonLocal.crossThroneOperation(dict)
	require("game.crossThrone.CrossThroneManager"):operation(dict)
end

function guiCommonLocal.addDespotBuildSwitch(vm)
	if vm then
		local world = WorldMapView:call("instance")
		if world and world.addDespotBuildSwitch then
	    	world:addDespotBuildSwitch(vm.cityIndex, vm.switch)
		end
	end
end

--亚特兰斯蒂boss
function guiCommonLocal.openAtlantisBossRaid()
	require("game.AtlantisBossRaid.AtlantisBossRaidController").getInstance():openMainView()
end

--获取 亚特兰斯蒂boss id
function guiCommonLocal.getAtlantisBossRaidId(dict)
    local raidId =   CCCommonUtilsForLua:getPropByIdGroup("data_config","BossRaidId","k1")
    if raidId and raidId ~= "" then 
		dict:setObject(CCString:create(raidId), "id")
	end 
	
end

function guiCommonLocal.getAtlantisBossRaidTime(dict)

	local raidId =   CCCommonUtilsForLua:getPropByIdGroup("data_config","BossRaidId","k1")
    if raidId and raidId ~= "" then 
		local data = RaidSystem:getRaidData(raidId)
		local str = os.date("%Y-%m-%d %H:%M",tonumber(data.dungeonStartTime)/1000).." - ".. os.date("%Y-%m-%d %H:%M",tonumber(data.dungeonEndTime)/1000)
		dict:setObject(CCString:create(str), "timeStr")
	end 
	
end

function guiCommonLocal.openAtlantisBossRaidName(dict)

	local raidId =   CCCommonUtilsForLua:getPropByIdGroup("data_config","BossRaidId", "k1")
    if raidId and raidId ~= "" then 
		
		local data = RaidSystem:getRaidData(raidId)
	    dict:setObject(CCString:create(data.name), "name")
	end 

	
end

--副本活动是否开启
function guiCommonLocal.isRaidStarted(dict)
	local raidId = dict:objectForKey("raidId"):getCString()
	dump("查询的id"..raidId)
	local result = RaidSystem:isRaidStarted(raidId)
	local value = result and "1" or "0"
	dict:setObject(CCString:create(value), "result")
end

--------------SHP专用，嘿嘿，避免冲突 End----------------------

function openChapterAni()
	if ChapterController:getInstance().m_StoryIsOver  == true then 
		return 
	end
	ChapterController.getInstance():openChapterView()
end

--【Awen】检查章节任务是否开启
function guiCommonLocal.onChapterEvent(data, newKey)
	ChapterController.getInstance():fireEventRef(newKey, data)
end

function onOpenReportNickName(dict)
	local tmp = dictToLuaTable(dict)
	local view  =  require("game.Nickname.NicknameView"):create(tmp.uid,tmp.time,tmp.defname)
	PopupViewController:call("addPopupView", view)
end

function getCivPrestigeNameByLevel(dict)
	local level = dict:objectForKey("level")
	level = tolua.cast(level, "CCInteger")
	level = level:getValue()
	local name = CivilizationController:getCivPrestigeNameByLevel(level)
	dict:setObject(CCString:create(name),"name")
	return name
end

function getCivPresigeLevelByType(dict)
	local type = dict:objectForKey("type")
	type = tolua.cast(type, "CCInteger")
	type = type:getValue()
	local level = CivilizationController:getCivPresigeLevelByType(type)
	dict:setObject(CCString:create(level),"curLevel")
	return level
end

function getCivilizationNameByType(dict)
	local type = dict:objectForKey("type")
	type = tolua.cast(type, "CCInteger")
	type = type:getValue()
	local name = CivilizationController:getCivilizationNameByType(type)
	dict:setObject(CCString:create(name),"civiName")
	return name
end

function getIconNameByLevel(dict)
	local level = dict:objectForKey("level")
	level = tolua.cast(level, "CCInteger")
	level = level:getValue()
	local icon = CivilizationController:getIconNameByLevel(level)
	dict:setObject(CCString:create(icon),"icon")
	return icon
end

function onHeroGarrisonViewNew(  )
	local view = Drequire("game.hero.NewHeroGarrison.HeroGarrisonView_new"):create()
	PopupViewController:addPopupInView(view)
end

function onDoubleDragonGarrisonViewNew()
	local prlvPath = "game.NewDragon.NewDragon_V2.DragonGarrisonView"

	if CCCommonUtilsForLua:isFunOpenByKey("double_dragon_garrison") then 
        prlvPath = "game.NewDragon.NewDragon_V2.DoubleDragonGarrisonView"
    end

    local view = Drequire(prlvPath)
    PopupViewController:call("addPopupInView", view:create())
end

function openAllStoreView(  )
	local view = Drequire("game.shop.AllStoreView"):create()
	PopupViewController:addPopupInView(view)
end

function open_PermitView()
	-- local tmp = dictToLuaTable(dict)
	-- dump(tmp,"onOpenReportNickName")
	-- local view  =  require("game.Nickname.NicknameView"):create(tmp.uid,tmp.time,tmp.defname)
	local view  =  require("game.setting.PermitView"):create()
	PopupViewController:call("addPopupView", view)
end

function open_SetupUsernameLockView( )
	local view = Drequire("game.UsernameLock.SetupUsernameLockView"):create()
	PopupViewController:addPopupView(view)
end

function open_CancelUsernameLockView( )
	local view = Drequire("game.UsernameLock.CancelUsernameLockView"):create()
	PopupViewController:addPopupView(view)
end

function open_CrownMainView( )
	if FunBuildController:call("getMainCityLv") < 15  then
		CCCommonUtilsForLua:call("flyHint", "", getLang("5600191"))
		return
	end
	local isInit = require("game.crown.CrownManager").isInit
	if require("game.crown.CrownManager").crown_list == nil  then -- not isInit
		CCCommonUtilsForLua:call("flyHint", "", getLang("5600192"))
		return
	end
	local view = nil 
	if require("game.crown.CrownManager").isNewCrown() then 
		view = Drequire("game.crown.CrownTopView"):create()
	else
		view = Drequire("game.crown.CrownMainView"):create(1)
	end
	PopupViewController:addPopupInView(view)
end

function getDailyTaskNode(dict )
	local view = require("game.Tavern.DailyTaskView"):create()
	dict:setObject(view,"dailytask")

end

function onAddAllianceActiveView(dict )
	local parent = dict:objectForKey("parentNode")
	local viewType = tonumber(dict:objectForKey("viewType"):getValue())
	local view = nil 
	if viewType == 1 then 
		view = Drequire("game.AllianceActive.AllianceActiveRankView"):create()
	else
		view = Drequire("game.AllianceActive.AllianceActiveSalaryView"):create()
	end
	parent:addChild(view)
end

function open_NewMerchantView(dict )
    local view = Drequire("game.CommonPopup.Merchant.NewMerchant.NewMerchantView"):create()
    PopupViewController:addPopupInView(view)
end

function open_ArmyUpgradeView(dict )
	local sourceArmyId = dict:valueForKey("sourceArmyId"):getCString()
	if CCCommonUtilsForLua:call("isFunOpenByKey", "SoldierRecruitment_NewUi") then 
		local view = Drequire("game.armyUpgrade.armyUpgradeView_v2025"):create(sourceArmyId)
		PopupViewController:addPopupInView(view)
	else 
		local view = Drequire("game.armyUpgrade.armyUpgradeView"):create(sourceArmyId)
		PopupViewController:addPopupInView(view)
	end 
   
end

function open_UseMultySpeedView(dict )
	local useTag = dict:valueForKey("useTag"):getCString()
	local timeCost = dict:valueForKey("timeCost"):getCString()
	local speedTypeId = dict:valueForKey("speedTypeId"):getCString()
    local view = Drequire("game.CommonPopup.UseMultySpeedView"):create(useTag, timeCost, 0, speedTypeId)
	PopupViewController:addPopupView(view)
end

function on_GetRewardType(dict )
	local itemId = dict:valueForKey("itemId"):getCString()
	local rwdType = getRewardType(itemId)
	dict:setObject(CCInteger:create(rwdType), "type")
end

function open_MagicDrawView(dict )
    local view = Drequire("game.magic.LuckDraw.MagicLuckDrawView").create()
    PopupViewController:call("addPopupInView", view)
end

function open_MagicBookView(dict )
    local view = Drequire("game.magic.book.MagicBookView").create()
    PopupViewController:call("addPopupInView", view)
end

function open_PermitChooseView(dict )
    local view = Drequire("game.setting.PermitChooseView"):create()
    -- PopupViewController:addPopupView(view)
end

function open_PermitViewForEUView(dict )
    local view = Drequire("game.setting.PermitViewForEU"):create()
    -- PopupViewController:addPopupView(view)
end

function open_PermitDisaViewForEUView(dict )
    local view = Drequire("game.setting.PermitDisapprovalViewForEU"):create(0)
    -- PopupViewController:addPopupView(view)
end

--拍卖行
function open_AuctionHouseView( dict )
	if FunOpenController:isUnlock("fun_auction", true) then
		local cross = GlobalData:call("getPlayerInfo"):getProperty("crossFightSrcServerId")
		if cross and cross ~= -1 then
			LuaController:flyHint("", "", getLang("9440926"))   --跨服状态,不能开启拍卖行
			return 
		end
	
		--先获取数据，活动不开启，inActivity=0
		AuctionHouseController:pullAuctionHouseViewData()
	end
end

function dumpDict( dict )
	local tbl = dictToLuaTable(dict)
end

function guiCommonLocal.onOpen_FangJianBeiView(dict)
	local FangJianBeiView = Drequire("game.FangJianBei.FangJianBeiView")

	local view = FangJianBeiView:create()

	PopupViewController:addPopupInView(view)
end


function getCivilizationIconByType( dict )
	local tbl = dictToLuaTable(dict)
	local icon_file = "CivilizationRace_1.png"
	if tbl.civilization_type == 2 then
		icon_file = "CivilizationRace_2.png"
	elseif tbl.civilization_type == 3 then
		icon_file = "CivilizationRace_3.png"
	elseif tbl.civilization_type == 4 then
		icon_file = "CivilizationRace_4.png"
	elseif tbl.civilization_type == 5 then
		icon_file = "CivilizationRace_5.png"
	end
	dict:setObject(CCString:create(icon_file),"icon")
end

function open_EquipmentRecastView( dict )
	-- local uuid = dict:objectForKey("uuid")
	
	local uuid = dict:valueForKey("uuid"):getCString()
	local view = open_EquipmentRecastViewByKey(uuid)
	PopupViewController:addPopupInView(view)
end

function open_EquipmentRecastViewByKey(uuid)
	local isOpen = CCCommonUtilsForLua:isFunOpenByKey("auto_recast") 
	local view = nil
	if isOpen then
		view = Drequire("game.equipment.NewEquip.EquipmentRecastViewNew"):create(uuid)
	else
		view = Drequire("game.equipment.NewEquip.EquipmentRecastView"):create(uuid)
	end
	return view
end


function open_GoodsRewardListView( dict )
	local rewardVec = string.split(dict:valueForKey("rewardId"):getCString(), "|")
	local rewardId = rewardVec[1]
	local rwd = GlobalData:call("getCachedRewardData", rewardId)
    local rwdData = arrayToLuaTable(rwd)

    if #rwdData == 0 then
	    GlobalData:call("checkAndRequestRewardData", rewardId)
    end
    local titleName
    if #rewardVec < 2 then  
	    titleName = getLang("9200246")
	else
		if tonumber(rewardVec[2]) == 0 then 
			titleName = getLang("9200246")
    	else 
    		titleName = getLang("9200247")
    	end
    end
	if not string.isNilOrEmpty(rewardVec[3]) and rewardVec[3] ~= "0" then --赛季箱
		local ctl = require("game.SkyCity.Bag.SkyCityBagController").getInstance()
		local rewardData = ctl:getRewardAwardById(rewardId)
		if not table.isNilOrEmpty(rewardData) then
			rwdData = rewardData
		else
			ctl:reqGetAward(rewardId, function(rewardData) 
				local view = Drequire("commonView.RewardListShowView"):create({rewardId = rewardId, reward = rewardData, btnName = getLang("101274"), titleName = titleName, rewardInfo = rewardVec})
				PopupViewController:addPopupView(view)
			end, true)
			return
		end
	end

	local view = Drequire("commonView.RewardListShowView"):create({rewardId = rewardId, reward = rwdData, btnName = getLang("101274"), titleName = titleName, rewardInfo = rewardVec})
	PopupViewController:addPopupView(view)
end

function guiCommonLocal.onOpen_OneRechargeView()

	local act = ActivityController:call("getActObj", "57190")
	if act and act:getProperty("endTime") then
		local now = LuaController:call("getWorldTime")
		if now >= act:getProperty("endTime") then
			LuaController:flyHint("","",getLang("102517"))
			return false
		end
	else
		LuaController:flyHint("","",getLang("102517"))
		return false
	end

	local view = Drequire("game.activity.OneRecharge.OneRechargeView"):create()
	PopupViewController:addPopupInView(view)
end


function guiCommonLocal.onOpen_NewAllianceBossPopupView (dict)
	local NewAllianceBossPopupView = Drequire("game.allianceBossNew.NewAllianceBossPlaceView")
	local view = NewAllianceBossPopupView.create(dict)
	PopupViewController:call("addPopupView", view)
end

-- 建造界面
function guiCommonLocal.onOpen_TerritoryHospitalPopupView (dict)
	local TerritoryHospitalPopupView = Drequire("game.allianceTerritory.TerritoryHospitalPopupView")
	local view = TerritoryHospitalPopupView.create(dict.point)
	PopupViewController:call("addPopupView", view)
end

function guiCommonLocal.onOpen_AllianceHospitalPopupView (dict)
	local AllianceHospitalPopupView = Drequire("game.allianceTerritory.AllianceHospitalPopupView")
	local view = AllianceHospitalPopupView.create(dict.uid, dict.point)
	PopupViewController:call("addPopupInView", view)
end

function guiCommonLocal.on_sendAllianceHospitalCancelCmd (dict)
	Drequire("game.allianceTerritory.AllianceHospitalCmd")('cancel', dict):send()
end

function guiCommonLocal.onOpen_AllianceHospitalTreatPopupView ()
	local AllianceHospitalTreatPopupView = Drequire("game.allianceTerritory.AllianceHospitalTreatPopupView")
	local view = AllianceHospitalTreatPopupView.create()
	PopupViewController:call("addPopupInView", view)
end

function guiCommonLocal.on_AllianceHospitalCureFinish (tbl)

	Drequire("game.allianceTerritory.AllianceHospitalController")
	local ctl = AllianceHospitalController.getInstance()
	ctl:cureFinish(tbl.quid)
end

function guiCommonLocal.openPveStartView()
	local view = Drequire("game.Training.PveStartView").create()
	PopupViewController:call("addPopupInView", view)
	-- body
end

local function openPveMapView( )
	local view = Drequire("game.Training.PveMapView").create()
	PopupViewController:call("addPopupInView", view)
end

function guiCommonLocal.createTrainingMapNode( dict)
	local tmp = dictToLuaTable(dict)
	--local node = Drequire("game.Training.PveMapNode"):create(tmp.index)
	local node = Drequire("game.Training.PveMapNode_v2"):create(tmp.index)
	dict:setObject(node,"node")
end
function guiCommonLocal.marchForPve(dict)
	local dataController = require("game.Training.PveDataController")
	PveDataController:getInstance():sendChallengePve(dict)
end

function guiCommonLocal.setPveArmyData(dict)
	local dataController = require("game.Training.PveDataController")
	PveDataController:getInstance():refreshArmInfoInPve(dict)
end
function guiCommonLocal.openHeroList(dict)
	local view = Drequire("game.Training.PveHeroListView"):create()
	PopupViewController:call("addPopupView", view)
end

function guiCommonLocal.refreshStarInfo( dict )
	local PveDataController = require("game.Training.PveDataController")
	local total_star = PveDataController:getInstance().m_totalStar
	dict:setObject(CCString:create(total_star),"total")
end

function guiCommonLocal.createPveMapOver( dict )
------------宝箱奖励部分
--	local  m_belowNode = dict:objectForKey("m_belowNode")
--	local  titleNode   = dict:objectForKey("titleNode")
	--local PveController = require("game.Training.PveController")
	--PveController:getInstance():setRewardInfo(m_belowNode,data)
	--Drequire("game.Training.PveMainBoxNode"):create(m_belowNode,titleNode)

    Drequire("game.Training.HeroPveMainView_v2"):create(dict)
end

function guiCommonLocal.setHeroPveViewNum()
	local PveDataController = require("game.Training.PveDataController").getInstance()
	PveDataController:setHeroPveViewNum(1)
end

function guiCommonLocal.addBuildingOnPve(dict)
	local PveController = require("game.Training.PveController")
	-- PveController:getInstance():getChallenge()
	PveController:getInstance():addSelBuildingfOnMap(dict)

end

function getMapFile(dict)
	local PveController = require("game.Training.PveController")
	PveController:getInstance():getMapFile(dict)
end

function guiCommonLocal.addStarProgressNode( dict)
	local  parent = dict:objectForKey("m_starNode")
	local m_titleTxt =  dict:objectForKey("m_titleTxt")
	local node = Drequire("game.Training.PveLevelProgressNode"):create(parent,m_titleTxt)

end

function guiCommonLocal.clearPveLevel( ... )
	local PveController = require("game.Training.PveController")
	PveController:getInstance():clear()
end

function guiCommonLocal.removePopUpMenu( dict )
	local PveController = require("game.Training.PveController")
	PveController:getInstance():removeTilePopUpMenu()
	-- body
end
function guiCommonLocal.onOpen_ProductionSoldierView(dict)
	if not dict then return end
	local m_buildingKey = tonumber(dict.m_buildingKey)
	--local info_get = dict["1"]
	local lua_path = "game.productionSoldier.ProductionSoldierView"
	if CCCommonUtilsForLua:call("isFunOpenByKey", "SoldierRecruitment_NewUi") then 
		lua_path = "game.productionSoldier.ProductionSoldierView_v2025"
	end
	package.loaded[lua_path] = nil
	
	local view = require(lua_path):create(m_buildingKey)
	PopupViewController:call("addPopupInView", view)
	if dict.m_armyId ~= nil then
		local m_armyId = tostring(dict.m_armyId)
		local m_needNum = tonumber(dict.m_needNum)
		view:setSoldierIdAndNum(m_armyId,m_needNum)
	end
 
end

function guiCommonLocal.onOpen_HeroPopupViewForLua(dict)
	local lua_path = "game.newHero.HeroPopupViewForLua"
	package.loaded[lua_path] = nil

	local view = Drequire(lua_path):create()
	PopupViewController:call("addPopupView", view)
end
function guiCommonLocal.getNeutralSaveStatus( dict )
	dict:setObject(CCString:create(NeutralLandManager.neutralSaveStatus), "neutralSaveStatus") 
	return NeutralLandManager.neutralSaveStatus
end

function open_alliance_legend(  )
    if FunOpenController:isUnlock("alliance_tournament", true) == false then
        return false
    end
	local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
	local allianceInfo = playerInfo:getProperty("allianceInfo")
	local obj = ActivityController:call("getInstance"):call("getActObj", "57235")
	if obj ~= nil then
		local st = obj:getProperty("startTime")
		local et = obj:getProperty("endTime")
		local now = GlobalData:call("getWorldTime")
		if now > et or now < st then
			local function fun(  )
		    end
			YesNoDialog:call("show", getLang("160637"), cc.CallFunc:create(fun)) --160637=该联盟活动暂未开启
			return
		end
	end
	AllianceLegendManager.getInstance():getQuestListData()
end

function guiCommonLocal.openDragonTowerRewardsView(dict)
	if nil == dict then
		return
	end

	local view = Drequire("game.dragonTower.DragonTowerRewardsView"):create(dict)
	PopupViewController:call("addPopupView",view)
end

function guiCommonLocal.openDragonTowerRankView()
     local view = Drequire("game.dragonTower.DragonTowerRankList"):create()
     PopupViewController:call("addPopupInView",view)
end

function guiCommonLocal.checkDragonTowerRewardsData()
	local DragonTowerRewardsController = require("game.dragonTower.DragonTowerRewardsController")
	DragonTowerRewardsController.getInstance():initDataFromSever()
end

function guiCommonLocal.on_checkIsInSaveZone( dict )
	local tbl = dictToLuaTable(dict)
	local point = {}
	point.x = tbl.pointX
	point.y = tbl.pointY
	local isSave = NeutralLandManager.checkIsInSaveZone(point)
	dict:setObject(CCBool:create(isSave), "isSave")
	local tbl = dictToLuaTable(dict)
	return isSave
end

function guiCommonLocal.on_luckyReturn (dict)
	-- local status = tolua.cast(ref, "CCInteger"):getValue()
	local tbl = dictToLuaTable(dict)
	local status = tonumber(tbl.lucky_return)
	local endTime = tonumber(tbl.lucky_return_endTime)
	ToNewServerController.getInstance():setStatus(status, endTime)	
	--王者归来活动开启了再下载资源
	if isFunOpenByKey("gift_sync_res") == false and ActivityController.getInstance():isActivityOpen("57242") then		
		ToNewServerController.getInstance():checkGiftDown()
	end	
	if tbl.invite_times then
		local invite_times = tonumber(tbl.invite_times)
		ToNewServerController.getInstance():setInviteTimes(invite_times)
	end
	return true
end

function guiCommonLocal.get_luckyReturn(dict)
	if not dict then
		return
	end
	local ctl = ToNewServerController.getInstance()
	local now = GlobalData:call("getTimeStamp")
	if ctl.status == 4 and ctl.chooseEndTime >= now then
		dict:setObject(CCString:create("1"), "isLuckyReturn")
	else
		dict:setObject(CCString:create("0"), "isLuckyReturn")
	end
end

function guiCommonLocal.open_select_throne_time(  )
	local view = Drequire("game.NewKingdomWar.NewWarBuildInfo"):create()
	PopupViewController:call("addPopupView", view)
end


function guiCommonLocal.get_kingdom_war_time_str( dict )
	local tbl = dictToLuaTable(dict)
	local timeIndex = tbl.timeIndex
	local timeStr = NewKingdomWarController:getBattleTimeStr(timeIndex)
	dict:setObject(CCString:create(timeStr), "timeStr")
	return timeStr
end

function guiCommonLocal.onOpen_PlayerFlowerViewForLua( dict )
	local tbl = dictToLuaTable(dict)
	local view = Drequire("game.player.FlowerGetPopupView"):create(tbl)

	if view then 
		local popupController = PopupViewController:call("getInstance")
		if tonumber(popupController:call("getCurrViewCount")) == 0 and not popupController:call("getPrincessShow") then
			popupController:call("addPopupView", view)
		else
			popupController:call("pushPop", view, true)
		end
	end
end

function guiCommonLocal.postIsHeroUnlockInList( dict )
	local HeroManager = require("game.hero.HeroManager")
	HeroManager.postIsHeroUnlockInList(dict)
end
function guiCommonLocal.open_TreasureFamActivityView(  )
    local mlv = FunBuildController:call("getMainCityLv") -- 玩家主城等级
    if mlv < TreasureFamManager.m_castleLimit then
        local function fun(  )
        end
        YesNoDialog:call("show", getLang("160639", TreasureFamManager.m_castleLimit), cc.CallFunc:create(fun)) --160639=该活动需要您的城堡到达{0}以上
    else
        local view = Drequire("game.TreasureFam.TreasureFamMainView"):create()
        PopupViewController:call("addPopupInView", view)
    end
end
function guiCommonLocal.setTreasureFamMonsterArmyData( dict )
	dict:setObject(CCString:create(TreasureFamManager.m_monsterSoldiersStr), "armyStr")
	dict:setObject(CCString:create(TreasureFamManager.m_monsterMarchLimit), "armyLimit")
end
function guiCommonLocal.marchForTreasureMonster( dict )
	TreasureFamManager:marchForTreasureMonster(dict)
end
function guiCommonLocal.marchForTreasureMine( dict )
	TreasureFamManager:marchForTreasureMine(dict)
end
function guiCommonLocal.openCacheBattleWin( dict )
	
	local PveController = require("game.Training.PveController")
	PveController:getInstance():openCacheBattleWin()
end

function guiCommonLocal.checkAbortReport( dict ) --战报为C++ cmd 返回消息后打开 有可能延迟，如果LUA 界面已经关闭。 就没必要再打开战报界面
	local PveController = require("game.Training.PveController")
	PveController:getInstance():chenkAbortBattleReport(dict)
end

--每月签到
function guiCommonLocal.onOpen_integrateSignInView()
	local view = Drequire("game.WelfareIntegrate.WelfareIntegrateMainView"):create()
	PopupViewController:addPopupInView(view)
end

-- 全服名人录
function guiCommonLocal.onOpen_FamousRank()
	local view = Drequire("game.rank.NewAllRankListView"):create() -- 2019-10-25 hyp 默认切换到全球页面
	if view then
		PopupViewController:addPopupInView(view)
	end
end

-- 【awen】获取当前是否有进阶龙
function guiCommonLocal.onDragonConfig( data, newKey )
	require('game.NewDragon.DragonConfig'):onDragonConfig(newKey, data)
end

-- 【Awen】士兵进阶
function guiCommonLocal.onArmyUp( data, newKey )
	require('game.army.ArmyController'):fireEventRef(newKey, data)
end

-- 【Awen】视频广告
function guiCommonLocal.onAdVideo( data, newKey )
	require("game.controller.LuaAdController").getInstance():fireEventRef(newKey, data)
end

-- 【Awen】新加速
function guiCommonLocal.onUseSpeedUp( data, newKey )
	require("game.speedup.UseSpeedUpController").getInstance():fireEventRef(newKey, data)
end

-- 【Awen】功能开关
function guiCommonLocal.onFunOpen( data, newKey )
	FunOpenController:fireEventRef(newKey, data)
end

-- 通用解锁条件检查：转发至 UnlockController
-- newKey:
--   "checkTableField" - 检查表字段解锁条件
--   "startBatch"      - 开始批量检查会话
--   "finishBatch"     - 结束批量检查会话，统一弹框
function guiCommonLocal.onUnlockCheck(data, newKey)
	local UnlockController = require("unlock_system.UnlockController")
	if newKey == "checkTableField" then
		local tbl = dictToLuaTable(data)
		local unlocked = UnlockController.getInstance():checkTableFieldUnlock(
			tbl["tableName"], tbl["key"], tbl["fieldName"]
		)
		data:setObject(CCString:create(unlocked and "1" or "0"), "unlocked")
	elseif newKey == "startBatch" then
		UnlockController.getInstance():startBatchCheck()
	elseif newKey == "finishBatch" then
		local view = UnlockController.getInstance():finishBatchCheck()
		if view then
			PopupViewController:addPopupView(view)
		end
	-- elseif newKey == "getHintView" then
	-- TODO: 后续扩展，返回解锁提示 view 数据
	end
end

-- 【Awen】打开首杀奖励
function guiCommonLocal.onFirstKillReward( data )
	local view = Drequire("game.CommonPopup.FirstKillRewardView").create(data)
	PopupViewController:addPopupView(view)
end

-- 【Awen】打开战报提示
function guiCommonLocal.onBattleReportTip( data )
	Drequire("game.CommonPopup.BattleReportTipView").create(data)
end

-- 【Awen】建筑升级后
function guiCommonLocal.onBuildingUp( data, newKey )
	require("game.controller.BuildingUpController"):fireEventRef(newKey, data)
end

-- hxq士兵技能转化
function guiCommonLocal.openGlory6SkillChangeView()
	local view = Drequire("game.Glory6.Glory6SkillChangeView"):create()
	if view then
		PopupViewController:addPopupInView(view)
	end
end
--hxq 打开四周年赠送道具界面
function guiCommonLocal.openFourthAnniversaryGiftView(data)
	if nil == data then
		return
	end
	local itemId = tonumber(data["itemId"])
	local FourthAnniversaryBlessData = require("game.activity.FourthAnniversary.FourthAnniversaryBlessData").getInstance()
	FourthAnniversaryBlessData:checkSendGiftCondition(itemId)
end
--hxq 打开四周年集画活动界面
function guiCommonLocal.openFourthAnniversaryBlessView()
	local FourthAnniversaryBlessData = require("game.activity.FourthAnniversary.FourthAnniversaryBlessData").getInstance()
	if FourthAnniversaryBlessData:isActiveOpen() then
		local view = Drequire("game.activity.FourthAnniversary.FourthAnniversaryView"):create(3)
		PopupViewController:addPopupView(view)
	else
		CCCommonUtilsForLua:call("flyHint", "", "", getLang("146313"))
	end
end

--【Awen】军团降临限时活动
function guiCommonLocal.onTrainingTroopsEvent( data, newKey )
	local TrainingTroopsController = require('game.Training.troops.TrainingTroopsController')
	TrainingTroopsController.getInstance():fireEventRef(newKey, data)
end

-- 文明堡垒限时活动
function guiCommonLocal.onCivilizationTimeLimitedEvent( data, newKey )
	local CivilizationTimeLimitedController = require('game.civilization.CivilizationTimeLimited.CivilizationTimeLimitedController')
	CivilizationTimeLimitedController.getInstance():fireEventRef(newKey, data)
end

--【Awen】王者之路
function guiCommonLocal.onKingRoad( data, newKey )
	local KingRoadController = require('game.WelfareIntegrate.kingRoad.KingRoadController')
	KingRoadController.getInstance():fireEventRef(newKey, data)
end

--【Awen】龙塔扫荡结果界面
function guiCommonLocal.onDragonTowerSweepResult( data )
	local view = Drequire("game.NewDragon.DragonTowerSweepResultNew").create(data)
	if view then
		PopupViewController:addPopupInView(view)
	end
end

-- 【Awen】新手士兵援助
function guiCommonLocal.onArmyAid( data, newKey )
	require("game.army.ArmyAidController").getInstance():fireEventRef(newKey, data)
end

-- 【Awen】新战报
function guiCommonLocal.onMailManager( data, newKey )
	require("game.Mail.MailManager").getInstance():fireEventRef(newKey, data)
end

--【Awen】装备宝石
function guiCommonLocal.onEquipmentGem( data, newKey )
	require("game.equipment.gem.EquipmentGemController").getInstance():fireEventRef(newKey, data)
end

--【Awen】物品奖励信息
function guiCommonLocal.onItemRewardInfo( data, newKey )
	require("game.controller.ItemRewardController").getInstance():fireEventRef(newKey, data)
end

--【Awen】使用道具
function guiCommonLocal.onUseTool( data )
	local view = Drequire("game.CommonPopup.ToolNumSelectView"):createByData(data)
    PopupViewController:addPopupView(view)
end

--【Awen】装备icon
function guiCommonLocal.onEquipmentIcon( dict )
	Drequire("game.equipment.EquipmentIcon"):create(dict)
end

--【Awen】城内警报
function guiCommonLocal.onCityAlarm( data, newKey )
	-- 新手士兵援助警报
	if CCCommonUtilsForLua:isFunOpenByKey("new_player_troops") then
		require("game.army.ArmyAidController").getInstance():fireEventRef(newKey, data)
	end
end

--【Awen】领主死斗
function guiCommonLocal.onFightDeath( data, newKey )
	require("game.fightDeath.FightDeathController").getInstance():fireEventRef(newKey, data)
end

function guiCommonLocal.open_ChapterTasksView(data)
	require("game.ChapterTasks.ChapterTasksMgr").getInstance():fireEventRef("open_ChapterTasksView", data)
end

-- ChapterTasks C++ 数据回流入口。
function guiCommonLocal.onChapterTasksEvent(data, newKey)
	require("game.ChapterTasks.ChapterTasksMgr").getInstance():fireEventRef(newKey, data)
end

--打气 更新 uid
function guiCommonLocal.onFiveballoonResult( data )
    local tbl =  arrayToLuaTable(data)
	require("game.FestivalActivities.FiveAnniversary.FestivalActBalloonWarNodeCtr").getInstance():refreshDaqiUid(tbl)
end



function guiCommonLocal.onBalloonMoveCdResult( data )
    local tbl =  dictToLuaTable(data)
    require("game.FestivalActivities.FiveAnniversary.FestivalActBalloonWarNodeCtr").getInstance():refreshMoveCD(tbl)
end

function guiCommonLocal.open_ItemRedPackageView( data )
    if data.id then
       require("game.FestivalActivities.FestivalActRedPacketCtr").getInstance():reqGetRedPacket(data.id)
    end

end

function guiCommonLocal.open_ItemRedPackageViewNew( data )
    if data then
	   
	   if CCCommonUtilsForLua:isFunOpenByKey("red_envelope_alliance") and string.find(data.id,"redEnvelopeAlliance")~= nil  then
		 
		  require("game.FestivalActivities.CommonRedPacketCtr").getInstance():openGetRedPacket(data)
	      return
	   end
       require("game.FestivalActivities.FestivalActRedPacketCtr").getInstance():openGetRedPacket(data)
    end
end

-- 【Awen】引导打开view
function guiCommonLocal.onLuaViewForGuide( data, newKey )
	Dprint("guiCommonLocal.onLuaViewForGuide", newKey)
	if newKey == "openChapterIntro" then	--打开章节介绍（黑屏白字）
		ChapterController.getInstance():openChapterIntroView(data)
	elseif newKey == "openChapterView" then	--打开章节界面
		ChapterController.getInstance():openChapterView()
	elseif newKey == "openMainCityUpResult" then	--打开建造升级结果界面
		local view = Drequire("game.buildingUpView.MainCityUpResultView").create(data)
		PopupViewController:call("addPopupView", view)
	elseif newKey == "openRaceSettingView" then		--打开选择文明界面
		local showType = "1"
		if data then
			showType = data:valueForKey("para"):getCString()
		end
		CivilizationController:fireCommonEvent("openRaceSettingView", CCInteger:create(showType))
	elseif newKey == "openShowChapterIcon" then	--显示章节入口图标
		CCSafeNotificationCenter:postNotification("UiCompoentLuaLayer:animChapter")
	elseif newKey == "openHideChapterIcon" then	--隐藏章节入口图标
		CCSafeNotificationCenter:postNotification("UiCompoentLuaLayer:animHideChapter")
	elseif newKey == "openKingRoadDialog" then	--打开王者之路引导对话框
		local KingRoadController = require('game.WelfareIntegrate.kingRoad.KingRoadController')
		KingRoadController.getInstance():fireEventRef("openDialog")
	elseif newKey == "openGuideHint" then
		local view = Drequire("game.guide.GuideHintDialog").create(data)
        PopupViewController:addPopupView(view)
	elseif newKey == "openGuideSpine" then
		local view = Drequire("game.guide.GuideSpineDialog").create(data)
        PopupViewController:addPopupView(view)
	elseif newKey == "openGuideEternalNight" then
		local view = Drequire("game.guide.GuideEternalNightDialog").create(data)
        PopupViewController:addPopupView(view)
    elseif newKey == "openGuideBattleBook" then
        local view = Drequire("game.BattleBook.BattleBookGuide"):create(data)
        PopupViewController:addPopupView(view)
	elseif newKey == "openNCCircus" then
       require("game.NightCity.dockCity.NCCircusCtl"):getInstance():showPopView()
    end
end

--【Awen】装扮图鉴
function guiCommonLocal.onDressIntroduction( data, newKey )
	DressIntroductionController:fireEventRef(newKey, data)
end

--【Awen】日常奖励
function guiCommonLocal.onWelfareIntegrate( data, newKey )
	require("game.WelfareIntegrate.WelfareIntegrateMainController"):fireEventRef(newKey, data)
end

--【Awen】快速切换装备
function guiCommonLocal.onQuickSwitchEquipment( data, newKey )
    local QuickEquipmentController_v2020 = require("game.QuickEquipment_v2020.QuickEquipmentController_v2020")
    if QuickEquipmentController_v2020.getInstance():isUsingQuickEquipV2020() then
        require("game.QuickEquipment_v2020.QuickSwitchEquipmentController_v2020").getInstance():fireEventRef(newKey, data)
    else
        Drequire("game.QuickEquipment.QuickSwitch.QuickSwitchEquipmentController").getInstance():fireEventRef(newKey, data)
    end
end

--【Awen】获取城内士兵信息
function guiCommonLocal.onCityArmyData( data, newKey )
	require("game.controller.CityArmyDataController").getInstance():fireEventRef(newKey, data)
end

--【Awen】联盟boss
function guiCommonLocal.onActAllianceBoss( data, newKey )
	require("game.controller.ActBossController").getInstance():fireEventRef(newKey, data)
end

-- 14级天使兵
function guiCommonLocal.onAngelArmy( data, newKey )
	require("game.army.angel.AngelArmyController").getInstance():fireEventRef(newKey, data)
end

-- 打开试炼场排行榜
function guiCommonLocal.onTrainingRank( data, newKey )
	local view = Drequire("game.CommonPopup.TrainingRankView").create()
	PopupViewController:addPopupInView(view)
end

-- 展示奖励概率
function guiCommonLocal.onRewardListRate( data, newKey )
	if data then
		data = arrayToLuaTable(data)
		local view = Drequire("game.CommonPopup.RewardListRateView"):create(data)
		PopupViewController:addPopupView(view)
	end
end

function guiCommonLocal.onModifyGift( data, newKey )
	require("game.LiBao.ModifyLibaoMgrV1").getInstance():fireEventRef(newKey, data)
end

-- 码头奖励
function guiCommonLocal.onCargoReward()
	if not require("game.ImperialScene.ImperialSceneZoneUnlockManager").getInstance():isOpen("52121004") then
		return
	end
	local view = Drequire("game.CommonPopup.CargoRewardDialog"):create()
	PopupViewController:addPopupView(view)
end

-- 分区域解锁
function guiCommonLocal.onZoneUnlock( data, newKey )
	require("game.ImperialScene.ImperialSceneZoneUnlockManager").getInstance():fireEventRef(newKey, data)
end

-- 初始化完成
function guiCommonLocal.onInitFinish()
	require("game.controller.InitFinishController").getInstance():reqData()
	setDrequireEnable(true)
end

-- 英雄多卡池
function guiCommonLocal.onHeroRecruit( data, newKey )
	require("game.hero.recruit.HeroRecruitController").getInstance():fireEventRef(newKey, data)
end

-- 引导
function guiCommonLocal.onGuideLua( data, newKey )
	require("game.guide.LuaGuideController").getInstance():fireEventRef(newKey, data)
end

-- 永夜城
function guiCommonLocal.onNightCity( data, newKey )
	NightCityController:getInstance():fireEventRef(data, newKey)
end

-- 决战暗影岛
function guiCommonLocal.onNightArena( data, newKey )
	require("game.NightArena.NA_Controller").getInstance():fireEventRef(newKey, data)
end

-- 分享
function guiCommonLocal.openCommonShareView(dict)
	local tbl = dictToLuaTable(dict)
	local shareType = tbl.shareType
	local shareId   = tbl.shareId
	local shareLink = tbl.shareLink
	local callback  = tbl.callback
	local shareTag  = tbl.shareTag
	local view = Drequire("game.CommonPopup.CommonShareView"):create(shareType, shareId, shareLink, callback, shareTag)
	if view and view:hasAnyShareChannel() then
		PopupViewController:addPopupView(view)
	else
		--目前没有C调用该接口，先注释掉，有应用场景的请测试下
		-- if callback then
		-- 	callback()
		-- end
	end
end

function guiCommonLocal.openDragonNodeIcons(dict)
     
	local unlockLevel = UiCompoentControoller.getDragonUnLockLevel()
	if FunBuildController:call("getMainCityLv") < unlockLevel   then
		 CCCommonUtilsForLua:call("flyHint","","", getLang("169900", unlockLevel))
		return
	end
	
	local node = dict:objectForKey("node")
	local view = Drequire("game.NewDragon.NewDragon_V2.DragonNodeIcons"):create(dict)
	if view then
		node:addChild(view)
	end
end
function  guiCommonLocal.onH5CallGame(dict)
  local data = dictToLuaTable(dict)
   if data.param then
       require("game.controller.H5CallGameController").parseH5CallGame(data.param)
   end
end
function guiCommonLocal.openActivityDayMakexxxSendGiftView(data)
	if data then
		local para1 = CCCommonUtilsForLua:call("getPropByIdGroup", "goods", data["itemId"], "para1")
		local tbl = string.split(para1,";")
		require("game.FestivalActivities.FestivalActivitiesMakexxxController").getInstance():openMailWriteByStoreBagView(data.itemId,tbl[2])
	end
end

function guiCommonLocal.onProcessSndGiftMailInLua(dict)
	local data = dictToLuaTable(dict)
	require("game.FestivalActivities.FestivalActivitiesMakexxxController").getInstance():sendGiftMail(data)
end

function guiCommonLocal.openActivityDayMakexxxView(data)
	local para1 = CCCommonUtilsForLua:call("getPropByIdGroup", "goods", tostring(data.itemId), "para1")
	local tbl = string.split(para1,";")
	CCCommonUtilsForLua.jumpToTarget(tbl[1],tbl[2])
end

function guiCommonLocal.open_UserLockedView()
	DataController.UserLockedController:showUserLockView()
end

function guiCommonLocal.open_EquipmentRankView()
	local view = Drequire("game.equipment.EquipRank.EquipmentInfoView"):create()
	PopupViewController:addPopupInView(view)
end

function guiCommonLocal.open_HeroRecruitRankView()
	--433000
	local qid = QueueController:call("getMinTimeQidByType", QueueType.TYPE_BUILDING)
	if qid ~= QID_MAX then
        local allQueuesInfos = GlobalData:call("shared"):call("allQueuesInfo")
        local info = allQueuesInfos[qid]
		local id = info:getProperty("itemId")
		if id == 433000 then
			return
		end
	end
	
	local view = Drequire("game.hero.NewUI_v2.HeroRecruitRankView"):create()
	PopupViewController:addPopupInView(view)
end

function guiCommonLocal.open_ShuaHaoPingView(  )
	local view = Drequire("game.ShuaHaoPing.ShuaHaoPingView"):create()
	PopupViewController:addPopupView(view)
end

function guiCommonLocal.send_ChaPingCmd(dict)
	local comment = dict:valueForKey("comment"):getCString()
	local sendType = dict:valueForKey("type"):intValue()
	local cmd = Drequire("game.ShuaHaoPing.ShuaHaoPingCmd").create(comment, sendType)
	cmd:send()
end

function guiCommonLocal.open_longjingInfoView( dict )
	local uuid = dict:valueForKey("uuid"):getCString()
	local view = Drequire("game.longjing.LongjingInfoView"):create(uuid)
	PopupViewController:addPopupView(view)
end

function guiCommonLocal.open_CrystalGetRotate( ) --水晶转盘
    local view = Drequire("game.hero.NewUI.HeroGetRotateView"):create("89698","crystal_type")
    PopupViewController:call("addPopupInView", view)
end 

function guiCommonLocal.open_EquipmentUpgradeView( dict ) --装备强化
	local uuid = dict:valueForKey("uuid"):getCString()
	local view = Drequire("game.equipment.EquipmentUpgrade.EquipmentStrengthView"):create(uuid)
	PopupViewController:addPopupView(view)
end

--幸运回归，小公主首弹
function guiCommonLocal.open_LuckyReturnNPCView( )
	local dialog1 = getLang("4249606")
	local dialog2 = getLang("4249607")
	local dialogs = {dialog1,dialog2}
	if LuaNpcTalkView == nil then
		require("game.CommonPopup.LuaNpcTalkView")
	end
	local view = LuaNpcTalkView.create(dialogs,0)
	if view ~= nil then
		local function callBack( )
			CCSafeNotificationCenter:postNotification("LuckyReturnNodeIcon.showGuide")
		end
		local showEntrance = cc.UserDefault:getInstance():getBoolForKey("show_lucky_return_entrance", false)
		if not showEntrance then
			cc.UserDefault:getInstance():setBoolForKey("show_lucky_return_entrance", true)
			cc.UserDefault:getInstance():flush()
		end		
		view:setCloseCallBack(callBack)
		PopupViewController:call("addPopupView", view)
	end
end

--王者回归活动玩家开始时间设置
function guiCommonLocal.kingRerutnActivate( dict )
	local actStartTime = dict:valueForKey("actStartTime"):getCString()
	local ctl = ToNewServerController.getInstance()
	ctl:setActStartTimeAndEndTime(actStartTime)
end

function guiCommonLocal.open_SnkLoginView( dict )
	local view = Drequire("game.activity.SNKMetalSlug.SNKLoginView"):create()
	PopupViewController:addPopupView(view)
end 

function guiCommonLocal.get_UicommonentName( dict )
	--ob 不走节日UI,这个优先级最大
	if require("game.dragonBattle.DragonBattleOBController").getInstance():isNewOBOpen() then
		dict:setObject(CCString:create("gameUI"), "ccbiName")
		dict:setObject(CCString:create("IPX_mainHead.png"), "IPXHeadName")
		return
	end
	--关于主UI资源显示，特效替换添加之类的走gameUIHelper实现
	Drequire("game.UIComponent.gameUIHelper"):getGameUIConfig(dict)
	return
end


--@description: 主UI上添加特效文件
function guiCommonLocal.add_UICommonentParticle(dict)
	Drequire("game.UIComponent.gameUIHelper"):addUIParticle(dict)
	return
end

function guiCommonLocal.OpenPreInfoView(dict)
	local node = dict:objectForKey("Node")
	if node then
		node:removeChildByTag(666)
		local view = nil
		local OverviewController = require("game.CommonPopup.OverviewNew.OverviewController")
		if OverviewController:checkIsOpen() then
			view = Drequire("game.CommonPopup.OverviewNew.OverviewMainView"):create(dict)
		else 
			view = Drequire("game.CommonPopup.OverView.InformationPreview"):create(dict)
		end
		-- PopupViewController:addPopupView(view)
		node:addChild(view)
		view:setTag(666)
	end
end

function guiCommonLocal.getConstId( dict )
	-- ThroneId
	Dprint("getConstId ", ThroneId)
	local tempTbl = dictToLuaTable(dict)
	if tempTbl and tempTbl.constName and tempTbl.constName == "ThroneId" then
		Dprint("getThroneId getString ")
		dict:setObject(CCString:create(tostring(ThroneId)), "constValue")
	end
end

function guiCommonLocal.checkIsInPVE( dict )
	local tempTbl = dictToLuaTable(dict)
	dict:setObject(CCString:create("0"), "isSkip")
	-- if tempTbl and tempTbl.cmdStr then
	-- 	local cmdTbl = {
	-- 		"cmd.ping","login","login.other","login.dataconfig"
	-- 	}
	-- 	local isSkip = not table.findVar(cmdTbl, function(cur)
	-- 		return cur == tempTbl.cmdStr
	-- 	end)
	--  local skipStr = isSkip and "1" or "0"
	-- 	dict:setObject(CCString:create(skipStr), "isSkip")
	-- end
end

function guiCommonLocal.screenAlarmView( dict )
	local tempTbl = dictToLuaTable(dict)
	if tempTbl then
		Drequire("game.UIComponent.ScreenAlarmView"):create(tempTbl)
	end
end

function guiCommonLocal.setKingCompensateData( dict )
	local tempTbl = dictToLuaTable(dict)
	if tempTbl and tempTbl.params and tempTbl.params.newCompensateObj then
		ImperialSceneLuaManager.getInstance():setKingCompensateData(tempTbl.params.newCompensateObj)
	end
end

function guiCommonLocal.getKingCompensateData( dict )
	Dprint("getKingCompensateData 1")
	if dict then
		Dprint("getKingCompensateData 2")
		ImperialSceneLuaManager.getInstance():getKingCompensateData(dict)
	end
end
function guiCommonLocal.get_heroPropertyDetail( dict )
	-- 注释掉，服务端没有property.hero协议
	-- local heroId = dict:valueForKey("heroId"):getCString()
	-- local cmd = Drequire("game.general.GeneralDetailCmdForHero").create(heroId)
	-- cmd:send()
end

function guiCommonLocal.get_dragonPropertyDetail( dict )
	-- 注释掉，服务端没有property.dragon协议
	-- local dragonUuid = dict:valueForKey("dragonUuid"):getCString()
	-- local cmd = Drequire("game.general.GeneralDetailCmdForDragon").create(dragonUuid)
	-- cmd:send()
end

function guiCommonLocal.OpenAllianceRallyPoint(dict)
	local view = Drequire("game.WorldMapView.AllianceMark.AllianceMarkView"):create(dict)
	PopupViewController:call("addPopupView", view)
end

function guiCommonLocal.set_AllianceRallyPointInfo(dict)
	require("game.WorldMapView.AllianceMark.AllianceMarkController").getInstance():setPointInfo(dict)
end

function guiCommonLocal.init_AllianceRallyPointInfo(dict)
	require("game.WorldMapView.AllianceMark.AllianceMarkController").getInstance():initPointInfo(dict)
end

function guiCommonLocal.openMonsterTileView(dict)
	local tbl = dictToLuaTable(dict)
	local function show()
		if isCurrentViewIsSpecified("MonsterTilePopView") then
			return
		end
		local view = Drequire("game.WorldMapView.Monster.MonsterTilePopView"):create(tonumber(tbl.index),atoi(tbl.cityType))
		PopupViewController:addPopupView(view)
	end
	--延时弹出
	if tbl.delayTime then
		local dt = tonumber(tbl.delayTime)
		local scene = cc.Director:sharedDirector():getRunningScene()
		runTimeDelayFunc(scene, show, dt)
		return
	end
	show()
end

function guiCommonLocal.openVoidBattlefieldKingdomListView(dict)
	local serverId = dict:valueForKey("serverId"):getCString()
	local params = {}
	params.serverId = tonumber(serverId)
	local view = Drequire("game.VoidBattlefield.VoidBattlefieldKingdomListView"):create(params)
	PopupViewController:addPopupInView(view)
end

function guiCommonLocal.openVoidBattlefieldDeclareWarView(dict)
	local view = Drequire("game.VoidBattlefield.VoidBattlefieldDeclareWarView"):create()
	PopupViewController:addPopupInView(view)
end

function guiCommonLocal.enterNationalWarServer()
	require("game.NationalWar.NationalWarController").getInstance():gotoNaitonalWarServerMap()
end

function guiCommonLocal.leaveNationalWarServer()
	require("game.NationalWar.NationalWarController").getInstance():leaveNationalWarServer()
end

function guiCommonLocal.openNationalWarWorldMapView(dict)
	local openType = dict:valueForKey("openType"):getCString()
	local params = {}
	params.openType = tonumber(openType)
	local view = Drequire("game.NationalWar.NationalWarWorldMapView"):create(params)
	PopupViewController:addPopupInView(view)
end

function guiCommonLocal.openNationalWarHonorView()
	local view = Drequire("game.NationalWar.NationalWarHonorView"):create()
	if view then
		PopupViewController:addPopupInView(view)
	end
end

function guiCommonLocal.openKingChangePalaceView()
	require("game.palace.KingChangePalaceController").getInstance():createView()
end

function guiCommonLocal.openNationalWarMainView()
	local view = Drequire("game.NationalWar.NationalWarMainView"):create()
	if view then
		PopupViewController:addPopupInView(view)
	end
end

function guiCommonLocal.onAddNationalWarThrone(data)
	Drequire("game.NationalWar.NationalWarThroneView"):create(data)
end

function guiCommonLocal.openNationalWarHospitalView(dict)
	local view = Drequire("game.NationalWar.NationalWarHospitalView"):create()
	PopupViewController:addPopupInView(view)
end

function guiCommonLocal.onNationalWarHospitalCureFinish (tbl)
	local ctl = Drequire("game.NationalWar.NationalWarHospitalController").getInstance()
	ctl:cureFinish(tbl.quid)
end

function guiCommonLocal.onAddExpeditionStarNode(dict)
	local param = {
		parent = dict:objectForKey("parent"),
		num = tonumber(dict:objectForKey("num"):getValue()),
		scale = tonumber(dict:objectForKey("scale"):getValue()),
	}
	Drequire("game.fortress.ExpeditionStarNode"):create(param)
end

function guiCommonLocal.onAddDragonTowerAniNode(dict)
	local param = {
		parent = dict:objectForKey("parent"),
		index = dict:objectForKey("index"):getCString(),
		hasNpc = dict:objectForKey("hasNpc"):getCString(),
		cityType = dict:objectForKey("cityType"):getCString()
	}
	Drequire("game.dragonBattle.S8.DragonTowerAniNode"):create(param)
end

function guiCommonLocal.onOpenDragonManageViewLua(dict)
	local tbl = dictToLuaTable(dict)
	local view = Drequire("game.dragonBattle.S10.command.DragonManageViewLua"):create(tbl)
	PopupViewController:addPopupView(view)
end

function guiCommonLocal.onDragonBattleEmploeeEnterBattle()
	local dbs10Ctrl = require("game.dragonBattle.S10.DragonBattleS10Controller").getInstance()
	dbs10Ctrl:employeeEnterBattle("")
end

function guiCommonLocal.onOpenDragonBattleCommandDataView(dict)
	local tbl = dictToLuaTable(dict)
	local view = Drequire("game.dragonBattle.S10.command.DragonBattleCommandDataView"):create(tbl)
	PopupViewController:addPopupView(view)
end

function guiCommonLocal.onOpenDragonBattleCommandAddMarkView(dict)
	local view = Drequire("game.dragonBattle.S10.command.DragonBattleCommandAddMarkView"):create(dict)
	PopupViewController:addPopupView(view)
end

function guiCommonLocal.onWorldMapAddCommandMark(dict)
	local param = {
		parent = dict:objectForKey("parent"),
		posX = tonumber(dict:objectForKey("posX"):getCString()),
		posY = tonumber(dict:objectForKey("posY"):getCString()),
		cityIndex = tonumber(dict:objectForKey("cityIndex"):getCString()),
		showType = tonumber(dict:objectForKey("type"):getCString()),
		posXOffset = tonumber(dict:objectForKey("posXOffset"):getCString()),
		posYOffset = tonumber(dict:objectForKey("posYOffset"):getCString()),
	}
	Drequire("game.dragonBattle.S10.command.DragonCommandMapMarkNode"):create(param)
end

function guiCommonLocal.onAddCommandViewMark(dict)
	local param = {
		parent = dict:objectForKey("parent"),
	}
	Drequire("game.dragonBattle.S10.command.DragonCommandViewMark"):create(param)
end

function guiCommonLocal.openAllianceDuelMainView()
	if FunOpenController:isUnlock("alliance_duel", true) then
		local adCtrl = require("game.AllianceDuel.AllianceDuelController").getInstance()
		adCtrl:requestInfoData(1)
	end
end

function guiCommonLocal.updateCivilizedBusinessInfo(dict)
	local  cbgCtrl = require("game.civilization.CivilizedBusinessGroup.CivilizedBusinessGroupController").getInstance()
	cbgCtrl:parseTaskListDataBack(dict, 1)
end

function guiCommonLocal.open_AllianceBossPopUp( dict )
	local cityIndex = dict:valueForKey("cityIndex"):getCString()
	local view = Drequire("game.allianceBoss.AllianceBossPopUp"):create(cityIndex)
	PopupViewController:addPopupView(view)
end

function guiCommonLocal.OpenTacticalDepView( dict )
	local view = Drequire("game.TacticalDeploy.TacticalDepMainView"):create()
	PopupViewController:addPopupInView(view)
end

function guiCommonLocal.open_TacSelectView(dict)
	--打开阵法选择界面
	if isFunOpenByKey('formation_train') then
        if BattleBookCtl.getInstance():isWearZhenFaOpen() then
           --战技书替换阵法佩戴
           local battleBookUuid = dict:objectForKey("battleBookUuid") and dict:objectForKey("battleBookUuid"):getCString()
           BattleBookCtl.getInstance():showBattleBookSelectView( battleBookUuid,dict)
           return
        end
		local view = Drequire('game.formationTrain.common.FTBattleView'):create(dict)
		PopupViewController:addPopupView(view)
	else
		local view = Drequire("game.TacticalDeploy.TacticalDepBattleView"):create(dict)
		PopupViewController:addPopupView(view)
	end
end

function guiCommonLocal.open_CreateLuaTilereviveInLua(dict)
	if dict then 
		if dict:objectForKey("WorldCityInfo") then 
			local cinfo = dict:objectForKey("WorldCityInfo")
			local tile = Drequire("game.revive2.ReviveTilePlus"):create(cinfo)
			if tile then 
				dict:setObject(tile, "tile")
			end
		end
	end
end


function guiCommonLocal.onCheckAormaionSel(dict)
	if isFunOpenByKey('formation_train') then
		FormationTrainCtr:getInstance():setBattleSel(dict, true)
	else
		TacticalDepController.getInstance():setBattleSel(dict, true)
	end
end

function guiCommonLocal.onCheckAormationState(dict)
	if isFunOpenByKey('formation_train') then
		FormationTrainCtr:getInstance():checkAormationState(dict)
	else
		TacticalDepController.getInstance():checkAormationState(dict)
	end
end

function guiCommonLocal.onBattleBookEvent(dict, newKey)
	BattleBookCtl.getInstance():fireCommonEvent(dict, newKey)
end

function guiCommonLocal.todoFormationTrain( dict )
	-- 新阵法的一些操作
	FormationTrainCtr:getInstance():todoFormationTrain(dict)
end
function guiCommonLocal.todoBattleBook( dict )
    -- c++调lua战技书的一些操作
        BattleBookCtl.getInstance():todoBattleBook(dict)
end

function guiCommonLocal.onMoveInMapCenterArea(dict)
	COSDataController.getInstance():sendPushLimitInfo(dict)
end

function guiCommonLocal.onCOSDataCtlEvent( data, newKey )
	COSDataController.getInstance():fireEventRef(newKey, data)
end

function guiCommonLocal.onAddCOSDragon(data, newKey)
	if newKey == "dragon" then
		Drequire("game.activity.CallOfSoldiresAct.COSThroneDragon"):create(data)	
	elseif newKey == "panel" then
		Drequire("game.activity.CallOfSoldiresAct.COSThroneNamePanel"):create(data)
	elseif newKey == "vampire_line" then
		--添加boss线
		local cityIndex = data:objectForKey('cityIndex')
    	cityIndex = tolua.cast(cityIndex, 'CCInteger'):getValue()
		if cityIndex<=0 then
			return
		end
		local cityInfo = WorldController:call("getCityInfoByIndex", cityIndex)
		if not cityInfo then
			return
		end
		local info_type = cityInfo:getProperty("hpWorldBossInfo"):getProperty("type")
		if info_type == WorldBossType.WorldBossType_Vampire then
			Drequire("game.Vampire.VampireBossLine"):create(data)
		elseif info_type == WorldBossType.WorldBossType_DunhuangDragon then
			DHDragonController:getInstance():addBossLine(data)
		end
	end
end

function guiCommonLocal.onSendDonateSoldire(dict)
	COSDataController.getInstance():sendDonateSoldire(dict)
end

function guiCommonLocal.onSendDonateSoldireFinish(dict)
	COSDataController.getInstance():sendQueueFinish(dict)
end

function guiCommonLocal.onAllianceAskForHelp(dict)
	require("game.alliance.AllianceAFHController").getInstance():onClickAFHBtn()
end

function guiCommonLocal.onDragonWarmUpConfig(data, newKey)
	DragonWarmUpManager:fireEventRef(newKey,data)
end

function guiCommonLocal.onSeaWarData(data, newKey)
	require("game.seaWar.SW_Controller").getInstance():fireEventRef(newKey,data)
end

function guiCommonLocal.onSkyWarData(data, newKey)
	local SkyBattlefieldController = require("game.SkyBattlefield.SBFInnerController.SkyBattlefieldController").getInstance()
	SkyBattlefieldController:fireEventRef(newKey,data)
end


function guiCommonLocal.onExtensionDataController(data, newKey)
	DataController.ExtensionDataController:fireEventRefByKey(newKey,data)
end

function guiCommonLocal.onCreateFlagParticleNode(data,newKey)
	require("game.alliance.AllianceFlag.AllianceFlagMgr").getInstance():attachParticleOnFlag(data,newKey)
end

function guiCommonLocal.onPost_handleFlag(data,newKey)
	-- cclog("guiCommonLocal.onPost_handleFlag(data)")
	require("game.alliance.AllianceFlag.AllianceFlagMgr").getInstance():postHandleFlag(data,newKey)
end

function guiCommonLocal.onOpen_AllianceFlag()
	require("game.alliance.AllianceFlag.AllianceFlagMgr").getInstance():requestInfo()
end

function guiCommonLocal.onAlchemyHouseController(data, newKey)
	require("game.workShop.AlchemyHouseController").getInstance():fireEventRefByKey(newKey,data)
end

function guiCommonLocal.open_ToolCreateAccelerateView(dict)
	local view = require("game.equipment.ToolCreateAccelerateView"):create(dict)
	PopupViewController:addPopupView(view)
end

function guiCommonLocal.open_DecomposeToolView(dict)
	local view = Drequire("game.CommonPopup.DecomposeToolView"):create(dict)
	PopupViewController:addPopupView(view)
end

function guiCommonLocal.onGoodsJump(dict)
	Drequire("game.bag.GoodsJumpMgr"):dealGoodsJump(dict)
end

function guiCommonLocal.open_ChangeSexAreaView(dict)
	local view = Drequire("game.role.ChangeSexAreaView"):create(dict)
	PopupViewController:addPopupView(view)
end

function guiCommonLocal.onCiviMiracleDefence(data,newKey)
	DataController.CiviMiracleDefenceController:fireEventRefByKey(newKey,data)
end

function guiCommonLocal.onAddCivilizationCarnivalNode(dict)
	Drequire("game.civilization.Carnival.CivilizationCarnivalNode"):create(dict)
end

function guiCommonLocal.onAddAncestorsBlessingBuildingNode(dict)
	Drequire("game.civilization.Blessing.AncestorsBlessingBuildingNode"):create(dict)
end

function guiCommonLocal.getActivityBlessingSwitchOn(dict)
	local abCtrl = require("game.civilization.BlessingNew.ActivityBlessingCtl").getInstance()
	dict:setObject(CCString:create(abCtrl.inAncestorActi and "1" or "0"), "inAncestorActi")
	dict:setObject(CCString:create(abCtrl.inSageActi and "1" or "0"), "inSageActi")
end

function guiCommonLocal.onAddActivityBlessingBuildingNode(dict)
    Drequire("game.civilization.BlessingNew.ActivityBlessingBuildingNode"):create(dict)
end

function guiCommonLocal.onAddSagaBlessBuildingNode(dict)
	local sbCtrl = require("game.HighTech.SagaBless.SagaBlessController").getInstance()
	Drequire("game.HighTech.SagaBless.SagaBlessBuildingNode"):create(dict)
end

function guiCommonLocal.onGetCivilizationCarnivalData(dict)
	local ccCtrl = require("game.civilization.Carnival.CivilizationCarnivalController").getInstance()
	dict:setObject(CCString:create(ccCtrl.ccActStatus), "ccActStatus")
	if ccCtrl.ccActStatus == ccCtrl.ccActStatusEnum.open 
	and not table.isNilOrEmpty(ccCtrl.m_buff_arr) then
		local arr = luaTableToArray(ccCtrl.m_buff_arr)
		dict:setObject(arr, "buff_arr")
	end
end

function guiCommonLocal.onAddCivilizationCarnivalBuffNode(dict)
	Drequire("game.civilization.Carnival.CivilizationCarnivalBuffNode"):create(dict)
end

function guiCommonLocal.onAddCivilizationHeroNode(dict)
	Drequire("game.civilization.raceHero.CivilizationHeroNode").new(dict)
end

function guiCommonLocal.onAddLordsTerritoryTaxView(dict )
	local parent = dict:objectForKey("parentNode")
	local view = Drequire("game.alliance.LordsTerritory.LordsTerritoryTaxView"):create()
	parent:addChild(view)
end

function guiCommonLocal.onAddLordsTerritoryBuildUpView()
    local view = Drequire("game.alliance.LordsTerritory.LordsTerritoryBuildUpView"):create()
    PopupViewController:addPopupInView(view)
end

function guiCommonLocal.onKnightActFunc( data,key )
	local ctl = require("game.knightActivity.KnightActivityController"):getInstance()
	ctl:fireEventRefByKey(key,data)
end

function guiCommonLocal.onSowrdOfKnightFunc(dict, key)
	local ctl = require("game.swordOfKnight.SwordOfKnightController").getInstance()
	ctl:fireEventRef(key,dict)
end

function guiCommonLocal.on_dictToLuaTable(dict)
	ToolController:getUseItemEvent():emit(dict)
	if dict:objectForKey('badgeList') then
		-- R英雄信物
		local list = arrayToLuaTable(dict:objectForKey('badgeList'))
		HeroBadgeController:getInstance():showBadgeListView(list)
	end
end

function guiCommonLocal.openWatchTowerSettingView(dict)
	local tbl = dictToLuaTable(dict)
	local view = Drequire("game.watchTower.WatchTowerSettingView"):create(tbl)
	PopupViewController:addPopupView(view)
end

function guiCommonLocal.open_MysteryBoxDetailView(dict)
	local itemId = dict:valueForKey("itemId"):getCString()
	local toolInfo = ToolController:call("getToolInfoForLua", atoi(itemId))
	if toolInfo and toolInfo:getProperty("type")==87 then
		require("game.MysteryBox.MysteryBoxController"):getInstance():ShowDetailView(itemId)
	end
end

function guiCommonLocal.on_useToolInLua(data)
	local itemId = data["itemId"]
	local num = data["num"]
	local toolInfo = ToolController:call("getToolInfoForLua", itemId)
	if toolInfo then
		local itemType = toolInfo:getProperty("type")
		if itemType==87 then
			require("game.MysteryBox.MysteryBoxController"):getInstance():reqUseItemData(itemId, num)
		end
	end
end

function guiCommonLocal.onUseToolSkinScaleView(data)
	local itemId = data["itemId"]
	AvatarController:getInstance():checkUseTool(itemId)
end

function guiCommonLocal.onAvatarOnMapEvent(data, newKey)
	require("game.avatar.AvatarPartnerMgr").getInstance():handleSKNode(newKey,data)
end

function guiCommonLocal.onGameSceneShareFunc(data, newKey)
	require("game.gameShare.GameSceneShareController").getInstance():fireEvent(newKey, data)
end

function guiCommonLocal.onTryGetPreviewSkinScale(dict)
	local mgrIns = require("game.skinScale.SkinScaleMgr").getInstance()
	local allScale = mgrIns and mgrIns:getPreviewScale() or ''
	dict:setObject(CCString:create(allScale), "allScale")
	return allScale
end

function guiCommonLocal.createNewMedalNode(dict)
	local control = Drequire('game.role.newHonor.AchievementController'):getInstance()
	control:dealFireEvent('createNewMedalNode', dict)
end

function guiCommonLocal.todoHeroBadge(dict)
	-- R英雄信物
	local control = HeroBadgeController:getInstance()
	control:todoHeroBadge(dict)
end

function guiCommonLocal.onAddHeroAwakenTrialMailNode(dict)
	local hatCtrl = require("game.hero.Awaken.Trial.HeroAwakenTrialController").getInstance()
	hatCtrl:addArmyAndDifficultyNode(dict)
end

function guiCommonLocal.checkCanGetRewardDaily(dict)
	local ret = false
	if DailyActiveController:call("getDailyActiveOpenFlag") == 1 and DailyActiveController:call("canGetReward") then
		ret = true
	end    
	local newDailyActiveController2025 = require('game.NewDailyActive2025.NewDailyActiveController2025').getInstance()
	if newDailyActiveController2025:isOpen() then
		ret = newDailyActiveController2025:canGetReward()
	end
	dict:setObject(CCBool:create(ret), "canGetReward")
end

function guiCommonLocal.onGetDragonBattleReward(dict)
	local resultType = dict:objectForKey("resultType"):getValue()
	require("game.dragonBattle.S8.DragonBattleS8Controller").getInstance():getBattleReward(resultType)
end

function guiCommonLocal.todoEquipment(dict, newKey)
	-- 装备相关处理
	EquipmentController:dealCEquipment(dict, newKey)
end

function guiCommonLocal.checkNewWordMapOpen(dict)
	local is_open = require("game.NewWorld.NewWorldMapMgr").getInstance():checkOpen()
	dict:setObject(CCBool:create(is_open), "isOpen")
end

function guiCommonLocal.onSkyBattlefieldShare(dict)
	local tbl = dictToLuaTable(dict)
	if tbl then
		local str_pos = string.split(tbl.pos,":")
		local pos = cc.p(str_pos[1],str_pos[2])
		SBFEController.getInstance():ChatShare(pos)
	end
end

function guiCommonLocal.getSkyBuildName(dict)
	local tbl = dictToLuaTable(dict)
	if tbl then
		local SkyBattlefieldController = require("game.SkyBattlefield.SBFInnerController.SkyBattlefieldController").getInstance()
		local name,pic,scale,x,y= SkyBattlefieldController:getNameAndPic(tonumber(tbl.buildType),tbl.sky_option_build_id)
		dict:setObject(CCString:create(name), "name")
		dict:setObject(CCString:create(pic..".png"), "pic")
		dict:setObject(CCString:create(tostring(scale)), "scale")
		dict:setObject(CCString:create(tostring(x)), "x")
		dict:setObject(CCString:create(tostring(y)), "y")
	end 
end

--- NEUTRAL_OP 大地图名称/图标（逻辑在 NewWorldNeuralController:fillBuildNameDisplayDict）
function guiCommonLocal.getNeutralOpBuildName(dict)
	require("game.NewWorldNeural.NewWorldNeuralController").getInstance():fillBuildNameDisplayDict(dict)
end

function guiCommonLocal.openSkyBattlefieldMinimapView(dict)
	local view = Drequire("game.SkyBattlefield.SBFView.SBFIView.ui.SkyWarMiniMapView"):create()
    PopupViewController:addPopupView(view)
end


function guiCommonLocal.checkFactionViewOpen(dict)
	local FactionCtrlIns = require("game.NewWorld.FactionController").getInstance()
	local is_open =	FactionCtrlIns:isViewOpen()
	dict:setObject(CCBool:create(is_open), "isOpen")
end

function guiCommonLocal.openNewWorldView(dict)
	local tbl = dictToLuaTable(dict)
	if tbl then
		local viewType = tbl.viewType and tonumber(tbl.viewType) or 1
		local FactionCtrlIns = require("game.NewWorld.FactionController").getInstance()
		if viewType == 2 and  (not FactionCtrlIns:isViewOpen()) then 
			LuaController:flyHint("", "", getLang("115359"))
		else 
			LogController:sendBiEvent("MinimapView_GotoFactionMap", {type = viewType})
			require("game.NewWorld.NewWorldMapMgr"):getInstance():showNewWorld(viewType)
		end 
	
	end
end

function guiCommonLocal.openDragonBag(dict)
	DragonManager.openDragonBag()
end

function guiCommonLocal.updatePlayerPower()
	require("game.WelfareIntegrate.powerRank.PowerRankController").getInstance():refreshTips()
end

function guiCommonLocal.resetRightDownBtnPos( dict )
	local tbl = dictToLuaTable(dict)
	if tbl and tbl.posY then
		UiCompoentControoller.rightDownBtnsPosY = atoi(tbl.posY)
	end
end

-- 王座重建
function guiCommonLocal.onThroneRebuild( data, newKey )
	require("game.activity.ThroneRebuild.ThroneRebuildMgr").getInstance():fireEventRef(newKey, data)
end
function guiCommonLocal.soloStarsResetTip()
    require("game.allianceTerritory.civiMiracle.CiviMiracleManager").soloStarsResetTip()
end

--战斗展示优化
function guiCommonLocal.showBattleDeath( dict )
	if dict then
		require("game.BattleDeath.BattleDeathMgr").getInstance():checkMail(dict)
	end
end

function guiCommonLocal.onDealCityTitle(dict, newKey)
	-- 处理称号
	AvatarController:getInstance():onDealCityTitle(dict, newKey)
end

function guiCommonLocal.onSetRaidDatas(dict, newKey)
	if dict then
		local data = arrayToLuaTable(dict)
		RaidSystem:SetRaidData(data)
	end
end

function guiCommonLocal.setOnlineUserInfo(dict)
	local tbl = dictToLuaTable(dict)
	local change = atoi(tbl.change)

	-- change = 1
    -- local uuid = "cok3a1e94327e46e890c752d68036eab90d"
    -- local gameUid = "538946657002124"
    -- local zone = 1
    -- local ip = "s1.cok.elexapp.com"
    -- local port = 9933
	if change == 1 then
		dict:setObject(CCString:create(tostring(change)), "change")
		dict:setObject(CCString:create(uuid), "uuid")
		dict:setObject(CCString:create(gameUid), "gameUid")
		dict:setObject(CCString:create(tostring(zone)), "zone")
		dict:setObject(CCString:create(ip), "ip")
		dict:setObject(CCString:create(tostring(port)), "port")
	end
end

function guiCommonLocal.dealInnerBuildSkin(dict, newKey)
	require('game.avatar.innerBuild.InnerBuildSkinController'):getInstance():dealInnerBuildSkin(dict, newKey)
end

function guiCommonLocal.onOpenKingRightsView(vm)
	Drequire('game.kingrights.KingRightsController'):getInstance():openKingRightsView(vm)
end

function guiCommonLocal.onCheckThroneNewInfoOpen(dict)
	local ret = false
	if CCCommonUtilsForLua:isFunOpenByKey("2026_fight_throne") then
        ret = true
    end
	dict:setObject(CCBool:create(ret), "isOpen")
end

function guiCommonLocal.onOpenThroneNewInfoView(vm)
	if table.isNilOrEmpty(vm) then return end
	local _cityType = vm.cityType
	local _cityIndex = vm.cityIndex
	if _cityType == WorldCityType.Throne then
		local view = Drequire("game.kingdomThrone.ThroneInfoView"):create(vm)
		PopupViewController:addPopupView(view)
	elseif _cityType == WorldCityType.Trebuchet then
		local view = Drequire("game.kingdomThrone.TrebuchetInfoView"):create(vm)
		PopupViewController:addPopupView(view)
	end
end

function guiCommonLocal.createEquipmentBreak(dict)
	-- 分解预览
	local uuid = dict:valueForKey("uuid"):getCString()
	local parent = dict:objectForKey('previewNode')
	if not parent then
		return
	end
	local size = parent:getContentSize()
	local node = Drequire('game.equipment.EquipmentBreakPreviewNode'):create(uuid, size)
	if node then
		parent:addChild(node)
	end
end
function guiCommonLocal.initDragonEffectMapLua( dict )
    DragonManager.initDragonEffectMapLua(dict)
end
function guiCommonLocal.getDragonBuffByEffNumLua( dict )
	local effectId = dict:valueForKey("effectId"):getCString()
    local value =  DragonManager.getDragonBuffByEffNum(effectId)
	dict:setObject(CCString:create(value), 'value')
end
function guiCommonLocal.conferenceTournamentAction( dict )
   require("game.ConferenceTournament.ConferenceTournamentController").getInstance():conferenceTournamentAction(dict)
end
function guiCommonLocal.HeiqishiAction( dict )
   require("game.activity.Heiqishi.HeiqishiCtl").getInstance():HeiqishiAllianceAction(dict)
end
function guiCommonLocal.AlliacneBoxRewardAction( dict )
   require("game.alliance.AllianceBoxRewardCtl").getInstance():AllianceBoxRewardAction(dict)
end

function guiCommonLocal.PVE2023TodoAction( dict )
    require("game.PVE2023.PVEMapCtl").getInstance():to_do_action(dict)
end

function guiCommonLocal.openPVEMoveToView()
	if PopupViewController:call("getCurrViewCount") > 0 then
		return
	end
	local view = Drequire("game.PVE2023.PVEExplore.PVEMoveToView"):create()
	if view then
		PopupViewController:addPopupView(view)
	end
end

function guiCommonLocal.openAtlantisStoreNew( dict )
	-- Dprint("@@@@打开联盟商店")
	-- local  ThemeGuideCtl = require("game.ThemeGuide.ThemeGuideCtl").getInstance()
	local  ctl  = require("game.NewAllianceStore.NewAllianceStoreCtl").getInstance()
	ctl:openAllianceStoreView()
    -- ThemeGuideCtl:showPopViewByShop()
end

function guiCommonLocal.openNewWorldNeuralAlliancePanel(dict)
	local param = {}
	if dict then
		param = dictToLuaTable(dict) or {}
	end
	local ctl = require("game.NewWorldNeural.NewWorldNeuralController").getInstance()
	ctl:openListView(param)
end

function guiCommonLocal.territoryTreev2View_open( dict ) --打开联盟树
	-- Dprint("@@@@打开联盟商店")
	-- local  ThemeGuideCtl = require("game.ThemeGuide.ThemeGuideCtl").getInstance()
	local view = Drequire('game.TerritoryTtreeV2.TerritoryTreeV2View'):create(vm)
	PopupViewController:addPopupView(view)
    -- ThemeGuideCtl:showPopViewByShop()
end 

function guiCommonLocal.openTerrioryTerrPlaceView( vm ) --打开联盟树
	local view = Drequire('game.TerritoryTtreeV2.TerritoryTreeV2PlaceView'):create(vm)
	PopupViewController:addPopupView(view)
end 

function guiCommonLocal.openAllianceTreeV2UpView( vm ) --打开联盟树种植升级UI
	local tbl = dictToLuaTable(vm)
	local view = Drequire("game.TerritoryTtreeV2.TerritoryTreeV2UpgradeView"):create(tbl)
	 PopupViewController:addPopupView(view)
end 

function guiCommonLocal.territoryFamousCity_open( vm ) --打开联盟树种植升级UI
	local tbl = dictToLuaTable(vm)
	local view = Drequire("game.TerritoryFamousCity.TerritoryFamousCityView"):create(tbl)
	 PopupViewController:addPopupView(view)
end 

function guiCommonLocal.territoryFamousCityNamed_open( vm ) --打开联盟树种植升级UI
	local tbl = dictToLuaTable(vm)
	local view = Drequire("game.TerritoryFamousCity.TerritoryFamousCityNamedView"):create(tbl)
	 PopupViewController:addPopupView(view)
end 

--身份是独立国/争霸国/附属臣服的王国玩家，在自己本服对古迹集结时，集结过程中和集结行军过程中应该可以开罩
function guiCommonLocal.checkFactionMaskCanOpen(dict)
	local factionCtr = require("game.NewWorld.FactionController").getInstance()
	local kingdomState = factionCtr:getKingdomState()
	local ret = false
	if kingdomState and tonumber(kingdomState) < 3 then
		ret = true
	end
	dict:setObject(CCBool:create(ret), "canUse")
end

function guiCommonLocal.checkFactionMaskCanOpen2(dict)
	local factionCtr = require("game.NewWorld.FactionController").getInstance()
	local isS3Open = factionCtr:isS3Open()
    local fightRebel = factionCtr:getFactionFightRebel()
	local ret = false
	if isS3Open then
		if isCrossServerNow() then
			ret = false
		else
			if fightRebel and fightRebel == "1" then
				ret = false
			else
				ret = true
			end
		end
	end
	dict:setObject(CCBool:create(ret),"canShowMask")
end

function guiCommonLocal.checkCommercialMarchState(dict)
	local ret = require("game.commercialDarts.CommercialController").getInstance():checkCommercialMarchAtk()
	dict:setObject(CCBool:create(ret), "isMarch")
end

function guiCommonLocal.quitAllianceCheck(dict)
	Drequire("game.allianceTerritory.AllianceHospitalController")
    local ctl = AllianceHospitalController.getInstance()
	ctl:requestHospitalCheckData()
end

function guiCommonLocal.useSkyCityBox(dict)
	-- local itemId = dict:valueForKey("itemId"):getCString()
	dump(dict)
	local ctl = require("game.SkyCity.Bag.SkyCityBagController").getInstance()
	ctl:useBox(dict.itemId)
end

function guiCommonLocal.showSkyCityBoxInfo(dict)
	-- local itemId = dict:valueForKey("itemId"):getCString()
	local ctl = require("game.SkyCity.Bag.SkyCityBagController").getInstance()
	ctl:showBoxInfo(dict.itemId)
end

function guiCommonLocal.onEnterHolyLandMap(dict)
	--local ctl = require("game.holyland.ctrl.HolyLandController").getInstance()
	HolyLandController:getInstance():onEnterMap(dict)
end


function guiCommonLocal.summaryPower(dict, newKey)
	local tbl = dictToLuaTable(dict)
	local summary = PowerCtrl:getInstance():getSummary(newKey)
	local power = summary:summary(tbl.array)
	dict:setObject(CCInteger:create(power), "power")
end

function guiCommonLocal.showPowerAni(dict)
	if dict ~= nil then
		local power = dict:valueForKey("power"):intValue()
		local parentNode = dict:objectForKey("parentNode")
		local funOnCfgKey = dict:valueForKey("funOnCfgKey"):getCString()
		local pos = nil
		if dict:objectForKey("x") and dict:objectForKey("y") then
			local posX = tonumber(dict:valueForKey("x"):getCString())
			local posY = tonumber(dict:valueForKey("y"):getCString())
			pos = ccp(posX, posY)
		end
		PowerCtrl:getInstance():showPowerAni(parentNode, power, pos, funOnCfgKey)
	end
end

function guiCommonLocal.getAllArmysPower(dict)
	if dict ~= nil then
		local atkPowerControl = require('game.AtkPowerController'):getInstance()
		local armysPower = atkPowerControl:getAllArmsPower()
		dict:setObject(CCString:create(tostring(armysPower)), "armysPower")
	end
end

function guiCommonLocal.onFireHolyLandReport(dict,newKey)
	local tbl = dictToLuaTable(dict)
	PopupViewController:call("removeAllPopupView")
	HolyLandMapView:call("instance"):locateToCityWithWarSituation(tbl.nodeId)
end


function guiCommonLocal.specialPaymentChannelEvent(dict,newKey)
	local tbl = dictToLuaTable(dict)
	local relust =  LiBaoController:getInstance():specialPaymentChannelEvent(tbl)
	dict:setObject(CCString:create(relust), "relust")
end

function guiCommonLocal.openAllianceScienceDonateNew(dict)
	if isCrossServerNow() then
		LuaController:flyHint("", "", getLang("53142866"))
		return 
	end
	if dict then
		local data = dictToLuaTable(dict)
		local scienceId = data.scienceId
		local view = Drequire("game.alliance.AllianceScience.AllianceScienceDonateViewNew"):create(scienceId)
	 	PopupViewController:addPopupView(view)
	end
end

function guiCommonLocal.getArmyPos(dict, newKey)
	local tbl = dictToLuaTable(dict)
	local  ImperialSceneArmy = Drequire("game.ImperialScene.ImperialSceneArrmyPos"):create(tbl)
    
  
	

	local  data = ImperialSceneArmy:getArmData()

	dict:setObject(CCString:create(data.tX), "tX")
	dict:setObject(CCString:create(data.tY), "tY")
	dict:setObject(CCString:create(data.perX), "perX")
	dict:setObject(CCString:create(data.perY), "perY")
	dict:setObject(CCString:create(data.scale), "scale")
	dict:setObject(CCString:create(data.rowWidth), "rowWidth")
	dict:setObject(CCString:create(data.colHeight), "colHeight")
	
end

function guiCommonLocal.processChangeDay()
	require("game.paoku.PaoKuController").getInstance():processChangeDay()
	print("processChangeDay")
end

local g_fireEventTable = 
{
	['setAnalyticId'] = guiCommonLocal.setAnalyticId,
	["initCrownEntranceView"] = guiCommonLocal.oninitCrownTableView,
	["createLuaTilereviveInLua"] = guiCommonLocal.open_CreateLuaTilereviveInLua,

	-- 获取服务器活动相关的数据
	["requestActValueAndTime"] = guiCommonLocal.on_requestActValueAndTime,
	-- 获取活动key对应的value
	["get_act_key_value"] = guiCommonLocal.on_get_act_key_value,
	-- 获取活动key对应的time
	["get_act_key_time"] = guiCommonLocal.on_get_act_key_time,
	-- 获取29活动类型世界boss的重置时间
	["get_29_boss_resetTime"] = guiCommonLocal.on_get_29_boss_resetTime,
	["open_SubEquipSelectView"] = guiCommonLocal.on_open_SubEquipSelectView,
	["get_put_equip_id"] = guiCommonLocal.on_get_put_equip_id,
	-- 点击聊天
	["clickchatmsg"] = guiCommonLocal.on_clickchatmsg,
	--获取每日任务未完成的状态
	["funNoFinishIconFlag"] = guiCommonLocal.funNoFinishIconFlag,
	--每日任务通讯
	["open_DailyTaskCommand"] = guiCommonLocal.open_DailyTaskCommand,
	-- 图腾放置时的底图
	["createTotemBounder"] = guiCommonLocal.on_createTotemBounder,
	--打开每日任务界面
	["open_DailyTaskView"] = guiCommonLocal.open_DailyTaskView,	
	["openChapterAni"] = openChapterAni,
	["onChapterEvent"] = guiCommonLocal.onChapterEvent,

	["open_ChangeNickNameView_fromchat_1"] = guiCommonLocal.open_ChangeNickNameView_fromchat_1,	
	["open_ChangeNickNameView_fromchat_0"] = guiCommonLocal.open_ChangeNickNameView_fromchat_0,	
	["open_alliance_boss"] = guiCommonLocal.on_open_alliance_boss,
	["open_alliance_darkCiv"] = guiCommonLocal.onOpenAllianceDarkCiv,
	["get_libao_data"] = guiCommonLocal.on_get_libao_data,

	--新版活动中心
	["ActivityListView_New"] = guiCommonLocal.ActivityListView_New,
	--龙模型数据获取
	["onCreateDragonFeature"] = guiCommonLocal.onCreateDragonFeature, 
--------------SHP专用，嘿嘿，避免冲突 Start----------------------
	["openDragonGlobalManagerView"] = guiCommonLocal.openDragonGlobalManagerView,
	["openDragonWorldCupHallOfFameView"] = guiCommonLocal.openDragonWorldCupHallOfFameView,
	["openNewDragonVictoryView"] = guiCommonLocal.openNewDragonVictoryView,
	["openDragonWorldCupRuleView"] = guiCommonLocal.openDragonWorldCupRuleView,
	--道具多选
	["openChooseItemView"] = guiCommonLocal.openChooseItemView,
	["openRewardBoxShowView"] = guiCommonLocal.openRewardBoxShowView,
	--跨服王座战
	["openCrossThroneEntryView"] = guiCommonLocal.openCrossThroneEntryView,
	["openCrossThroneWorldView"] = guiCommonLocal.openCrossThroneWorldView,
	["openCrossThroneBuffView"] = guiCommonLocal.openCrossThroneBuffView,
	["reqCrossThroneBattleRank"] = guiCommonLocal.reqCrossThroneBattleRank,
	["openCrossThroneHonorView"] = guiCommonLocal.openCrossThroneHonorView,
	["openExpeditionDonateView"] = guiCommonLocal.openExpeditionDonateView,
	["openCrossThroneTowerDetailsView"] = guiCommonLocal.openCrossThroneTowerDetailsView,
	["crossThroneOperation"] = guiCommonLocal.crossThroneOperation,
	["addDespotBuildSwitch"] = guiCommonLocal.addDespotBuildSwitch,
	["dumpDictionary"] = guiCommonLocal.dumpDictionary,
	["dumpArray"] = guiCommonLocal.dumpArray,
	["OneKeyBuffMainView"] = guiCommonLocal.OneKeyBuffMainView, -- 一键buff
	["webActivityInterface"] = guiCommonLocal.webActivityInterface,
	["openWebActivityView"] = guiCommonLocal.openWebActivityView,
	["open_MailSurvey"] = guiCommonLocal.openMailSurvey,
	["openDragonBattleRecordView"] = guiCommonLocal.openDragonBattleRecordView,
	["openDragonBattleComparisonView"] = guiCommonLocal.openDragonBattleComparisonView,
	--大炮
	["ArtilleryInterface"] = guiCommonLocal.ArtilleryInterface,
	["openArtillerySelectView"] = guiCommonLocal.openArtillerySelectView,
	["openArtilleryProduceView"] = guiCommonLocal.openArtilleryProduceView,
	["openPlayerSearchListView"] = guiCommonLocal.openPlayerSearchListView,
	--联盟庇护所
	["openTerrioryShelterPlaceView"] = guiCommonLocal.openTerrioryShelterPlaceView,
	--联盟神像
	["openTerrioryStatuePlaceView"] = guiCommonLocal.openTerrioryStatuePlaceView,
	["checkAllianceBuildingFunOpen"] = guiCommonLocal.checkAllianceBuildingFunOpen,
	["ReqShelterCancel"] = guiCommonLocal.ReqShelterCancel,

	["ReqTransportCancel"] = guiCommonLocal.ReqTransportCancel,
	--联盟年夜饭建筑
	["openTerrioryDinnerPlaceView"] = guiCommonLocal.openTerrioryDinnerPlaceView,

	--联盟村庄
	["openTerrioryVillagePlaceView"] = guiCommonLocal.openTerrioryVillagePlaceView,
	--联盟庄园
	["openTerrioryStonePlaceView"] = guiCommonLocal.openTerrioryStonePlaceView,

	["openNeverlandRanchPlaceView"] = guiCommonLocal.openNeverlandRanchPlaceView,
	--联盟小镇
--	["openTerriorySmallTownPlaceView"] = guiCommonLocal.openTerriorySmallTownPlaceView,
	--文明奇迹
	["openCiviMiraclePopupView"] = guiCommonLocal.openCiviMiraclePopupView,
	["ReqCiviMiracleCancel"] = guiCommonLocal.ReqCiviMiracleCancel,
	["isCiviMiracleExist"] = guiCommonLocal.isCiviMiracleExist,
	["openCiviMiracleFunctionView"] = guiCommonLocal.openCiviMiracleFunctionView,
	["shareCiviMiracleBuild"] = guiCommonLocal.shareCiviMiracleBuild,
	["shareCiviMiracleHelp"] = guiCommonLocal.shareCiviMiracleHelp,
	["getCiviMiraclePic"] = guiCommonLocal.getCiviMiraclePic,
	["showCiviMiracleAni"] = guiCommonLocal.showCiviMiracleAni,
	["getCiviMiracleFreeTimes"] = guiCommonLocal.getCiviMiracleFreeTimes,
	["getQIJISHIFreeTimes"] = guiCommonLocal.getQIJISHIFreeTimes,
	["checkIsBuySpecialMonthCard"] = guiCommonLocal.checkIsBuySpecialMonthCard,
	--随机属性激活
	["openRpActiveView"] = guiCommonLocal.openRpActiveView,
	--跨服战斗接受数据
	["onAccessCSData"] = guiCommonLocal.onAccessCSData,
	--主UI任务提示
	["canTipsEventShow"] = guiCommonLocal.canTipsEventShow,
	["tipsEventGoto"] = guiCommonLocal.tipsEventGoto,
	--英雄皮肤
	["activeHeroSkin"] = guiCommonLocal.activeHeroSkin,
	["onHeroSkinEvent"] = guiCommonLocal.onHeroSkinEvent,
	------英雄-------
	["hero_start_put_monster"] = guiCommonLocal.hero_start_put_monster,
	-----矿脉安全区------
	["addSafeArea"] = guiCommonLocal.addSafeArea,
	-- 打开通用说明面板 --
	["openCommonInfoViewNew"] = guiCommonLocal.openCommonInfoViewNew,
	-- 打开王国星级排行榜
	["openCountryStarRankView"] = guiCommonLocal.openCountryStarRankView,
	-- 打开联盟捐献排行榜
	["openAllianceDonateRankNewView"] = guiCommonLocal.openAllianceDonateRankNewView,
	-----巨龙奖励展示-------
	["openDragonBattleRewardView"] = guiCommonLocal.openDragonBattleRewardView,
	["openDragonBattleUpdateView"] = guiCommonLocal.openDragonBattleUpdateView,
	["openDragonBattlePlayOffRewardView"] = guiCommonLocal.openDragonBattlePlayOffRewardView,
	["openDragonBattlePlayOffRewardViewNew"] = guiCommonLocal.openDragonBattlePlayOffRewardViewNew,
	["openDragonPlayoffUpdateView"] = guiCommonLocal.openDragonPlayoffUpdateView,
	["openDragonBattleS8RankView"] = guiCommonLocal.openDragonBattleS8RankView,
	["openDragonBattleS8ChampionView"] = guiCommonLocal.openDragonBattleS8ChampionView,
	["openDragonBattleS8LotView"] = guiCommonLocal.openDragonBattleS8LotView,
	["openDragonBattleS8ChooseGroupView"] = guiCommonLocal.openDragonBattleS8ChooseGroupView,
	['onAddDragonTowerAniNode'] = guiCommonLocal.onAddDragonTowerAniNode,
	['onOpenDragonManageViewLua'] = guiCommonLocal.onOpenDragonManageViewLua,
	["onDragonBattleEmploeeEnterBattle"] = guiCommonLocal.onDragonBattleEmploeeEnterBattle,
	["onOpenDragonBattleCommandDataView"] = guiCommonLocal.onOpenDragonBattleCommandDataView,
	["onOpenDragonBattleCommandAddMarkView"] = guiCommonLocal.onOpenDragonBattleCommandAddMarkView,
	["onWorldMapAddCommandMark"] = guiCommonLocal.onWorldMapAddCommandMark,
	["onAddCommandViewMark"] = guiCommonLocal.onAddCommandViewMark,
	["openAgainstInfoLuaView"] = guiCommonLocal.openAgainstInfoLuaView,
    ["openDragonBattleS8GloryRankView"] = guiCommonLocal.openDragonBattleS8GloryRankView,
	["openDragonStatisticsView"] = guiCommonLocal.openDragonStatisticsView,
	["openDragonPrizeGetView"] = guiCommonLocal.openDragonPrizeGetView,
	["openDragonTileTipView"] = guiCommonLocal.openDragonTileTipView,
	["onDragonBattle13Event"] = guiCommonLocal.onDragonBattle13Event,
	["onDragonBattleBuffEvent"] = guiCommonLocal.onDragonBattleBuffEvent,
	["onPushDrangonBattleOccupy"] = guiCommonLocal.onPushDrangonBattleOccupy,
	["onPushDBBuildOwnerChange"] = guiCommonLocal.onPushDBBuildOwnerChange,
	["openDBS13RepairDetailView"] = guiCommonLocal.openDBS13RepairDetailView,
	["onAddDBS13BuildExtNode"] = guiCommonLocal.onAddDBS13BuildExtNode,
	-----建筑按钮--------
	["onBuildingBtn"] = guiCommonLocal.onBuildingBtn,

	-----建筑按钮--------
	["ImperialSceneStageEvent"] = guiCommonLocal.onImperialSceneStageEvent,
	-----LuaFlyHint------
	["addLuaFlyHint"] = guiCommonLocal.addLuaFlyHint,
	-----战报配置-----
	["getConfigHeight"] = guiCommonLocal.getConfigHeight,
	["getConfigNode"] = guiCommonLocal.getConfigNode,
	-----联盟资源-----
    ["openAllianceResourceView"] = guiCommonLocal.openAllianceResourceView,
    -----联盟属性总览-----
    ["openAlliancePropertyView"] = guiCommonLocal.openAlliancePropertyView,
	-----巨龙OB小地图------
	["openDragonMinimapView"] = guiCommonLocal.openDragonMinimapView,
	["openSeaWarMinimapView"] = guiCommonLocal.openSeaWarMinimapView, -- 新海域缩略图
	-----跨服王战Boss------
	["openNationalWarBossView"] = guiCommonGlobal.openNationalWarBossView,
	["openSeaWarBossView"] = guiCommonGlobal.openSeaWarBossView,
	["openSeaWarAddAttactTimesView"] = guiCommonGlobal.openSeaWarAddAttactTimesView,
	-----个人运势------
	["openFortuneMainView"] = guiCommonGlobal.openFortuneMainView,
	["getFortuneToday"] = guiCommonGlobal.getFortuneToday,
	["openFortuneExplain"] = guiCommonGlobal.openFortuneExplain,
    ["showCityStyleView"] = guiCommonGlobal.showCityStyleView,
	["openRegressionBuffActive"] = guiCommonGlobal.openRegressionBuffActive,
	----2019新版聊天信息点击回调----
	["handleClickCommonMessage"] = guiCommonGlobal.handleClickCommonMessage,
	----超级防守----
	["openSuperDefenseView"] = guiCommonGlobal.openSuperDefenseView,
	----领土战----
	["openTerritorialWarMinimapView"] = guiCommonLocal.openTerritorialWarMinimapView,
	----巨龙领土战----
	["openDragonBattleTWMinimapView"] = guiCommonLocal.openDragonBattleTWMinimapView,
	["onDragonBattleTWCarrMarch"] = guiCommonLocal.onDragonBattleTWCarrMarch,
	["onDragonBattleTWCarrMarchCancle"] = guiCommonLocal.onDragonBattleTWCarrMarchCancle,
	["onDragonBattleTWCarrMarchWin"] = guiCommonLocal.onDragonBattleTWCarrMarchWin,
	["onDragonBattleTWCarrMarchLose"] = guiCommonLocal.onDragonBattleTWCarrMarchLose,
	["onDragonBattleTWCarrSpeedUp"] = guiCommonLocal.onDragonBattleTWCarrSpeedUp,
	["onDragonBattleTWCarrMarchDel"] = guiCommonLocal.onDragonBattleTWCarrMarchDel,
	["onDragonBattleTWAttackChange"] = guiCommonLocal.onDragonBattleTWAttackChange,
	["onDragonBattleTWCarrUnion"] = guiCommonLocal.onDragonBattleTWCarrUnion,
	["onDragonBattleTWEvent"] = guiCommonLocal.onDragonBattleTWEvent,
	["onNewAllianceBossEvent"] = guiCommonLocal.onNewAllianceBossEvent,
	-----
	["onAllianceWarEvent"] = guiCommonLocal.onAllianceWarEvent,
--------------SHP专用，嘿嘿，避免冲突 End----------------------


--------------ZT专用，嘿嘿，避免冲突 Start----------------------
	["onNewbeeCastleEvent"] = guiCommonLocal.onNewbeeCastleEvent,
	["onPayUserRewardEvent"] = guiCommonLocal.onPayUserRewardEvent,
	["onShowRechargeFeedBack"] = guiCommonLocal.onShowRechargeFeedBack,
	["onNewRecallEvent"] = guiCommonLocal.onNewRecallEvent,
	-- 文明系统事件函数
	["onCivilizationEvent"] = guiCommonLocal.onCivilizationEvent,
	["open_luckyDay_View"] = guiCommonLocal.open_luckyDay_View,
	["onGetWorldCupBuildConfig"] = guiCommonLocal.onGetWorldCupBuildConfig,
	["onCivFortressEvent"] = guiCommonLocal.onCivFortressEvent,
	["onCivFortress2Event"] = guiCommonLocal.onCivFortress2Event,	-- 【Awen】文明堡垒分城
	["onWorldControllerEvent"] = guiCommonLocal.onWorldControllerEvent,
	["onActivityPageController"] = guiCommonLocal.onActivityPageController,
	["onPlayerInfoController"] = guiCommonLocal.onPlayerInfoController,
	["onPVEDataCtl"] = guiCommonLocal.onPVEDataCtl,
    ["onAvatarCommonEvent"] = guiCommonLocal.onAvatarCommonEvent,
	["newLoadingEvent"] = guiCommonLocal.onNewLoadingEvent,
	["onChangeBattleSceneLoadingEvent"] = guiCommonLocal.onChangeBattleSceneLoadingEvent,
	["openCrossBattleStatusView"] = guiCommonLocal.openCrossBattleStatusView,
	["openMilitaryCapabilityView"] = guiCommonLocal.openMilitaryCapabilityView,
    ["openShowFightView"] = guiCommonLocal.openShowFightView,
	["getUserSettingSwitch"] = guiCommonLocal.getUserSettingSwitch,
	["setLoginDataInfo"] = guiCommonLocal.setLoginDataInfo,			-- 用于登录信息同步lua
	["onActivityDataEvent"] = guiCommonLocal.onActivityDataEvent,			-- 用于登录信息同步lua
	["createBuildQueueLineCell"] = guiCommonLocal.createBuildQueueLineCell, -- 新队列展示模式
--------------ZT专用，嘿嘿，避免冲突 Ended----------------------
	--可冲突版DMM金币展现
	["open_DmmGoldInfoView"] = guiCommonLocal.open_DmmGoldInfoView,
	--接收防沉迷数据
	["setAntiAddictionData"] = guiCommonLocal.setAntiAddictionData,
	--鲜花排行榜
	["open_FlowerRank"] = guiCommonLocal.open_FlowerRank,
	["start_put_allianceBoss"] = guiCommonLocal.on_put_allianceBoss,
	--英雄转盘获取
	["open_HeroGetRotate"] = guiCommonLocal.open_HeroGetRotate,
	-- 英雄抽卡
	["onHeroLuckDraw"] = guiCommonLocal.onHeroLuckDraw,			-- 英雄抽卡
	--龙商店
	["open_DragonShop"] = guiCommonLocal.open_DragonShop,
	--选择种族
	["open_RaceSettingView"] = guiCommonLocal.open_RaceSettingView,
	--获取建筑ccbName
	["onGetCivilizationBuildCCBName"] = guiCommonLocal.onGetCivilizationBuildCCBName,
	--声望捐献相关
	["onGetPrestigeDonateTipsTime"] = guiCommonLocal.onGetPrestigeDonateTipsTime ,
	["open_Report_NickName"] = onOpenReportNickName ,
	["get_CivPrestige_Name_By_Level"] = getCivPrestigeNameByLevel,
	
	["get_CivPrestige_Level_By_Type"] = getCivPresigeLevelByType,
	["get_Civilization_Name_By_Type"] = getCivilizationNameByType,
	["get_Icon_Name_By_Level"] = getIconNameByLevel,
	--新英雄驻守
	["onHeroGarrisonViewNew"] = onHeroGarrisonViewNew ,
	--守城龙
	["onDoubleDragonGarrisonViewNew"] = onDoubleDragonGarrisonViewNew ,
	--商店入口整合界面
	["open_AllStoreView"] = openAllStoreView,
	--新装备系统
	["open_NewEquipView"] = guiCommonLocal.open_NewEquipView,
	["open_NewSuitListView"] = guiCommonLocal.open_NewSuitListView,
	["open_NewEquipListView"] = guiCommonLocal.open_NewEquipListView,
	--隐私条款面板
	["open_PermitView"] = open_PermitView,
	["getDailyTaskNode"] = getDailyTaskNode,
	["onAddAllianceActiveView"] = onAddAllianceActiveView,
	--旅行商人
	["open_NewMerchantView"] = open_NewMerchantView,
	["open_SetupUsernameLockView"] = open_SetupUsernameLockView,
	["open_CancelUsernameLockView"] = open_CancelUsernameLockView,
	["dumpDict"] = guiCommonLocal.dumpDict,
	["open_FangJianBeiView"] = guiCommonLocal.onOpen_FangJianBeiView,
	["getCivilizationIconByType"] = getCivilizationIconByType,
	["open_AuctionHouseView"] = open_AuctionHouseView, --拍卖行
	["open_EquipmentRecastView"] = open_EquipmentRecastView,
	["open_EquipmentRecastViewByKey"] = open_EquipmentRecastViewByKey,
	["open_GoodsRewardListView"] = open_GoodsRewardListView,

	["open_OneRechargeView"] = guiCommonLocal.onOpen_OneRechargeView,

	["openHeroList"] = guiCommonLocal.openHeroList,
	["marchForPve"] = guiCommonLocal.marchForPve,
	["createMapNode"] = guiCommonLocal.createTrainingMapNode,
	["createPveMapOver"] = guiCommonLocal.createPveMapOver,
	["setHeroPveViewNum"] = guiCommonLocal.setHeroPveViewNum,
	["addBuildingOnPve"] = guiCommonLocal.addBuildingOnPve,
	["removePopUpMenu"] = guiCommonLocal.removePopUpMenu,
	["setPveArmyData"] = guiCommonLocal.setPveArmyData,
	["clearPveLevel"] = guiCommonLocal.clearPveLevel,
	["refreshStarInfo"] = guiCommonLocal.refreshStarInfo,
	["addStarProgressNode"] = guiCommonLocal.addStarProgressNode,
	["getMapFile"] = getMapFile,
	--联盟医院UI
	["open_TerritoryHospitalPopupView"] = guiCommonLocal.onOpen_TerritoryHospitalPopupView,
	["open_AllianceHospitalPopupView"] = guiCommonLocal.onOpen_AllianceHospitalPopupView,
	["open_AllianceHospitalTreatPopupView"] = guiCommonLocal.onOpen_AllianceHospitalTreatPopupView,
	['allianceHospitalCureFinish'] = guiCommonLocal.on_AllianceHospitalCureFinish,
	['sendAllianceHospitalCancelCmd'] = guiCommonLocal.on_sendAllianceHospitalCancelCmd,
	['openPveStartView'] = guiCommonLocal.openPveStartView,
	--新联盟boss
	["open_NewAllianceBossPopupView"] = guiCommonLocal.onOpen_NewAllianceBossPopupView,

	["getNeutralSaveStatus"] = guiCommonLocal.getNeutralSaveStatus,
	["open_alliance_legend"] = open_alliance_legend,
	["on_checkIsInSaveZone"] = guiCommonLocal.on_checkIsInSaveZone,
	['onLuckyReturn'] = guiCommonLocal.on_luckyReturn,
	['getLuckyReturn'] = guiCommonLocal.get_luckyReturn,
	["open_CrownMainView"] = open_CrownMainView,
	["open_select_throne_time"] = guiCommonLocal.open_select_throne_time,
	["get_kingdom_war_time_str"] = guiCommonLocal.get_kingdom_war_time_str,
	["open_TreasureFamActivityView"] = guiCommonLocal.open_TreasureFamActivityView,
	["setTreasureFamMonsterArmyData"] = guiCommonLocal.setTreasureFamMonsterArmyData,
	["marchForTreasureMonster"] = guiCommonLocal.marchForTreasureMonster,
	["marchForTreasureMine"] = guiCommonLocal.marchForTreasureMine,
	-- 欧盟条款
	["open_PermitViewForEUView"] = open_PermitViewForEUView,
	["open_PermitDisaViewForEUView"] = open_PermitDisaViewForEUView,
	["open_PermitChooseView"] = open_PermitChooseView,
	-- 士兵升级
	["open_ArmyUpgradeView"] = open_ArmyUpgradeView,
	--批量使用加速道具
	["open_UseMultySpeedView"] = open_UseMultySpeedView,
	--获取道具类型
	["on_GetRewardType"] = on_GetRewardType,
	--魔法学院 抽卡
	["open_MagicDrawView"] = open_MagicDrawView,
	["open_MagicBookView"] = open_MagicBookView,

--------------HXQ专用，嘿嘿，避免冲突 Start----------------------
	--造兵新UI
    ["open_ProductionSoldierView"] = guiCommonLocal.onOpen_ProductionSoldierView,
    --小公主界面
	["open_HeroPopupViewForLua"] = guiCommonLocal.onOpen_HeroPopupViewForLua,
	["open_PlayerFlowerViewForLua"] = guiCommonLocal.onOpen_PlayerFlowerViewForLua,
	["postIsHeroUnlockInList"] = guiCommonLocal.postIsHeroUnlockInList,
	["openCacheBattleWin"] = guiCommonLocal.openCacheBattleWin,
	["checkAbortReport"] = guiCommonLocal.checkAbortReport,
	["open_DragonTowerRewardsView"] = guiCommonLocal.openDragonTowerRewardsView,
    ["open_DragonTowerRankView"] = guiCommonLocal.openDragonTowerRankView,
	["check_DragonTowerRewardsData"] = guiCommonLocal.checkDragonTowerRewardsData,
	["openGlory6SkillChangeView"] = guiCommonLocal.openGlory6SkillChangeView,
	["open_FourthAnniversaryGiftView"] = guiCommonLocal.openFourthAnniversaryGiftView,
	["open_FourthAnniversaryBlessView"] = guiCommonLocal.openFourthAnniversaryBlessView,
	--新版龙界面
	["open_DragonList_New_V2"] = guiCommonLocal.openDragonNodeIcons,
	--装备强化
	["open_EquipmentUpgradeView"] = guiCommonLocal.open_EquipmentUpgradeView,
	--小公主回归对话
	["open_LuckyReturnNPCView"] = guiCommonLocal.open_LuckyReturnNPCView,
	["kingRerutnActivate"] = guiCommonLocal.kingRerutnActivate,
	--总览
	["open_PreInfoView"] = guiCommonLocal.OpenPreInfoView,
	--联盟标记
	["open_AllianceRallyPoint"] = guiCommonLocal.OpenAllianceRallyPoint,
	["set_AllianceRallyPointInfo"] = guiCommonLocal.set_AllianceRallyPointInfo,
	["init_AllianceRallyPointInfo"] = guiCommonLocal.init_AllianceRallyPointInfo,	
	--阵法
	["open_tacticalDepView"] = guiCommonLocal.OpenTacticalDepView,
	["open_TacSelectView"] = guiCommonLocal.open_TacSelectView,
	
	["checkAormaionSel"] = guiCommonLocal.onCheckAormaionSel,
	["checkAormationState"] = guiCommonLocal.onCheckAormationState,
	["onBattleBookEvent"] = guiCommonLocal.onBattleBookEvent,
	--新阵法
	["todo_formationTrain"] = guiCommonLocal.todoFormationTrain,
     ["todo_BattleBook"] = guiCommonLocal.todoBattleBook,
	--消耗士兵活动
	--世界地图上进入王座视野范围
	["moveInMapCenterArea"] = guiCommonLocal.onMoveInMapCenterArea,
	["onCOSDataCtlEvent"] = guiCommonLocal.onCOSDataCtlEvent,
	["onAddCOSDragon"] = guiCommonLocal.onAddCOSDragon,
	["onSendDonateSoldire"] = guiCommonLocal.onSendDonateSoldire,
	["send_donateSoldire_finish"] = guiCommonLocal.onSendDonateSoldireFinish,
	--获取龙皮肤相关信息
	["onGetDragonAvatarFeature"] = guiCommonLocal.onGetDragonAvatarFeature,
	--巨龙演武场相关
	["onDragonWarmUpConfig"] = guiCommonLocal.onDragonWarmUpConfig,
	--新海域相关
	["onSeaWarData"] = guiCommonLocal.onSeaWarData,
	--建筑扩建改造相关
	["onExtensionDataController"] = guiCommonLocal.onExtensionDataController,
	--炼金坊
	["onAlchemyHouseController"] = guiCommonLocal.onAlchemyHouseController,
	["open_ToolCreateAccelerateView"] = guiCommonLocal.open_ToolCreateAccelerateView,
	--通用道具分解界面
	["open_DecomposeToolView"] = guiCommonLocal.open_DecomposeToolView,
	--奇迹保卫战
	["civiMiracleDefence"] = guiCommonLocal.onCiviMiracleDefence,
	--骑士系统
	["onKnightActFunc"] = guiCommonLocal.onKnightActFunc,
	--游戏截屏分享
	["gameSceneShareFunc"] = guiCommonLocal.onGameSceneShareFunc,
	--骑士之剑
	["onSowrdOfKnightFunc"] = guiCommonLocal.onSowrdOfKnightFunc,
--------------HXQ专用，嘿嘿，避免冲突 Ended----------------------

	["onOpen_integrateSignInView"] = guiCommonLocal.onOpen_integrateSignInView,
	["onOpen_FamousRank"] = guiCommonLocal.onOpen_FamousRank, -- 全服名人录

	-- 【Awen】获取当前是否有进阶龙
	["onDragonConfig"] = guiCommonLocal.onDragonConfig,
	-- 【Awen】士兵进阶
	["onArmyUp"] = guiCommonLocal.onArmyUp,
	-- 【Awen】引导打开view
	["onLuaViewForGuide"] = guiCommonLocal.onLuaViewForGuide,
	-- 【Awen】装扮图鉴
	["onDressIntroduction"] = guiCommonLocal.onDressIntroduction,
	-- 【Awen】视频广告
	["onAdVideo"] = guiCommonLocal.onAdVideo,
	--【Awen】日常奖励
	["onWelfareIntegrate"] = guiCommonLocal.onWelfareIntegrate,
	--【Awen】新手士兵援助
	["onArmyAid"] = guiCommonLocal.onArmyAid,
	--【Awen】快速切换装备
	["onQuickSwitchEquipment"] = guiCommonLocal.onQuickSwitchEquipment,
	--【Awen】获取城内士兵信息
	["onCityArmyData"] = guiCommonLocal.onCityArmyData,
	--【Awen】新战报
	["onMailManager"] = guiCommonLocal.onMailManager,
	--【Awen】装备宝石
	["onEquipmentGem"] = guiCommonLocal.onEquipmentGem,
	--【Awen】物品奖励信息
	["onItemRewardInfo"] = guiCommonLocal.onItemRewardInfo,
	--【Awen】使用道具
	["onUseTool"] = guiCommonLocal.onUseTool,
	--【Awen】装备icon
	["onEquipmentIcon"] = guiCommonLocal.onEquipmentIcon,
	--【Awen】城内警报
	["onCityAlarm"] = guiCommonLocal.onCityAlarm,
	--【Awen】领主死斗
	["onFightDeath"] = guiCommonLocal.onFightDeath,
	--【Awen】联盟boss
	["onActAllianceBoss"] = guiCommonLocal.onActAllianceBoss,
	-- 14级天使兵
	["onAngelArmy"] = guiCommonLocal.onAngelArmy,
	-- 打开试炼场排行榜
	["onTrainingRank"] = guiCommonLocal.onTrainingRank,
	-- 展示奖励概率
	["onRewardListRate"] = guiCommonLocal.onRewardListRate,
	["onModifyGift"] = guiCommonLocal.onModifyGift,
	-- 码头奖励
	["onCargoReward"] = guiCommonLocal.onCargoReward,
	-- 分区域解锁
	["onZoneUnlock"] = guiCommonLocal.onZoneUnlock,
	-- 初始化完成
	["onInitFinish"] = guiCommonLocal.onInitFinish,
	-- 英雄多卡池
	["onHeroRecruit"] = guiCommonLocal.onHeroRecruit,
	-- 引导
	["onGuideLua"] = guiCommonLocal.onGuideLua,
	-- 永夜城
	["onNightCity"] = guiCommonLocal.onNightCity,
	-- 夜之角斗场
	["onNightArena"] = guiCommonLocal.onNightArena,
	
	-- 分享
	["open_CommonShareView"] = guiCommonLocal.openCommonShareView,
	["open_ActivityDayMakexxxSendGiftView"] = guiCommonLocal.openActivityDayMakexxxSendGiftView,
	["open_ActivityDayMakexxxView"] = guiCommonLocal.openActivityDayMakexxxView,
	["processSndGiftMailInLua"] = guiCommonLocal.onProcessSndGiftMailInLua,
	["open_UserLockedView"] = guiCommonLocal.open_UserLockedView,
	--装备详情和战力排行榜
	["open_EquipmentRankView"] = guiCommonLocal.open_EquipmentRankView,
	--招募之神界面
	["open_HeroRecruitRankView"] = guiCommonLocal.open_HeroRecruitRankView,
	["open_ShuaHaoPingView"] = guiCommonLocal.open_ShuaHaoPingView,
	["send_ChaPingCmd"] = guiCommonLocal.send_ChaPingCmd,
	["open_longjingInfoView"] = guiCommonLocal.open_longjingInfoView,
	["open_CrystalGetRotate"] = guiCommonLocal.open_CrystalGetRotate,
	["open_SnkLoginView"] = guiCommonLocal.open_SnkLoginView,
	["get_UicommonentName"] = guiCommonLocal.get_UicommonentName,
	["add_UICommonentParticle"] = guiCommonLocal.add_UICommonentParticle,
	["getConstId"] = guiCommonLocal.getConstId,
	["checkIsInPVE"] = guiCommonLocal.checkIsInPVE,
	["screenAlarmView"] = guiCommonLocal.screenAlarmView,
	["setKingCompensateData"] = guiCommonLocal.setKingCompensateData,-- 国王援助 传递字段
	["getKingCompensateData"] = guiCommonLocal.getKingCompensateData,-- 国王援助 传递字段
	["get_heroPropertyDetail"] = guiCommonLocal.get_heroPropertyDetail,
	["get_dragonPropertyDetail"] = guiCommonLocal.get_dragonPropertyDetail,
	["openMonsterTileView"] = guiCommonLocal.openMonsterTileView,
	--虚空战场王国界面
	["openVoidBattlefieldKingdomListView"] = guiCommonLocal.openVoidBattlefieldKingdomListView,
	--虚空战场宣战界面
	["openVoidBattlefieldDeclareWarView"] = guiCommonLocal.openVoidBattlefieldDeclareWarView,

	--八国国战进入和退出服务器
	["leaveNationalWarServer"] = guiCommonLocal.leaveNationalWarServer,
	["enterNationalWarServer"] = guiCommonLocal.enterNationalWarServer,
	--八国国战世界地图界面
	["openNationalWarWorldMapView"] = guiCommonLocal.openNationalWarWorldMapView,
	["openNationalWarHonorView"] = guiCommonLocal.openNationalWarHonorView,
	["openKingChangePalaceView"] = guiCommonLocal.openKingChangePalaceView,
	["openNationalWarMainView"] = guiCommonLocal.openNationalWarMainView,
	["onAddNationalWarThrone"] = guiCommonLocal.onAddNationalWarThrone,
	--八国国战海域圣泉
	["openNationalWarHospitalView"] = guiCommonLocal.openNationalWarHospitalView,
	['onNationalWarHospitalCureFinish'] = guiCommonLocal.onNationalWarHospitalCureFinish,
	-- 远征星级
	['onAddExpeditionStarNode'] = guiCommonLocal.onAddExpeditionStarNode,
	-- 联盟对决
	["openAllianceDuelMainView"] = guiCommonLocal.openAllianceDuelMainView,
	-- 文明商团
	["updateCivilizedBusinessInfo"] = guiCommonLocal.updateCivilizedBusinessInfo,

	["open_AllianceBossPopUp"] = guiCommonLocal.open_AllianceBossPopUp,
	["onTrainingTroopsEvent"] = guiCommonLocal.onTrainingTroopsEvent,--【Awen】军团降临限时活动
	["onCivilizationTimeLimitedEvent"] = guiCommonLocal.onCivilizationTimeLimitedEvent,-- 文明堡垒限时活动
	['onKingRoad'] = guiCommonLocal.onKingRoad,	--【Awen】王者之路
	["checkAndSendAFHCmd"] = guiCommonLocal.onAllianceAskForHelp,
	["onUseSpeedUp"] = guiCommonLocal.onUseSpeedUp, --【Awen】新加速
	["onFunOpen"] = guiCommonLocal.onFunOpen, --【Awen】功能开关
	["onUnlockCheck"] = guiCommonLocal.onUnlockCheck, -- 通用解锁条件检查
	["onFirstKillReward"] = guiCommonLocal.onFirstKillReward,--【Awen】打开首杀奖励
	["onBattleReportTip"] = guiCommonLocal.onBattleReportTip,--【Awen】打开战报提示
	["onBuildingUp"] = guiCommonLocal.onBuildingUp,--【Awen】建筑升级后
	["onDragonTowerSweepResult"] = guiCommonLocal.onDragonTowerSweepResult,--【Awen】龙塔扫荡结果界面
    ["fiveballoon"] = guiCommonLocal.onFiveballoonResult,--气球大作战  同步打气uid
    ["balloonMoveCd"] = guiCommonLocal.onBalloonMoveCdResult,--气球大作战  同步打气移动cd

    ["open_ItemRedPackageView"] = guiCommonLocal.open_ItemRedPackageView,--红包活动 打开红包界面
    ["open_ItemRedPackageViewNew"] = guiCommonLocal.open_ItemRedPackageViewNew,--红包活动 打开红包界面
    ["createFlagParticleNode"] = guiCommonLocal.onCreateFlagParticleNode,--创建旗帜粒子
    ["post_handleFlag"] = guiCommonLocal.onPost_handleFlag,--修改地图上旗帜
    ["open_AllianceFlag"] = guiCommonLocal.onOpen_AllianceFlag,--打开修改旗帜界面
    ["onGoodsJump"] = guiCommonLocal.onGoodsJump,--物品跳转到可以使用的界面
	["open_ChangeSexAreaView"] = guiCommonLocal.open_ChangeSexAreaView,--更改性别和地区
	["onAddCivilizationCarnivalNode"] = guiCommonLocal.onAddCivilizationCarnivalNode, --文明庆典图标
	["onGetCivilizationCarnivalData"] = guiCommonLocal.onGetCivilizationCarnivalData, --文明庆典数据
	["onAddCivilizationCarnivalBuffNode"] = guiCommonLocal.onAddCivilizationCarnivalBuffNode, --文明庆典buffNode
	["onAddCivilizationHeroNode"] = guiCommonLocal.onAddCivilizationHeroNode, --文明英雄
	["onAddLordsTerritoryTaxView"] = guiCommonLocal.onAddLordsTerritoryTaxView, --领主税收
	["onAddLordsTerritoryBuildUpView"] = guiCommonLocal.onAddLordsTerritoryBuildUpView, --建筑重装
	["onAddAncestorsBlessingBuildingNode"] = guiCommonLocal.onAddAncestorsBlessingBuildingNode, --先祖祝福图标
    ["getActivityBlessingSwitchOn"] = guiCommonLocal.getActivityBlessingSwitchOn, --新先祖祝福&贤者赐福获取开关
    ["onAddActivityBlessingBuildingNode"] = guiCommonLocal.onAddActivityBlessingBuildingNode, --新先祖祝福&贤者赐福图标
	["onAddSagaBlessBuildingNode"] = guiCommonLocal.onAddSagaBlessBuildingNode, --贤者赐福图标
    ["onH5CallGame"] = guiCommonLocal.onH5CallGame,--原生拦截h5调用游戏参数传递
	["on_dictToLuaTable"] = guiCommonLocal.on_dictToLuaTable, --cpp dict 转luaTable 事件
	["openWatchTowerSettingView"] = guiCommonLocal.openWatchTowerSettingView, --瞭望塔军情设置
	["open_MysteryBoxDetailView"] = guiCommonLocal.open_MysteryBoxDetailView, --查看宝箱详情
	["on_useToolLua"] = guiCommonLocal.on_useToolInLua, --给C提供lua中使用道具调用逻辑
	["onAvatarOnMapEvent"] = guiCommonLocal.onAvatarOnMapEvent, --创建世界地图上的骨骼动画事件
	["tryGetPreviewSkinScale"] = guiCommonLocal.onTryGetPreviewSkinScale, --尝试获取本地皮肤缩放数据
	["createNewMedalNode"] = guiCommonLocal.createNewMedalNode, -- 创建新的印记展示列表
	["open_UseToolSkinScaleView"] = guiCommonLocal.onUseToolSkinScaleView, --使用可缩放皮肤道具时特殊处理
	["onAddHeroAwakenTrialMailNode"] = guiCommonLocal.onAddHeroAwakenTrialMailNode, --英雄觉醒试炼战报新加node
	['checkCanGetRewardDaily'] = guiCommonLocal.checkCanGetRewardDaily, -- 新每日任务日常奖励是否可领取
	["todoHeroBadge"] = guiCommonLocal.todoHeroBadge,
	["onGetDragonBattleReward"] = guiCommonLocal.onGetDragonBattleReward, -- 巨龙单场战斗结束奖励

	['todoEquipment'] = guiCommonLocal.todoEquipment, --装备相关
	['checkNewWordMapOpen'] = guiCommonLocal.checkNewWordMapOpen, -- 新世界地图是否开启
	['checkFactionViewOpen'] = guiCommonLocal.checkFactionViewOpen, -- 是否显示纷争势力地图
	['openNewWorldView'] = guiCommonLocal.openNewWorldView, -- 新世界地图
	['openDragonBag'] = guiCommonLocal.openDragonBag, -- 打开龙背包
	['updatePlayerPower'] = guiCommonLocal.updatePlayerPower, -- 玩家战力更新
	["resetRightDownBtnPos"] = guiCommonLocal.resetRightDownBtnPos, -- 更新右下角按钮posY
	["onThroneRebuild"] = guiCommonLocal.onThroneRebuild,	-- 王座重建
    ["solo_stars_reset_tip"] = guiCommonLocal.soloStarsResetTip, --个人星盘重置提示
	["showBattleDeath"] = guiCommonLocal.showBattleDeath, --战斗展示优化
	["onDealCityTitle"] = guiCommonLocal.onDealCityTitle, --城堡称号
	["setOnlineUserInfo"] = guiCommonLocal.setOnlineUserInfo, --登录线上玩家账号
	["dealInnerBuildSkin"] = guiCommonLocal.dealInnerBuildSkin, --内城皮肤
	["open_KingRightsView"] = guiCommonLocal.onOpenKingRightsView, --国王大厅
	['checkThroneNewInfoOpen'] = guiCommonLocal.onCheckThroneNewInfoOpen, --是否开启新王座/投石机详情
	["open_ThroneNewInfoView"] = guiCommonLocal.onOpenThroneNewInfoView, --王座/投石机详情

------------------------------- 副本 -------------------------------
	["setRaidDatas"] = guiCommonLocal.onSetRaidDatas, --login.other 副本信息
	['isRaidStarted'] = guiCommonLocal.isRaidStarted, --副本活动是否开启
	['open_atlantis_boss_raid'] = guiCommonLocal.openAtlantisBossRaid, --亚特兰蒂斯boss
	['get_atlantis_boss_raid_id'] = guiCommonLocal.getAtlantisBossRaidId, --获取亚特兰蒂斯boss副本活动id
	['get_atlantis_boss_raid_time'] = guiCommonLocal.getAtlantisBossRaidTime, --获取亚特兰蒂斯boss副本活动时间（入口使用)
	['get_atlantis_boss_raid_name'] = guiCommonLocal.openAtlantisBossRaidName, --亚特兰蒂斯boss 活动名称 

	['create_Equipment_break'] = guiCommonLocal.createEquipmentBreak, --怀旧服装备分解预览
	--驻守龙龙技能作用号更新c++逻辑移到lua中
	["initDragonEffectMapLua"] = guiCommonLocal.initDragonEffectMapLua,
	["getDragonBuffByEffNumLua"] = guiCommonLocal.getDragonBuffByEffNumLua,
    ["conferenceTournament_action"] = guiCommonLocal.conferenceTournamentAction,--联盟锦标赛c++调lua
    --pvec++ 调lua接口--------------------------------------------------
    ["PVE2023_to_do_action"] = guiCommonLocal.PVE2023TodoAction,
	["openPVEMoveToView"] = guiCommonLocal.openPVEMoveToView,
    ["Heiqishi_action"] = guiCommonLocal.HeiqishiAction,--联盟黑骑士c++调lua
	["AlliacneBoxReward_action"] = guiCommonLocal.AlliacneBoxRewardAction,--联盟宝箱c++调lua
    -------------------------------------------------------------------
	
	-------------------------新章节任务--------------------------------------------------
    ["open_ChapterTasksView"] = guiCommonLocal.open_ChapterTasksView,
	["onChapterTasksEvent"] = guiCommonLocal.onChapterTasksEvent,

----------------------------------联盟商店------------------------------------------------
	['open_alliance_store_new'] = guiCommonLocal.openAtlantisStoreNew, --联盟新商店 
	['openNewWorldNeuralAlliancePanel'] = guiCommonLocal.openNewWorldNeuralAlliancePanel, --新联盟据点 NewWorldNeural（联盟界面 Cell_26）

-------------------------新联盟生命树--------------------------------------------------
	['openAllianceTreeV2UpView'] = guiCommonLocal.openAllianceTreeV2UpView, --联盟新商店 
	['territoryTreev2View_open'] = guiCommonLocal.territoryTreev2View_open, --联盟新商店 
	['openTerrioryTerrPlaceView'] = guiCommonLocal.openTerrioryTerrPlaceView, --联盟新商店 
-------------------------名城--------------------------------------------------
	['territoryFamousCity_open'] = guiCommonLocal.territoryFamousCity_open, --联盟新商店 
	['territoryFamousCityNamed_open'] = guiCommonLocal.territoryFamousCityNamed_open, --联盟新商店 
	-----------------------------------------------------------------
	['checkFactionMaskCanOpen'] = guiCommonLocal.checkFactionMaskCanOpen,
	['checkFactionMaskCanOpen2'] = guiCommonLocal.checkFactionMaskCanOpen2,
	['checkCommercialMarchState'] = guiCommonLocal.checkCommercialMarchState,
--------------------------------------天空战场---------------------------------------------------------
    ['getSkyBuildName'] = guiCommonLocal.getSkyBuildName, -- 新世界地图是否开启
	['getNeutralOpBuildName'] = guiCommonLocal.getNeutralOpBuildName,
	["onSkyWarData"] = guiCommonLocal.onSkyWarData,
	["openSkyBattlefieldMinimapView"] = guiCommonLocal.openSkyBattlefieldMinimapView, -- 新海域缩略图
	['SkyBattlefield_ShareInfo'] = guiCommonLocal.onSkyBattlefieldShare,--城堡坐标分享 
	-------------------------------------------------------------------
	['quitAllianceCheck'] = guiCommonLocal.quitAllianceCheck,	--退盟检测

--------------------------------------天空家园---------------------------------------------------------
	['useSkyCityBox'] = guiCommonLocal.useSkyCityBox,	--使用家园箱子
	['showSkyCityBoxInfo'] = guiCommonLocal.showSkyCityBoxInfo, --查看家园箱子详情


	---------------------------------圣域之战------------------
	['EnterHolyLandMap'] = guiCommonLocal.onEnterHolyLandMap,

--------------------------------------新战力计算---------------------------------------------------------
	['summaryPower'] = guiCommonLocal.summaryPower,
	['showPowerAni'] = guiCommonLocal.showPowerAni,
	['getAllArmysPower'] = guiCommonLocal.getAllArmysPower,


	['getArmyPos'] = guiCommonLocal.getArmyPos,

	['onFireHolyLandReport'] = guiCommonLocal.onFireHolyLandReport,
     
	['specialPaymentChannelEvent'] = guiCommonLocal.specialPaymentChannelEvent,

	-- 新联盟科技捐献
	["openAllianceScienceDonateNew"] = guiCommonLocal.openAllianceScienceDonateNew,


	-- 跨天处理
	["processChangeDay"] = guiCommonLocal.processChangeDay

}

function onFireEvent2(eventID, data, newKey)
	if g_fireEventTable[eventID] then
		g_fireEventTable[eventID](data, newKey)
	end
end

