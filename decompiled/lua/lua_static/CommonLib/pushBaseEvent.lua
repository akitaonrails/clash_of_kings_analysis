------------------------------------------------------------------
-------- 在这里不断的增加处理函数吧 ----------------
------------------------------------------------------------------

local onPushHandler = {}
-- 英雄界面
local function onUpdate_HeroInfo(dict)
	-- package.loaded["game.hero.HeroManager"] = nil
	local HeroManager = require("game.hero.HeroManager")
	HeroManager.initHeroInfo(dict)
end

local function onUpdate_HeroPrisonInfo(dict)
	-- package.loaded["game.hero.HeroManager"] = nil
	local HeroManager = require("game.hero.HeroManager")
	HeroManager.initPrisonerInfo(dict)
	CCSafeNotificationCenter:call("postNotification", "hero_prisoner_info_refresh")
end

local function onPushHeroSkillHospital( dict )
	local HeroManager = require("game.hero.HeroManager")
	HeroManager.onPushHeroSkillHospital( dict )
end

local function onPushMonthFund( dict )
	require("game.CommonPopup.MonthFundView.MonthFundController").getInstance():onPushMonthFund( dict )
end

local function onPushLiBaoPopValue( dict )
	LiBaoController.getInstance():onPushLiBaoPopValue( dict )
end

local function onDuoBaoLiBaoTooMuch( dict )
    if not dict then 
        return 
    end
    DuoBaoActivityController:processLiBaoTooMuch(dict)
end

local function onGetPushEffectUser(dict)
	local tbl = dictToLuaTable(dict)
	package["game.controller.ServerActionPush"] = nil
	local ServerActionPush = require("game.controller.ServerActionPush")
	ServerActionPush.getPushEffectUser(tbl)
end

--关联邮件成功推送
local function onGetPushAssociateInfo(dict)
	MyPrint("onGetPushAssociateInfo", dict)
	if (dict == nil) then return end
	local associationManager = require("game.association.AssociationManager") 
	associationManager.getAssoEmailPush(dict)
end

local function onUpdateNeutralLandInfo(dict)
	MyPrint("onUpdateNeutralLandInfo")
	NeutralLandManager.refreshData(dict)
end

local function onUpdateNeutralLandMiracleInfo(dict)
	MyPrint("onUpdateNeutralLandMiracleInfo")
	NeutralLandManager.refreshMiracleData(dict)
end

local function onPushArenaState(dict)
	MyPrint("onPushArenaState")
	ArenaController.getInstance():pushArenaData(dict)
end

local function onPushArenaScore(dict)
	MyPrint("onPushArenaScore")
	ArenaController.getInstance():scroePushHandler(dict)
end

--荣耀6新兵种虚弱信息同步
local function onUpdateNewArmyWeakInfo(dict)
	require("game.Glory6.Glory6Manager").syncWeakArmy(dict)
end

--章节任务完成
local function onChapterTaskStatusChanged( dict )
	-- body
	ChapterController.getInstance():sendGetChapterList()
    ChapterController.getInstance():setTaskStatus(true, dict)
	MyPrint("onChapterTaskStatusChanged")
end 

local function onDailyTashCompletePush( dict )
	--taskId  int
	CCCommonUtilsForLua:call("flyHint", "", "", _lang("167558"))
end

local function onDailyQuestPush(dict)
	local newDailyActiveController2025 = require('game.NewDailyActive2025.NewDailyActiveController2025')
	newDailyActiveController2025.getInstance():onDailyQuestPush(dict)
end

-- 英雄使用主动技能 减少锻造时间
local function on_CutEquipTime( dict )
	-- body
	if nil == dict then
		return
	end
	-- local qid = dict:valueForKey("queueId"):intValue()
	-- qid = CCCommonUtilsForLua:call("getQueueSortByType", QueueType.TYPE_FORGE) * 1000 + (QueueType.TYPE_FORGE + 1) * 100 + qid
	-- qid = CCCommonUtils::getQueueSortByType(this->type) *1000 + (this->type + 1)*100+this->qid;
	local uuid = dict:valueForKey("queueId"):getCString()
	local queueInfo = QueueController:call("getQueueInfoByUuid", uuid)
	if nil == queueInfo then
		MyPrint("nil == queueInfo !!!")
		return
	end
	local updateTime = dict:valueForKey("updateTime"):doubleValue()
	updateTime = updateTime / 1000
	if updateTime == 0 then
		queueInfo:setProperty("finishTime", 0)
	else
		updateTime = GlobalData:call("changeTime", updateTime)
		queueInfo:setProperty("finishTime", updateTime)
	end
end

-- local function onRefreshThroneRank( dict )
-- 	if nil == dict then 
-- 		return
-- 	end
-- 	local cmd = Drequire("game.command.NewKingdonRankCmd").create("Get.FightOfKing.Info", laFunc)
-- 	cmd:sendAndRelease()
-- end

local function onThroneOccupyChange( dict )
	MyPrint("onThroneOccupyChange")
	if nil == dict then
		return
	end

	local cmd = Drequire("game.command.NewKingdomRankCmd").create()
	cmd:send()
end

local function onCrossThroneOccupyChange( dict )
	local serverType = GlobalData:call("shared"):getProperty("serverType")
	if (serverType == ServerType.SERVER_DESPOT or serverType == ServerType.SERVER_EMPIRE) then
		CCSafeNotificationCenter:postNotification("crossThrone.refreshOccupyRank")
	end
end

local function onSetCrystalGold(dict)
	local tbl = dictToLuaTable(dict)
	local crystalGoldNum = tonumber(tbl.crystalGold)
	-- MyPrint("crystalGoldNum", crystalGoldNum)
	PlayerInfoController:setCrystalGold(crystalGoldNum)
	CCSafeNotificationCenter:postNotification("MSG_REFRESH_CRYSTAL")
end

local function onQuickUpgradeComplete_Science(dict)
	local keyIndex = 1;
	while true do
		local upgradeDict = dict:objectForKey(""..keyIndex)
		if upgradeDict == nil then
			break
		end
		ScienceController:call("getInstance"):call("retFinishScience", upgradeDict)
		keyIndex = keyIndex + 1
	end
end

local function onQuickUpgradeComplete_Building(dict)
	local keyIndex = 1;
	while true do
		local upgradeDict = dict:objectForKey(""..keyIndex)
		if upgradeDict == nil then
			break
		end
		FunBuildController:call("getInstance"):call("endUpFunBuild", upgradeDict, 1)
		keyIndex = keyIndex + 1
	end
end

local function onPushMilitaryBuf(dict)
	local dataArr = dict:objectForKey("skillBuffArr")
	local arc = ArmedRankController:call("getInstance")
	arc:call("updateArmedBuffArr", dataArr)
end

local function onAuctionGivePricePushBack( dict )
	local data = dictToLuaTable(dict)
	AuctionHouseController:processGivePriceData(data)
end 

local function onGlobalAuctionDataChangedPushBack( dict )
	local data = dictToLuaTable(dict)
	AuctionHouseController:processGlobalAuctionDataChanged(data)
end 

local function onGlobalAuctionPriceReplaced( dict )
	local data = dictToLuaTable(dict)
	AuctionHouseController:processGlobalAuctionPriceReplaced(data)
end

local function onPushFestivalActivitTips( dict )
	local data = dictToLuaTable(dict)
	require("game.FestivalActivities.FestivalActivitiesMakexxxController").getInstance():processActTips(data)
end

local function onPushActTime2026( dict )
	local data = dictToLuaTable(dict)
	local ctrl = require("game.WelfareIntegrate.FightForThrone.FightForThroneController").getInstance()
	if ctrl.m_nowStageNum ~= atoi(phase) and ctrl:checkOpen() then
		ctrl:reqData()
	end
end

local function onAuctionAddPricePushBack( dict )
	local data = dictToLuaTable(dict)
	AuctionHouseController:processAddPriceData(data)
end 

local function onAuctionMyPriceIsReplaced( dict )
	local data = dictToLuaTable(dict)
	AuctionHouseController:processMyPriceIsReplacedData(data)
end 

local function onAuctionListViewDataChanged(dict)
	local data = dictToLuaTable(dict)
	AuctionHouseController:processListViewDataChanged(data)
end

local function onTerritoryHospitalCreate (dict)
	local data = dictToLuaTable(dict)
	Drequire('game.allianceTerritory.AllianceHospitalController')
	AllianceHospitalController.getInstance():handlePushTerritoryCreate(data)
end

local function onTerritoryHospitalUpdate (dict)
	local data = dictToLuaTable(dict)
	Drequire('game.allianceTerritory.AllianceHospitalController')
	AllianceHospitalController.getInstance():handlePushTerritoryUpdate(data)
end

local function onTerritoryHospitalCancel (dict)
	local data = dictToLuaTable(dict)
	Drequire('game.allianceTerritory.AllianceHospitalController')
	AllianceHospitalController.getInstance():handlePushTerritoryCancel(data)
end

local function onAllianceHospitalTreated (dict)
	local data = dictToLuaTable(dict)
	Drequire('game.allianceTerritory.AllianceHospitalController')
	AllianceHospitalController.getInstance():handlePushTreated(data)
end

local function onPushEffects(dict)
	local data = dictToLuaTable(dict)
	if data.crown_effects then
		require("game.crown.CrownManager").updateEffects(data.crown_effects)
	end
end

local function onPushAllianceLengendComplete(dict)
	GlobalData:call("shared"):setProperty("allianceLegendComplete", true)
end

local function onPushArtilleryDamage(dict)
	local data = dictToLuaTable(dict)
	require("game.artillery.ArtilleryManager").updateDamage(data.damage)
	CCSafeNotificationCenter:postNotification("artillery.damage")
end

local function onPushArtilleryChange(dict)
	local data = dictToLuaTable(dict)
	require("game.artillery.ArtilleryManager").updateArtilleryData(data)
end

local function onPushArtillryStatus(dict)
	local data = dictToLuaTable(dict) 
	require("game.artillery.ArtilleryManager").updateStatus(data.status)
end

local function onPushArtilleryCityDefense(dict)
	local data = dictToLuaTable(dict) 
	require("game.artillery.ArtilleryManager").updateCityDefense(data.cityDefValue)
end

local function onPushAllianceStar(dict)
	local data = dictToLuaTable(dict) 
	require("game.allianceTerritory.civiMiracle.CiviMiracleManager").updateAllianceStar(data)
end

local function onPushCiviMiracleFinish(dict)
	local data = dictToLuaTable(dict) 
	--改变结构 调用统一数据同步接口
	if data.civiMiracle then
        local finishinfo = data.finishinfo
        data = data.civiMiracle
        data.finishinfo = finishinfo
    end
    require("game.allianceTerritory.civiMiracle.CiviMiracleManager").clearStarMap()
	require("game.allianceTerritory.civiMiracle.CiviMiracleManager").updateData(data)
	CCSafeNotificationCenter:postNotification("civiMiracle.refreshStar")  
end

local function onPushAllianceCiviEffect(dict)
	local data = dictToLuaTable(dict) 
	require("game.allianceTerritory.civiMiracle.CiviMiracleManager").updateData(data)
end

local function onPushAllianceCiviJoin(dict)
	local data = dictToLuaTable(dict)
	require("game.allianceTerritory.civiMiracle.CiviMiracleManager").updateData(data)

	--同步所有个人技能信息
	local generalSkillArray = tolua.cast(dict:objectForKey("generalSkillArray"), "CCArray")
	if generalSkillArray then
		local skills =  tolua.cast(generalSkillArray:objectAtIndex(0), "CCArray")
		if skills then
			local count = skills:count()
			for index = 0, count - 1 do
				local cdInfo = skills:objectAtIndex(index)
				if cdInfo then
					GeneralManager:call("updateOneSkillCDInfo", cdInfo)
				end
			end
		end
	end
end

local function onPushCiviMiracleRecommend(dict)
	local data = dictToLuaTable(dict)
	require("game.allianceTerritory.civiMiracle.CiviMiracleManager").updateData(data)
	CCSafeNotificationCenter:postNotification("civiMiracle.refreshStar") 
end

local function onPushCiviPerSkill(dict)
	local data = dictToLuaTable(dict)
	GeneralManager:call("updateOneSkillCDInfo", dict)
end

local function onPushDragonTalentPoints(dict)
	local data = dictToLuaTable(dict)
	DragonActiveSkillManagerNew.getInstance():updateData(data)
end

local function pushTreasureFamChange( dict )
	CCSafeNotificationCenter:postNotification("treasurefam_changed")
end

local function pushTreasureFamColllectTimeChanged( dict )
	local data = dictToLuaTable(dict) 
	local selfEndTime = tonumber(data.collectionEndTime)
	TreasureFamManager:setCollectionEndTime(selfEndTime)
	CCSafeNotificationCenter:postNotification("treasurefam_collect_time_changed")
end

local function onPushAllianceBossOpen( dict )
	if dict then 
        local params = dictToLuaTable(dict) 
        if params.bossId and params.pointId and params.endTime then
            AllianceBossController.getInstance():refreshBossStatus(params, 1)
        end
    end
end

local function onPushAllianceBossDead( dict )
	if dict then 
        local params = dictToLuaTable(dict) 
        if params.bossId then
            AllianceBossController.getInstance():refreshBossStatus(params, 2)
        end
    end
end

local function onPushAncientArmyChange( dict )
	local data = dictToLuaTable(dict)
	require("game.army.ArmyController"):syncAncientArmy(data)
end

local function onPushCrossThroneSwitch(dict)
	local data = dictToLuaTable(dict)
	CCSafeNotificationCenter:postNotification("crossthrone.switch", dict)

	local scene = WorldMapView:call("instance")
	if nil ~= scene and nil ~= scene.addDespotBuildSwitch then
		MyPrint("scene.addDespotBuildSwitch")
		scene:addDespotBuildSwitch(atoi(data.pointId), (data.switch == "1"))
	end
end

local function onPushCrossThroneEnd(dict)
	local data = dictToLuaTable(dict)
	require("game.crossThrone.CrossThroneManager"):showFinalRank(data)
end

local function onPushDespotProtectRm(dict)
	local playerInfo = GlobalData:call("getPlayerInfo")
	playerInfo:setProperty("protectTimeStamp", 0)
end

local function pushKingdomBattleTeam( dict )
	local data = dictToLuaTable(dict)
	UiCompoentControoller.kingdomBattleTeam(data)
end

local function pushCampBattleTeam( dict )
	local data = dictToLuaTable(dict)

	local skyController = require("game.SkyBattlefield.SBFInnerController.SkyBattlefieldController").getInstance()
	if skyController:isSkyBattlefield() then 
        
	  if data.teamType == "3" or data.teamType == "4" then
		--   local warCtl =  require("game.SkyBattlefield.SBFView.SBFIView.controler.SkyCampWarController").getInstance()
        --   warCtl:reqSkyCampWar()
	  else 
		UiCompoentControoller.SkyMassNodeShow()
	  end 
		
	
	else 
		UiCompoentControoller.campBattleTeam(data)
	end 
	   -- 
	
end

local function pushCampBattleTeamCancel( dict )
	local data = dictToLuaTable(dict)
	local skyController = require("game.SkyBattlefield.SBFInnerController.SkyBattlefieldController").getInstance()
	if skyController:isSkyBattlefield() then 
		local warCtl =  require("game.SkyBattlefield.SBFView.SBFIView.controler.SkyCampWarController").getInstance()
		warCtl:updateTeamMap(data.campBattleTeamUid)
	end 
end 

local function pushBoxScience( dict )
    ScienceController:call("getInstance"):call("retFinishScience", dict)
end

-- 活动排行榜数据
local function onPushTriggerRank( dict )
	ActivityWeekController.getInstance():ackRank(dict)
end

--【Awen】更新龙技能状态
local function onPushDragonSkillState( dict )
	DragonActiveSkillManager.getInstance():pushUpdateState(dict)
end

----------------------------------------------- 
-- 【Awen】更新文明堡垒占领信息
local function onPushCivOccupy( dict )
	CCSafeNotificationCenter:postNotification("CivFortressAddUnder:updataOccupy", dict)
end

-- 【Awen】文明堡垒状态
local function onPushCivStatus( dict )
	CivFortress2Controller:setStatus(dict)
end

----------------------------------------------- 
--hxq 王者归来活动开启
local function onPushKingReturnState( dict )
	local data = dictToLuaTable(dict)
	ToNewServerController.getInstance():pushKingReturnState(data)
end

--【Awen】集结攻打年兽失败
local function onPushBossFail(dict)
	-- 661004=集结失败，该单位不存在\n已返还攻打次数和{0}体力。
	local _worldConfig = GlobalData:call("shared"):getProperty("worldConfig")
	local _decr = _worldConfig:getProperty("boss_decr") or 20
	CCCommonUtilsForLua:call("flyHint", "", "", getLang("661004", tostring(_decr)))
end

--【Awen】新手士兵援助获取数据
local function onPushArmyAidHelp(dict)
	require("game.army.ArmyAidController").getInstance():pushData(dictToLuaTable(dict))
end

--【Awen】新手士兵援助
local function onPushArmyAid(dict)
	require("game.army.ArmyAidController").getInstance():pushFinish(dictToLuaTable(dict))
end

--【Awen】合服活动：作战任务
local function onPushMergeServer(dict)
	local data = dictToLuaTable(dict)
	require("game.activity.MergeServerActivity.MergeServerController").getInstance():setPushTipsNum(data)
end

-- 【Awen】装备宝石：出现稀有宝石
local function onPushRareGemAppear(dict)
	local data = dictToLuaTable(dict)
	require("game.equipment.gem.EquipmentGemController").getInstance():onPushRareGemAppear(data)
end

-- 【Awen】装备宝石：稀世宝石消失
local function onPushRareGemDisappear(dict)
	local data = dictToLuaTable(dict)
	require("game.equipment.gem.EquipmentGemController").getInstance():onPushRareGemDisappear(data)
end

--领主死斗：收到对决
local function onPushFightReceive(dict)
	local data = dictToLuaTable(dict)
	require("game.fightDeath.FightDeathController").getInstance():pushFightReceive(data)
end

--领主死斗：取消对决
local function onPushFightCancel(dict)
	local data = dictToLuaTable(dict)
	require("game.fightDeath.FightDeathController").getInstance():pushFightCancel(data)
end

--领主死斗：玩家准备完成
local function onPushFightReady(dict)
	local data = dictToLuaTable(dict)
	require("game.fightDeath.FightDeathController").getInstance():pushFightReady(data)
end

--领主死斗：防守方接受向攻击方推送
local function onPushFightAccept(dict)
	local data = dictToLuaTable(dict)
	require("game.fightDeath.FightDeathController").getInstance():pushFightAccept(data)
end

--领主死斗：支持人气值
local function onPushFightSupport(dict)
	local data = dictToLuaTable(dict)
	require("game.fightDeath.FightDeathController").getInstance():pushFightSupport(data)
end

--领主死斗：超时
local function onPushFightOvertime(dict)
	local data = dictToLuaTable(dict)
	require("game.fightDeath.FightDeathController").getInstance():pushFightOvertime(data)
end

--领主死斗：对决结束后
local function onPushFightEnd(dict)
	local data = dictToLuaTable(dict)
	require("game.fightDeath.FightDeathController").getInstance():pushFightEnd(data)
end

-- 通用任务
local function onPushCommonTask(dict)
	local data = dictToLuaTable(dict)
	require("game.common.task.TaskCommonController").getInstance():refreshRwardNum(data)
end

-- 训练14兵额外赠送
local function onPushTrainAngelArmyExtr(dict)
	local data = dictToLuaTable(dict)
	--671448={0}技能触发成功，额外获得{1}个{2}	671442=不可思议的训练
	YesNoDialog:call("show", getLang("671448", getLang("671442"), atoi(data.num), ArmyController:call("getArmyNameById", data.armyId)))
end

-- 功能解锁
local function onFunUnlock(dict)
	FunOpenController:setFunUnlock(dictToLuaTable(dict))
end

-- 纪元等级
local function onEarLevel(dict)
	FunOpenController:setEarLevel(dictToLuaTable(dict))
end

-- 决战暗影岛:刷新匹配信息
local function onNfightSynMatchInfo(dict)
	CCSafeNotificationCenter:postNotification("NA_MatchingView:refreshView", dict)
end

-- 决战暗影岛:匹配失败
local function onNfightMatchFail(dict)
	CCSafeNotificationCenter:postNotification("NA_MatchingView:matchFail")
end

-- 决战暗影岛:准备跨服
local function onNfightMatchStart(dict)
	require("game.NightArena.NA_Controller").getInstance():reqEnterBattle()
end

-- 决战暗影岛:刷新血量
local function onNfightRefreshAllHp(dict)
	require("game.NightArena.NA_Controller").getInstance():pushRefreshAllHp(dict)
end

-- 决战暗影岛:结算
local function onNfightBattleEnd(dict)
	require("game.NightArena.NA_Controller").getInstance():pushBattleEnd(dict)
end

-- 决战暗影岛:刷新玩家信息
local function onNfightRefreshPlayer(dict)
	require("game.NightArena.NA_Controller").getInstance():pushRefreshPlayer(dict)
end

local function onNfightRefreshPlayerWorship(dict)
	require("game.NightArena.NA_Controller").getInstance():pushRefreshPlayerWorship(dict)
end

local function onRefreshVipInfo( dict )
	if dict and dict:objectForKey("vip") then
		local vipInfo = dictToLuaTable(dict:objectForKey("vip"))
		local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
		playerInfo:setProperty("vipPoints", tonumber(vipInfo.score))
		playerInfo:setProperty("vipEndTime", tonumber(vipInfo.vipEndTime))
		playerInfo:setProperty("nextDayLoginVipReward", tonumber(vipInfo.nextDayScore))
		playerInfo:setProperty("consecutiveLoginDays", tonumber(vipInfo.loginDays))
		playerInfo:setProperty("SVIPPoint",tonumber(vipInfo.spoint))
		playerInfo:setProperty("SVIPLevel",tonumber(vipInfo.slevel))
		playerInfo:setProperty("svipShop_level", tonumber(vipInfo.shop_level))
		playerInfo:setProperty("svipShop_exp", tonumber(vipInfo.shop_exp))
		CCSafeNotificationCenter:postNotification("vip.refresh")
	end
end

local function onPushMiracleSpeState(dict)
	CCSafeNotificationCenter:postNotification("MiracleDetailView:updateSpeState", dict)
end

-- 虚空战场攻击时VS信息
local function onPushVoidBattlefieldVSInfo(dict)
	local data = dictToLuaTable(dict)
	VoidBattlefieldController.getInstance():pushVoidBattlefieldVSInfo(data)
end

local function onPushTransferApply(dict)
	local data = dictToLuaTable(dict)
	require("game.CommonPopup.ChangeServer.ChangeServerController").getInstance():joinSuccess(data)
end

local function onPushAormationItemInfo(dict)
	local data = dictToLuaTable(dict)
	TacticalDepController.getInstance():getPushData(1,data)
end

local function onPushAormationMarch(dict)
	local data = dictToLuaTable(dict)
	TacticalDepController.getInstance():getPushData(2,data)
end

local function onPushAormationReturn(dict)
	local data = dictToLuaTable(dict)
	TacticalDepController.getInstance():getPushData(3,data)
end

local function onPushFormationTrainState( dict )
	-- 新阵法出征与回归的推送
	local data = dictToLuaTable(dict)
	FormationTrainCtr:getInstance():onPushFTState(data)
end
local function onPushBattleBookState( dict )
    -- 战技书出征与回归的推送
    local data = dictToLuaTable(dict)
    BattleBookCtl.getInstance():onPushBattleBookState(data)
end
local function onPushUpdateGuardState( dict )
    local data = dictToLuaTable(dict)
	if tonumber(data.sign) == 1 then		--阵法 
		local bagModel = FormationTrainCtr.getInstance():getBagModel()
		bagModel:setPageDefence(tonumber(data.state))
	-- elseif tonumber(data.sign) == 2 then	--战技书
		-- 不处理因为有推送push.tacticsbook.guard
		-- BattleBookCtl.getInstance():onPushBattleBookState({battleBookUuid=data.uuid,state=data.state})
	end
end

local function onPushFormationTrainAdd( dict )
	-- 添加阵法球的推送
	local data = dictToLuaTable(dict)
	local cmd = FormationTrainCtr:getInstance():getCmdManager()
	cmd:pushFormationTrainAdd(data)
end

local function onPushEquipmentStrength(dict)
	local data = dictToLuaTable(dict)
	EquipmentController:call("getInstance"):strengthPerfectEquip(data)
end

local function onPushKillMonsterBuff(dict)
	CCSafeNotificationCenter:postNotification("MSG_kill_monster_buff", dict)
end

local function onPushMonthlyCardsExtra(dict)
	local data = dictToLuaTable(dict)
	MonthCardController.getInstance():updateExtraData(data)
end

local function onPushNewSerActTipsNum(dict)
	local data = dictToLuaTable(dict)
	require('game.WelfareIntegrate.kingRoad.KingRoadController').getInstance():setPushTipsNum(data)
	require("game.WelfareIntegrate.advancedRoad.advancedRoadController").getInstance():setPushTipsNum(data)
end

local function onPushBindResult( dict )
	local data = dictToLuaTable(dict)
	if data.resultCode then
		if data.resultCode == "100" then 
			CCCommonUtilsForLua:call("flyHint", "", "", _lang("105290"))-- 105290=绑定成功
		elseif data.resultCode == "101" then

		elseif data.resultCode == "102" then -- 您已经被其他玩家绑定了，不能再绑定其他玩家
			CCCommonUtilsForLua:call("flyHint", "", "", _lang("9700311"))
		elseif data.resultCode == "103" then -- 目标玩家已经被太多玩家绑定了，换个人试试
			CCCommonUtilsForLua:call("flyHint", "", "", _lang("9700312"))
		elseif data.resultCode == "104" then -- 已绑定
			CCCommonUtilsForLua:call("flyHint", "", "", _lang("149505"))
		end
	end
end

local function onPushArmyUpdate( dict )
	local armyData = dictToLuaTable(dict)
	local armyInfo = armyData.armyInfo or {}
	-- armyId|string|兵种id
	-- num|int|兵种数量
	if #armyInfo > 0 then
		local _armylist = GlobalData:call("shared"):getProperty("armyList") 
		for k,v in pairs(armyInfo) do
			local _armyInfo = _armylist[v.armyId]
			if _armyInfo then
				_armyInfo:setProperty("free", tonumber(v.num))
			end
		end
	end
end

local function onPushCOSSoldire(dict)
	COSDataController.getInstance():getPushData(dict)
end

local function onPushDBStageUpdate(dict)
	local tbl = dictToLuaTable(dict)
	require("game.dragonBattle.S13.DragonBattleS13Controller").getInstance():updateDBFStage(tbl)
end 

local function onPushDBBuffUnlock(dict)
	local tbl = dictToLuaTable(dict)
	require("game.dragonBattle.S13.DragonBattleS13BuildBuffController").getInstance():updDBFBuffData(tbl, "unlock")
end

local function onPushDBBuffUpdate(dict)
	local tbl = dictToLuaTable(dict)
	require("game.dragonBattle.S13.DragonBattleS13BuildBuffController").getInstance():updDBFBuffData(tbl)
end

local function onPushDBEffectBuffUpdate(dict)
	local data = dictToLuaTable(dict)
	local ctrl = require("game.dragonBattle.S13.DragonBattleS13Controller").getInstance()
	local nowWorldTime = GlobalData:call("getWorldTime")
	local effectEndTime = GlobalDataCtr.changeTime(atoi(data.effectEndTime)/1000)
	local leftTime = effectEndTime - nowWorldTime
	if leftTime > 0 then
		local tip = ctrl:showUseBuffTip(data)
		ctrl:showFlySystemUpdateHint(tip)
	end
	require("game.dragonBattle.S13.DragonBattleS13BuildBuffController").getInstance():onDBEffectBuffUpdate(dict)
	local buffCfg = ctrl:getConfigModel():getDragonBuffCfgById(data.buffId)
	if buffCfg then
		local dict = CCDictionary:create()
		dict:setObject(CCString:create(data.buffId), "buffId")
		dict:setObject(CCString:create(buffCfg.skill_type), "skillType")
		CCSafeNotificationCenter:postNotification("msg_DBBuff_effectEndTime_upd",dict)
	end
end

local function onPushDBBuildFixUpdate(dict)
	local data = dictToLuaTable(dict)
	if require("game.dragonBattle.DragonBattleOBController").getInstance():isNewOBOpen() then
		require("game.dragonBattle.DragonBattleOBController").getInstance():onOBBuildFixUpdate(dict)
		return
	end
	require("game.dragonBattle.S13.DragonBattleS13Controller").getInstance():onDBBuildFixUpdate(dict)
end

--巨龙联盟晶矿数量变化推送
local function onPushDBBuildCrystalUpdate(dict)
	local data = dictToLuaTable(dict)
	require("game.dragonBattle.DragonBattleCrystalController").getInstance():onDBBuildCrystalUpdate(dict)
end

-- 巨龙晶矿点刷新
require("game.dragonBattle.S11DBTerritorialWar.DBTerritorialWarController")
local function onPushDBCrystalResourceRefresh(dict)
	local data = dictToLuaTable(dict)
	-- dump(data, "onPushDBCrystalResourceRefresh")
	local serverType = GlobalData:call("shared"):getProperty("serverType")
	local ctrl = require("game.dragonBattle.S13.DragonBattleS13Controller").getInstance()
	local curStage = ctrl.m_currentStage
	local stages = ctrl.m_stages
	local maxStage = #stages
	local nameStr = ""
	for key, value in pairs(data.buildings or {}) do
		local preStr = string.isNilOrEmpty(nameStr) and "" or ","
		local name = ""
		if (serverType == ServerType.SERVER_DRAGON_BATTLE 
			or serverType == ServerType.SERVER_DRAGON_BATTLE_GLOBAL) and curStage < maxStage then
			local buildName,posStr = ctrl:getConfigModel():getDBBuildNameByBuildingId(value)
			name = buildName .. posStr
			nameStr = nameStr .. preStr .. name
		end
		if serverType == ServerType.SERVER_DRAGON_BATTLE_TERRITORIAL_WAR then
			local config = DBTerritorialWarController.getInstance():getBuildingConfig(value)
        	name = config and getLang(config.name) or ""
			nameStr = nameStr .. preStr .. name
		end
    end
	if not string.isNilOrEmpty(nameStr) then
		local tip = getLang("53139829", nameStr)
		ctrl:showFlySystemUpdateHint(tip)
	end
	
	require("game.dragonBattle.DragonBattleCrystalController").getInstance():onDBCrystalResourceRefresh(dict, true)
end

-- 巨龙晶矿点领完更新
local function onPushDBCrystalResourceEmpty(dict)
	local data = dictToLuaTable(dict)
	require("game.dragonBattle.DragonBattleCrystalController").getInstance():onDBCrystalResourceRefresh(dict)
end

local function onPushDBCrystalRefreshDelayTime(dict)
	local data = dictToLuaTable(dict)
	require("game.dragonBattle.DragonBattleCrystalController").getInstance():onDBCrystalResourceTimeRefresh(data.buildingRefresh)
end

local function onPushDBScore(dict)
	local serverType = GlobalData:call("shared"):getProperty("serverType")
	if serverType == ServerType.SERVER_DRAGON_BATTLE_TERRITORIAL_WAR then
        return 
    end
	local data = dictToLuaTable(dict)
	require("game.dragonBattle.DragonBattleOBController").getInstance():refreshScore(data)
	CCSafeNotificationCenter:postNotification("db.score.change", dict)
end

local function onPushDBOBMarch(dict)
	local data = dictToLuaTable(dict)
	require("game.dragonBattle.DragonBattleOBController").getInstance():refreshMarch(data)
end

local function onPushDBOBBuild(dict)
	local data = dictToLuaTable(dict)
	local serverType = GlobalData:call("shared"):getProperty("serverType")
	if serverType == ServerType.SERVER_DRAGON_BATTLE_TERRITORIAL_WAR then
        return 
    end
	
	require("game.dragonBattle.DragonBattleOBController").getInstance():refreshBuild(data)
end

local function onPushDBOBTrans(dict)
	local data = dictToLuaTable(dict)
	require("game.dragonBattle.DragonBattleOBController").getInstance():refreshTrans(data)
end

local function onPushDBOBMember(dict)
	local data = dictToLuaTable(dict)
	require("game.dragonBattle.DragonBattleOBController").getInstance():refreshMember(data)
end

local function onPushDBOBMass(dict)
	local data = dictToLuaTable(dict)
	require("game.dragonBattle.DragonBattleOBController").getInstance():refreshMass(data)
end

local function onPushDBOBPVPFirstWin(dict)
	local data = dictToLuaTable(dict)
	require("game.dragonBattle.DragonBattleOBController").getInstance():flyPVPNoticeHint(data)
end

local function onPushDBOBBless(dict)
	local data = dictToLuaTable(dict)
	require("game.dragonBattle.DragonBattleOBController").getInstance():refreshBless(data)
end


local function onPushAllianceBossAct(dict)
	local data = dictToLuaTable(dict)
	require("game.controller.ActBossController").getInstance():refreshData(data)
end

local function onPushBattlePassNewTaskFinish(dict)
   
    --更新battlepass任务小红点
     CCSafeNotificationCenter:postNotification("FestivalActivitiesBattlePassIconRedDot_refresh",dict)
end
local function onPushDragonBPTaskFinish(dict)
     require("game.WelfareIntegrate.DragonBP.DragonBPController").getInstance():refreshPushTipsNum(dict)
end

local function onPushFavorabilityScore(dict)
	local data = dictToLuaTable(dict)
	data.infoDic = {}
	data.infoDic.activityId = data.activityId
	require("game.FestivalActivities.Favorability.FavorabilityController").getInstance():parseData(data)
end

function onPushHandler.onPushAddEquip(dict)
	local equipArr = dict:objectForKey("equip")
    if equipArr then
        EquipmentController:call("addEquip", equipArr)
    end
end

--竞技场货币变化
local function onPushLadderCoin(dict)
	local data = dictToLuaTable(dict)
	if data.remain then
		local res = {}
		res.curCoin = data.remain
		TournamentControllerInst:refreshRaceData(res)
		CCSafeNotificationCenter:postNotification("ladder_data_change")
	end
end

--竞技场Buf变化
local function onPushLadderBuf(dict)
	local skillBuffArr = dict:objectForKey("skillBuffArr")
	if skillBuffArr then
		local buffArr = arrayToLuaTable(skillBuffArr)
		TournamentControllerInst:updateBuffMap(buffArr)
	end
end

--竞技场奖杯和段位变化
local function onPushLadderCup(dict)
	local data = dictToLuaTable(dict)
	TournamentControllerInst:refreshRaceData(data)
	CCSafeNotificationCenter:postNotification("ladder_data_change")
end

-- 巅峰竞技场货币变化
local function onPushPeakLadderCoin(dict)
	local data = dictToLuaTable(dict)
	if data.remain then
		local res = {}
		res.curCoin = data.remain
		PinnacleControllerInst:refreshRaceData(res)
		CCSafeNotificationCenter:postNotification("ladder_data_change")
	end
end

-- 巅峰竞技场Buf变化
local function onPushPeakLadderBuf(dict)
	local skillBuffArr = dict:objectForKey("skillBuffArr")
	if skillBuffArr then
		local buffArr = arrayToLuaTable(skillBuffArr)
		PinnacleControllerInst:updateBuffMap(buffArr)
	end
end

-- 巅峰竞技场奖杯和段位变化
local function onPushPeakLadderCup(dict)
	local data = dictToLuaTable(dict)
	PinnacleControllerInst:refreshRaceData(data)
	CCSafeNotificationCenter:postNotification("ladder_data_change")
end

function onPushHandler.onPushOpenDoor(dict)
	require("game.FestivalActivities.FestivalActKingdomTransController").getInstance():parsePushInfo(dict)
end

local function onPushTanchuang(dict)
	local data = dictToLuaTable(dict)
	if data.tanchuangObj then
		utils.runOnGLThread( function ()
			local id = data.tanchuangObj.id
			if id == '35012071' then
				local ctl = require("game.LiBao.NewSubscribe.NewSubscribeMgr").getInstance()
				if not ctl:isSubscribeOpen() then
					return
				end
			end
			require("game.PropaPopup.PropaPopupController").getInstance():enQueue(data.tanchuangObj)
		end )
	end
end

function onPushHandler.onPushReward(dict)
	local tbl = dictToLuaTable(dict)
	if tbl.rewardArray then
		local rwdArr = luaToArray(tbl.rewardArray)
		local rwdInfo = RewardController:call("retReward", rwdArr)
	end
end

----------永夜城----------
function onPushHandler.onPushNightCityTaskFinish(dict)
	local tbl = dictToLuaTable(dict)
	if tbl.finishTaskNum then
		CCCommonUtilsForLua:call("flyHint", "", "", getLang("52226977"))
		require("game.NightCity.control.NCTaskController").getInstance():setFinishCnt(tbl.finishTaskNum)
	end
end

----------永夜城----------

local function onPushSuperCampAttackLast(dict)
	local data = dictToLuaTable(dict)
	XEvtTimer:post("OnSuperCampAttackLastChanged", data)
end

local function onPushAllianceNameAudit(dict)
	local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
    local allianceInfo = playerInfo:getProperty("allianceInfo")	
	if nil == allianceInfo then
		return
	end
	local data = dictToLuaTable(dict)
	if data.name and data.name ~= "" then
		allianceInfo:setProperty("name",data.name)
	end
	if data.chNameState then
		local state = tonumber(data.chNameState) or 0
		allianceInfo:setProperty("chNameState",state)
	end
end


local function onPushDragonWorldBossState(dict)
	local data = dictToLuaTable(dict)
	CCSafeNotificationCenter:postNotification("WorldBossStateChange", dict)
end

local function onPushSeaWarBossChange(dict)
	CCSafeNotificationCenter:postNotification("SeaWarBossChange", dict)
end

local function onPushSeaWarPointChange(dict)
	CCSafeNotificationCenter:postNotification("SeaWarPointChange", dict)
end

local function onPushSeaWarCurSub(dict)
	require("game.seaWar.SW_Controller").getInstance():refreshCurSub(dict)
end

local function onPushFaceReward(dict)
    local tbl = dictToLuaTable(dict)
    if tbl.rewardArray then
        local allRewards = {}
        for k, v in pairs(tbl.rewardArray) do
           allRewards[#allRewards + 1] = v
        end
        createTableFlyReward(allRewards,false)
    end
end

local function onPushLuaEffectInfo(dict)
	local tbl = dictToLuaTable(dict)
	DataController.LuaEffectController:updateEffectInfo(tbl)
end



local function onPushGiftFightCount(dict)
   	local tbl =  dictToLuaTable(dict)
	require("game.FestivalActivities.FiveAnniversary.FestivalActGiftWarNodeCtr").getInstance():refreshLeftGiftCount(tbl)
end
local function  onPushGiftFightZero(dict)
    local tbl =  dictToLuaTable(dict)
    require("game.FestivalActivities.FiveAnniversary.FestivalActGiftWarNodeCtr").getInstance():refreshLeftGiftZero(tbl)
end

local function onPushBalloonUid(dict)
    local tbl =  dictToLuaTable(dict)
    tbl.isOne = true
    require("game.FestivalActivities.FiveAnniversary.FestivalActBalloonWarNodeCtr").getInstance():refreshDaqiUid(tbl)
end

local function onPushExtensionResource(dict)
	local tbl = dictToLuaTable(dict)
	DataController.ExtensionDataController:onPushResourceValues(tbl)
end

local function onAnswerQuestionRaceWillStart(dict)
	local tbl = dictToLuaTable(dict)
	Drequire("game.FestivalActivities.FestivalActivitiesAnswerQuestionRaceController"):onWillStartPush(tbl)
end

local function onFortunePushPray(dict)
	local tbl = dictToLuaTable(dict)
	-- dump(tbl, "onFortunePushPray-------")
	require("game.Fortune.FortuneController").getInstance():parsePushData(tbl)
end

function onPushHandler.onPushCommonNoticeLua(dict)
	local tbl = dictToLuaTable(dict)
	require("game.flyHint.PushNoticeMgr").getInstance():handleNotice(tbl)
end

local function onBanquetLock(dict)
	XEvtTimer:post("FestivalActivitiesBanquetController.cmd.lock")
end

function onPushHandler.onAvatarToBag(dict)
	local tbl = dictToLuaTable(dict)
	if tbl.avatar and tbl.expirationTime then
		AvatarController:getInstance():tryStoreStatus(tbl,true)
	end
end

function onPushHandler.onAutoQueueData(dict)
	local data = dictToLuaTable(dict)
	require("game.autoQueue.AutoQueueController").getInstance():parseData(data)
end

function onPushHandler.onPushEscortCaravan(dict)
	local data = dictToLuaTable(dict)
	-- dump(data, "push.escort.caravan")
	require("game.commercialDarts.CommercialController").getInstance():addEscortQueue(data)
end

function onPushHandler.onPushEscortCaravanStart(dict)
	local data = dictToLuaTable(dict)
	-- dump(data, "push.escort.caravanStart")
	require("game.commercialDarts.CommercialController").getInstance():startEscort(data)
end

function onPushHandler.onPushConvoyCaravan(dict)
	local data = dictToLuaTable(dict)
	-- dump(data, "push.convoy.caravan")
	require("game.TradeCaravan.TradeCaravanController").getInstance():addEscortQueue(data)
end

function onPushHandler.onPushAttackCaravan(dict)
	local data = dictToLuaTable(dict)
	-- dump(data, "push.escort.march")
	require("game.commercialDarts.CommercialController").getInstance():addAttackQueue(data)
end

function onPushHandler.onPushEscortBack(dict)
	local data = dictToLuaTable(dict)
	-- dump(data, "push.escort.marchOver")
	require("game.commercialDarts.CommercialController").getInstance():marchBackSync(data)
end

function onPushHandler.onPushEscortContinue(dict)
	local data = dictToLuaTable(dict)
	-- dump(data, "push.escort.notice")
	require("game.commercialDarts.CommercialController").getInstance():noticeContinue()
end

function onPushHandler.onPushEnemyEscort(dict)
	local data = dictToLuaTable(dict)
	-- dump(data, "onPushEnemyEscort")
	require("game.commercialDarts.CommercialController").getInstance():noticeEnemyEscort(data)
end

function onPushHandler.onPushEscortImprove(dict)
	CCSafeNotificationCenter:postNotification("msg.escort.improve", dict)
end

function onPushHandler.onPushCommonToast(dict)
	local data = dictToLuaTable(dict)
	-- dump(data, "onPushCommonToast")
	if data.dialog and data.params then
		CCCommonUtilsForLua:call("flyHint", "", "", getLang(data.dialog, unpack(data.params)))
	end
end



function onPushHandler.onPushLiBaoBuyTrigger(dict)
	-- 巨龙s8战场攻守城失败不处理推送礼包
	local serverType = GlobalData:call("shared"):getProperty("serverType")
	if serverType == ServerType.SERVER_DRAGON_BATTLE 
	or serverType == ServerType.SERVER_DRAGON_BATTLE_GLOBAL then
        return 
    end

	local data = dictToLuaTable(dict)
	local LibaoPusherMgrIns = require("game.LiBao.LibaoPusher.LibaoPusherMgr").getInstance()
	-- 页面中直接弹窗礼包
	if data and ( data.eventType == '139' or data.eventType == '16' or data.eventType == '140' 
	or data.eventType == '141' or data.eventType == '142' ) then
		LibaoPusherMgrIns:handlePushData(data)
	else
		utils.getExtendClass("callFuncWhenNoView"):create(function (  )
			LibaoPusherMgrIns:handlePushData(data)
		end)
	end
end

function onPushHandler.onAllianceDuelUnifightData(dict)
	require("game.AllianceDuel.AllianceDuelController").getInstance():parsePushUnifightData(dict)
end

function onPushHandler.onGodTreasureSendAward(dict)
	require("game.WelfareIntegrate.tiandaoBox.TiandaoBoxController").getInstance():onGodTreasureSendAward(dict)
end

function onPushHandler.onGodTreasureBuy(dict)
	require("game.WelfareIntegrate.tiandaoBox.TiandaoBoxController").getInstance():onGodTreasureBuy(dict)
end

function onPushHandler.onTradeRedPoint(dict)
    local tbl = dictToLuaTable(dict)
    require("game.FestivalActivities.moonCakeDay.FestivalActMakeMoonCakeCtr").getInstance():refreshRedpoint(tbl)
end

function onPushHandler.onDukePoint(dict)
    local tbl = dictToLuaTable(dict)
    require("game.Vip.VipDukeMgr").getInstance():onDukePoint(tbl)
end

function onPushHandler.onGodTreasureTaskFinish(dict)
	--[[
		dict = {
		    "activityId" = "57472"
		    "num"        = "1"
		}
	]]
	local data = dictToLuaTable(dict)
	local num = atoi(data.num)
	if num > 0 then
		if data.activityId == "57472" then	--天道宝箱
			require("game.WelfareIntegrate.tiandaoBox.TiandaoBoxController").getInstance():sendGetViewCmd()
		elseif data.activityId == "57539" then	--怪物猎人
			require("game.WelfareIntegrate.teamHunt.integrateTeamHuntController").getInstance():setNewFinishCount(num)
		end
	end
end

function onPushHandler.onPushWishesTask(dict)
	local tbl = dictToLuaTable(dict)
	require("game.activity.ValentinesDayWishes.ValentinesDayWishesController").getInstance():setRedCountFromPush(tbl)
end

function onPushHandler.onPushDigTreasureTask(dict)
	local tbl = dictToLuaTable(dict)
	require("game.activity.GoldDigTreasure.GoldDigTreasureController").getInstance():setRedCountFromPush(tbl)
end

function onPushHandler.onPushGeoTreasureTask(dict)
	local tbl = dictToLuaTable(dict)
	require("game.activity.GeocentricTreasure.GeocentricTreasureMgr").getInstance():setRedCountFromPush(tbl)
end

function onPushHandler.onPushCiviMiracleDefenceData(dict)	
	local tbl = dictToLuaTable(dict)
	DataController.CiviMiracleDefenceController:syncServerPushData(tbl)
end

function onPushHandler.onPushFoisonRedDot(dict)	
	local tbl = dictToLuaTable(dict)
	require('game.activity.Windmill.WindmillMgr').getInstance():pushToShowRedDot()
end

function onPushHandler.onPushCraftData(dict)
	local tbl = dictToLuaTable(dict)
	require("game.worldCraft.battle.WorldCraftController").getInstance():updateBaseData(tbl.data)
end

function onPushHandler.onPushCraftArea(dict)
	local data = dictToLuaTable(dict)
	require("game.worldCraft.battle.WorldCraftController").getInstance():synCraftArea(data)
	CCSafeNotificationCenter:postNotification("msg.craft.area", dict)
end

function onPushHandler.onPushCraftScience(dict)
	local data = dictToLuaTable(dict)
	require("game.worldCraft.battle.WorldCraftController").getInstance():showScienceToast(data)
end

function onPushHandler.onPushCraftAppoint(dict)
	local data = dictToLuaTable(dict)
	require("game.worldCraft.battle.WorldCraftController").getInstance():beAppointed()
end

function onPushHandler.onPushCraftDuelActive(dict)
	local data = dictToLuaTable(dict)
	-- dump(data, "onPushCraftDuelActive")
	require("game.worldCraft.battle.WorldCraftController").getInstance():updateDuelData(data, true)
end

function onPushHandler.onPushCraftDuelSelect(dict)
	local data = dictToLuaTable(dict)
	require("game.worldCraft.battle.WorldCraftController").getInstance():showDuelToast(data)
end

function onPushHandler.onPushCraftDuel(dict)
	local data = dictToLuaTable(dict)
	-- dump(data, "onPushCraftDuel")
	require("game.worldCraft.battle.WorldCraftController").getInstance():showDuelResult(data)
end

function onPushHandler.onPushCraftBoss(dict)
	local data = dictToLuaTable(dict)
	-- dump(data, "onPushCraftBoss")
	
	local array = {}
	table.insert(array, data)
	require("game.worldCraft.battle.WorldCraftController").getInstance():updateBossData(array, true)
end

function onPushHandler.onPushCraftWinLose(dict)
	local data = dictToLuaTable(dict)
	
	require("game.worldCraft.battle.WorldCraftController").getInstance():showWinLose(data)
end

function onPushHandler.onPushCraftRoom(dict)
	-- local data = dictToLuaTable(dict)
	-- dump(data, "onPushCraftRoom")
	CCSafeNotificationCenter:postNotification("msg.craft.room", dict)
end

function onPushHandler.onPushCraftThroneOccupy(dict)
	CCSafeNotificationCenter:postNotification("msg.craft.throneOccupy", dict)
end

function onPushHandler.workfesAddScore(dict)	
	local tbl = dictToLuaTable(dict)
	require('game.WelfareIntegrate.integrateWorkFestival.integrateWorkFestivalMgr').getInstance():pushAddScore(tbl)
end


function onPushHandler.knightActTeamInfo(dict)
	local tbl = dictToLuaTable(dict)
	local ctl = require("game.knightActivity.KnightActivityController"):getInstance()
	ctl:parsePushBaseEvent("team.info",tbl)
end

function onPushHandler.knightActTeamKicked(dict)
	local tbl = dictToLuaTable(dict)
	local ctl = require("game.knightActivity.KnightActivityController"):getInstance()
	ctl:parsePushBaseEvent("team.kicked",tbl)
end

function onPushHandler.knightActCancelMatch(dict)
	local tbl = dictToLuaTable(dict)
	local ctl = require("game.knightActivity.KnightActivityController"):getInstance()
	ctl:parsePushBaseEvent("team.cancelMatch",tbl)
end

function onPushHandler.knightActTeamFight(dict)
	local tbl = dictToLuaTable(dict)
	local ctl = require("game.knightActivity.KnightActivityController"):getInstance()
	ctl:parsePushBaseEvent("team.fight",tbl)
end
function onPushHandler.knightActTeamExchangePos(dict)
	local tbl = dictToLuaTable(dict)
	local ctl = require("game.knightActivity.KnightActivityController"):getInstance()
	ctl:parsePushBaseEvent("team.reqExchangePos",tbl)
end
function onPushHandler.knightActTeamRejectChange(dict)
	local tbl = dictToLuaTable(dict)
	local ctl = require("game.knightActivity.KnightActivityController"):getInstance()
	ctl:parsePushBaseEvent("team.rejectExchangePos",tbl)
end

function onPushHandler.knightActTeamSyncPos(dict)
	local tbl = dictToLuaTable(dict)
	local ctl = require("game.knightActivity.KnightActivityController"):getInstance()
	ctl:parsePushBaseEvent("team.syncPos",tbl)
end

function onPushHandler.knightActPlayerReady(dict)
	local tbl = dictToLuaTable(dict)
	local ctl = require("game.knightActivity.KnightActivityController"):getInstance()
	ctl:parsePushBaseEvent("player.ready",tbl)
end

function onPushHandler.knightActTeamReady(dict)
	local tbl = dictToLuaTable(dict)
	local ctl = require("game.knightActivity.KnightActivityController"):getInstance()
	ctl:parsePushBaseEvent("team.ready",tbl)
end

function onPushHandler.statueReceiveDead(dict)	
	local tbl = dictToLuaTable(dict)
	require("game.allianceTerritory.AllianceTerritoryController").getInstance():pushStatueReceiveDead(tbl)
end
function onPushHandler.corssTeamError(dict)	
	local tbl = dictToLuaTable(dict)
	require("game.controller.CommonTeamController").getInstance():parseErrorMsg(tbl)
end
function onPushHandler.pushFireworksLight(dict)
    local tbl = dictToLuaTable(dict)
    require("game.FestivalActivities.SixAnniversary.FestivalActFireworksCtr").getInstance():pushFireworksPoint(tbl)
end

-- pushProtoBufferTest
function onPushHandler.pushProtoBufferTest(dict)
	local tbl = dictToLuaTable(dict)
	require("game.controller.ProbufferMgr").getInstance():handlePushedMsg(tbl)
end

function onPushHandler.dragonBattleS8TowerAttack(dict)	
	postNotification("MsgDragonTowerAniNode", dict)
end

function onPushHandler.dragonBattleS8ChooseGroup(dict)	
	postNotification("MsgDragonBattleS8ChooseGroup", dict)
end

function onPushHandler.dragonBattleS8Sign(dict)	
	postNotification("MsgDragonBattleS8LotResult", dict)
end

function onPushHandler.dragonBattleS8BlessStateChange(dict)	
	require("game.dragonBattle.S8.DragonBattleS8Controller").getInstance():flyBuffChangeHint(dict)
end

function onPushHandler.pushUpdateCommandMark(dict)	
	local tbl = dictToLuaTable(dict)
	require("game.dragonBattle.S10.DragonBattleS10Controller").getInstance():updateOneCommandMark(tbl)
end

--幸运轮盘中奖信息推送
function onPushHandler.LuckyRouletteNoticeList(dict)
	local tbl = dictToLuaTable(dict)
	require("game.activity.LuckyRoulette.LuckyRouletteController").getInstance():handlePushedMsg(tbl)
end

--白金币抽奖中奖信息推送
function onPushHandler.CoinLuckyRouletteNoticeList(dict)
	local tbl = dictToLuaTable(dict)
	require("game.WelfareIntegrate.LuckyPlatinum.LuckyPlatinumController").getInstance():handlePushedMsg(tbl)
end

--实名认证推送
function onPushHandler.pushAddictionData(dict)
	local tbl = dictToLuaTable(dict)
	DataController.AntiAddictionController:onPushAddictionData(tbl)
end

-- 停服公告
function onPushHandler.pushServerStopNotice(dict)
    if dict then
        require("game.CommonPopup.ServerStopNoticeController").getInstance():receiveNotice(dictToLuaTable(dict))
    end
end

-- 无尽的试炼收到第一名的战报
function onPushHandler.pushEndlessChallengeTopReport(dict)
	local PveDataController = require("game.Training.PveDataController").getInstance()
    if dict and PveDataController:isInEndlessView() then
		openSpecialBattleReport(dict, eBattleType.eBattleType_NEW_GENERAL_CHALLENGE, 1)
    end
end

-- 无尽的试炼第一次生成队列
function onPushHandler.pushEndlessQueueArray(dict)
	local PveDataController = require("game.Training.PveDataController").getInstance()
	local tbl = dictToLuaTable(dict)
    if tbl and not table.isNilOrEmpty(tbl.queueArray) then
		PveDataController.m_queueArray = tbl.queueArray
		CCSafeNotificationCenter:postNotification("PveHeroView_SelectHeroUpdate")
    end
end

-- 大天使幸运日
function onPushHandler.onPushLuckyAngelUpdate(dict)
	local data = dictToLuaTable(dict)
	-- dump(data, "onPushLuckyAngelUpdate")
	if data.luckyAngel then
		require("game.army.angel.AngelArmyController").getInstance():updateLuckyAngelMap(data.luckyAngel)
	end
end

-- 影龙出现
function onPushHandler.onPushShadowDragonAppear(dict)
	local data = dictToLuaTable(dict)
	require("game.WelfareIntegrate.shadowDragon.integrateShadowDragonMgr").getInstance():showDragonAppear(data)
end

-- 影龙消失
function onPushHandler.onPushShadowDragonDisappear(dict)
	require("game.WelfareIntegrate.shadowDragon.integrateShadowDragonMgr").getInstance():shadowDragonDisappear()
end

-- 莫奈特出现
function onPushHandler.onPushMonetAppear(dict)
	local data = dictToLuaTable(dict)
	-- dump(data, "push.monet.appear")
	require("game.WelfareIntegrate.monet.integrateMonetMgr").getInstance():showMonetAppear(data)
end

-- 阵法狂欢直购
function onPushHandler.onFormationBuyRedDot(dict)
	local data = dictToLuaTable(dict)
	local redNum = atoi(data.canRewardNum)
	require("game.WelfareIntegrate.FormationBuy.FormationBuyMgr").getInstance():setRedDotCount(redNum)
end

-- 狂欢直购系列活动推送
function onPushHandler.onCarnivalPreferenceRedDot(dict)
	local data = dictToLuaTable(dict)
	local redNum = atoi(data.canRewardNum)
	local activityId = data.activityId

	local carnivalTbl = {
		["57608"] = "game.WelfareIntegrate.EquipUpgradeBuy.EquipUpgradeBuyMgr",
		["57617"] = "game.WelfareIntegrate.DragonCarnivalBuy.DragonCarnivalBuyMgr",
		["57618"] = "game.WelfareIntegrate.GemCarnivalBuy.GemCarnivalBuyMgr",
	}

	local mgrPath = activityId and carnivalTbl[activityId] or nil
	if not string.isNilOrEmpty(mgrPath) then
		require(mgrPath).getInstance():setRedDotCount(redNum)
	end
end

function onPushHandler.onBadgeInfo(dict)
    -- 英雄信物
    local data = dictToLuaTable(dict)
    HeroBadgeController:getInstance():onPushEvent('push.badge.info', data)
end

function onPushHandler.onBadgeAdd(dict)
	-- 信物添加
	local data = dictToLuaTable(dict)
    HeroBadgeController:getInstance():onPushEvent('push.badge.add', data)
end

function onPushHandler.pushGameChessMatchingResult(dict)
    local tbl = dictToLuaTable(dict)
    require("game.GameChess.GameChessController").getInstance():pushMatchingResult(tbl)
end
function onPushHandler.pushGameChessFightResult(dict)
    local tbl = dictToLuaTable(dict)
    require("game.GameChess.GameChessController").getInstance():pushFightResult(tbl)
end
function onPushHandler.pushGameChessFightWin(dict)
    local tbl = dictToLuaTable(dict)
    require("game.GameChess.GameChessController").getInstance():pushFightWin(tbl)
end

function onPushHandler.pushNightHeroTask(dict)
	local tbl = dictToLuaTable(dict)
	require('game.NightCity.control.NCHeroGetController'):getInstance():pushNightHeroTask(tbl)
end

function onPushHandler.pushNightHeroTaskFinish(dict)
	local tbl = dictToLuaTable(dict)
	require('game.NightCity.control.NCHeroGetController'):getInstance():pushNightHeroTaskFinish(tbl)
end

function onPushHandler.pushLuckyStreetGift(dict)
	Drequire("game.CommonPopup.LuaNpcTalkView")
    local view = LuaNpcTalkView.create({getLang("690196")},LuaNpcTalkType.MouseMerchant)
    if view == nil then
        return
    end
	local tbl = dictToLuaTable(dict)
	require("game.WelfareIntegrate.LuckyStreet.LuckyStreetMgr").getInstance():setGroupData(tbl)
    local callback = function( ) 
		PopupViewController:call("removeAllPopupView")
		CCCommonUtilsForLua.jumpToTarget("117","integrateLuckyStreet")
	end
    view:setButtonCallBack(callback)
    view:setButtonTitle(getLang("9400546"))
	if PopupViewController:call("getCurrViewCount") > 0 then
        PopupViewController:call("pushPop", view, true)
    else
        PopupViewController:addPopupView(view)
    end
end

function onPushHandler.LuckyPlatinumV2NoticeList()
	local tbl = dictToLuaTable(dict)
	require("game.WelfareIntegrate.LuckyPlatinumV2.LuckyPlatinumV2Mgr").getInstance():handlePushedMsg(tbl)
end

function onPushHandler.pushStrongestLordScore(dict)
    require("game.WelfareIntegrate.StrongestLord_v2021.StrongestLordController_v2021").getInstance():onPushScore(dict)
end

function onPushHandler.pushPictureBookTaskFinish(dict)
    require("game.WelfareIntegrate.CarnivalPictureBook.CarnivalPictureBookController").getInstance():onPushTaskFinish(dict)
end

function onPushHandler.pushAddictionUserOff(dict)
	local tbl = dictToLuaTable(dict)
	DataController.AntiAddictionController:OnPushAddictionUserOff(tbl)
end

function onPushHandler.pushCarnivalSkinRedDot(dict)
	local tbl = dictToLuaTable(dict)
	require("game.WelfareIntegrate.CarnivalSkin.CarnivalSkinMgr").getInstance():handlePushedMsg(tbl)
end

function onPushHandler.pushCastleLevelLibaoTimeLimit(dict)
	local tbl = dictToLuaTable(dict)
	require("game.LiBao.LevelLibaoTimeLimit.LevelLibaoTimeLimitMgr").getInstance():handlePushedMsg(tbl)
end

function onPushHandler.pushNightPetPower(dict)
	-- 'push.nightPet.power'
	local tbl = dictToLuaTable(dict)
	NCPetController:getInstance():handlePushedMsg('push.nightPet.power', tbl)
end
function onPushHandler.pushNightPetFetters(dict)
   
    local tbl = dictToLuaTable(dict)
     require("game.NightCity.nightPet.NCPetAtlas.NCPetAtlasCtl").getInstance():pushNightPetFetters(tbl)

end

function onPushHandler.pushGeneralAwakeAddAvatar(dict)
	local tbl = dictToLuaTable(dict)
	require("game.hero.HeroSkinManager").getInstance():updateHeroSkinData(tbl)
end

function onPushHandler.pushNightPetUnbind(dict)
	-- push.night.pet.unbind.general
	local tbl = dictToLuaTable(dict)
	NCPetController:getInstance():handlePushedMsg('push.night.pet.unbind.general', tbl)
end
function onPushHandler.pushBlindBoxOpen(dict)
   CCSafeNotificationCenter:postNotification("BlindBox_open",dict)
end
function onPushHandler.pushBlindBoxGuess(dict)
   CCSafeNotificationCenter:postNotification("BlindBox_guess",dict)
end

function onPushHandler:pushDragonS9TaskFinish(dict)
	local tbl = dictToLuaTable(dict)
	require("game.activity.GiantDragon.GiantDragonMgr").getInstance():handlePushedMsg(tbl)
end

function onPushHandler:pushDragonS9TaskLineFinish(dict)
	local tbl = dictToLuaTable(dict)
	require("game.activity.GiantDragon.GiantDragonMgr").getInstance():handlePushedMsg(tbl)
end

-- 皮肤属性变化推送
function onPushHandler.pushGeneralSkinEffectChange(dict)
	local tbl = dictToLuaTable(dict)
	if tbl then
		local HeroManager = require("game.hero.HeroManager")
		HeroManager.updateSkinEffect(tbl.newGeneralId, tbl.skinsEffectAll)
	end
end

--战力增加活动的显示和小时时间
function onPushHandler.pushActPowerAddTime(dict)
	local tbl = dictToLuaTable(dict)
	if tbl then
		require("game.activity.ActivityPowerAdd.ActivityPowerAddCtl").getInstance():updateActTime(tbl)
	end
end

-- 绿色服城建BP活动显示和消失时间
function onPushHandler.buildBPInfo(dict)
	local tbl = dictToLuaTable(dict)
	if tbl then
		require("game.GreenServerNewBp.GreenServerBp2026Controller").getInstance():updateActTime(tbl)
	end
end

-- 绿色服新手登录BP活动显示和消失时间
function onPushHandler.newPlayerLoginInfo(dict)
	local tbl = dictToLuaTable(dict)
	if tbl then
		require("game.GreenServerNewBp.GreenServerNewPlayerLoginBp2026Controller").getInstance():updateActTime(tbl)
	end
end

function onPushHandler.pushFakePlayerVerifyImage(dict)
	local tbl = dictToLuaTable(dict)
	if tbl then
		require("game.FakePlayerVerify.FakePlayerVerifyMgr").getInstance():handlePushedMsg(tbl)
	end
end

function onPushHandler.pushNewUserPayTaskFinish(dict)
	local tbl = dictToLuaTable(dict)
	if tbl then
		require("game.activity.NewUserPay.NewUserPayMgr").getInstance():handlePushedMsg(tbl)
	end
end

function onPushHandler.pushMonopolyActivityTaskFinish(dict)
	-- require("game.activity.Richman.RichmanMgr").getInstance():handlePushedMsg()
	local tbl = dictToLuaTable(dict)
	if tbl then
		MonopolyController:getInstance():handlePushedMsg(tbl)
	end
end

-- 斋月出征领奖推送
function onPushHandler.pushRamadanMarchReward(dict)
	local tbl = dictToLuaTable(dict)
	if not table.isNilOrEmpty(tbl) then
		createTableFlyReward(tbl.rewardArr,false)
	end
end

function onPushHandler.pushRelicTasks(dict)
	local data = dictToLuaTable(dict)
    RelicController:getInstance():onPushEvent('push.relic.tasks', data)
end
--英雄集结城堡到达四级推送
function onPushHandler.pushHeroGather(dict)
	local data = dictToLuaTable(dict)
	require("game.activity.HeroGather.HeroGatherController").getInstance():handlePushedMsg(data)
end

-- 龙魂赐福 每日消耗 和 本期消耗 数量变更推送
function onPushHandler.pushDragonSoulCostValUpdate(dict)
	local data = dictToLuaTable(dict)
	BPActivityController:getInstance():pushDragonSoulCostValUpdate(data)
end

function onPushHandler.pushBossAttackDetailInfo(dict)
    local data = dictToLuaTable(dict)
    require("game.activity.BossAttack.BossAttackCtl").getInstance():pushBossDetialInfo(data)
end
function onPushHandler.pushReturnActGuideTaskFinish(dict)
    local data = dictToLuaTable(dict)
    require("game.activity.ReturnAct.ReturnActCtl").getInstance():pushReturnActGuideTaskFinish(data)
end

function onPushHandler.pushLordTask(dict)
	local data = dictToLuaTable(dict)
	-- 兼容旧逻辑
	LordTaskController:getInstance():pushChangeTask(data)
	if SevenDayTaskController ~= nil then 
		SevenDayTaskController.getInstance():pushChangeTask(data)
	end
	if not table.isNilOrEmpty(data.changeTaskArr) then
		for k,v in pairs(data.changeTaskArr) do
			-- 活动任务的更新走通用推送，通过data.moduleId判断是什么活动，避免每个活动都要加新推送的问题。
			if v.moduleId and v.moduleId == "achievement_task" then -- 成就任务刷新推送
				local AchievementTaskController = require("game.WelfareIntegrate.AchievementTask2026.AchievementTaskController").getInstance()
				AchievementTaskController:updateTaskByData(v, true)
			end
		end
		gNotifierCenter:trigger("MSG_COMMON_TASK_CHANGE",data.changeTaskArr)
	end
end

function onPushHandler.pushTWcarriage(dict)
	local data = dictToLuaTable(dict)
	require("game.territorialWar.TerritorialWarController")
	TerritorialWarController.getInstance().carrCtl:updateInfo(data)
end

function onPushHandler.pushTWcarriageRouteChange(dict)
	local data = dictToLuaTable(dict)
	require("game.territorialWar.TerritorialWarController")
	TerritorialWarController.getInstance().carrCtl:updateInfoWithRouteChange(data)
end

function onPushHandler.pushTWScore(dict)
	local data = dictToLuaTable(dict) --http://10.1.3.209:8181/docs/a/a-1e2agm8oh84nc#bq0npq
	dump(data)
	-- require("game.territorialWar.TerritorialWarController")
	TerritorialWarController.getInstance():showScoreTips(data)
end

function onPushHandler.pushTWPlayerScore(dict)
	local data = dictToLuaTable(dict) --http://10.1.3.209:8181/docs/a/a-1e2agm8oh84nc#etsw6e
	dump(data)
	-- require("game.territorialWar.TerritorialWarController")
	TerritorialWarController.getInstance():showPlayerScoreTips(data)
end

function onPushHandler.pushTWBuildLog(dict)
	local data = dictToLuaTable(dict)
	TerritorialWarController.getInstance():pushTWBuildLog(data)
end

function onPushHandler.pushTWBattleEnd(dict)
	--http://10.1.3.209:8181/docs/a/a-1e2agm8oh84nc#boiyep
	local data = dictToLuaTable(dict)
	TerritorialWarController.getInstance():OnBattleEnd(data)
end

-------------------- 巨龙领土战 推送 start --------------------
-- http://10.1.3.209:8181/docs/a/a-1f02mth1mdnkj
function onPushHandler.pushDBTWcarriage(dict)
	local data = dictToLuaTable(dict)
	DBTerritorialWarController.getInstance().carrCtl:updateInfo(data)
end

function onPushHandler.pushDBTWcarriageRouteChange(dict)
	local data = dictToLuaTable(dict)
	DBTerritorialWarController.getInstance().carrCtl:updateInfoWithRouteChange(data)
end

function onPushHandler.pushDBTWcarriageUpdate(dict)
	local data = dictToLuaTable(dict)
	DBTerritorialWarController.getInstance().carrCtl:updateCarriageInfo(data)
end

function onPushHandler.pushDBTWScore(dict)
	if require("game.dragonBattle.DragonBattleOBController").getInstance():isNewOBOpen() then
		require("game.dragonBattle.DragonBattleOBController").getInstance():refreshDBTWScore(dict)
		return
	end
	local data = dictToLuaTable(dict)
	DBTerritorialWarController.getInstance():showTipsByType(dict,0)
end

function onPushHandler.pushDBTWBuildLog(dict)
	if require("game.dragonBattle.DragonBattleOBController").getInstance():isNewOBOpen() then
		return
	end
	local data = dictToLuaTable(dict)
	DBTerritorialWarController.getInstance():pushTWBuildLog(data)
end

function onPushHandler.pushDBTWChangeDirection(dict)
	local data = dictToLuaTable(dict)
	if require("game.dragonBattle.DragonBattleOBController").getInstance():isNewOBOpen() then
		require("game.dragonBattle.DragonBattleOBController").getInstance():showTipsByTypeOb(dict,1)
		return
	end
	DBTerritorialWarController.getInstance():showTipsByType(dict,1)
end

function onPushHandler.pushDBTWResetBuild(dict)
	local data = dictToLuaTable(dict)
	if require("game.dragonBattle.DragonBattleOBController").getInstance():isNewOBOpen() then
		require("game.dragonBattle.DragonBattleOBController").getInstance():updateDBTWResetBuild(dict)
		return
	end
	DBTerritorialWarController.getInstance():updateDBTWResetBuild(dict)
end

function onPushHandler.pushDBTWCampChange(dict)
	local data = dictToLuaTable(dict)
	if require("game.dragonBattle.DragonBattleOBController").getInstance():isNewOBOpen() then
		require("game.dragonBattle.DragonBattleOBController").getInstance():updateDBTWCampChange(dict)
		return
	end
	DBTerritorialWarController.getInstance():updateDBTWCampChange(dict)
end

function onPushHandler.pushDBTWCrystalRefreshTip(dict)
	local data = dictToLuaTable(dict)
	DBTerritorialWarController.getInstance():showFlySystemUpdateHint(dict, 1)
end

function onPushHandler.pushDBTWWarTipsMsg(dict)
	local data = dictToLuaTable(dict)
	CCCommonUtilsForLua:call("flyHint", "march_icon.png", "", getLang(data.lang), 2, 0, true)
end
-------------------- 巨龙领土战 推送 end --------------------
    
function onPushHandler.pushTutorialBossDetail(dict)
	-- body
	local data = dictToLuaTable(dict)
	TutorialBossController:getInstance():pushTutorialBossData(data)
end

function onPushHandler.pushFactionBattleTeam()
	require("game.NewWorld.FactionController").getInstance():resetMassIconShow(true)
end

function onPushHandler.pushFactionBattleTeamCancel()
	require("game.NewWorld.FactionController").getInstance():resetMassIconShow(false)
end

function onPushHandler.pushFactionFight(dict)
	require("game.NewWorld.FactionController").getInstance():initData(dict)
end

function onPushHandler.pushFactionChatChange(dict)
	local factionChat = dict:objectForKey("factionChat")
    if factionChat then
		local tbl = dictToLuaTable(factionChat)
		require("game.NewWorld.FactionController").getInstance():initChat(tbl)
	end
end

--亚特兰蒂斯boss 开战推送
function onPushHandler.pushAtlantisBossRaidBattleStart(dict)
	local data = dictToLuaTable(dict)
	require("game.AtlantisBossRaid.AtlantisBossRaidController").getInstance():pushAtlantisBossRaidBattleStart(data)
end

	--亚特兰蒂斯boss 加人推送（接收到可以刷新页面）
function onPushHandler.pushAtlantisBossRaidJoinPlayer(dict)
	local data = dictToLuaTable(dict)
	require("game.AtlantisBossRaid.AtlantisBossRaidController").getInstance():pushAtlantisBossRaidJoinPlayer(data)
end

	--亚特兰蒂斯boss 踢出副本
function onPushHandler.pushAtlantisBossRaidKick(dict)
	local data = dictToLuaTable(dict)
	require("game.AtlantisBossRaid.AtlantisBossRaidController").getInstance():pushAtlantisBossRaidKick(data)
end

	--亚特兰蒂斯boss 退出副本推送
function onPushHandler.pushAtlantisBossRaidLeavePlayer(dict)
	local data = dictToLuaTable(dict)
	require("game.AtlantisBossRaid.AtlantisBossRaidController").getInstance():pushAtlantisBossRaidLeavePlayer(data)
end

	--亚特兰蒂斯boss 怪物技能推送
function onPushHandler.pushAtlantisBossRaidMonsterSkill(dict)
	local data = dictToLuaTable(dict)
	RaidSystem.getInstance():pushAtlantisBossRaidMonsterSkill(data)
end

--怪物被攻打推送
function onPushHandler.pushNewDungeonAttackMonster(dict)
	RaidSystem.getInstance():pushNewDungeonAttackMonster( dictToLuaTable(dict) )
end

--玩家移动推送(包括被打进安全区)
function onPushHandler.pushNewDungeonCityMove(dict)
	RaidSystem.getInstance():pushNewDungeonCityMove( dictToLuaTable(dict) )
end

--出征队列状态变化推送
function onPushHandler.pushNewDungeonMarch(dict)
	RaidSystem.getInstance():pushNewDungeonMarch( dictToLuaTable(dict) )
end

function onPushHandler.pushNewDungeonCityMoveFail(dict)
	RaidSystem.getInstance():pushNewDungeonCityMoveFail( dictToLuaTable(dict) )
end

function onPushHandler.pushNewDungeonPointReflush(dict)
	RaidSystem.getInstance():pushNewDungeonPointReflush( dictToLuaTable(dict) )
end

function onPushHandler.pushNewDungeonLeaveFight(dict)
	RaidSystem.getInstance():pushNewDungeonLeaveFight( dictToLuaTable(dict) )
end

function onPushHandler.pushNewDungeonOver(dict)
	RaidSystem.getInstance():pushNewDungeonOver( dictToLuaTable(dict) )
end

function onPushHandler.pushNewDungeonCityHp(dict)
	RaidSystem.getInstance():pushNewDungeonCityHp( dictToLuaTable(dict) )
end

function onPushHandler.pushNewDungeonSkillWarning(dict)
	RaidSystem.getInstance():pushNewDungeonSkillWarning( dictToLuaTable(dict) )
end
function onPushHandler.pushNewDungeonBossReturn(dict)
	RaidSystem.getInstance():pushNewDungeonBossReturn( dictToLuaTable(dict) )
end 

function onPushHandler.pushDinnerTableCreate(dict)
	local control = require('game.activity.NewYearDinner.NewYearDinnerController'):getInstance()
	control:pushDinnerTable(dictToLuaTable(dict), 'create')
end

function onPushHandler.pushDinnerTableUpdate(dict)
	local control = require('game.activity.NewYearDinner.NewYearDinnerController'):getInstance()
	control:pushDinnerTable(dictToLuaTable(dict), 'update')
end

function onPushHandler.pushDinnerTableCancel(dict)
	local control = require('game.activity.NewYearDinner.NewYearDinnerController'):getInstance()
	control:pushDinnerTable(dictToLuaTable(dict), 'cancel')
end

function onPushHandler.pushScrapeHappyBigReward(dict)
	require("game.activity.ScratchCard.ScratchCardMgr").getInstance():onBigRewardNotice(dictToLuaTable(dict))
end

--村庄推送 这里需要添加控制器
function onPushHandler.pushVillageCreate(dict)
	local control = require('game.AlliancePlayMethod.buildingCtl.TerritoryBuildController'):getInstance()
	control:pushVillage(dictToLuaTable(dict), 'create')
end

function onPushHandler.pushVillageUpdate(dict)
	local control = require('game.AlliancePlayMethod.buildingCtl.TerritoryBuildController'):getInstance()
	control:pushVillage(dictToLuaTable(dict), 'update')
end

function onPushHandler.pushVillageCancel(dict)
	local control = require('game.AlliancePlayMethod.buildingCtl.TerritoryBuildController'):getInstance()
	control:pushVillage(dictToLuaTable(dict), 'cancel')
end



--村庄推送 这里需要添加控制器
function onPushHandler.pushNeverlaRanchCreate(dict)
	local control = require('game.AlliancePlayMethod.buildingCtl.TerritoryBuildController'):getInstance()
	control:pushNeverlaRanch(dictToLuaTable(dict), 'create')
end

function onPushHandler.pushNeverlaRanchUpdate(dict)
	local control = require('game.AlliancePlayMethod.buildingCtl.TerritoryBuildController'):getInstance()
	control:pushNeverlaRanch(dictToLuaTable(dict), 'update')
end

function onPushHandler.pushNeverlaRanchCancel(dict)
	local control = require('game.AlliancePlayMethod.buildingCtl.TerritoryBuildController'):getInstance()
	control:pushNeverlaRanch(dictToLuaTable(dict), 'cancel')
end


--石料场 
function onPushHandler.pushStoneCreate(dict)
	local control = require('game.AlliancePlayMethod.buildingCtl.TerritoryBuildController'):getInstance()
	control:pushStone(dictToLuaTable(dict), 'create')
end

function onPushHandler.pushStoneUpdate(dict)
	local control = require('game.AlliancePlayMethod.buildingCtl.TerritoryBuildController'):getInstance()
	control:pushStone(dictToLuaTable(dict), 'update')
end

function onPushHandler.pushStoneCancel(dict)
	local control = require('game.AlliancePlayMethod.buildingCtl.TerritoryBuildController'):getInstance()
	control:pushStone(dictToLuaTable(dict), 'cancel')
end


--石料场 
function onPushHandler.territoryTreeCreate(dict)
	local control = require('game.TerritoryTtreeV2.TerritoryTreeV2Ctl'):getInstance()
	control:pushTerritoryTree(dictToLuaTable(dict), 'create')
end

function onPushHandler.territoryTreeUpdate(dict)
	local control = require('game.TerritoryTtreeV2.TerritoryTreeV2Ctl'):getInstance()
	control:pushTerritoryTree(dictToLuaTable(dict), 'update')
end

function onPushHandler.territoryTreeCancel(dict)
	local control = require('game.TerritoryTtreeV2.TerritoryTreeV2Ctl'):getInstance()
	control:pushTerritoryTree(dictToLuaTable(dict), 'cancel')
end

function onPushHandler.territoryTreeMove(dict)
	local control = require('game.TerritoryTtreeV2.TerritoryTreeV2Ctl'):getInstance()
	control:pushTerritoryTree(dictToLuaTable(dict), 'move')
end


function onPushHandler.pushCommonRedTips(dict)
	local data = dictToLuaTable(dict)
	require("game.controller.CommonRedTipsController").getInstance():handlePushedMsg(data)
end

function onPushHandler.pushRubbishMailDelete(dict)
	local data = dictToLuaTable(dict)
	local scene = cc.Director:sharedDirector():getRunningScene()
	local function deleteMail()
		local idstr = ""
		for k, v in ipairs(data.deleteMailIds or {}) do
			if idstr ~= "" then
				idstr = idstr .. "," .. v
			else
				idstr = v
			end
			
			if k % 20 == 0 then
				MailController2:call("getInstance"):call("setMutiMailStatus", idstr, 2)
				MailController:call("getInstance"):call("deleteSingleSysMail", idstr)
				idstr = ""
			end
			if k == #data.deleteMailIds and idstr ~= "" then
				
				MailController2:call("getInstance"):call("setMutiMailStatus", idstr, 2)
				MailController:call("getInstance"):call("deleteSingleSysMail", idstr)
			end
		end
	end
	scene:runAction(utils.getDelayAction(10, deleteMail))
end

function onPushHandler.onPushPVEExploreResult(dict)
    local data = dictToLuaTable(dict)
    require("game.PVE2023.PVEExplore.PVEExploreCtl").getInstance():pushPVEExploreResult(data)
end

function onPushHandler.onPushPVEEquipmentDamaged(dict)
    local data = dictToLuaTable(dict)
	local equipCommond = PveEquipmentMgr.getInstance():getEquipCommod()
	equipCommond:onPushPVEEquipmentDamaged(data)
    
end
--[[
	任务推送 push.task.action
	String taskId
	String action  值为 taskReward 或 taskFinish
]]
function onPushHandler.taskAction(dict)
	local data = dictToLuaTable(dict)
	local event = "task_" .. data.taskId .. "_" .. data.action
	LuaScriptGuideController:getInstance():push(event)
end

function onPushHandler.onPushPVEMail(dict)
    local data = dictToLuaTable(dict)
    PveReportMgr.getInstance():getBattleReportCommod():onHandlePushMail(data)
end

function onPushHandler.onPushPveDailyRecord(dict)
    local data = dictToLuaTable(dict)
    PveReportMgr.getInstance():getDailyRecordCommod():onHandlePushDailyRecord(data)
end

function onPushHandler.updatePVEUserAction(dict)
    local data = dictToLuaTable(dict)
    PVEDataCtl:updatePVEUserAction(data)
end

function onPushHandler.updatePVEUserData(dict)
    local data = dictToLuaTable(dict)
    PVEDataCtl:updatePVEUserData(data)
end

function onPushHandler.updatePVETroopsInfo(dict)
    local data = dictToLuaTable(dict)
    PVEDataCtl:updatePVETroopsInfo(data)
end

function onPushHandler.onPushPVEUserEffect(dict)
    local data = dictToLuaTable(dict)
    PVEDataCtl:updatePveUserEffect(data)
end

function onPushHandler.updatePVESelfExploreSize(dict)
    local data = dictToLuaTable(dict)
    PVEDataCtl:updatePVESelfExploreSize(data)
end

function onPushHandler.updatePVEAllExploreSize(dict)
    local data = dictToLuaTable(dict)
    PVEDataCtl:updatePVEAllExploreSize(data)
end

function onPushHandler.updatePVEReward(dict)
    local data = dictToLuaTable(dict)
    PVEDataCtl:updatePVEReward(data)
end

function onPushHandler.updatePVEPointDonate(dict)
    local data = dictToLuaTable(dict)
    require("game.PVE2023.PVEMapCtl").getInstance():updatePVEPointDonate(data)
end

function onPushHandler.updatePVEMiniMap(dict)
    local data = dictToLuaTable(dict)
    require("game.PVE2023.PVEMapCtl").getInstance():updatePVEMiniMap(data)
end

--资源连线图送
function onPushHandler.collectAllianceUpdate(dict)
	local data = dictToLuaTable(dict)
	local  ATLCtl = require("game.AlliancePlayMethod.AllianceTransportLineManager").getInstance()
	ATLCtl:pushCollect(data)
end
function onPushHandler.onPushPVETeamCreate(dict)
    local data = dictToLuaTable(dict)
	dump(data,"onPushHandler.onPushPVETeamCreate----",10)
	data.type = 1
	gNotifierCenter:trigger("MSG_PVE_TEAM_PUSH",data)
end
function onPushHandler.onPushPVETeamAdd(dict)
    local data = dictToLuaTable(dict)
	dump(data,"onPushHandler.onPushPVETeamAdd----",10)
	data.type = 2
	gNotifierCenter:trigger("MSG_PVE_TEAM_PUSH",data)
end
function onPushHandler.onPushPVETeamLeave(dict)
	
    local data = dictToLuaTable(dict)
	dump(data,"onPushHandler.onPushPVETeamLeave----",10)
	data.type = 3
	gNotifierCenter:trigger("MSG_PVE_TEAM_PUSH",data)
end
function onPushHandler.onPushPVETeamKick(dict)
    local data = dictToLuaTable(dict)
	dump(data,"onPushHandler.onPushPVETeamKick----",10)
	data.type = 4
	gNotifierCenter:trigger("MSG_PVE_TEAM_PUSH",data)
	--52630572=您被踢出队伍
	LuaController:flyHint("", "", getLang("52630572"))
end
function onPushHandler.onPushPVETeamDelete(dict)
	local data = dictToLuaTable(dict)
	dump(data,"onPushHandler.onPushPVETeamDelete----",10)
	data.type = 5
	gNotifierCenter:trigger("MSG_PVE_TEAM_PUSH",data)
	if data.flag and data.flag == "1" then
		--52630571=该队伍已解散
	    LuaController:flyHint("", "", getLang("52630571"))
	end
end
function onPushHandler.onPushFightResult(dict)
	local data = dictToLuaTable(dict)
	dump(data,"onPushFightResult---------",10)
	--延时弹出
	local function show()
		local dialog = data.isWin == "1" and "52630090" or "52630091"
		LuaController:flyHint("", "", getLang(dialog))
	   if data.reward	then
		   if not table.isNilOrEmpty(data.reward ) then
			   local merge = {}
			   for i,v in ipairs(data.reward) do
				   for j,value in ipairs(v) do
					   table.insert(merge,value)
				   end
			   end
			   createTableFlyReward(merge)
		   end
	   end
	end
	local flushTime = tonumber(data.flushTime or 0)/1000
    if    flushTime > getTimeStamp() then
		  local scene = cc.Director:sharedDirector():getRunningScene()
		  runTimeDelayFunc(scene,show,flushTime - getTimeStamp())
		 return
	end
    show()
end

function onPushHandler.onPushPVEPointSpecial(dict)
    local data = dictToLuaTable(dict)
	gNotifierCenter:trigger("MSG_PVE_POINT_SPECIAL",data)
end

function onPushHandler.onPushPVELeaveCfk(dict)
    local data = dictToLuaTable(dict)
	if data and data.uid then
		CCUserDefault:sharedUserDefault():setStringForKey("game_uid", data.uid)
		CCUserDefault:sharedUserDefault():flush()
	end
	if dict then
		CCSafeNotificationCenter:call("postNotification", "leave_ckf_server", dict)
	end
end

function onPushHandler.onPushPVEGameItemValue(dict)
    local data = dictToLuaTable(dict)
	PVEDataCtl:updatePVEGameItemValue(data)
end

function onPushHandler.onPushPVEWorldMoveAfter(dict)
    local data = dictToLuaTable(dict)
	require("game.PVE2023.PVEBuild.PVEMapBuildCtl").getInstance():showTipsPVEWorldMoveAfter(data)
end

function onPushHandler.onPushPveTaskTypeFinish(dict)
	local data = dictToLuaTable(dict)
	PveTaskMgr.getInstance():getTaskCommod():handlePushPveTaskTypeFinish(data)
end

function onPushHandler.onPushCrownUnlocks(dict)
    local data = dictToLuaTable(dict)
	if data.unlockCrowns then
		--dump(data,"onPushCrownUnlocks")
		require("game.crown.CrownManager").updateOrgState(data.unlockCrowns)
	end
end

----------------------天空战场-----------------------------
function onPushHandler.onPushSBFEscortCaravan(dict)
	local data = dictToLuaTable(dict)
	SBFEController.getInstance():addEscortQueue(data)
end

function onPushHandler.onPushSBFEscortCaravanStart(dict)
	local data = dictToLuaTable(dict)
	SBFEController.getInstance():startEscort(data)
end

function onPushHandler.onPushSBFAttackCaravan(dict)
	local data = dictToLuaTable(dict)
	SBFEController.getInstance():addAttackQueue(data)
end

function onPushHandler.onPushSBFEscortBack(dict)
	local data = dictToLuaTable(dict)
	SBFEController.getInstance():marchBackSync(data)
end

function onPushHandler.onPushSBFEscortContinue(dict)
	local data = dictToLuaTable(dict)
	SBFEController.getInstance():noticeContinue()
end

function onPushHandler.onPushSBFEscortEnemy(dict)
	local data = dictToLuaTable(dict)
	SBFEController.getInstance():noticeEnemyEscort(data)
end

function onPushHandler.onPushSBFEscortImprove(dict)
	CCSafeNotificationCenter:postNotification("msg.escort.improve", dict)
end

--------------------------天空战场 矿车----------------------------------------
function onPushHandler.onPushSBFMEscortCaravan(dict)
	local data = dictToLuaTable(dict)
	SBFMController.getInstance():addEscortQueue(data)
end

-- function onPushHandler.onPushSBFEMscortCaravanStart(dict)
-- 	local data = dictToLuaTable(dict)
-- 	SBFMController.getInstance():startEscort(data)
-- end

function onPushHandler.onPushSBFMAttackCaravan(dict)
	local data = dictToLuaTable(dict)
	SBFMController.getInstance():addAttackQueue(data)
end

function onPushHandler.onPushRootAssemble(dict)
	local data = dictToLuaTable(dict)
	SBFMController.getInstance():updateRootAssemble(data)
end

function onPushHandler.onPushSBFMEscortBack(dict)
	local data = dictToLuaTable(dict)
	SBFMController.getInstance():marchBackSync(data)
end

function onPushHandler.onPusharkhAmResourceChange(dict)
	local data = dictToLuaTable(dict)
	ArkhamFactoryController:onResourceChange(data)
end

function onPushHandler.onPushSkyCityHonorChange(dict)
	local data = dictToLuaTable(dict)
	if data.newValue then
		if SkyCityEntranceController:getPlayerInfo().initSkyCityHonor then 
			SkyCityEntranceController:getPlayerInfo().prevSkyCityHonor = SkyCityEntranceController:getPlayerInfo().skyCityHonor
		else
			SkyCityEntranceController:getPlayerInfo().initSkyCityHonor = true
			SkyCityEntranceController:getPlayerInfo().prevSkyCityHonor = atoi(data.newValue )
		end
		SkyCityEntranceController:getPlayerInfo().skyCityHonor = atoi(data.newValue )
		-- gNotifierCenter:trigger("SkyInnerCityView:updateData")
	end
end

--城堡上飞 文字
function onPushHandler.skyfightpoint(dict)
	local data = dictToLuaTable(dict) 
	local  _data = {}
	_data.cityIndex =  tonumber(data.pointId) 
	_data.num = tonumber(data.num) 
	_data.pointType = tonumber(data.pointType)
	local SkyBattlefieldController = require("game.SkyBattlefield.SBFInnerController.SkyBattlefieldController").getInstance()
	SkyBattlefieldController:flyNumEvent(_data)

	--ArkhamFactoryController:onResourceChange(data)
end

--天空就战场 建筑更新推送
function onPushHandler.skybuilddata(dict)
	local data = dictToLuaTable(dict)
	local SkyBattlefieldController = require("game.SkyBattlefield.SBFInnerController.SkyBattlefieldController").getInstance()
    SkyBattlefieldController:updateSkyBuildData(data)

	--ArkhamFactoryController:onResourceChange(data)
end


function onPushHandler.onPushSkyKillEffect(dict)
	local data = dictToLuaTable(dict)
	local SkyBattlefieldController = require("game.SkyBattlefield.SBFInnerController.SkyBattlefieldController").getInstance()

	local parmas = {}
	parmas.killNum = data.killNum
	parmas.startTime = data.startTime
	parmas.uid = data.uid
	parmas.updateTime = data.updateTime
	parmas.buffLevel = data.buffLevel
    SkyBattlefieldController:setKillEffectInfo(parmas)

	--ArkhamFactoryController:onResourceChange(data)
end

function onPushHandler.onPushSkyWarPointChange(dict)
     
	LuaController:call("refreshWorldMap",-1,-1)
	local data = dictToLuaTable(dict)
	CCSafeNotificationCenter:postNotification("SkyWarPointChange", data)
	
end  
--城堡上飞 文字
function onPushHandler.skyAppointOfficer(dict)
	local data = dictToLuaTable(dict)
	local SBFCController = require("game.SkyBattlefield.SBFCamp.controler.SBFCController").getInstance()
	SBFCController:updateOfficer(data)
end

function onPushHandler.onPushSkyWarAttackTime(dict)
	local data = dictToLuaTable(dict)
	local SkyBattlefieldController = require("game.SkyBattlefield.SBFInnerController.SkyBattlefieldController").getInstance()
	SkyBattlefieldController.atkBossNum = tonumber(data.remainAttackTime)
end 	

function onPushHandler.onPushFreeMoveNums(dict)
	local data = dictToLuaTable(dict)
	local SkyBattlefieldController = require("game.SkyBattlefield.SBFInnerController.SkyBattlefieldController").getInstance()
	SkyBattlefieldController.freeMoveNum = tonumber(data.freeMoveNum)
end 	

function onPushHandler.onPushSkyTaskRed(dict)
	local data = dictToLuaTable(dict)
	require("game.SkyBattlefield.SBFCamp.controler.SBFCController").getInstance():refreshTaskRed(data)
end 

function onPushHandler.onPushSkyEscortData(dict)
	local data = dictToLuaTable(dict)
	gNotifierCenter:trigger("SkyMineCartNodeIcon_view", data)
end 

function onPushHandler.ChangeSkyCurSub(dict)
	local data = dictToLuaTable(dict)
	require("game.SkyBattlefield.SBFCamp.controler.SBFCController").getInstance():refreshSkyCurSub(data)

	if data.subFSM then

		local SkyBattlefieldController = require("game.SkyBattlefield.SBFInnerController.SkyBattlefieldController").getInstance()
		SkyBattlefieldController.currentStage =  tonumber(data.subFSM)
    end

end

function onPushHandler.onPushFactionMaterial(dict)
	local tbl = dictToLuaTable(dict)
	require("game.NewWorld.fallMaterial.FactionFallMaterialBoxCtr").getInstance():refreshFallMaterial(tbl)
end

function onPushHandler.onPushFactionMaterialDrop(dict)
	local tbl = dictToLuaTable(dict)
	local _worldTime = GlobalData:call("shared"):call("getWorldTime") 
    _worldTime = _worldTime * 1000
    _worldTime = GlobalData:call("shared"):call("renewTime", _worldTime)
    local _time = _worldTime + 1000 * 60
	local ctrl = require("game.NewWorld.FactionController").getInstance()
	local name = ctrl:getNameByIndex(tonumber(tbl.clashIndex)) or ""
    local eName = CCCommonUtilsForLua:getPropByIdGroup("equipment", "1001015", "name")
    local _tip = getLang("52660539", name, tbl.percent)
    CCCommonUtilsForLua:call("flySystemUpdateHint", _time, true, _tip, FlyHintType.FLY_HINT_NORMAL)
end

function onPushHandler.onPushFactionAddDefence(dict)
	local tbl = dictToLuaTable(dict) 
	gNotifierCenter:trigger("faction_flyRecoverDefence",tbl)
end

function onPushHandler.GetKillEnemyChest(dict)
	local data = dictToLuaTable(dict)
	local KillBoxController = require("game.WelfareIntegrate.KillBox.KillBoxController").getInstance()
	KillBoxController:flyBox(data)
end

function onPushHandler.festivalDailyTask(dict)
	local tbl = dictToLuaTable(dict)
	path = "game.anniversary11.StageTaskNA.StageTaskNAController"
	if tbl.activityId == "57730" then
		path = "game.anniversary11.StageTask.StageTaskController"
	end
	local ctrl = require(path).getInstance()
	ctrl:refreshFestivalDailyTask(tbl)
end

function onPushHandler.festivalDropItem(dict)
	local tbl = dictToLuaTable(dict)
	local path = "game.anniversary11.DropTask.AnniDropTaskNAController"
	if tbl.activityId == "57742" then
		path = "game.anniversary11.DropTask.AnniDropTaskController"
	end
	local ctrl = require(path).getInstance()
	ctrl:updateTaskList(tbl)
end

function onPushHandler.festivalMissionControl(dict)
	local tbl = dictToLuaTable(dict)
	local path = "game.anniversary11.CurrentTaskNA.CurrentTaskNAController"
	if tbl.activityId == "57740" then
		path = "game.anniversary11.CurrentTask.CurrentTaskController"
	end
	local ctrl = require(path).getInstance()
	ctrl:updateMission(tbl)
end

function onPushHandler.clashSettlementTask(dict)
	local tbl = dictToLuaTable(dict)
	local ClashSettlementController = require("game.WelfareIntegrate.ClashSettlement.ClashSettlementController").getInstance()
	ClashSettlementController:updateTaskByData(tbl, true)
end

function onPushHandler.clashSettlementScore(dict)
	local tbl = dictToLuaTable(dict)
	local ClashSettlementController = require("game.WelfareIntegrate.ClashSettlement.ClashSettlementController").getInstance()
	ClashSettlementController:refreshScore(tbl)
end

function onPushHandler.monsterHuntingTask(dict)
	local tbl = dictToLuaTable(dict)
	local MonsterHuntingController = require("game.WelfareIntegrate.MonsterHunting.MonsterHuntingController").getInstance()
	MonsterHuntingController:refreshTaskScore(tbl)
end

function onPushHandler.activityPreviewData(dict)
	local tbl = dictToLuaTable(dict)
 	local ActivityPreviewController = require("game.activity.ActivityPreview.ActivityPreviewController").getInstance()
	ActivityPreviewController:pushPreviewTimeData(tbl)
end

function onPushHandler.OutlandMapUpdate(dict)
	local OL_Controller = require("game.OutlandLegend.OutlandLegendController").getInstance()
	OL_Controller:outlandLegendPush("push.outland.map.update", dictToLuaTable(dict))
end

function onPushHandler.OutlandBattleMonsterGroup(dict)
	local OL_BattleController = require("game.OutlandLegend.battle.OLegendBattleController").getInstance()
	OL_BattleController:oLegendBattle_push("push.outland.monster.group", dictToLuaTable(dict))
end



function onPushHandler.OutlandBattleEquipment(dict)
	local OL_BattleController = require("game.OutlandLegend.battle.OLegendBattleController").getInstance()
	OL_BattleController:oLegendBattle_push("push.outland.equipment", dictToLuaTable(dict))
end

function onPushHandler.OutlandRefresfTool(dict)
	OLegendItemController:getInstance():getItemModle():upItemData(dictToLuaTable(dict))
end
function onPushHandler.OutlandGhost(dict)
	local OL_GhostsController =require("game.OutlandLegend.playAble.Ghosts.OLegendGhostsController").getInstance()
	OL_GhostsController:pushOutlandGhost(dictToLuaTable(dict))
end

function onPushHandler.outlandIcefield(dict)
	local OL_GhostsController = require("game.OutlandLegend.playAble.Ice.OLegendIceController").getInstance()
	OL_GhostsController:outlandIcefield(dictToLuaTable(dict))
end
function onPushHandler.onPushPetDragonPower(dict)
	local data = dictToLuaTable(dict)
	local dragonInfo = DragonController:call("getDragonInfoByUuid", data.uuid)
	if dragonInfo then
		dragonInfo:call("setPower", tonumber(data.power))
	end
	CCSafeNotificationCenter:call("postNotification", "msg_dragon_refresh_view")
end

function onPushHandler.onPushMonsterKill(dict)
	local tbl = dictToLuaTable(dict)
	local OL_Controller = require("game.OutlandLegend.OutlandLegendController").getInstance()
	OL_Controller:updateMonsterDataById(tbl)
end

function onPushHandler.OutlandBattleEquipment(dict)
	local OL_BattleController = require("game.OutlandLegend.battle.OLegendBattleController").getInstance()
	OL_BattleController:oLegendBattle_push("push.outland.equipment", dictToLuaTable(dict))
end

function onPushHandler.outlandEffect(dict)
	local OL_Controller = require("game.OutlandLegend.OutlandLegendController").getInstance()
	OL_Controller:outlandLegendPush("push.outland.effect", dictToLuaTable(dict))
end

function onPushHandler.outlandGuideTask(dict)
	local OL_Controller = require("game.OutlandLegend.OutlandLegendController").getInstance()
	OL_Controller:outlandLegendPush("push.outland.guideTask", dictToLuaTable(dict))
end

function onPushHandler.outlandHideSeek(dict)
	local OL_HideController =require("game.OutlandLegend.playAble.Hide.OLegendHideController").getInstance()
	OL_HideController:outlandHideAndSeek("push.outland.hideSeek", dictToLuaTable(dict))
end

function onPushHandler.outlandElfDome(dict)
	local OL_ElfDomeController = require("game.OutlandLegend.playAble.ElfDome.OLegendElfDomeController").getInstance()
	OL_ElfDomeController:pushOutlandElfDome("push.outland.elfTower", dictToLuaTable(dict))
end

function onPushHandler.outlandZombies(dict)
	local OL_ZombiesController = require("game.OutlandLegend.playAble.Zombies.OLegendZombiesController").getInstance()
	OL_ZombiesController:outlandZombies("push.outland.zombies",dictToLuaTable(dict))
end 

function onPushHandler.pushOutlandElfMiniGame(dict)
	local OL_MoonController = require("game.OutlandLegend.playAble.ElfMoon.OLegendElfMoonController").getInstance()
	OL_MoonController:pushOutlandElfMoon("push.outland.elfMoon",dictToLuaTable(dict))

	local OL_DreamController = require("game.OutlandLegend.playAble.ElfDream.OLegendElfDreamController").getInstance()
	OL_DreamController:pushOutlandElfDream("push.outland.elfDream",dictToLuaTable(dict))

	local OL_GlacierController = require("game.OutlandLegend.playAble.GlacierPort.OLegendGlacierPortController").getInstance()
	OL_GlacierController:pushOutlandGlacierPort("push.outland.glacierPort",dictToLuaTable(dict))
end 

function onPushHandler.push_qieziGold(dict)
	local tbl = dictToLuaTable(dict)

	local playerInfo = GlobalData:call("getPlayerInfo")
    if playerInfo ~= nil then
        num = playerInfo:setProperty("qiezi_gold", tonumber(tbl.qiezi_gold))
    end

	gNotifierCenter:trigger("qizi_gold_update")

end

function onPushHandler.dropDownPushNotification(dict)
	local data = dictToLuaTable(dict)
	require("game.DropDownNotificationCenter.DropDownNotificationController")
	local controller = DropDownNotificationController.getInstance()
	controller:handleNotification(data)
end

function onPushHandler.onPushGlobalRank(dict)
	local data = dictToLuaTable(dict)
	local handler = require("game.Handler.GlobalRankHandler")
	handler:handlePush(data)
end

function onPushHandler.onPushOverview(dict)
	local data = dictToLuaTable(dict)
	local OverviewController = require("game.CommonPopup.OverviewNew.OverviewController").getInstance()
	OverviewController:updatePushServerData(data)
end

function onPushHandler.onPushAllianceHelpAuto(dict)
	local data = dictToLuaTable(dict)
	local autoCount = data.autoCount
	local maxCount = data.maxCount
	local nowCount = data.nowCount

	if autoCount and maxCount and nowCount then
		CCCommonUtilsForLua:call("flyHint", "", "", getLang("53152801", tostring(autoCount), tostring(nowCount), tostring(maxCount)))
	end
end

function onPushHandler.onPushAllianceRec(dict)
	local data = dictToLuaTable(dict)
	local MSG_AL_SCIENCE_PUSH = "msg_al_science_push"
	local sMap = ScienceController:call("getInstance"):getProperty("allianceScienceMap")
	if not string.isNilOrEmpty(data.recScienceId) then
		local recScienceId = tonumber(data.recScienceId)
		local scienceInfo = sMap[recScienceId]
		scienceInfo:setProperty("isRecommended", true)
		CCSafeNotificationCenter:postNotification(MSG_AL_SCIENCE_PUSH, CCInteger:create(recScienceId))
	end
	if not string.isNilOrEmpty(data.cancelScienceId) then
		local cancelScienceId = tonumber(data.cancelScienceId)
		local scienceInfo = sMap[cancelScienceId]
		scienceInfo:setProperty("isRecommended", false)
		CCSafeNotificationCenter:postNotification(MSG_AL_SCIENCE_PUSH, CCInteger:create(cancelScienceId))
	end
end

function onPushHandler.onPushAllianceAccPoint(dict)
	local data = dictToLuaTable(dict)
	local accPoint = tonumber(data.accPoint)

	if data.accPoint then 
		local accPoint = tonumber(data.accPoint)
        local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
		local allianceInfo = playerInfo:getProperty("allianceInfo")
		allianceInfo:setProperty("accPoint", accPoint)
	end
end

function onPushHandler.onPushActivityUpdate(dict)
	local data = dictToLuaTable(dict)
	if data.activityId and data.activityId == "57386" then -- 荣耀之路入口刷新
		local HonorRoadController = require("game.activity.HonorRoad.HonorRoadController").getInstance()
		HonorRoadController:getActOpenData(data)
		HonorRoadController:checkIcon()
	end
end

function onPushHandler.onPushHonorRoadRedDot(dict)
	-- 更新荣耀之路入口红点
	CCSafeNotificationCenter:postNotification("HonorRoadMainIconRedDot_refresh",dict)
end

function onPushHandler.onPushChapterTasks(dict)
	local data = dictToLuaTable(dict) or {}
	require("game.ChapterTasks.ChapterTasksMgr").getInstance():updateTaskByPush(data)
end

--------------- 周卡/月卡 积分推送 ---------------
function onPushHandler.onPushGreenServerWeekCardScore(dict)
	local data = dictToLuaTable(dict) or {}
	require("game.GreenServerCard.GreenServerWeekCardController").getInstance():onPushScore(data)
end

function onPushHandler.onPushGreenServerMonthCardScore(dict)
	local data = dictToLuaTable(dict) or {}
	require("game.GreenServerCard.GreenServerMonthCardController").getInstance():onPushScore(data)
end
-- function onPushHandler.onPushSBFMEscortContinue(dict)
-- 	local data = dictToLuaTable(dict)
-- 	SBFMController.getInstance():noticeContinue()
-- end

-- function onPushHandler.onPushSBFMEscortEnemy(dict)
-- 	local data = dictToLuaTable(dict)
-- 	SBFMController.getInstance():noticeEnemyEscort(data)
-- end

-- function onPushHandler.onPushSBFMEscortImprove(dict)
-- 	CCSafeNotificationCenter:postNotification("msg.escort.improve", dict)
-- end

------------------------------------------------------------------
-- all function *MUST* defined forward!!!
-- 增加的一个事件映射表。
local g_pushBaseEventTable = 
{
	-- system
	["push.general.info"] = onUpdate_HeroInfo,
	["push.general.prison"] = onUpdate_HeroPrisonInfo,
	["push.sub.effect.user"] = onGetPushEffectUser,
	["push.server.action"] = TriggerEventUtils.handleEvent,
	["push.overlap.status"] = TriggerEventUtils.handleOverLap,
	["push.city.status"] = TriggerEventUtils.handleWorldCityAvatar,
	["push.associate.info"] = onGetPushAssociateInfo,
	["push.user.neutral.info"] = onUpdateNeutralLandInfo,
	-- ["push.world.march.win"] = require("game.push.WorldMarchWinPush"),
	["push.user.gold"] = require("game.push.userGoldPush"),
	["push.world.building"] = onUpdateNeutralLandMiracleInfo,
	["push.arena.state"] = onPushArenaState,
	["push.arena.score"] = onPushArenaScore,
	["push.weakness.receive"] = onUpdateNewArmyWeakInfo,
	["push.story.task.complete"] = onChapterTaskStatusChanged,
	["push.gemeral.useskill.equip"] = on_CutEquipTime,
	["push.daily.task.complete"] = onDailyTashCompletePush,
	["push.daily.quest.2025"] = onDailyQuestPush,
	-- ["push.throne.occupy.change"] = onRefreshThroneRank,
	["push.throne.occupy.change"] = onThroneOccupyChange,
	["push.user.crystalGold"] = onSetCrystalGold,
	["push.science.quickUpgrade"] = onQuickUpgradeComplete_Science,
	["push.building.quickUpgrade"] = onQuickUpgradeComplete_Building,
	["push.military.buf"] = onPushMilitaryBuf,
	["push.crossThrone.occupy.change"] = onCrossThroneOccupyChange,
	["push.auction"] = onAuctionGivePricePushBack,         --拍卖行出价返回
	["push.add.price"] = onAuctionAddPricePushBack,        --拍卖行加价返回
	["push.auction.replace"] = onAuctionMyPriceIsReplaced, --拍卖行自己的最高价被超越
	["push.auction.list"] = onAuctionListViewDataChanged,  --拍卖行列表数据变化
	["push.decision"] = onAuctionListViewDataChanged,	   --一口价消息返回
	["push.auction.global"] = onGlobalAuctionDataChangedPushBack,  			--全服拍卖数据变化
	["push.auction.replace.global"] = onGlobalAuctionPriceReplaced,			--全服拍卖价格被超越
	["push.act.notice"] = onPushFestivalActivitTips, --活动推送
	["push.act.time2026"] = onPushActTime2026, --王座改版时间推送
	["push.territory.hospital.create"] = onTerritoryHospitalCreate,
	["push.territory.hospital.update"] = onTerritoryHospitalUpdate,  --
	["push.territory.hospital.cancel"] = onTerritoryHospitalCancel,  --
	["push.alliance.hospital.treat"] = onAllianceHospitalTreated,  --
	["push.effects"] = onPushEffects, --作用号变化推送
	["push.bounty.task.complete"] = onPushAllianceLengendComplete, -- 当前联盟传奇任务完成
	["push.artillery.damage"] = onPushArtilleryDamage, --大炮破坏值改变
	["push.artillery.change"] = onPushArtilleryChange, --大炮数量改变
	["push.artillery.status"] = onPushArtillryStatus, --大炮所受状态推送
	["push.artillery.city.defence"] = onPushArtilleryCityDefense, --大炮打城防推送
	["push.civiMiracle.allianceStar"] = onPushAllianceStar, --联盟星盘等级升级推送  
	["push.civiMiracle.finish"] = onPushCiviMiracleFinish, --文明奇迹建成
	["push.alliance.civi.effect"] = onPushAllianceCiviEffect, --文明奇迹技能作用号推送
	["push.alliance.civi.join"] = onPushAllianceCiviJoin, --加入联盟同步技能还有作用号
	["push.alliance.civi.pers.skill"] = onPushCiviPerSkill, --点亮文明星盘个人技能同步技能信息
	["push.civiMiracle.recommend"] = onPushCiviMiracleRecommend, --星盘推荐推送
	["push.dragontalent.points"] = onPushDragonTalentPoints, --龙天赋点数
	["push.treasure.fam.change"] = pushTreasureFamChange, 
	["push.treasure.fam.end.time"] = pushTreasureFamColllectTimeChanged, 
	["push.ancient.army.change"] = onPushAncientArmyChange,
	["push.allianceboss.win"] = onPushAllianceBossDead,
	["push.allianceboss.open"] = onPushAllianceBossOpen,
	--大王战建筑开关推送
	["push.crossthrone.switch"] = onPushCrossThroneSwitch,
	--霸主战结束
	["push.cross.throne.end"] = onPushCrossThroneEnd,
	--霸主战迁城破罩
	["push.despot.protectRm"] = onPushDespotProtectRm,
	-- 英雄技能
	['push.hospital'] = onPushHeroSkillHospital,		-- 英雄技能【斩草】：单人攻城胜利可以使敌方急救帐篷内8%的伤兵死亡
	["push.get.monthly.fund"] = onPushMonthFund, 
	["push.exchange.pop.change"] = onPushLiBaoPopValue, --礼包pop值变化 
	["push.win.gift.charge"] = onDuoBaoLiBaoTooMuch, 	--夺宝冲礼包跨阶段 
	["push.kingdomBattleTeam"] = pushKingdomBattleTeam, --王国集结推送数据
	["push.camp.team"] = pushCampBattleTeam, --阵营集结推送数据
	["push.camp.team.cancel"] = pushCampBattleTeamCancel, --阵营集结推送数据
    ["push.box.science"] = pushBoxScience,

	-- 【Awen】活动排行榜数据
	['push_trigger_rank'] = onPushTriggerRank,
	-- 【Awen】更新龙技能状态
	['push.dragon.talent.skill.state'] = onPushDragonSkillState,
	-- 【Awen】更新文明堡垒占领信息
	['push.civiCastle.occupy'] = onPushCivOccupy,
	-- 【Awen】文明堡垒状态
	['push.civi.castle.status'] = onPushCivStatus,
	--------------------------------------- 
	--hxq 王者归来活动：活动开始
	['push.lucky.return.state'] = onPushKingReturnState,
	--【Awen】集结攻打年兽失败
	["push.monster.fail"] = onPushBossFail,
	--【Awen】新手士兵援助获取数据
	["push.soldier.help"] = onPushArmyAidHelp,
	--【Awen】新手士兵援助
	["soldierHelp.push"] = onPushArmyAid,	
	--【Awen】合服活动：作战任务
	["push.merge.server.task.finish"] = onPushMergeServer,
	-- 【Awen】装备宝石：出现稀有宝石
	["push.rare.gem.appear"] = onPushRareGemAppear,
	-- 【Awen】装备宝石：稀世宝石消失
	["push.rare.gem.disappear"] = onPushRareGemDisappear,
	--领主死斗：收到对决
	["push.deathMatch.initiatePush"] = onPushFightReceive,
	--领主死斗：取消对决
	["push.deathMatch.cancelPush"] = onPushFightCancel,
	--领主死斗：完成玩家准备
	["push.deathMatch.readyChange"] = onPushFightReady,
	--领主死斗：防守方接受向攻击方推送
	["push.deathMatch.acceptPush"] = onPushFightAccept,
	--领主死斗：支持人气值
	["push.deathMatch.supportPush"] = onPushFightSupport,
	--领主死斗：超时
	["push.deathMatch.refusePush"] = onPushFightOvertime,
	--领主死斗：对决结束后
	["push.deathMatch.endPush"] = onPushFightEnd,
	-- 通用任务
	["push.common.task.finish"] = onPushCommonTask,
	-- 训练14兵额外赠送
	["push.train.soldier.14.extr"] = onPushTrainAngelArmyExtr,
	-- 功能解锁
	["push.new.unlock.function"] = onFunUnlock,
	-- 纪元等级
	["push.era.level"] = onEarLevel,
	-- 决战暗影岛:刷新匹配信息
	['push.nfight.syn.match.info'] = onNfightSynMatchInfo,
	-- 决战暗影岛:匹配失败
	['push.nfight.match.fail'] = onNfightMatchFail,
	-- 决战暗影岛:准备跨服
	['push.nfight.match.start'] = onNfightMatchStart,
	-- 决战暗影岛:刷新血量
	['push.nfight.refresh.all.hp'] = onNfightRefreshAllHp,
	-- 决战暗影岛:结算
	['push.nfight.battle.end'] = onNfightBattleEnd,
	-- 决战暗影岛:刷新玩家信息
	['push.nfight.refresh.player'] = onNfightRefreshPlayer,
	-- 决战暗影岛:刷新玩家崇拜信息
	['push.nfight.refresh.player.worship'] = onNfightRefreshPlayerWorship,
	
	-- 刷新vip信息
	["push.vip.score.new"] = onRefreshVipInfo,
	-- 矿脉特殊状态
	["push.miracle.speState"] = onPushMiracleSpeState,
	-- 虚空战场攻击时VS信息
	['push.vcant.attack'] = onPushVoidBattlefieldVSInfo,

	-- 加入转服联盟成功
	["push.transfer.apply"] = onPushTransferApply,

	--阵法研习成功
	["push.aormation.change"] = onPushAormationItemInfo,
	--阵法出征
	["push.aormation.march"] = onPushAormationMarch,
	--阵法出征回归
	["push.aormation.march.return"] = onPushAormationReturn,
	--新阵法出征与回归
	["push.formation.train.state"] = onPushFormationTrainState,
	--添加阵法球
	["push.formation.train.add"] = onPushFormationTrainAdd,
	-- 装备强化跑马灯推送
	["push.equipment.strength"] = onPushEquipmentStrength,
	-- 急速杀怪buff变化推送
	["push.buff.level.up"] = onPushKillMonsterBuff,
	-- 月卡等级相关信息改变
	["push.monthLyCards.extra"] = onPushMonthlyCardsExtra,
	--新服活动任务角标推送处理
	["push_open_server_task_finish"] = onPushNewSerActTipsNum,
	-- 呼朋唤友绑定结果推送
	["push.bind.result"] = onPushBindResult,
	--校场士兵数量推送处理
	["push.army.update"] = onPushArmyUpdate,
	--士兵消耗活动推送
	["push.consume.soldier.num"] = onPushCOSSoldire,

	-- 巨龙S13
	["push.drangonBattle.stage.update"] = onPushDBStageUpdate, --巨龙推送
	["push.drangonBattle.buff.unlock"] = onPushDBBuffUnlock, --巨龙Buff解锁推送
	["push.drangonBattle.buff.update"] = onPushDBBuffUpdate, --巨龙Buff更新推送
	["push.drangonBattle.effect.buff.update"] = onPushDBEffectBuffUpdate, --巨龙生效Buff推送
	["push.drangonBattle.build.fix.update"] = onPushDBBuildFixUpdate, --巨龙建筑修复状态推送
	["push.drangonBattle.build.crystal.update"] = onPushDBBuildCrystalUpdate, --巨龙联盟晶矿数量变化推送
	["push.drangonBattle.crystal.refresh.building"] = onPushDBCrystalResourceRefresh, --巨龙晶矿建筑点刷新推送
	["push.drangonBattle.crystal.empty.building"] = onPushDBCrystalResourceEmpty, --巨龙晶矿领取完推送
	["push.drangonBattle.crystal.refresh.delay.time"] = onPushDBCrystalRefreshDelayTime, --巨龙刷矿时间推送
	--巨龙积分变化
	["push.db.score.change"] = onPushDBScore,
	--巨龙OB的积分变化
	["push.ob.score.change"] = onPushDBScore,
	--巨龙ob数据推送
	["push.ob.dragonbattle.march"] = onPushDBOBMarch,
	["push.ob.dragonbattle.build"] = onPushDBOBBuild,
	["push.ob.dragonbattle.build.change"] = onPushDBOBBuild,
	["push.ob.dragonbattle.moveport"] = onPushDBOBTrans,
	["push.ob.dragonbattle.member"] = onPushDBOBMember,
	["push.ob.dragonbattle.supermass"] = onPushDBOBMass,
	["push.drangonBattle.pvp.win.first"] = onPushDBOBPVPFirstWin,
	["push.ob.dragonbattle.bless"] = onPushDBOBBless,
	
	["push.alliance.boss.attact"] = onPushAllianceBossAct,
     ---新battlepass完成任务推送
	["push_battle_pass_task_finish"] = onPushBattlePassNewTaskFinish,
    --巨龙battlepass完成任务推送
    ["push_dragon_battle_pass_task_finish"] = onPushDragonBPTaskFinish,
	--好感度积分推送
	["push.user.activity.score"] = onPushFavorabilityScore,
	["push.add.equip"] = onPushHandler.onPushAddEquip,
	--竞技场
	["push.ladder.coin"] = onPushLadderCoin,
	["push.ladder.buf"] = onPushLadderBuf,
	["push.ladder.cup"] = onPushLadderCup,
	--巅峰竞技场
	["push.peak.ladder.coin"] = onPushPeakLadderCoin,
	["push.peak.ladder.buf"] = onPushPeakLadderBuf,
	["push.peak.ladder.cup"] = onPushPeakLadderCup,
	--传送门开启push
	["push.open.door"] = onPushHandler.onPushOpenDoor,
	--游戏宣传推送
	["push.tanchuang"] = onPushTanchuang,
	--奖励推送
	["push.reward.array"] = onPushHandler.onPushReward,

	----------永夜城----------
	--暗夜任务
	["push.night.city.task.finish"] = onPushHandler.onPushNightCityTaskFinish,
	-- 暗夜英雄领取状态
	['push.night.hero.task'] = onPushHandler.pushNightHeroTask,
	['push.night.hero.task.finish'] = onPushHandler.pushNightHeroTaskFinish,
	----------永夜城----------

	-- 剩余攻击超级营地次数
	["super.camp.get"] = onPushSuperCampAttackLast,
	--联盟更名审核推送
	["push.alliance.nameAudit"] = onPushAllianceNameAudit,
	--跨服世界boss状态同步
	["push.dragonWorld.bossState"] = onPushDragonWorldBossState,
	--新海域boss状态同步
	["push.sa.boss.refresh.point"] = onPushSeaWarBossChange,
	--新海域投石机和王座状态同步
	["push.sa.refresh.point"] = onPushSeaWarPointChange,
	--新海域子阶段状态同步
	["push.sa.refresh.curSub"] = onPushSeaWarCurSub,
    --金币喷泉推送推送
	["push.face.reward.array"] = onPushFaceReward,
	--作用号数据更新推送
	["effectCenter.single"] = onPushLuaEffectInfo,
    ---礼物大战l更新礼物数量
    ["push.gift.fight.count"] = onPushGiftFightCount,
    ---礼物大战 礼物数量为0 推送
    ["push.gift.fight.zero"] = onPushGiftFightZero,
    ---气球大作战 更新玩家 打气uid
	["push.balloon.blow"] = onPushBalloonUid,
	--扩建建筑资源田推送
	["push.extension.resourceField"] = onPushExtensionResource,
	--智者的挑战-即将开始
	["guessing.willStart"] = onAnswerQuestionRaceWillStart,
	--个人运势推送
	["push.pray"] = onFortunePushPray,
	-- lua 跑马灯
	["push.new.common.notice"] = onPushHandler.onPushCommonNoticeLua,
	--犒赏三军锁定人数
	["allianceBanquet.lock"] = onBanquetLock,
	--皮肤外显推送放置衣柜
	["push.add.avatar.storage"] = onPushHandler.onAvatarToBag,
	--自动打怪数据推送
	["push.autoQueue.data"] = onPushHandler.onAutoQueueData,
	--运镖队列推送
	["push.escort.caravan"] = onPushHandler.onPushEscortCaravan,
	--接到镖推送
	["push.escort.caravanStart"] = onPushHandler.onPushEscortCaravanStart,
	--新运镖队列推送
	["push.convoy.caravan"] = onPushHandler.onPushConvoyCaravan,
	--抢镖推送
	["push.escort.march"] = onPushHandler.onPushAttackCaravan,
	--部队返回
	["push.escort.marchOver"] = onPushHandler.onPushEscortBack,
	--提示玩家继续运镖
	["push.escort.notice"] = onPushHandler.onPushEscortContinue,
	--使用道具提升镖车品质
	["push.escort.improve"] = onPushHandler.onPushEscortImprove,
	--通用toast推送
	["push.common.toast"] = onPushHandler.onPushCommonToast,
	--仇人押镖推送
	["push.escort"] = onPushHandler.onPushEnemyEscort,
	--礼包推送 特定条件会触发此推送 收到推送后 展示相应礼包即可
	["push.show.exchange"] = onPushHandler.onPushLiBaoBuyTrigger,
	--联盟对决推送其他联盟成员的布阵
	["push.unifight.data"] = onPushHandler.onAllianceDuelUnifightData,
	--推送天道宝箱发放奖励状态
	["push.god.treasure.send.award"] = onPushHandler.onGodTreasureSendAward,
	--推送天道宝箱升级结果
	["push.god.treasure.buy"] = onPushHandler.onGodTreasureBuy,
    --推送交易小红点
	["push.serverTrade.trade"] = onPushHandler.onTradeRedPoint,
	--推送天道宝箱任务待领取数量
	["push.mission.num.finish"] = onPushHandler.onGodTreasureTaskFinish,
	--推送公爵vip变化
	["push.nobility.data"] = onPushHandler.onDukePoint,
	--推送节日祝福任务完成
	["push.task.reward.task.finish"] = onPushHandler.onPushWishesTask,
	--推送黄金探宝任务完成
	["push.dig.treasure.task.finish"] = onPushHandler.onPushDigTreasureTask,
	--推送地心探宝任务完成
	["push.geo.treasure.task.finish"] = onPushHandler.onPushGeoTreasureTask,
	--奇迹保卫战数据同步
	[CiviMiracleConstData.PUSH_TYPE[1]] = onPushHandler.onPushCiviMiracleDefenceData,
	--丰收礼金红点
	["push.foison.gift.score.enough.one"] = onPushHandler.onPushFoisonRedDot,
	--世界争霸基础数据推送
	["push.craft.data"] = onPushHandler.onPushCraftData,
	--区域改变
	["push.craft.area"] = onPushHandler.onPushCraftArea,
	--科技推送
	["push.craft.science"] = onPushHandler.onPushCraftScience,
	--科技官任命推送
	["push.craft.appoint"] = onPushHandler.onPushCraftAppoint,
	--决斗开启
	["push.craft.duelActive"] = onPushHandler.onPushCraftDuelActive,
	--指定决斗
	["push.craft.duelSelect"] = onPushHandler.onPushCraftDuelSelect,
	--决斗结果
	["push.craft.duel"] = onPushHandler.onPushCraftDuel,
	--神兽
	["push.craft.boss"] = onPushHandler.onPushCraftBoss,
	--胜负spine
	["push.craft.winlose"] = onPushHandler.onPushCraftWinLose,
	--房间模式
	["push.craft.room"] = onPushHandler.onPushCraftRoom,
	--王座占领
	["push.craft.throneOccupy"] = onPushHandler.onPushCraftThroneOccupy,
	--劳动标兵任务完成
	["push.labor.model.add.score"] = onPushHandler.workfesAddScore,
	--骑士系统组队作战推送
	["push.knight.arena.team.info"] = onPushHandler.knightActTeamInfo,
	--骑士系统组队作战被踢出队伍
	["push.knight.arena.kicked"] = onPushHandler.knightActTeamKicked,
	--骑士系统取消匹配
	["push.knight.arena.cancel"] = onPushHandler.knightActCancelMatch,
	--骑士系统组队匹配结果通知
	["push.knight.arena.fight"] = onPushHandler.knightActTeamFight,
	["push.knight.arena.invite.exchange"] = onPushHandler.knightActTeamExchangePos, --请求交换位置的推送
	["push.knight.arena.reject.exchange"] = onPushHandler.knightActTeamRejectChange, --请求交换位置的推送
	["push.knight.arena.exchanged"] = onPushHandler.knightActTeamSyncPos, --同步交换位置
	["push.knight.arena.team.kicked"] = onPushHandler.knightActTeamKicked,
	["push.knight.arena.ready.refresh"] = onPushHandler.knightActPlayerReady,
	["push.knight.arena.ready.all"] = onPushHandler.knightActTeamReady,
	--死兵灵魂进入联盟神像
	["push.statue.receieve_dead"] = onPushHandler.statueReceiveDead,
	--佣兵小队错误推送
	["push.corssTeam.error"] = onPushHandler.corssTeamError,
    --烟花推送
	["push.fireworks"] = onPushHandler.pushFireworksLight,
	--protoBuffer 测试推送
	["cok.proto"] = onPushHandler.pushProtoBufferTest,
	-- 巨龙s8 龙塔攻击推送
	["push.dragon.battle.trebuchet.attack"] = onPushHandler.dragonBattleS8TowerAttack,
	-- 巨龙s8 选分组推送
	["push.dragon.battle.choose.group"] = onPushHandler.dragonBattleS8ChooseGroup,
	-- 巨龙s8 抽签推送
	["push.dragon.battle.sign"] = onPushHandler.dragonBattleS8Sign,
	-- 巨龙s8 buff塔变更推送
	["push.bless.tower.state.change"] = onPushHandler.dragonBattleS8BlessStateChange,
	-- 巨龙S10推送标记变更
	['push.dragon_s10_command.mark'] = onPushHandler.pushUpdateCommandMark,
	--幸运轮盘中奖信息推送
	["push.lucky.wheel.tv.wall"] = onPushHandler.LuckyRouletteNoticeList,
	["push.anti.addiction.data"] = onPushHandler.pushAddictionData,
	--白金币抽奖
	["push.coin.lucky.wheel.tv.wall"] = onPushHandler.CoinLuckyRouletteNoticeList,
    --停服公告
    ["push.stop.server.notice"] = onPushHandler.pushServerStopNotice,
	--无尽的试炼收到第一名的战报
    ["push.endless.chlg.top.report"] = onPushHandler.pushEndlessChallengeTopReport,
	--无尽的试炼第一次生成队列
	["push.endless.queue.array"] = onPushHandler.pushEndlessQueueArray,
	--大天使幸运日
	["push.luckyAngel.update"] = onPushHandler.onPushLuckyAngelUpdate,
	-- 影龙出现
	["push.shadowDragon.appear"] = onPushHandler.onPushShadowDragonAppear,
	-- 影龙消失
	["push.shadowDragon.disappear"] = onPushHandler.onPushShadowDragonDisappear,
	-- 莫奈特出现
	["push.monet.appear"] = onPushHandler.onPushMonetAppear,
	--阵法狂欢直购
	["push.formation.train.preference.reward"] = onPushHandler.onFormationBuyRedDot,
	--狂欢直购系列活动推送 (装备狂欢直购后通用此接口)
	["push.carnival.preference.reward"] = onPushHandler.onCarnivalPreferenceRedDot,
	--英雄信物修改
	['push.badge.info'] = onPushHandler.onBadgeInfo,
	--英雄信物添加
	['push.badge.add'] = onPushHandler.onBadgeAdd,
	--对战棋匹配成功
	['push.chess.march.succ'] = onPushHandler.pushGameChessMatchingResult,
    --对战棋匹配失败
    ['push.chess.march.fail'] = onPushHandler.pushGameChessMatchingResult,
	--对战棋战斗结果
	['push.chess.fight'] = onPushHandler.pushGameChessFightResult,
    --对战棋3局2胜输赢推送
    ['push.chess.fight.win'] = onPushHandler.pushGameChessFightWin,
	--好运街活动礼包触发购买推送
	['push.lucky.street.gift'] = onPushHandler.pushLuckyStreetGift,
	--新白金币电视墙推送
	['push.new.coin.lucky.tv.wall'] = onPushHandler.LuckyPlatinumV2NoticeList,
    --最强领主积分推送
    ["score.new.push"] = onPushHandler.pushStrongestLordScore,
	--狂欢绘本推送完成任务数
    ["push_picture_book_task_finish"] = onPushHandler.pushPictureBookTaskFinish,
	-- 防沉迷 服务器强制下线推送
	["push.kick.under.age"] = onPushHandler.pushAddictionUserOff,
	--狂欢皮肤解锁活动红点推送
	['push_free_skin_task_finish'] = onPushHandler.pushCarnivalSkinRedDot,
	--城堡等级对应时间限制礼包
	['push.castle.act'] = onPushHandler.pushCastleLevelLibaoTimeLimit,
	-- 宠物之力改变
	['push.nightPet.power'] = onPushHandler.pushNightPetPower,
    --魔物图鉴新生效的羁绊集合
    ['push.nightPet.fetters'] = onPushHandler.pushNightPetFetters,
	--皮肤推送
    ['push.general.awake.add.avatar'] = onPushHandler.pushGeneralAwakeAddAvatar,
	--英雄被抓后宠物推送
	['push.night.pet.unbind.general'] = onPushHandler.pushNightPetUnbind,
    --盲盒活动 开盒推送
    ['push.mysteryBoxes.openResult'] = onPushHandler.pushBlindBoxOpen,
    --盲盒活动竞猜推送
    ['push.mysteryBoxes.quizNum'] = onPushHandler.pushBlindBoxGuess,
	--巨龙活动任务 任务完成次数推送
	['push.dragons9task.finish'] = onPushHandler.pushDragonS9TaskFinish,
	--巨龙活动任务 协作任务完成推送
	['push.dragons9task.line.finish'] = onPushHandler.pushDragonS9TaskLineFinish,
	-- 皮肤属性变化推送
	['push.general.skin.effect.change'] = onPushHandler.pushGeneralSkinEffectChange,
	-- 收到推送弹出验证界面让玩家答题
	['push.fake.player.verify.image'] = onPushHandler.pushFakePlayerVerifyImage,
	-- 新手付费活动完成任务推送
	['new.user.pay.task.finish'] = onPushHandler.pushNewUserPayTaskFinish,
	-- cok大富翁活动任务推送
	['push.monopoly.activity.task.finish'] = onPushHandler.pushMonopolyActivityTaskFinish,
	-- 斋月灯出征领奖推送
	['push.ramadan.march.reward'] = onPushHandler.pushRamadanMarchReward,
	-- 圣器任务推送
	['push.relic.tasks'] = onPushHandler.pushRelicTasks,
	-- 英雄集结城堡升到4级时判断活动开启推送
	['push.general.choice.open.key'] = onPushHandler.pushHeroGather,
	-- 龙魂赐福 每日消耗 和 本期消耗 数量变更推送
	['push.dragon.soul.cost.val.update'] = onPushHandler.pushDragonSoulCostValUpdate,
    --伊欧德来袭活动boss推送
    ['push.eightanniversary_boss.detail'] = onPushHandler.pushBossAttackDetailInfo,
    --回归任务指引任务完成
    ['push.new.return.guide.task.finish'] = onPushHandler.pushReturnActGuideTaskFinish,
	--领主任务进度推送
	['push.user.common.task.change'] = onPushHandler.pushLordTask,
	--新手boss推送
	['push.new_server_boss.detail'] = onPushHandler.pushTutorialBossDetail,
	-- 战力提升活动的显示和消失时间
	['push.power.improve'] = onPushHandler.pushActPowerAddTime,
	-- 绿色服新手登录BP活动的显示和消失时间
	['newPlayerLoginInfo'] = onPushHandler.newPlayerLoginInfo,
	-- 绿色服城建BP活动的显示和消失时间
	['buildBPInfo'] = onPushHandler.buildBPInfo,

	----------领土战----------
	['territorial.war.carriage']              = onPushHandler.pushTWcarriage,
	['territorial.war.carriage.route.change'] = onPushHandler.pushTWcarriageRouteChange,
	['territorial.war.add.team.score']        = onPushHandler.pushTWScore,
	['territorial.war.battle.end']            = onPushHandler.pushTWBattleEnd,
	['territorial.war.add.player.score']      = onPushHandler.pushTWPlayerScore,
	['territorial.war.building.log']          = onPushHandler.pushTWBuildLog,

	----------巨龙领土战----------
	['push.dragon.battle.tw.carriage']             			= onPushHandler.pushDBTWcarriage, --马车状态改变
	['push.dragon.battle.tw.carriage.route.change']			= onPushHandler.pushDBTWcarriageRouteChange, -- 马车路线变更
	['push.dragon.battle.tw.carriage.update']				= onPushHandler.pushDBTWcarriageUpdate, -- 马车信息变更
	['push.dragon.battle.tw.add.crystal.ore']        		= onPushHandler.pushDBTWScore, -- 增加晶矿
	['push.dragon.battle.tw.building.log']          		= onPushHandler.pushDBTWBuildLog, -- 建筑推送日志
	['push.dragon.battle.tw.change.direction']          	= onPushHandler.pushDBTWChangeDirection, -- 建筑改变方向推送
	['push.dragon.battle.tw.reset.build.to.occupy.user'] 	= onPushHandler.pushDBTWResetBuild, -- 重置建筑给被重置的建筑占领玩家的推送
	['push.dragon.battle.tw.camp.change'] 					= onPushHandler.pushDBTWCampChange, -- 建筑占领变更
	["push.drangonBattle.war.crystal.refresh.delay.tips"] 	= onPushHandler.pushDBTWCrystalRefreshTip, --晶矿即将刷新的推送
	["push.drangonBattle.war.tips.msg"] 					= onPushHandler.pushDBTWWarTipsMsg, --巨龙马车提示推送

	--纷争势力集结
	['push.factionBattleTeam'] = onPushHandler.pushFactionBattleTeam,
	--纷争势力集结入口隐藏
	['push.factionBattleTeam.cancel'] = onPushHandler.pushFactionBattleTeamCancel,
	--纷争阶段开始
	['push.clash.kingdom.fight'] = onPushHandler.pushFactionFight,
	--纷争势力聊天改变推送
	['push.faction.chat.change'] = onPushHandler.pushFactionChatChange,

     --战技书出征
    ["push.tacticsbook.march"] = onPushBattleBookState,
    --战技书出征回归
    ["push.tacticsbook.march.return"] = onPushBattleBookState,
    --战技书新加状态改变推送
    ["push.tacticsbook.state"] = onPushBattleBookState,
	-- 战技书守城
	["push.tacticsbook.guard"] = onPushBattleBookState,
	-- 战技书 || 阵法 (守城) 被动替换推送
	["push.free.t.a.state.update"] = onPushUpdateGuardState,

	--亚特兰蒂斯boss 开战推送
	["push.newDungeon.fight.start"] = onPushHandler.pushAtlantisBossRaidBattleStart,

	--亚特兰蒂斯boss 加人推送（接收到可以刷新页面）
	["push.newDungeon.join.player"] = onPushHandler.pushAtlantisBossRaidJoinPlayer,

	--亚特兰蒂斯boss 踢出副本
	["newDungeon.kick"] = onPushHandler.pushAtlantisBossRaidKick,

	--亚特兰蒂斯boss 退出副本推送
	["push.newDungeon.leave.player"] = onPushHandler.pushAtlantisBossRaidLeavePlayer,

	--亚特兰蒂斯boss 怪物技能推送
	["push.newDungeon.monster.skill"] = onPushHandler.pushAtlantisBossRaidMonsterSkill,

	--亚特兰蒂斯boss 怪物被攻打推送
	["push.newDungeon.attack.monster"] = onPushHandler.pushNewDungeonAttackMonster,
	--亚特兰蒂斯boss 玩家移动推送
	["push.newDungeon.city.move"] = onPushHandler.pushNewDungeonCityMove,
	--亚特兰蒂斯boss 出征队列状态变化推送
	["push.newDungeon.march"] = onPushHandler.pushNewDungeonMarch,
	--亚特兰蒂斯boss 副本结束推送
	--迁城失败推送
	["push.newDungeon.city.move.fail"] = onPushHandler.pushNewDungeonCityMoveFail,
	--地图单点推送
	["push.newDungeon.point.reFlush"] = onPushHandler.pushNewDungeonPointReflush,
	--退出战斗推送当前玩家
	["push.newDungeon.leave.fight"] = onPushHandler.pushNewDungeonLeaveFight,
	--副本结束
	["push.newDungeon.over"] = onPushHandler.pushNewDungeonOver,
	--回血推送
	["push.newdungeon.restore.city.hp"] = onPushHandler.pushNewDungeonCityHp,
	--严特兰蒂斯boss 怪物技能预警推送
	["push.newdungeon.skill.warning"] = onPushHandler.pushNewDungeonSkillWarning,
    
	["push.newDungeon.boss.return"] = onPushHandler.pushNewDungeonBossReturn,
	
	--年夜饭
	["push.territory.dinnertable.create"] = onPushHandler.pushDinnerTableCreate,
	["push.territory.dinnertable.update"] = onPushHandler.pushDinnerTableUpdate,
	["push.territory.dinnertable.cancel"] = onPushHandler.pushDinnerTableCancel,
    
	-- 刮刮乐
	["push.scrape.happy.big.reward"] = onPushHandler.pushScrapeHappyBigReward,

	--村庄
	["push.territory.resource.build.create"] = onPushHandler.pushVillageCreate,
	["push.territory.resource.build.update"] = onPushHandler.pushVillageUpdate,
	["push.territory.resource.build.cancel"] = onPushHandler.pushVillageCancel,
    
	["push.territory.stone.factory.create"] = onPushHandler.pushStoneCreate,
	["push.territory.stone.factory.update"] = onPushHandler.pushStoneUpdate,
	["push.territory.stone.factory.cancel"] = onPushHandler.pushStoneCancel,
     
   
	["push.territory.tree.create_v2"] = onPushHandler.territoryTreeCreate,
	["push.territory.tree.update_v2"] = onPushHandler.territoryTreeUpdate,
	["push.territory.tree.cancel_v2"] = onPushHandler.territoryTreeCancel,
	["push.tree.change.v2"] = onPushHandler.territoryTreeMove,
    
	--村庄
	["push.territory.famous.city.build.create"] = onPushHandler.pushNeverlaRanchCreate,
	["push.territory.famous.city.build.update"] = onPushHandler.pushNeverlaRanchUpdate,
	["push.territory.famous.city.build.cancel"] = onPushHandler.pushNeverlaRanchCancel,

	--庄园
	-- ["push.territory.resource.build.manor.create"] = onPushHandler.pushManorCreate,
	-- ["push.territory.resource.build.manor.update"] = onPushHandler.pushManorUpdate,
	-- ["push.territory.resource.build.manor.cancel"] = onPushHandler.pushManorCancel,

	-- --小镇
	-- ["push.territory.resource.build.small.town.create"] = onPushHandler.pushSmallTownCreate,
	-- ["push.territory.resource.build.small.town.update"] = onPushHandler.pushSmallTownUpdate,
	-- ["push.territory.resource.build.small.town.cancel"] = onPushHandler.pushSmallTownCancel,

	["push.common.red.tips"] = onPushHandler.pushCommonRedTips,

	-- 删除玩家错误发送的邮件
	["push.delete.rubbish.mail"] = onPushHandler.pushRubbishMailDelete,

    --pve2023推送探索事件结果
    ["push.pve.explore"] = onPushHandler.onPushPVEExploreResult,

	-- 任务系统触发脚本系统
	["push.task.action"] = onPushHandler.taskAction,

    -- PVE战报邮件推送
    ["push.pve.mail"] = onPushHandler.onPushPVEMail,

	-- PVE日志推送
	["push.pve.ali.log"] = onPushHandler.onPushPveDailyRecord,
	-- PVE任务进度推送
	["push.pve.task.finish"] = onPushHandler.onPushPveTaskTypeFinish,

	["push.pve.user.update"] = onPushHandler.updatePVEUserData,
	["push.pve.action.force.add"] = onPushHandler.updatePVEUserAction,
	["push.pve.action.force.cost"] = onPushHandler.updatePVEUserAction,
	["push.pve.world.mini"] = onPushHandler.updatePVEMiniMap,
	["push.pve.toops.info"] = onPushHandler.updatePVETroopsInfo,
	["push.pve.explore.size"] = onPushHandler.updatePVESelfExploreSize,
	["push.pve.explore.count"] = onPushHandler.updatePVEAllExploreSize,
	["push.pve.reward"] = onPushHandler.updatePVEReward,
	["push.pve.user.effect"] = onPushHandler.onPushPVEUserEffect,
	["push.pve.build.donate"] = onPushHandler.updatePVEPointDonate,
    --pve集结创建推送
    ["push.pve.team.create"] = onPushHandler.onPushPVETeamCreate,
    --集结加人推送
    ["push.pve.team.add.member"] = onPushHandler.onPushPVETeamAdd,
    --有人离开推送
    ["push.pve.team.leave.member"] = onPushHandler.onPushPVETeamLeave,
	--被踢的推送 只有被踢的人有
	["push.pve.team.kick"] = onPushHandler.onPushPVETeamKick,
	--解散队伍推送
	["push.pve.team.delete"] = onPushHandler.onPushPVETeamDelete,
	--战斗结果推送
	["push.pve.fight.result"] = onPushHandler.onPushFightResult,
	--pve 点状态变化数据推送 处理瞬时特效
	["push.pve.point.special"] = onPushHandler.onPushPVEPointSpecial,
	--pve 推送装备损坏列表
	["push.pve.equip.del"] = onPushHandler.onPushPVEEquipmentDamaged,
	--连线更新推送
	["push.collect.alliance.resource"] = onPushHandler.collectAllianceUpdate,
	["push.pve.point.fight.special"] = onPushHandler.onPushPVEPointSpecial,
	["push.pve.leave.ckf"] = onPushHandler.onPushPVELeaveCfk,
	["push.pve.game.item.value"] = onPushHandler.onPushPVEGameItemValue,
	["push.pve.world.move.after"] = onPushHandler.onPushPVEWorldMoveAfter,
	--神器解锁推送
	["push.crown.unlocks"] = onPushHandler.onPushCrownUnlocks,

	---------------天空战场押镖---------------
		--运镖队列推送
	["push.skyEscort.caravan"] = onPushHandler.onPushSBFEscortCaravan,
	--接到镖推送
	["push.skyEscort.caravanStart"] = onPushHandler.onPushSBFEscortCaravanStart,
	--抢镖推送
	["push.skyEscort.march"] = onPushHandler.onPushSBFAttackCaravan,
	--部队返回
	["push.skyEscort.marchOver"] = onPushHandler.onPushSBFEscortBack,
	--提示玩家继续运镖
	["push.skyEscort.notice"] = onPushHandler.onPushSBFEscortContinue,
	--使用道具提升镖车品质
	["push.skyEscort.improve"] = onPushHandler.onPushSBFEscortImprove,
	--仇人押镖推送
	["push.skyEscort"] = onPushHandler.onPushSBFEscortEnemy,

	---------------天空战场推送---------------

	["push.skyBigEscort.caravan"] = onPushHandler.onPushSBFMEscortCaravan,
	--接到镖推送
	--["push.skyBigEscort.caravanStart"] = onPushHandler.onPushSBFMEscortCaravanStart,
	--抢镖推送
	["push.skyBigEscort.march"] = onPushHandler.onPushSBFMAttackCaravan,
	--部队返回
	["push.skyBigEscort.marchOver"] = onPushHandler.onPushSBFMEscortBack,
	-- --提示玩家继续运镖
	-- ["push.skyBigEscort.notice"] = onPushHandler.onPushSBFMEscortContinue,
	-- --使用道具提升镖车品质
	-- ["push.skyBigEscort.improve"] = onPushHandler.onPushSBFMEscortImprove,
	-- --仇人押镖推送
	-- ["push.skyBigEscort"] = onPushHandler.onPushSBFMEscortEnemy,
    ["push.camp.car.info"] = onPushHandler.onPushRootAssemble, 

	["push.arkhamResource.change"] = onPushHandler.onPusharkhAmResourceChange,

	["push.sky.city.honor.change"] = onPushHandler.onPushSkyCityHonorChange,

	["push.sky.fight.point"] = onPushHandler.skyfightpoint,
     
	["push.update.sky.build.data"] = onPushHandler.skybuilddata,

	["push.sky.killBuff"] = onPushHandler.onPushSkyKillEffect,
	-- 官员任命推送
	["push.sky.appoint.officer.data"] = onPushHandler.skyAppointOfficer,
	
	["push.sky.refresh.point"] = onPushHandler.onPushSkyWarPointChange,

	["push.sky.refresh.remainAttackTime"] = onPushHandler.onPushSkyWarAttackTime,

	["push.sky.city.task.red"] = onPushHandler.onPushSkyTaskRed,

	["push.sky.escort.data"] = onPushHandler.onPushSkyEscortData,

	["push.sky.refresh.curSub"] =  onPushHandler.ChangeSkyCurSub,

	--["push.sky.refresh.freeMoveNum"] = onPushHandler.onPushFreeMoveNums,
	-- 古迹材料掉落
	["push.clash.civilization.relic.material"] = onPushHandler.onPushFactionMaterial,
	["push.clash.civilization.relic.drop"] = onPushHandler.onPushFactionMaterialDrop,
	["push.clash.civilization.relic.add.defence"] = onPushHandler.onPushFactionAddDefence,
	
	["push.get.kill.enemy.chest"] =  onPushHandler.GetKillEnemyChest,

	---------------周年庆11---------------
	["push.festival.daily.task"] =  onPushHandler.festivalDailyTask,
	["push.festival.drop.item"] =  onPushHandler.festivalDropItem,
	["push.festival.mission.control"] =  onPushHandler.festivalMissionControl,
	---------------聚落之战活动---------------
	["push.clashSettlement.task"] =  onPushHandler.clashSettlementTask,
	["push.clashSettlement.score"] =  onPushHandler.clashSettlementScore,
	---------------野怪狩猎活动---------------
	["push.festival.wildmonster.task"] =  onPushHandler.monsterHuntingTask,
	---------------通用预告时间信息---------------
	["push.activity.preview.update"] = onPushHandler.activityPreviewData,
	---------------主界面活动入口刷新推送--------
	["push.activity.self.update"] = onPushHandler.onPushActivityUpdate,
	---------------荣耀之路任务完成推送---------------
	["push_honor_way_task_finish"] = onPushHandler.onPushHonorRoadRedDot,
	---------------老国王推送---------------
	["push.outland.map.update"] =  onPushHandler.OutlandMapUpdate,
	["push.outland.monster.group"] =  onPushHandler.OutlandBattleMonsterGroup,
	["push.outland.equipment"] =  onPushHandler.OutlandBattleEquipment,
	["push.outland.item"] =  onPushHandler.OutlandRefresfTool,
	["push.outland.ghost"] =  onPushHandler.OutlandGhost,
	["push.outland.iceField"] =  onPushHandler.outlandIcefield,
	["push.outland.effect"] =  onPushHandler.outlandEffect,
	["push.outland.hideSeek"] =  onPushHandler.outlandHideSeek,
	["push.outland.elfTower"] =  onPushHandler.outlandElfDome,
	["push.outland.zombies"] =  onPushHandler.outlandZombies,
	["push.outland.miniGame"] =  onPushHandler.pushOutlandElfMiniGame,
	["push.petdragon.power"] =  onPushHandler.onPushPetDragonPower,
	["push.outland.monsterKill"] =  onPushHandler.onPushMonsterKill,
	["push.outland.guideTask"] =  onPushHandler.outlandGuideTask,
	
	------------------茄子----------------------
	["push.qiezi.gold"] =  onPushHandler.push_qieziGold,

	-----------------------通用的顶部弹出的通知------------------------
	["push.feature.state.change"] = onPushHandler.dropDownPushNotification,

	-----------------通用排行小榜--------
	["push.global.rank.view"] = onPushHandler.onPushGlobalRank,

	-----------------新版总览---------
	["push.overview_new"] = onPushHandler.onPushOverview,

	----------------联盟自动帮助-------
	["push.al.help.update.auto"] = onPushHandler.onPushAllianceHelpAuto,

	---------------联盟推荐推送--------
	["push.al.science.rec"] = onPushHandler.onPushAllianceRec,

	---------------联盟荣誉推送--------
	["al.accPoint.push"] = onPushHandler.onPushAllianceAccPoint,

	---------------新章节任务--------
	["push.chapter.task"] = onPushHandler.onPushChapterTasks,

	---------------周卡/月卡 积分推送--------
	["push.special.week.card.score"] = onPushHandler.onPushGreenServerWeekCardScore,
	["push.special.month.card.score"] = onPushHandler.onPushGreenServerMonthCardScore,
}

function onPushBaseEvent(eventID, data)
	if g_pushBaseEventTable[eventID] then
		g_pushBaseEventTable[eventID](data)
	end
end
