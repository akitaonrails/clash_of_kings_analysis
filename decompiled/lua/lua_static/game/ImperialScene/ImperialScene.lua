
require("game.ImperialScene.ImperialSceneLuaManager")
require("game.ImperialScene.ImperialSceneUsedClass")
require("game.setting.PermitCommandController")

local ImperialScenePosManager = require("game.ImperialScene.ImperialScenePosManager")

local WorkerCnt = 5
local CitizenCnt = 5
local HeadCnt = 0

local TopKaiChengNpcCnt = 9
local BottomKaiChengNpcCnt = 24

local onEnterLuaHandler = require("game.ImperialScene.ImperialSceneEnterHandler")

local RouteNode = class("RouteNode")

function RouteNode:ctor( idx )
	self.pre = nil
	self.next = {}
	self.idx = idx
end

--------------------------------------------------------
--------------------------------------------------------
--------------- 从此主城nb了!!!!--------------------------
--------------------------------------------------------
--------------------------------------------------------

function ImperialScene:initInLua(  )
	self:ShowUserLockedView()
	local tLayer = self:call("getTouchLayer")
	self.npcs = {}
	self.baoxiangs = {}
	self.buildingIds = {}
     
    CCLoadSprite:call("loadDynamicResourceByName", "newMarch_15gong")
    CCLoadSprite:call("loadDynamicResourceByName", "newMarch_15qi")
    CCLoadSprite:call("loadDynamicResourceByName", "newMarch_15qiang")
    CCLoadSprite:call("loadDynamicResourceByName", "newMarch_15toushi")

    CCLoadSprite:call("loadDynamicResourceByName", "newMarch_16chongche")
    CCLoadSprite:call("loadDynamicResourceByName", "newMarch_16dun")
    CCLoadSprite:call("loadDynamicResourceByName", "newMarch_16nu")
    CCLoadSprite:call("loadDynamicResourceByName", "newMarch_16qishe")

    CCLoadSprite:call("loadDynamicResourceByName", "newMarch_17chongche")
    CCLoadSprite:call("loadDynamicResourceByName", "newMarch_17dun")
    CCLoadSprite:call("loadDynamicResourceByName", "newMarch_17gong")
    CCLoadSprite:call("loadDynamicResourceByName", "newMarch_17nu")
    CCLoadSprite:call("loadDynamicResourceByName", "newMarch_17qi")
    CCLoadSprite:call("loadDynamicResourceByName", "newMarch_17qiang")
    CCLoadSprite:call("loadDynamicResourceByName", "newMarch_17qishe")
        CCLoadSprite:call("loadDynamicResourceByName", "newMarch_17qishe1")
    CCLoadSprite:call("loadDynamicResourceByName", "newMarch_17toushi")
   
    CCLoadSprite:call("loadDynamicResourceByName", "newMarch_18chongche")
    CCLoadSprite:call("loadDynamicResourceByName", "newMarch_18dun")
    CCLoadSprite:call("loadDynamicResourceByName", "newMarch_18gong")
    CCLoadSprite:call("loadDynamicResourceByName", "newMarch_18nu")
    CCLoadSprite:call("loadDynamicResourceByName", "newMarch_18qi")
    CCLoadSprite:call("loadDynamicResourceByName", "newMarch_18qi1")
    CCLoadSprite:call("loadDynamicResourceByName", "newMarch_18qiang")
    CCLoadSprite:call("loadDynamicResourceByName", "newMarch_18qishe")
    CCLoadSprite:call("loadDynamicResourceByName", "newMarch_18toushi")
    
    CCLoadSprite:call("loadDynamicResourceByName", "newMarch_skill")
    CCLoadSprite:call("loadDynamicResourceByName", "newMarch_body")
    CCLoadSprite:call("loadDynamicResourceByName", "newMarch_head")

	utils.loadDynamicResourceByFoldName("equipment")
    
	self.fenChengCartoonNode = cc.Node:create()
	self.fenChengCartoonNode:setLocalZOrder(2030)
	tLayer:addChild(self.fenChengCartoonNode)

	local function onNodeEvent( event )
		if event == "enter" then
			self:onLuaEnter()
		elseif event == "enterTransitionFinish" then
			self:onEnterTransitionFinish()
	    elseif event == "exit" then
			self:onLuaExit()
		elseif event == "cleanup" then
			self:onLuaCleanUp()
	    end
	end

	self:registerScriptHandler(onNodeEvent)

	self.parBatchLayers = {}
    


	-- 添加主城里的粒子特效
	self.RACE_TYPE = CCCommonUtilsForLua:call("RACETYPE")
	if not utils.isNewInnerCity() then
		self:addParticles()
		self:addSkeletons()
	end
	
	
	-- 添加主城里的骨骼动画
	

	self:configHFViewPort()

	self:createEventCenter()

	--黄金宝箱奖品发送时间（秒）
	self.m_goldBoxRewardSendTime = 0
	local goldBoxRewardSendTime = tonumber(CCCommonUtilsForLua:call("getPropByIdGroup", "golden_roulette", "89600", "rewardSendTime"))
	if goldBoxRewardSendTime then
		self.m_goldBoxRewardSendTime = goldBoxRewardSendTime * 60
	end
	self:chooseCountryOrEu()
	self:sendInfoCmd()

	self:showForcedView()
end

function ImperialScene:sendInfoCmd(  )
	-- 魔法学院
	if isMagicBookOpen() then
		MagicManager.getSkillInfoFromServer()
	end
end

function ImperialScene:chooseCountryOrEu(  )
	-- 强制用户选择地区 
	local isCutGuide = false
	local channel = GlobalData:call("shared"):getProperty("analyticID")
    if channel ~= "nstore" and channel ~= "tstore" then
    	if CCCommonUtilsForLua:isFunOpenByKey("EUagreement") then
    		PlayerInfoController:checkEUMember()
    		if PlayerInfoController.isEUMember 
    			and cc.UserDefault:getInstance():getStringForKey("user_EU_commit", "") == ""
    			then
    			-- dump("ImperialScene:chooseCountryOrEu() 11111 ")
				isCutGuide = true
				Drequire("game.setting.PermitViewForEU"):create()
    		end
    	elseif ImperialSceneLuaManager.getInstance().isInPermitCountry then 
    		local user_EU_commit = cc.UserDefault:getInstance():getStringForKey("user_EU_commit", "")
	    	if CCCommonUtilsForLua:isFunOpenByKey("GDRP_chooise_country_switch") 
	    		and user_EU_commit == ""
	    		and cc.UserDefault:getInstance():getStringForKey("user_choose_area", "") == ""
	    		then 
		    	isCutGuide = true
				-- 加载欧盟选择界面
			    Drequire("game.setting.PermitChooseView"):create()
			elseif CCCommonUtilsForLua:isFunOpenByKey("GDRP_EU_limit_switch") 
				and user_EU_commit == "" 
				then
				isCutGuide = true
				Drequire("game.setting.PermitViewForEU"):create()
			end
		end
		if isCutGuide then
			-- 强制切断新手引导
	    	local uid = GlobalData:call("shared"):getProperty("playerInfo"):getProperty("uid")
	    	if cc.UserDefault:getInstance():getStringForKey("EU_isSavedChooseArea", "") ~= "1" then
	    		-- 没有转存过 需要添加标志缓存
	    		-- "Guide_Fake"
	    		local userGuideFakeValue = cc.UserDefault:getInstance():getStringForKey("Guide_Fake", "")
				cc.UserDefault:getInstance():setStringForKey("EU_userGuideFakeValue", userGuideFakeValue)

				-- "guideStep"
				local userGuideStepValue = cc.UserDefault:getInstance():getStringForKey(uid .. "guideStep", "")
				cc.UserDefault:getInstance():setStringForKey("EU_userGuideStepValue", userGuideStepValue)

				-- 添加转存标记
				cc.UserDefault:getInstance():setStringForKey("isSavedChooseArea", "1")
	    	end

			cc.UserDefault:getInstance():setStringForKey("Guide_Fake", "user_choose_area")
			cc.UserDefault:getInstance():setStringForKey(uid .. "guideStep", "user_choose_area")
			cc.UserDefault:getInstance():flush()
		end
	end
	if isCutGuide == false then
		if ImperialSceneLuaManager.getInstance().dragon_state_isShow then --强制用户选择巨龙季后赛
			Drequire("game.dragonBattle.DragonStatementView"):create()
        elseif CCCommonUtilsForLua:isFunOpenByKey("uid_statement_new") then 
			PermitCommandController:sendInfoCmd()
		end
	end
end

function ImperialScene:getIsActivityOpen( activityId )
    local isActivityOpen = false
    local act = ActivityController:call("getActObj", activityId)
    if act then
        if act:getProperty("endTime") then
            local endTime = tonumber(act:getProperty("endTime"))
            if endTime > 0 and getWorldTime() > endTime then
                return false
            end
        end
        if act:getProperty("startTime") then
            local startTime = tonumber(act:getProperty("startTime"))
            if startTime > 0 and getWorldTime() < startTime then
                return false
            end
        end
        isActivityOpen = true
    end
    return isActivityOpen
end

function ImperialScene:onGetChooseCountry( ref  )
	local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
	local level = playerInfo:getProperty("level")
	local exp = playerInfo:getProperty("exp")
	local uid = playerInfo:getProperty("uid")

	local gFake = cc.UserDefault:getInstance():getStringForKey("EU_userGuideFakeValue", "")
	cc.UserDefault:getInstance():setStringForKey("Guide_Fake", gFake)
	local guideId = ""
	if level == 1 and exp == 0 and (gFake == "" or gFake == "start_1") then
		if isFunOpenByKey("new_story_guide") then
			if isFunOpenByKey("opening_animation2") then
				guideId = "3910000"
			else
				guideId = "3910500"
			end
			if isFunOpenByKey("functionopen") and CCCommonUtilsForLua:call("isTestPlatformAndServer", "GUIDE_UI") 
			and not FunBuildController:call("getInstance"):call("IsHaveRecordeByKey", "ui_hide") then
				FunBuildController:call("getInstance"):call("SendRecordeToServer", "ui_hide")
				CCSafeNotificationCenter:call("postNotification", "guide_ui_button_hide")
			end
		else
			guideId = "3401100"
			if CCCommonUtilsForLua:isFunOpenByKey("civilization") then
				local uidKey = "Guide_SKipAnim" .. uid
				local gSkipAnim = cc.UserDefault:getInstance():getStringForKey(uidKey, "")
				if gSkipAnim == "1" then
					guideId = "3401700"
				end
			end
			if CCCommonUtilsForLua:call("isTestPlatformAndServer", "GUIDE_UI") and not FunBuildController:call("getInstance"):call("IsHaveRecordeByKey", "ui_hide") then
				FunBuildController:call("getInstance"):call("SendRecordeToServer", "ui_hide")
				CCSafeNotificationCenter:call("postNotification", "guide_ui_button_hide")
			end
		end
	else
		local stepKey = uid .. "guideStep"
		guideId = cc.UserDefault:getInstance():getStringForKey("EU_userGuideStepValue", "")
		cc.UserDefault:getInstance():setStringForKey(stepKey, guideId)
	end

	-- 修改转存标记
	cc.UserDefault:getInstance():setStringForKey("isSavedChooseArea", "")
	cc.UserDefault:getInstance():flush()
	--这里运行新的脚本
	UiCompoentControoller.pop_statGuide()
end

function ImperialScene:registerNotificationListener(  )

	local function onGetChooseCountry( ref )
		self:onGetChooseCountry(ref)
	end
	local handlerChoose = self:registerHandler(onGetChooseCountry)
	CCSafeNotificationCenter:registerScriptObserver(self, handlerChoose, "user_choose_area")



	local function onGetRmvBaoxiang( ref )
		self:onGetRmvBaoxiang(ref)
	end
	local handler1 = self:registerHandler(onGetRmvBaoxiang)
	CCSafeNotificationCenter:registerScriptObserver(self, handler1, "remove_baoxiang_by_index")



	local function onGetRefreshBaoxiang( ref )
		self:refreshAllBaoxiang()
	end
	local handler2 = self:registerHandler(onGetRefreshBaoxiang)
	CCSafeNotificationCenter:registerScriptObserver(self, handler2, "baoxiang_data_refresh")



	local function onGetMsgConfigHFViewport( ref )
		self:configHFViewPort()
	end
	local handler3 = self:registerHandler(onGetMsgConfigHFViewport)
	CCSafeNotificationCenter:registerScriptObserver(self, handler3, "msg_config_hfviewport")


	-- 当有建筑升级完成 此处会收到消息
	local function onGetMsgBuildCreateUpdate( ref )
		if nil == ref then
			return 
		end
		local pint = tolua.cast(ref, "CCInteger")
		local buildingId = pint:getValue()
		if buildingId == FUN_BUILD_MAIN_CITY_ID then
			ImperialSceneLuaManager.getInstance():checkAndOpenLeftScene()
            --新手我要变强功能
            require("game.GuideGrow.GuideGrowCtl").getInstance():checkIcon()
			--直升
			require("game.WelfareIntegrate.upgradeDirect.integrateUpDirectMgr").getInstance():checkOpen()
            
			local v_mainCityLv = FunBuildController:call("getMainCityLv")
			
			local _selfPoint = WorldController:call("getInstance"):getProperty("selfPoint")
            
			if  isFunOpenByKey("unlock_feature_2026")  and v_mainCityLv >=5  then --2级的时候开龙蛋
				CCSafeNotificationCenter:call("postNotification", "msg_dragon_active_changed")
			end
			-- if  isFunOpenByKey("onNostalgicDragon") and  v_mainCityLv >= 15 and _selfPoint.x > 0 then
                
			-- 	

			-- 	local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
			-- 	local key = string.format("%s_%s", playerInfo:getProperty("uid"), "GreenDragonGuide")
		
			-- 	if cc.UserDefault:getInstance():getStringForKey(key, "0") ~= "1" then
			-- 		PopupViewController:call("forceClearAll", true)
			-- 		local view = Drequire("game.NewDragon.GreenDragonTipsView").create()
			-- 		if view then
			-- 			PopupViewController:addPopupView(view)
			-- 		end
			-- 		cc.UserDefault:getInstance():setStringForKey(key, "1")
			-- 		cc.UserDefault:getInstance():flush()
			-- 	end 
			-- end 
		end
	end
	local handler4 = self:registerHandler(onGetMsgBuildCreateUpdate)
	CCSafeNotificationCenter:registerScriptObserver(self, handler4, "msg_update_create_building")


	-- 播放开启左侧主城动画
	local function onGetOpenLeftSceneMsg( ref )
		self:onGetOpenLeftSceneMsg()
	end
	local handler5 = self:registerHandler(onGetOpenLeftSceneMsg)
	CCSafeNotificationCenter:registerScriptObserver(self, handler5, "left_scene_opened")

	--播放英雄殿堂地图解锁动画
	registerScriptObserver(self, self.onGetOpenHeroSceneMsg, "hero_scene_opened")

	local function onGetDataInitEnd( ref )
		self:onGetDataInitEnd()
	end
	local handler6 = self:registerHandler(onGetDataInitEnd)
	CCSafeNotificationCenter:registerScriptObserver(self, handler6, "notify_data_init_end")

	--龙语变更或者龙语神殿位置变更
	local function onLongYuEnd( ref )
		self:ShowLongYu()
	end
	local handler7 = self:registerHandler(onLongYuEnd)
	CCSafeNotificationCenter:registerScriptObserver(self, handler7, "longyu_show")

	--【Awen】新加速界面立即完成 
	registerScriptObserver(self, self.onMultySpeedCD, 'ImperialScene:onMultySpeedCD')

    --创建节日活动监听
	-- registerScriptObserver(self, self.onFestivalActivityNpc, 'msg.activity.init')
	registerScriptObserver(self, self.onActivityInitNotify, 'msg.activity.init')

	-- 监听列王传
	local function onKingBlogInfo( ref )
		onEnterLuaHandler["402000"](self)
	end
	
	local handlerKingBlog = self:registerHandler(onKingBlogInfo)
	CCSafeNotificationCenter:registerScriptObserver(self, handlerKingBlog, "KingBiography:refreshData")
	CCSafeNotificationCenter:registerScriptObserver(self, handlerKingBlog, "msg_tool_init_end")
	local function onKnightActInfo( ref )
		onEnterLuaHandler["427000"](self)
	end
	local handlerKnightAct = self:registerHandler(onKnightActInfo)
	CCSafeNotificationCenter:registerScriptObserver(self,handlerKnightAct, "msg.KnightActivity.redDot")
    local function treasureMapData()
		-- body
		onEnterLuaHandler["401000"](self)
	end
    registerScriptObserver(self, treasureMapData, "TreasureMapAct_refresh")

    --添加旗帜抽卡
    local function showBuildFlagIcon( ref, dict )
    	onEnterLuaHandler["9990001"](self, dict)
    end
	registerScriptObserver(self, showBuildFlagIcon, "showBuildFlagIcon")
	registerScriptObserver(self, self.createFestivalActNpc, "ImperialScene:createFestivalActNpc")

	local function showDragonBagShopIcon()
    	onEnterLuaHandler["9990500"](self)
    end
	local dragonBagShopMgr = require("game.NewDragon.DragonBag.DragonBagShopController").getInstance()
	gNotifierCenter:listen(dragonBagShopMgr:getRedChangeEvent(), showDragonBagShopIcon, self)

	-- 神器
	local function showMagicWeaponIcon( ref, dict )
    	onEnterLuaHandler["4220001"](self, dict)
    end
	registerScriptObserver(self, showMagicWeaponIcon, "ImperialScene_showMagicWeaponIcon")
end

function ImperialScene:unregisterNotificationListener(  )
	CCSafeNotificationCenter:unregisterScriptObserver(self, "user_choose_area")
	CCSafeNotificationCenter:unregisterScriptObserver(self, "remove_baoxiang_by_index")
	CCSafeNotificationCenter:unregisterScriptObserver(self, "baoxiang_data_refresh")
	CCSafeNotificationCenter:unregisterScriptObserver(self, "msg_config_hfviewport")
	CCSafeNotificationCenter:unregisterScriptObserver(self, "msg_update_create_building")
	CCSafeNotificationCenter:unregisterScriptObserver(self, "left_scene_opened")
	CCSafeNotificationCenter:unregisterScriptObserver(self, "notify_data_init_end")
	CCSafeNotificationCenter:unregisterScriptObserver(self, "hero_scene_opened")
	CCSafeNotificationCenter:unregisterScriptObserver(self, "longyu_show")
	unregisterScriptObserver(self, "ImperialScene:onMultySpeedCD")
	unregisterScriptObserver(self, "msg.activity.init")
	unregisterScriptObserver(self, "KingBiography:refreshData")
	unregisterScriptObserver(self, "msg_tool_init_end")
	unregisterScriptObserver(self, "msg.KnightActivity.redDot")
    unregisterScriptObserver(self, "TreasureMapAct_refresh")
    unregisterScriptObserver(self, "showBuildFlagIcon")
	unregisterScriptObserver(self, "ImperialScene:createFestivalActNpc")
	unregisterScriptObserver(self, "ImperialScene_showMagicWeaponIcon")
	gNotifierCenter:ignoreScope(self)
end

function ImperialScene:onActivityInitNotify() -- msg.activity.init消息处理整合在一起
	--创建节日活动监听
	self:onFestivalActivityNpc()

	-- 创建活动npc
	if CCCommonUtilsForLua:isFunOpenByKey("new_activity_npc") then
		self:createActivityNpc()
	end

	-- 活动气泡刷新
	onEnterLuaHandler["99900051"](self)
	
	--伊欧德大事件触发
	require("game.activity.BossAttack.BossAttackCtl").getInstance():startYieldBossEvent()
end

function ImperialScene:onFestivalActivityNpc(  )
	if FunOpenController:isShow("act_theme") then
		self:createFestivalActivitiesBoxNpc()
	end
	self:createFestivalActivitiesMoreBoxNpc()
	--节日活动 的 某些子活动的npc
	self:createFestivalActNpc()
end

--【Awen】新加速界面立即完成 
function ImperialScene:onMultySpeedCD(dict)
    if CCCommonUtilsForLua:isFunOpenByKey("speedup_UI") then
		local _data = dictToLuaTable(dict)
		if _data then
			local _qid = atoi(_data.qid)
			if 1 == atoi(_data.multySpeedType) and _qid > 0 then
				QueueController:call("getInstance"):call("startCDMultySpeedQueue", _qid, tostring(_data.tempGoodsStr))
			end
		end
	end
end

-- 会先执行此onLuaEnter 然后执行c＋＋的onenter
function ImperialScene:onLuaEnter(  )

	-- ----------------------------------------------
	-- 定时触发
	local function onEnterFrame(dt)
		if not tolua.isnull(self) then
			self:onEnterFrame()
		end
	end
	onEnterFrame(0)
	self.entry = tonumber(self:getScheduler():scheduleScriptFunc(onEnterFrame, 1.0, false))
	-- ----------------------------------------------

	-- 创建npc
	if self.RACE_TYPE==0 then
		self:checkAndCreateNpc()
	end
	
	local new_activity_npc = CCCommonUtilsForLua:isFunOpenByKey("new_activity_npc")
	--黄金宝箱
	local touchLayer = self:call("getTouchLayer")
	if touchLayer and touchLayer:getChildByTag(57153) then
		touchLayer:removeChildByTag(57153)
	end
	if touchLayer and not touchLayer:getChildByTag(57153) and not new_activity_npc then
		self:createGoldBoxNpc()
	end

	self:create4thCakeBoxNpc(true)

	if not new_activity_npc then
		--【Awen】创建军团降临限时活动NPC
		self:createTrainingTroopsNpc()
		-- 创建文明堡垒限时活动NPC
		self:createCivilizationTimeLimitNpc()
		--消耗士兵排行榜活动NPC
		self:createCOSRankActNpc()
		
		--联盟快速杀怪活动
		self:createCityNpcView(57405)
	end
	
	--竞技场NPC
	self:createTournamentNpc()
	--聚宝盆NPC
	self:createGoldBasinNpc()
    ---节日活动npc
	self:onFestivalActivityNpc()

	--女王世界杯npc
	self:createQueenWorldCupNpc()
	--文明商团npc
	self:createCivilizedBusinessGroupNpc()

	if new_activity_npc then
		self:createActivityNpc()
	end

	----------------------------------------------
	----------------------------------------------
	----------------------------------------------
	-- 注册消息监听
	self:registerNotificationListener()
	----------------------------------------------
	----------------------------------------------
	----------------------------------------------
	
	-- self:createCityBalloon()
	self:createCityCartoon()

	self:createCityTouchCartoon()

	-- 建筑周边处理
	for k,v in pairs(onEnterLuaHandler) do
		v(self)
	end

	if isFunOpenByKey("zone_unlock") then
		require("game.ImperialScene.ImperialSceneZoneUnlockManager").getInstance():init(touchLayer)
	end

   registerScriptObserver(self, self.openDragonNodeIcon,"Msg_Nostalgia_Dragon_Click")

  --
   self:checkOpenGreenDragonGuideView()

  
end

-- 打开怀旧服引导UI
function ImperialScene:checkOpenGreenDragonGuideView(  )
	local v_mainCityLv = FunBuildController:call("getMainCityLv")
	Dprint("")
end 
function ImperialScene:openDragonNodeIcon(  )
	PopupViewController:call("forceClearAll", true)
	
	local prlvPath = "game.NewDragon.NewDragon_V2.DragonGarrisonView"

	if CCCommonUtilsForLua:isFunOpenByKey("double_dragon_garrison") then 
        prlvPath = "game.NewDragon.NewDragon_V2.DoubleDragonGarrisonView"
    end

    local view = Drequire(prlvPath)
    PopupViewController:call("addPopupInView", view:create())
end 
-- c++的onenter执行完后会执行此函数 
function ImperialScene:onEnterTransitionFinish(  )
	--设置分城类型
	ImperialSceneLuaManager.getInstance():setBranchOpenType()

	if CCCommonUtilsForLua:isFunOpenByKey("open_new_inner_city") then 
		require("game.ImperialScene.ImperialSceneStageManager").getInstance():initViewNode()
	end 
	-- 请求宝箱数据
	if ImperialSceneLuaManager.getInstance():isLeftSceneOpened() == true then
		NpcController.getInstance():getNpcRwd()
	else
		ImperialSceneLuaManager.getInstance():checkAndOpenLeftScene()
	end
	-- 
	FunBuildController:call("setIsFirst", true)

	-- 显示脚手架
	self:fixBuildFenChengCartoon()

	-- 出发某些活动
	self:triggerActivity()

	require("game.DropDownNotificationCenter.DropDownNotificationController")
	local controller = DropDownNotificationController.getInstance()
	controller:queryOfflineNotification()
end

function ImperialScene:triggerActivity(  )
	local touchLayer = self:call("getTouchLayer")
	if nil == touchLayer then
		return
	end
	if RecallController.getInstance():isRecallOpen() and DynamicResourceController2:call("checkDynamicResource", "Npc_Citizen_face") == true then
		local npc = RecallNpc.new()
		touchLayer:addChild(npc)
		self.recallNpc = npc
	end
end

function ImperialScene:getRecallNpc(  )
	return self.recallNpc
end

function ImperialScene:onLuaCleanUp()
	self:unscheduleUpdate()
	if self.entry then
		self:getScheduler():unscheduleScriptEntry(self.entry)
	end

	if self.m_entryId then
    	self:getScheduler():unscheduleScriptEntry(self.m_entryId)
  	end
  	if self.m_entryId1 then
    	self:getScheduler():unscheduleScriptEntry(self.m_entryId1)
  	end
	
	-- 注销消息监听
	self:unregisterNotificationListener()
end

function ImperialScene:onLuaExit(  )
	-- TriggerEventUtils.triggerMonsterProGet( )

	self:unscheduleUpdate()
	if self.entry then
		self:getScheduler():unscheduleScriptEntry(self.entry)
	end

	if self.m_entryId then
    	self:getScheduler():unscheduleScriptEntry(self.m_entryId)
  	end
  	if self.m_entryId1 then
    	self:getScheduler():unscheduleScriptEntry(self.m_entryId1)
  	end

	unregisterScriptObserver(self, "Msg_Nostalgia_Dragon_Click")
	----------------------------------------------
	----------------------------------------------
	----------------------------------------------
	-- 注销消息监听
	self:unregisterNotificationListener()
	----------------------------------------------
	----------------------------------------------
	----------------------------------------------
end

function ImperialScene:onGetDataInitEnd( ref )
	-- 请求宝箱数据
	if ImperialSceneLuaManager.getInstance():isLeftSceneOpened() == true then
		NpcController.getInstance():getNpcRwd()
	else
		ImperialSceneLuaManager.getInstance():checkAndOpenLeftScene()
	end
	self:configHFViewPort()
	--黄金宝箱
	local touchLayer = self:call("getTouchLayer")
	if touchLayer and touchLayer:getChildByTag(57153) then
		touchLayer:removeChildByTag(57153)
	end

	local new_activity_npc = CCCommonUtilsForLua:isFunOpenByKey("new_activity_npc")
	if touchLayer and not touchLayer:getChildByTag(57153) and not new_activity_npc then
		self:createGoldBoxNpc()
	end
	self:create4thCakeBoxNpc(true)
end

function ImperialScene:onGetRmvBaoxiang( ref )
	local pint = tolua.cast(ref, "CCInteger")
	if pint then
		local rmvIdx = pint:getValue()
		for k,v in pairs(self.baoxiangs) do
			if v ~= nil and v.rwdIdx == rmvIdx then
				v:removeFromParent()
				self.baoxiangs[k] = nil
			end
		end
	end
end

function ImperialScene:onEnterFrame()
	self:checkNewCreateUpBuild()

	local now = LuaController:call("getWorldTime")
	local goldBoxStartTime = tonumber(ActivityController:call("getInstance"):getProperty("goldBoxStartTime"))
	local goldBoxEndTime = tonumber(ActivityController:call("getInstance"):getProperty("goldBoxEndTime"))
	if not goldBoxStartTime or not goldBoxEndTime then
		return
	end
	local showGoldBoxNpc = now >= goldBoxStartTime and now <= (goldBoxEndTime + (self.m_goldBoxRewardSendTime or 0))
	local touchLayer = self:call("getTouchLayer")
	if showGoldBoxNpc then
		local new_activity_npc = CCCommonUtilsForLua:isFunOpenByKey("new_activity_npc")
		if touchLayer and not touchLayer:getChildByTag(57153) and not new_activity_npc then
			self:createGoldBoxNpc()
		end
	else
		if touchLayer and touchLayer:getChildByTag(57153) then
			touchLayer:removeChildByTag(57153)
		end
	end
	self:create4thCakeBoxNpc(false)
end

local particleTable1 = 
{
	-- 主堡后瀑布
	{name = "CityFountainNew_1", pos = cc.p(10, 1923), zOrder = 101},
	{name = "CityFountainNew_2", pos = cc.p(-88, 1906), zOrder = 101},
	{name = "CityFountainNew_0", pos = cc.p(-39, 1902), zOrder = 101},
	{name = "CityFountainNew_3", pos = cc.p(46, 1712), zOrder = 101},

	-- 城墙外瀑布
	{name = "CityFallNew_0", pos = cc.p(1018.9, 240), zOrder = 101},
	{name = "CityFallNew_0", pos = cc.p(1130.8, 199), zOrder = 101},
	{name = "CityFallNew_1", pos = cc.p(999, 45.1), zOrder = 101},
	{name = "CityFallNew_2", pos = cc.p(999, 45.1), zOrder = 101},

	-- 贤者之塔特效
	{name = "InstituteBuilding_0", pos = cc.p(-1840, 1028), zOrder = 2000},
	{name = "InstituteBuilding_1", pos = cc.p(-1840, 1028), zOrder = 2000},
	{name = "InstituteBuilding_2", pos = cc.p(-1840, 1028), zOrder = 2000},
	{name = "InstituteBuilding_3", pos = cc.p(-1859.3, 700.2), zOrder = 2000},
	{name = "InstituteBuilding_4", pos = cc.p(-1859.3, 700.2), zOrder = 2000},

	-- 英雄殿堂特效
	{name = "HeroBuilding_0", pos = cc.p(-695, 935), zOrder = 2000},
	{name = "HeroBuilding_1", pos = cc.p(-695, 935), zOrder = 2000},
	{name = "HeroBuilding_2", pos = cc.p(-695, 950), zOrder = 2000},
	{name = "HeroBuilding_3", pos = cc.p(-695, 950), zOrder = 2000},
	{name = "HeroBuilding_4", pos = cc.p(-464.9, 1180), zOrder = 2000},
	{name = "HeroBuilding_5", pos = cc.p(-464.9, 1130), zOrder = 2000},
}

--mid
local particleTable3 = 
{
	{name = "ShengWangTa_1", pos = cc.p(1217, 1239), zOrder = 2000},
	{name = "ShengWangTa_2", pos = cc.p(1217, 1239), zOrder = 2000},
	{name = "ShengWangTa_3", pos = cc.p(1217, 1239), zOrder = 2000},
	{name = "ShengWangTa_4", pos = cc.p(1217, 1239), zOrder = 2000},
}
--vik
local particleTable4 = 
{
	{name = "ShengWangTa_1", pos = cc.p(1234, 1181), zOrder = 2000},
	{name = "ShengWangTa_2", pos = cc.p(1234, 1181), zOrder = 2000},
	{name = "ShengWangTa_3", pos = cc.p(1234, 1181), zOrder = 2000},
	{name = "ShengWangTa_4", pos = cc.p(1234, 1181), zOrder = 2000},
}
--jp
local particleTable5 = 
{
	{name = "ShengWangTa_1", pos = cc.p(1498, 1018), zOrder = 2000},
	{name = "ShengWangTa_2", pos = cc.p(1498, 1018), zOrder = 2000},
	{name = "ShengWangTa_3", pos = cc.p(1498, 1018), zOrder = 2000},
	{name = "ShengWangTa_4", pos = cc.p(1498, 1018), zOrder = 2000},
}
--huaxia
local particleTable6 = 
{
	-- {name = "ShengWangTa_1", pos = cc.p(1077, 1301), zOrder = 2000},
	-- {name = "ShengWangTa_2", pos = cc.p(1077, 1301), zOrder = 2000},
	-- {name = "ShengWangTa_3", pos = cc.p(1077, 1301), zOrder = 2000},
	-- {name = "ShengWangTa_4", pos = cc.p(1077, 1301), zOrder = 2000},

	
	{name = "huaxiafall_0_cloud", pos = cc.p(-2743, 682), zOrder = 2000},
	{name = "huaxiafall_1", pos = cc.p(-2707, 682), zOrder = 2000},
	{name = "huaxiafall_2_cloud", pos = cc.p(-2697, 700), zOrder = 2000},
	{name = "huaxiafall_3", pos = cc.p(-2661, 712), zOrder = 2000},
	{name = "huaxiafall_4_r", pos = cc.p(-2644, 584), zOrder = 2000},
	{name = "huaxiafall_5_smoke", pos = cc.p(-2644, 584), zOrder = 2000},
	{name = "huaxiafall_6_r", pos = cc.p(-2613, 595), zOrder = 2000},
	{name = "huaxiafall_7_cloud", pos = cc.p(-2745, 682), zOrder = 2000},
	{name = "huaxiafall_8", pos = cc.p(-2717, 302), zOrder = 2000},
	{name = "huaxiafall_9", pos = cc.p(-2680, 284), zOrder = 2000},
	{name = "huaxiafall_10_r", pos = cc.p(-2763, 140), zOrder = 2000},
	{name = "huaxiafall_11_smoke", pos = cc.p(-2738, 151), zOrder = 2000},
	{name = "huaxiafall_12_r", pos = cc.p(-2655, 274), zOrder = 2000},

	{name = "qilin_1_cloud", pos = cc.p(2654, 1954), zOrder = 2000},
	{name = "qilin_2_r", pos = cc.p(2685, 1947), zOrder = 2000},
	{name = "qilin_3_r", pos = cc.p(2751, 1936), zOrder = 2000},
	{name = "qilin_4_r", pos = cc.p(2887, 1937), zOrder = 2000},
	{name = "qilin_5_cloud", pos = cc.p(2921, 1938), zOrder = 2000},
	{name = "qilin_6_fall", pos = cc.p(3057, 1914), zOrder = 2000},
	{name = "qilin_7_cloud", pos = cc.p(3014, 1884), zOrder = 2000},
	{name = "qilin_8_r", pos = cc.p(2630, 1832), zOrder = 2000},
	{name = "qilin_9_smoke", pos = cc.p(2660, 1851), zOrder = 2000},
	{name = "qilin_10_r", pos = cc.p(2771, 1804), zOrder = 2000},
	{name = "qilin_11_smoke", pos = cc.p(2824, 1815), zOrder = 2000},
	{name = "qilin_12_r", pos = cc.p(2878, 1794), zOrder = 2000},
	{name = "qilin_13_smoke", pos = cc.p(2970, 1800), zOrder = 2000},
	{name = "qilin_14_r", pos = cc.p(3020, 1774), zOrder = 2000},
}

--大和樱花粒子特效
local particleTable7=
{
	{name = "yinghua", pos = cc.p(-2931, 1682), zOrder = 2000},
	{name = "yinghua", pos = cc.p(-2650, 1607), zOrder = 2000},
	{name = "yinghua", pos = cc.p(-2583, 1421), zOrder = 2000},
	{name = "yinghua", pos = cc.p(-3015, 738), zOrder = 2000},
	{name = "yinghua", pos = cc.p(-2971, 602), zOrder = 2000},
	{name = "yinghua", pos = cc.p(-1460, 700), zOrder = 2000},
	{name = "yinghua", pos = cc.p(1764, 572), zOrder = 2000},
	{name = "yinghua", pos = cc.p(-1867, 378), zOrder = 2000},
	{name = "yinghua", pos = cc.p(-1634, 330), zOrder = 2000},
	{name = "yinghua", pos = cc.p(-1400, 214), zOrder = 2000},
	{name = "yinghua", pos = cc.p(-1395, 1097), zOrder = 2000},
	{name = "yinghua", pos = cc.p(-831, 614), zOrder = 2000},
	{name = "yinghua", pos = cc.p(-1127, 2002), zOrder = 2000},
	{name = "yinghua", pos = cc.p(-1025, 1915), zOrder = 2000},
	{name = "yinghua", pos = cc.p(-710, 1727), zOrder = 2000},
	{name = "yinghua", pos = cc.p(-797, 1395), zOrder = 2000},
	{name = "yinghua", pos = cc.p(-590, 1520), zOrder = 2000},
	{name = "yinghua", pos = cc.p(-445, 1382), zOrder = 2000},
	{name = "yinghua", pos = cc.p(-557, 1152), zOrder = 2000},
	{name = "yinghua", pos = cc.p(-132, 1452), zOrder = 2000},
	{name = "yinghua", pos = cc.p(-50, 1070), zOrder = 2000},
	{name = "yinghua", pos = cc.p(77, 1017), zOrder = 2000},
	{name = "yinghua", pos = cc.p(517, 1270), zOrder = 2000},
	{name = "yinghua", pos = cc.p(840, 1725), zOrder = 2000},
	{name = "yinghua", pos = cc.p(1017, 1700), zOrder = 2000},
	{name = "yinghua", pos = cc.p(1252, 1732), zOrder = 2000},
	{name = "yinghua", pos = cc.p(1360, 1835), zOrder = 2000},
	{name = "yinghua", pos = cc.p(1462, 1857), zOrder = 2000},
	{name = "yinghua", pos = cc.p(1472, 1580), zOrder = 2000},
	{name = "yinghua", pos = cc.p(1370, 1315), zOrder = 2000},

	{name = "yamato_city_star_1", pos = cc.p(3000, 1850), zOrder = 2000},
	{name = "yamato_city_star_1", pos = cc.p(2800, 1650), zOrder = 2000},
	{name = "yamato_city_star_1", pos = cc.p(3150, 1550), zOrder = 2000},

	{name = "CityWaterfall_0", pos = cc.p(2970, 1770), zOrder = 2000},
	{name = "CityWaterfall_1", pos = cc.p(3000, 2270), zOrder = 2000},
	{name = "CityWaterfall_2", pos = cc.p(2950, 2250), zOrder = 2000},
	{name = "CityWaterfall_3", pos = cc.p(2900, 2200), zOrder = 2000},
	{name = "huaxiafall_5_smoke", pos = cc.p(2930, 1800), zOrder = 2000},
	{name = "huaxiafall_5_smoke", pos = cc.p(3000, 1820), zOrder = 2000},
	{name = "huaxiafall_5_smoke", pos = cc.p(3050, 1770), zOrder = 2000},
	{name = "huaxiafall_5_smoke", pos = cc.p(2900, 1770), zOrder = 2000},

}

--维京雪花粒子特效
local particleTable8={
	{name = "snow_back", pos = cc.p(3400, 2580), zOrder = 1500},
	{name = "snow_back", pos = cc.p(3000, 2580), zOrder = 1500},
	{name = "snow_back", pos = cc.p(2600, 2580), zOrder = 1500},
	{name = "snow_back", pos = cc.p(2200, 2580), zOrder = 1500},
	{name = "snow_back", pos = cc.p(1800, 2580), zOrder = 1500},
	{name = "snow_back", pos = cc.p(1400, 2580), zOrder = 1500},
	{name = "snow_back", pos = cc.p(1000, 2580), zOrder = 1500},
	{name = "snow_back", pos = cc.p(600, 2580), zOrder = 1500},
	{name = "snow_back", pos = cc.p(200, 2580), zOrder = 1500},
	{name = "snow_back", pos = cc.p(-200, 2580), zOrder = 1500},
	{name = "snow_back", pos = cc.p(-600, 2580), zOrder = 1500},
	{name = "snow_back", pos = cc.p(-1000, 2580), zOrder = 1500},
	{name = "snow_back", pos = cc.p(-1400, 2580), zOrder = 1500},
	{name = "snow_back", pos = cc.p(-1800, 2580), zOrder = 1500},
	{name = "snow_back", pos = cc.p(-2200, 2580), zOrder = 1500},
	{name = "snow_back", pos = cc.p(-2600, 2580), zOrder = 1500},
	{name = "snow_back", pos = cc.p(-3000, 2580), zOrder = 1500},
	{name = "snow_back", pos = cc.p(-3400, 2580), zOrder = 1500},
	{name = "snow_back", pos = cc.p(-3800, 2580), zOrder = 1500},

	{name = "snow_front", pos = cc.p(3300, 2580), zOrder = 2100},
	{name = "snow_front", pos = cc.p(2900, 2580), zOrder = 2100},
	{name = "snow_front", pos = cc.p(2500, 2580), zOrder = 2100},
	{name = "snow_front", pos = cc.p(2100, 2580), zOrder = 2100},
	{name = "snow_front", pos = cc.p(1700, 2580), zOrder = 2100},
	{name = "snow_front", pos = cc.p(1300, 2580), zOrder = 2100},
	{name = "snow_front", pos = cc.p(900, 2580), zOrder = 2100},
	{name = "snow_front", pos = cc.p(500, 2580), zOrder = 2100},
	{name = "snow_front", pos = cc.p(100, 2580), zOrder = 2100},
	{name = "snow_front", pos = cc.p(-300, 2580), zOrder = 2100},
	{name = "snow_front", pos = cc.p(-700, 2580), zOrder = 2100},
	{name = "snow_front", pos = cc.p(-1100, 2580), zOrder = 2100},
	{name = "snow_front", pos = cc.p(-1500, 2580), zOrder = 2100},
	{name = "snow_front", pos = cc.p(-1900, 2580), zOrder = 2100},
	{name = "snow_front", pos = cc.p(-2300, 2580), zOrder = 2100},
	{name = "snow_front", pos = cc.p(-2700, 2580), zOrder = 2100},
	{name = "snow_front", pos = cc.p(-3100, 2580), zOrder = 2100},
	{name = "snow_front", pos = cc.p(-3500, 2580), zOrder = 2100},
	{name = "snow_front", pos = cc.p(-3900, 2580), zOrder = 2100},

	{name = "UiFire_1", pos = cc.p(1070, 1500), zOrder = 2100},
	{name = "UiFire_2", pos = cc.p(1070, 1500), zOrder = 2100},
	{name = "UiFire_3", pos = cc.p(1070, 1500), zOrder = 2100},
	{name = "UiFire_4", pos = cc.p(1070, 1500), zOrder = 2100},

	{name = "UiFire_1", pos = cc.p(910, 1430), zOrder = 2100},
	{name = "UiFire_2", pos = cc.p(910, 1430), zOrder = 2100},
	{name = "UiFire_3", pos = cc.p(910, 1430), zOrder = 2100},
	{name = "UiFire_4", pos = cc.p(910, 1430), zOrder = 2100},
}

function ImperialScene:addParticles(  )
	if self.RACE_TYPE == 0 then
		local cnt = #particleTable1
		for i=1,cnt do
			local t = particleTable1[i]
			local particle = ParticleController:call("createParticle", t.name)
			particle:setPosition(t.pos)
			self:getParticleBatchLayerByZorder(t.zOrder):addParticle(particle)
		end
	end

 	if CCCommonUtilsForLua:isFunOpenByKey("civilization") and CivilizationController:getCivilizationType() > 0 and not FunBuildController:call("getInstance"):call("checkSpeBuildLock", SPE_BUILD_PRESTIGE) then
 		if self.RACE_TYPE == 3 then 
 			particleTbl = particleTable6
 			local cnt = #particleTbl
			for i=1,cnt do
				local t = particleTbl[i]
				local particle = ParticleController:call("createParticle", t.name)
				particle:setPosition(cc.p(t.pos.x , t.pos.y))
				self:getParticleBatchLayerByZorder(t.zOrder):addParticle(particle)
			end

		--大和樱花粒子特效
		elseif self.RACE_TYPE == 2 then
			local cnt = #particleTable7
			for i=1,cnt do
				local t = particleTable7[i]
				local particle = ParticleController:call("createParticle", t.name)
				particle:setPosition(t.pos)
				self:getParticleBatchLayerByZorder(t.zOrder):addParticle(particle)
			end

		--维京雪花粒子特效
		elseif self.RACE_TYPE == 1 then
			local cnt = #particleTable8
			for i=1,cnt do
				local t = particleTable8[i]
				local particle = ParticleController:call("createParticle", t.name)
				particle:setPosition(t.pos)
				self:getParticleBatchLayerByZorder(t.zOrder):addParticle(particle)
			end
		end
	end
end

function ImperialScene:getParticleBatchLayerByZorder( order )
	if nil == self.parBatchLayers[order] then
		local layer = ParticelBatchLayer.new()
		layer:setLocalZOrder(order)
		self:call("getTouchLayer"):addChild(layer)
		self.parBatchLayers[order] = layer
	end
	return self.parBatchLayers[order]
end

function ImperialScene:addSkeletons(  )
	-- 获取touchlayer
	local touchLayer = self:call("getTouchLayer")
	if nil == touchLayer then
		return
	end

	if self.RACE_TYPE == 0 then
		-- 动态路径
		local utils = cc.FileUtils:getInstance()
		local wpath = utils:getWritablePath()
		local dpath = wpath .. "dresource/"

		-- 观星仪动画 在贤者之塔上方
		if DynamicResourceController2:call("checkDynamicResource", "HighTech_face") == true then
			local json = dpath .. "HighTech_guanxingyi.json"
			local atlas = dpath .. "sk_HighTech_guanxingyi.atlas"
			if utils:isFileExist(json) and utils:isFileExist(atlas) then
				local animationObj = IFSkeletonAnimation:call("create", json, atlas)
				if nil ~= animationObj then
					touchLayer:addChild(animationObj)
				    animationObj:setToSetupPose()
				    animationObj:setAnimation(0, "animation", true)
				    animationObj:setLocalZOrder(1232)
				    animationObj:setPosition(cc.p(-1815, 930))
				end
			end
		end
		-- if condition then
		-- 	-- body
		-- end
	end

	if self.RACE_TYPE == 3 then
		-- 动态路径
		local tmpOrder = 1232
		local utils = cc.FileUtils:getInstance()
		local wpath = utils:getWritablePath()
		local dpath = wpath .. "dresource/"

		-- 观星仪动画 在贤者之塔上方
		if DynamicResourceController2:call("checkDynamicResource", "HighTech_face") == true then
			local json = dpath .. "zahuoshang.json"
			local atlas = dpath .. "sk_HighTech_guanxingyi.atlas"
			if utils:isFileExist(json) and utils:isFileExist(atlas) then
				local animationObj = IFSkeletonAnimation:call("create", json, atlas)
				if nil ~= animationObj then
					touchLayer:addChild(animationObj)
				    animationObj:setToSetupPose()
				    animationObj:setAnimation(0, "animation", true)
				    animationObj:setLocalZOrder(tmpOrder)
				    tmpOrder = tmpOrder+1
				    animationObj:setPosition(cc.p(1517, 1154))
				end
			end

			json = dpath .. "zuheduihua01.json"
			if utils:isFileExist(json) and utils:isFileExist(atlas) then
				local animationObj = IFSkeletonAnimation:call("create", json, atlas)
				if nil ~= animationObj then
					touchLayer:addChild(animationObj)
				    animationObj:setToSetupPose()
				    animationObj:setAnimation(0, "duihua", true)
				    animationObj:setLocalZOrder(tmpOrder)
				    tmpOrder = tmpOrder+1
				    animationObj:setPosition(cc.p(2100, 1700))
				end

				local animationObj1 = IFSkeletonAnimation:call("create", json, atlas)
				if nil ~= animationObj1 then
					touchLayer:addChild(animationObj1)
				    animationObj1:setToSetupPose()
				    animationObj1:setAnimation(0, "duihua", true)
				    animationObj1:setLocalZOrder(tmpOrder)
				    tmpOrder = tmpOrder+1
				    animationObj1:setPosition(cc.p(204, 1258))
				end
			end

			if 1 then
				local json = dpath .. "qizi_01.json"
				local atlas = dpath .. "sk_HighTech_guanxingyi.atlas"
				if utils:isFileExist(json) and utils:isFileExist(atlas) then
					local posTab = {{-600, 920},{-1510, 1016},{-955, 723}}
					for i=1,#posTab do
						local animationObj = IFSkeletonAnimation:call("create", json, atlas)
						if nil ~= animationObj then
							touchLayer:addChild(animationObj)
						    animationObj:setToSetupPose()
						    animationObj:setAnimation(0, "animation", true)
						    animationObj:setLocalZOrder(tmpOrder)
						    tmpOrder = tmpOrder+1
						    animationObj:setPosition(cc.p(posTab[i][1], posTab[i][2]))
						end
					end
				end
			end

			if 1 then
				local json = dpath .. "HX_qizi04.json"
				local atlas = dpath .. "sk_HighTech_guanxingyi.atlas"
				if utils:isFileExist(json) and utils:isFileExist(atlas) then
					local posTab = {
						{161, 1563},
						{757, 1871}
					}
					for i=1,#posTab do
						local animationObj = IFSkeletonAnimation:call("create", json, atlas)
						if nil ~= animationObj then
							touchLayer:addChild(animationObj)
						    animationObj:setToSetupPose()
						    animationObj:setAnimation(0, "animation", true)
						    animationObj:setLocalZOrder(tmpOrder)
						    tmpOrder = tmpOrder+1
						    animationObj:setPosition(cc.p(posTab[i][1], posTab[i][2]))
						end
					end
				end
			end
			if 1 then
				local json = dpath .. "HX_qizi_01.json"
				local atlas = dpath .. "sk_HighTech_guanxingyi.atlas"
				if utils:isFileExist(json) and utils:isFileExist(atlas) then
					local posTab = {
						{1141, 2160},
						{1518, 2195},
						{1695, 2110},
						{2424, 1542},
						{2600, 1453},
						{862, 441},
						{641, 555},
						{-523, 1120},
						{-768, 1242},
						{-929, 1326},
						{-666, 1845},
						{-512, 1763},
						{-1335, 1720},
						{-1113, 1605},
						{-1262, 1890},
						{-1293, 1907},
						{-1645, 2061},
						{-1719, 2101},
						{-2130, 890},
						{-2300, 703},
						{-2061, 584},
						{-1947, 525},
						{-3082, 1355},
						{-3151, 1392}
					}
					for i=1,#posTab do
						local animationObj = IFSkeletonAnimation:call("create", json, atlas)
						if nil ~= animationObj then
							touchLayer:addChild(animationObj)
						    animationObj:setToSetupPose()
						    animationObj:setAnimation(0, "animation", true)
						    animationObj:setLocalZOrder(tmpOrder)
						    tmpOrder = tmpOrder+1
						    animationObj:setPosition(cc.p(posTab[i][1]-40, posTab[i][2]))
						end
					end
				end
			end

			if 1 then
				local json = dpath .. "HX_yu.json"-- HX_shouge HX_tuiche HX_yu HX_yufu
				local atlas = dpath .. "sk_huaxianpc.atlas"
				if utils:isFileExist(json) and utils:isFileExist(atlas) then
					local posTab = {{-1773, 1103}}
					for i=1,#posTab do
						local animationObj = IFSkeletonAnimation:call("create", json, atlas)
						if nil ~= animationObj then
							touchLayer:addChild(animationObj)
						    animationObj:setToSetupPose()
						    animationObj:setAnimation(0, "animation", true)
						    animationObj:setLocalZOrder(7)
						    animationObj:setPosition(cc.p(posTab[i][1], posTab[i][2]))
						end
					end
				end
			end

			if 1 then
				local json = dpath .. "HX_yufu.json"-- HX_shouge HX_tuiche HX_yu HX_yufu
				local atlas = dpath .. "sk_huaxianpc.atlas"
				if utils:isFileExist(json) and utils:isFileExist(atlas) then
					local posTab = {{3255, 1264}}
					for i=1,#posTab do
						local animationObj = IFSkeletonAnimation:call("create", json, atlas)
						if nil ~= animationObj then
							touchLayer:addChild(animationObj)
						    animationObj:setToSetupPose()
						    animationObj:setAnimation(0, "dj", true)
						    animationObj:setLocalZOrder(tmpOrder)
						    animationObj:setPosition(cc.p(posTab[i][1], posTab[i][2]))
						end
					end
				end
			end

			if 1 then
				local json = dpath .. "HX_tuiche.json"-- HX_shouge HX_tuiche HX_yu HX_yufu
				local atlas = dpath .. "sk_huaxianpc.atlas"
				if utils:isFileExist(json) and utils:isFileExist(atlas) then
					local posTab = {{3178+100, 170-50}, {2646, 383}}
					local animationTab = {"-45_lujing02", "45_lujing01"}
					for i=1,#posTab do
						local animationObj = IFSkeletonAnimation:call("create", json, atlas)
						if nil ~= animationObj then
							touchLayer:addChild(animationObj)
						    animationObj:setToSetupPose()
						    local entry = animationObj:setAnimation(0, animationTab[i], true)
						    animationObj:setLocalZOrder(tmpOrder)
						    animationObj:setPosition(cc.p(posTab[i][1], posTab[i][2]))
						    -- animationObj:setTimeScale(entry.endTime/10)
						end
					end
				end
			end
		end
	end
	-- self:ShowLongYu()
	self.m_entryId = self:getScheduler():scheduleScriptFunc(function(dt) self:ShowLongYu() end, 5, false)
end

function ImperialScene:checkNewCreateUpBuild(  )
	-- 找到当前正在施工的建筑id们
	-- MyPrint("ImperialScene:checkNewCreateUpBuild")

	local arr = FunBuildController:call("getCurBuildingUpingBuildId")
	arr = arrayToLuaTable(arr)
	local curBuildingIds = {}
	for i,v in ipairs(arr) do
		curBuildingIds[tonumber(v)] = true
	end

	-- MyPrint("curBuildingIds")
	-- dump(curBuildingIds)
	-- MyPrint("self.buildingIds")
	-- dump(self.buildingIds)

	--找到之前建造现在已经不在建造的建筑 让相应的npc取消工作
	for k,v in pairs(self.buildingIds) do
		if v == true and curBuildingIds[k] ~= true then
			for i,vv in ipairs(self.npcs) do
				if vv ~= nil and vv.state == NpcState.Working and vv.helpBuildData.buildingId == k then
					vv:setFree()
				end
			end
			self.buildingIds[k] = nil
		end
	end

	-- 找到新建造或者升级的建筑 让空闲的npc前去工作 

	for k,v in pairs(curBuildingIds) do
		if v == true and self.buildingIds[k] ~= true then
			self.buildingIds[k] = self:callFreeNpcGoBuild(k)
		end
	end
end

function ImperialScene:callFreeNpcGoBuild( buildingId )
	local posId = ImperialSceneLuaManager.getInstance():getPosIdByBuildingId(buildingId)
	local FunBuildPosData = FunBuildLocation[posId]
	if nil == FunBuildPosData then
		return false
	end

	local ret = nil
	local sides = clone(FunBuildPosData.sides)
	for i,v in ipairs(self.npcs) do
		if v ~= nil 
			and v.state ~= NpcState.Working 
			and v.class == ImperialWorkerNpc
			and #sides > 0 
			then
			local helpBuildData = {}
			local lineId = sides[1]
			local line = ImperialLines[lineId]
			local midpos = cc.pMul(cc.pAdd(ImperialPointTable[ line[1] ].pos, ImperialPointTable[ line[2] ].pos), 0.5)
			local len, route = self:getNearearestRoute(v.startPtIdx, v.endPtIdx, cc.p(v:getPositionX(), v:getPositionY()), line[1], line[2], midpos)
			helpBuildData.route = route
			helpBuildData.endPt = midpos
			helpBuildData.line = line
			helpBuildData.buildingId = buildingId
			helpBuildData.buildPos = FunBuildPosData.pos
			v:setGotoHelpBuild(helpBuildData)
			table.remove(sides, 1)
			ret = true
		end
	end

	return ret
end

function ImperialScene:getRoutineByPtIdx( idx1, idx2 )
	-- MyPrint("ImperialScene:getRoutineByPtIdx", idx1, idx2)
	local rootnode = RouteNode.new(idx1)
		
	local tmp = {}
	local tmpTails = {}
	tmpTails[1] = {rootnode}
	tmp[idx1] = true

	local i = 1
	while i <= #tmpTails
	do
		-- MyPrint("tmpTails bianli .. ", i)
		-- MyPrint("#tmpTails", #tmpTails)
		-- dump(tmpTails)
		local rownodes = tmpTails[i]
		-- dump(rownodes, "rownodes")
		for j,tnode in ipairs(rownodes) do
			local spt = ImperialPointTable[tnode.idx]
			-- dump(spt, "spt")
			for k,v in ipairs(spt.linkPoint) do
				if tmp[v] == nil then
					-- dump(tmp, "tmp")
					tmp[v] = true
					local newnode =  RouteNode.new(v)
					newnode.pre = tnode
					tnode.next[v] = newnode

					-- MyPrint("pre addline tmpTails")
					-- dump(tmpTails)
					tmpTails[i + 1] = tmpTails[i + 1] or {}
					tmpTails[i + 1][#(tmpTails[i + 1]) + 1] = newnode
					-- MyPrint("end addline tmpTails")
					-- dump(tmpTails)
					
					if v == idx2 then
						local tnode = newnode
						local ret = {}
						while tnode ~= nil do
							table.insert(ret, 1, tnode.idx)
							tnode = tnode.pre
						end
						-- MyPrint("getRoutineByPtIdx has ret:")
						-- dump(ret)
						return ret
					end
				end
			end
		end
		i = i + 1
	end
	return {}
end

function ImperialScene:getNearearestRoute( sp1, sp2, spos, ep1, ep2, epos )
	if (sp1 == ep1 and sp2 == ep2) or (sp1 == ep2 and sp2 == ep1) then
		return cc.pGetDistance(spos, epos), {}
	end

	local function getLenByRoute( route )
		if nil == route then
			return 0
		end
		if #route <= 1 then
			return 0
		end
		local ret = 0
		for i=1,#route - 1  do
			local npcPoint1 = ImperialPointTable[ route[i] ]
			local npcPoint2 = ImperialPointTable[ route[i + 1] ]
			ret = ret + cc.pGetDistance(npcPoint1.pos, npcPoint2.pos)
		end
		return ret
	end


	local t1 = {sp1, sp2}
	local t2 = {ep1, ep2}

	local retTable = {}

	local shortestlen = 10000000
	local shortestroute = nil
	for i,v in ipairs(t1) do
		for j,k in ipairs(t2) do
			local route
			if v == k then
				route = {v}
			else
				route = self:getRoutineByPtIdx(v, k)
			end
			local npcPoint1 = ImperialPointTable[v]
			local npcPoint2 = ImperialPointTable[k]
			local len = cc.pGetDistance(npcPoint1.pos, spos) + cc.pGetDistance(npcPoint2.pos, epos) + getLenByRoute(route) 
			if len < shortestlen and #route > 0 then
				shortestroute = route
				shortestlen = len
			end
		end
	end

	return shortestlen, shortestroute
end

function ImperialScene:checkAndCreateNpc(  )
	local touchLayer = self:call("getTouchLayer")
	if nil == touchLayer then
		return
	end

	-- 创造npc
	if true 
		and nil ~= DynamicResourceController2
		and DynamicResourceController2:call("checkDynamicResource", "Npc_Worker_face") == true 
		then
		CCLoadSprite:call("loadDynamicResourceByName", "Npc_Worker_face")
		for i=1,WorkerCnt do
			local npc = ImperialWorkerNpc.new()
			touchLayer:addChild(npc)
			self.npcs[#self.npcs + 1] = npc
		end
	end
	
	if true 
		and nil ~= DynamicResourceController2
		and DynamicResourceController2:call("checkDynamicResource", "Npc_Citizen_face") == true 
		then
		CCLoadSprite:call("loadDynamicResourceByName", "Npc_Citizen_face")
		for i=1,CitizenCnt do
			local npc = ImperialCitizenNpc.new()
			touchLayer:addChild(npc)
			self.npcs[#self.npcs + 1] = npc
		end
	end

	if true
		and nil ~= DynamicResourceController2
		and DynamicResourceController2:call("checkDynamicResource", "Npc_Head_face") == true 
		then
		CCLoadSprite:call("loadDynamicResourceByName", "Npc_Head_face")
		for i=1,HeadCnt do
			local npc = ImperialHeadNpc.new()
			touchLayer:addChild(npc)
			self.npcs[#self.npcs + 1] = npc
		end

		-- 临时 todo
		-- local head = TmpHeadNpc.new()
		-- touchLayer:addChild(head)
	end
end

--四周年蛋糕
local Act_Id_4th_Cake = 57291
function ImperialScene:create4thCakeBoxNpc( bForceCreate )
	local touchLayer = self:call("getTouchLayer")
	local open = require("game.activity.MidAutumnFestival.MAFMainController").isActivityOpen()
	if not open then 
		if touchLayer and touchLayer:getChildByTag(Act_Id_4th_Cake) then
			touchLayer:removeChildByTag(Act_Id_4th_Cake)
		end
		return 
	end

	if not bForceCreate then 
		if touchLayer and touchLayer:getChildByTag(Act_Id_4th_Cake) then
			return 
		end
	end
	
	if touchLayer and touchLayer:getChildByTag(Act_Id_4th_Cake) then
		touchLayer:removeChildByTag(Act_Id_4th_Cake)
	end
	if not touchLayer or touchLayer:getChildByTag(Act_Id_4th_Cake) then
		return 
	end
	local touchLayer = self:call("getTouchLayer")
	package.loaded["game.activity.MidAutumnFestival.MidAutumnDayActNpcBox"] = nil
	local ActivityBoxLayer = require("game.activity.MidAutumnFestival.MidAutumnDayActNpcBox")
    local boxView = ActivityBoxLayer:create()
    touchLayer:addChild(boxView,2011)
    boxView:setTag(Act_Id_4th_Cake)
end

-- 节日活动 NPC
local Festival_Activities_Npc_Box = 57292
function ImperialScene:createFestivalActivitiesBoxNpc()
	local FestivalActivitiesCtl =  require("game.FestivalActivities.FestivalActivitiesController").getInstance()
	 local festivalId =  FestivalActivitiesCtl:getOpenFestivalId()
     if   festivalId == "" then return end
	 if festivalId ~= "" then
	 	local festivalConfig = FestivalActivitiesCtl:getOpenFestivalConfig()
	 	if festivalConfig and festivalConfig.npc_activity and  festivalConfig.npc_activity ~= ""then
	 		return
	 	end
	 end
	
	local touchLayer = self:call("getTouchLayer")
	if not touchLayer then
		return
	end

	if touchLayer:getChildByTag(Festival_Activities_Npc_Box) then
		touchLayer:removeChildByTag(Festival_Activities_Npc_Box)
	end
	local boxView = Drequire("game.FestivalActivities.FestivalActivitiesNpcBox"):create()
	boxView:setTag(Festival_Activities_Npc_Box)

	local funLayer = touchLayer:getChildByName("m_funLayer")
	if funLayer then funLayer:addChild(boxView, -1) end
end

--节日活动多个npc
function  ImperialScene:createFestivalActivitiesMoreBoxNpc()

	local touchLayer = self:call("getTouchLayer")
	if not touchLayer then
		return
	end 
	local FestivalActivitiesCtl =  require("game.FestivalActivities.FestivalActivitiesController").getInstance()
     local festivalId = FestivalActivitiesCtl:getOpenFestivalId()
     if festivalId ~= "" then
         local festivalConfig = FestivalActivitiesCtl:getOpenFestivalConfig()
         if not festivalConfig then
         	return
         end

         if festivalConfig.npc_activity == nil or festivalConfig.npc_activity == "" then
         	return
         end
         local activityNpc = string.split(festivalConfig.npc_activity,";")
         if #activityNpc > 0 then
         	 CCLoadSprite:call("loadDynamicResourceByName", festivalConfig.dynamicRes)
         	for i=1,#activityNpc do

				if touchLayer:getChildByTag(tonumber(activityNpc[i])) then
					touchLayer:removeChildByTag(tonumber(activityNpc[i]))
				end
         		local boxView = Drequire("game.FestivalActivities.FestivalActivitiesNpcBoxByActId"):create(activityNpc[i])
	            touchLayer:addChild(boxView)
	            boxView:setTag(tonumber(activityNpc[i]))
         	end
         end

     end
end
---节日活动子活动npc
function ImperialScene:createFestivalActNpc()
	local touchLayer = self:call("getTouchLayer")
	if not touchLayer then
		return
	end
	
end

function ImperialScene:createGoldBoxNpc(  )
	if FunOpenController:isShow("act_57153") == false then
		return
	end
	--黄金宝箱
	local canCreate = false
	local now = LuaController:call("getWorldTime")
	local goldBoxEndTime = tonumber(ActivityController:call("getInstance"):getProperty("goldBoxEndTime"))
	local rewardSendTime = 0
	local xmlData = CCCommonUtilsForLua:getGroupByKey("golden_roulette")
	for k,v in pairs(xmlData) do
        if v.rewardSendTime and v.rewardSendTime ~= "" then
        	rewardSendTime = tonumber(v.rewardSendTime)
        	break
        end
    end
	if rewardSendTime and goldBoxEndTime and (now < goldBoxEndTime + rewardSendTime * 60) then
		canCreate = true
  	end

	if (require("game.dragonWorldCup.DragonWorldCupManager").isDragonGlobalServer()) then canCreate = false end

	if canCreate and self:call("getTouchLayer") then
		local touchLayer = self:call("getTouchLayer")
		package.loaded["game.activity.57153.ActivityGoldBox"] = nil
		local ActivityGoldBoxLayer = require("game.activity.57153.ActivityGoldBox")
	    local goldBoxView = ActivityGoldBoxLayer:create()
	    touchLayer:addChild(goldBoxView)
	    goldBoxView:setTag(57153);
	end
end

--【Awen】创建军团降临限时活动NPC
local TIME_EVENT_TRAINING_TROOPS = 57340
function ImperialScene:createTrainingTroopsNpc()
	local touchLayer = self:call("getTouchLayer")
	if not touchLayer then
		return
	end

	if touchLayer:getChildByTag(TIME_EVENT_TRAINING_TROOPS) then
		touchLayer:removeChildByTag(TIME_EVENT_TRAINING_TROOPS)
	end
	local TrainingTroopsController = require('game.Training.troops.TrainingTroopsController')
	local _npc = TrainingTroopsController.getInstance():createNpc()
	if _npc then
		touchLayer:addChild(_npc, 2012)
		_npc:setTag(TIME_EVENT_TRAINING_TROOPS)
	end
end

-- 创建文明堡垒限时活动NPC
local TIME_EVENT_CIVILIZATION = 57359
function ImperialScene:createCivilizationTimeLimitNpc()
	local touchLayer = self:call("getTouchLayer")
	if not touchLayer then
		return
	end

	if touchLayer:getChildByTag(TIME_EVENT_CIVILIZATION) then
		touchLayer:removeChildByTag(TIME_EVENT_CIVILIZATION)
	end
	local CivilizationTimeLimitedController = require('game.civilization.CivilizationTimeLimited.CivilizationTimeLimitedController')
	local _npc = CivilizationTimeLimitedController.getInstance():createNpc()
	if _npc then
		touchLayer:addChild(_npc, 2019)
		_npc:setTag(TIME_EVENT_CIVILIZATION)
	end
end

local RANKACT_NPC_TAG = 57370
function ImperialScene:createCOSRankActNpc()
	local touchLayer = self:call("getTouchLayer")
	if not touchLayer then
		return
	end

	if touchLayer:getChildByTag(RANKACT_NPC_TAG) then
		touchLayer:removeChildByTag(RANKACT_NPC_TAG)
	end
	local _npc = COSDataController.getInstance():createNpc()
	if _npc then		
		touchLayer:addChild(_npc)
		_npc:setTag(RANKACT_NPC_TAG)		
	end
end

-- local ALLIANCE_QUICKLY_KILLMONSTER_ACTIVITY = 57405
function ImperialScene:createCityNpcView(actId)
	local touchLayer = self:call("getTouchLayer")
	if not touchLayer then
		return
	end
	if not actId then
		return
	end
	local nTag = tonumber(actId)

	if touchLayer:getChildByTag(nTag) then
		touchLayer:removeChildByTag(nTag)
	end
	-- local _npc = COSDataController.getInstance():createNpc()
	local _npc = CityNpcController.getInstance():createCityNpcView(actId)
	if _npc then		
		touchLayer:addChild(_npc)
		_npc:setTag(nTag)		
	end
end

local TOURNAMENT_NPC_TAG = 57471
function ImperialScene:createTournamentNpc()
	-- cclog("ImperialScene:createTournamentNpc()")
	local touchLayer = self:call("getTouchLayer")
	if not touchLayer then
		return
	end

	if touchLayer:getChildByTag(TOURNAMENT_NPC_TAG) then
		touchLayer:removeChildByTag(TOURNAMENT_NPC_TAG)
	end
	local _npc = TournamentControllerInst:createNpc()
	if _npc then		
		touchLayer:addChild(_npc)
		_npc:setTag(TOURNAMENT_NPC_TAG)		
	end
end

local GOLDBASIN_NPC_TAG = 57406
function ImperialScene:createGoldBasinNpc()
	local touchLayer = self:call("getTouchLayer")
	if not touchLayer then
		return
	end

	if touchLayer:getChildByTag(GOLDBASIN_NPC_TAG) then
		touchLayer:removeChildByTag(GOLDBASIN_NPC_TAG)
	end
	local _npc = require("game.activity.GoldBasin.GoldBasinController").getInstance():createNpc()
	if _npc then		
		touchLayer:addChild(_npc, 2110)
		_npc:setTag(GOLDBASIN_NPC_TAG)		
	end
end

-- 创建女王世界杯活动NPC
local QUEEN_WORLDCUP_NPC_TAG = 88441
function ImperialScene:createQueenWorldCupNpc()
	local touchLayer = self:call("getTouchLayer")
	if not touchLayer then
		return
	end

	if touchLayer:getChildByTag(QUEEN_WORLDCUP_NPC_TAG) then
		touchLayer:removeChildByTag(QUEEN_WORLDCUP_NPC_TAG)
	end
	local _npc = require("game.QueenWorldCup.QueenWorldCupController").getInstance():createNpc()
	if _npc then
		touchLayer:addChild(_npc)
		_npc:setTag(QUEEN_WORLDCUP_NPC_TAG)
	end
end

function ImperialScene:createActivityNpc()
	-- dump("--------- createActivityNpc")
	local touchLayer = self:call("getTouchLayer")
	if not touchLayer then
		return
	end

	require("game.ActivityNpc.ActivityNpcController").getInstance():createAllActivityNpc(touchLayer)
end

-- 创建文明商团NPC
local CIVILIZED_BUSINESS_GROUP_NPC_TAG = 88442
function ImperialScene:createCivilizedBusinessGroupNpc()
	local touchLayer = self:call("getTouchLayer")
	if not touchLayer then
		return
	end

	if touchLayer:getChildByTag(CIVILIZED_BUSINESS_GROUP_NPC_TAG) then
		touchLayer:removeChildByTag(CIVILIZED_BUSINESS_GROUP_NPC_TAG)
	end
	local _npc = require("game.civilization.CivilizedBusinessGroup.CivilizedBusinessGroupController").getInstance():createNpc()
	if _npc then
		touchLayer:addChild(_npc)
		_npc:setTag(CIVILIZED_BUSINESS_GROUP_NPC_TAG)
	end
end

function ImperialScene:clearBaoxiangs(  )
	if nil == self.baoxiangs then
		self.baoxiangs = {}
		return
	end
	for k,v in pairs(self.baoxiangs) do
		if nil ~= v then
			v:removeFromParent()
		end
	end
	self.baoxiangs = {}
end

function ImperialScene:refreshAllBaoxiang( )
	-- 刷新主城上的所有的宝箱 先把先前的宝箱全部去掉

	self:clearBaoxiangs()

	if self.RACE_TYPE ~= 0 then
		return
	end
	--去掉宝箱，只有龙裔文明有宝箱不公平

	-- local touchLayer = self:call("getTouchLayer")
	-- if nil == touchLayer then
	-- 	return 
	-- end

	-- local rwds = NpcController.getInstance().rwds
	-- local map = {}
	-- local allline = clone(ImperialLines)
	-- for k,v in pairs(rwds) do
	-- 	if #allline >= 1 and v ~= nil then
	-- 		local rmvIdx = math.random(1, #allline)
	-- 		local line = allline[rmvIdx]
	-- 		table.remove(allline, rmvIdx)
	-- 		local p1 = ImperialPointTable[ line[1] ].pos
	-- 		local p2 = ImperialPointTable[ line[2] ].pos
	-- 		local tpos = cc.pMul(cc.pAdd(p1, p2), 0.5)
	-- 		local rwdBox = ImperialRwdBox.new(k)
	-- 		rwdBox.line = line
	-- 		rwdBox:setPosition(tpos)
	-- 		-- 特意多减一些
	-- 		rwdBox:setLocalZOrder((ImperialData.TopSceneHeight - tpos.y / 2) / 2 - 5)
	-- 		touchLayer:addChild(rwdBox)
	-- 		-- table.insert(self.baoxiangs, rwdBox)
	-- 		self.baoxiangs[#self.baoxiangs + 1] = rwdBox
	-- 	end
	-- end
end

function ImperialScene:callNpcGetRwd( baoxiang )
	if nil == baoxiang then
		return false
	end
	-- 要找到距离这个rwd最近的闲置npc
	-- 这个目测必须要遍历所有的npc了
	local line = baoxiang.line
	local freenpc = nil
	local neareastDis = 1000000
	local neareastRoute = {}
	for i,v in ipairs(self.npcs) do
		if v.state ~= NpcState.Working and v.class == ImperialCitizenNpc then
			local len, route = self:getNearearestRoute(v.startPtIdx, v.endPtIdx, cc.p(v:getPositionX(), v:getPositionY()), line[1], line[2], cc.p(baoxiang:getPositionX(), baoxiang:getPositionY()))
			if len < neareastDis and nil ~= route then
				freenpc = v
				neareastDis = len
				neareastRoute = route
			end
		end
	end
	if nil == freenpc then
		return false
	end

	local goRwdData = {}
	goRwdData.endPt = cc.p(baoxiang:getPositionX(), baoxiang:getPositionY())
	goRwdData.route = neareastRoute
	goRwdData.index = baoxiang.rwdIdx
	goRwdData.line = baoxiang.line
	freenpc:setGoToGetRwd(goRwdData)
	return true
end

function ImperialScene:configHFViewPort(  )
	local viewport = self:call("getHFViewport")
	if nil == viewport then
		return
	end
	local mycitylv = FunBuildController:call("getMainCityLv")
	if ImperialSceneLuaManager.getInstance():isLeftSceneOpened() then
		viewport:call("setWorldBound", cc.rect(-ImperialData.LeftSceneWidth, -ImperialData.BottomSceneHeight, ImperialData.LeftSceneWidth + ImperialData.RightSceneWidth, ImperialData.TopSceneHeight + ImperialData.BottomSceneHeight))
	elseif tonumber(mycitylv) >=  atoi(ImperialSceneLuaManager.getInstance().heroSceneOpenMinLevel) then
		if self.RACE_TYPE == 1 then
			viewport:call("setWorldBound", cc.rect(-ImperialData.Race1HeroSceneWidth, -ImperialData.BottomSceneHeight, ImperialData.RightSceneWidth + ImperialData.Race1HeroSceneWidth, ImperialData.TopSceneHeight + ImperialData.BottomSceneHeight))
		elseif self.RACE_TYPE == 2 then
			viewport:call("setWorldBound", cc.rect(-ImperialData.Race2HeroSceneWidth, -ImperialData.BottomSceneHeight, ImperialData.RightSceneWidth + ImperialData.Race2HeroSceneWidth, ImperialData.TopSceneHeight + ImperialData.BottomSceneHeight))
		elseif self.RACE_TYPE == 3 then
			viewport:call("setWorldBound", cc.rect(-ImperialData.Race3HeroSceneWidth, -ImperialData.BottomSceneHeight, ImperialData.RightSceneWidth + ImperialData.Race3HeroSceneWidth, ImperialData.TopSceneHeight + ImperialData.BottomSceneHeight))
		elseif self.RACE_TYPE == 4 then
			viewport:call("setWorldBound", cc.rect(-ImperialData.Race4HeroSceneWidth, -ImperialData.BottomSceneHeight, ImperialData.RightSceneWidth + ImperialData.Race4HeroSceneWidth, ImperialData.TopSceneHeight + ImperialData.BottomSceneHeight))
		else
			viewport:call("setWorldBound", cc.rect(-ImperialData.HeroSceneWidth, -ImperialData.BottomSceneHeight, ImperialData.RightSceneWidth + ImperialData.HeroSceneWidth, ImperialData.TopSceneHeight + ImperialData.BottomSceneHeight))
		end
	else
		if self.RACE_TYPE == 1 then
			viewport:call("setWorldBound", cc.rect(-ImperialData.Race1SceneInitWidth, -ImperialData.BottomSceneHeight, ImperialData.Race1SceneInitWidth + ImperialData.RightSceneWidth, ImperialData.TopSceneHeight + ImperialData.BottomSceneHeight))
		elseif self.RACE_TYPE == 2 then
			viewport:call("setWorldBound", cc.rect(-ImperialData.Race2SceneInitWidth, -ImperialData.BottomSceneHeight, ImperialData.Race2SceneInitWidth + ImperialData.RightSceneWidth, ImperialData.TopSceneHeight + ImperialData.BottomSceneHeight))
		elseif self.RACE_TYPE == 3 then
			viewport:call("setWorldBound", cc.rect(-ImperialData.Race3SceneInitWidth, -ImperialData.BottomSceneHeight, ImperialData.Race3SceneInitWidth + ImperialData.RightSceneWidth, ImperialData.TopSceneHeight + ImperialData.BottomSceneHeight))
		elseif self.RACE_TYPE == 4 then
			viewport:call("setWorldBound", cc.rect(-ImperialData.Race4SceneInitWidth, -ImperialData.BottomSceneHeight, ImperialData.Race4SceneInitWidth + ImperialData.RightSceneWidth, ImperialData.TopSceneHeight + ImperialData.BottomSceneHeight))
		else
			viewport:call("setWorldBound", cc.rect(0, -ImperialData.BottomSceneHeight, ImperialData.RightSceneWidth, ImperialData.TopSceneHeight + ImperialData.BottomSceneHeight))
		end
	end
-- viewport:call("setWorldBound", cc.rect(-ImperialData.LeftSceneWidth, -ImperialData.BottomSceneHeight, ImperialData.LeftSceneWidth + ImperialData.RightSceneWidth, ImperialData.TopSceneHeight + ImperialData.BottomSceneHeight))

end

function ImperialScene:onGetOpenHeroSceneMsg(  )
	-- 重新设置边界
	self:configHFViewPort()

	-- 测试代码------
	-- viewport:call("setWorldBound", cc.rect(-ImperialData.LeftSceneWidth, -250, ImperialData.LeftSceneWidth + ImperialData.RightSceneWidth, ImperialData.FullSceneHeight + ImperialData.UpExtH))
	
	-- 告知主城播放动画
	-- self:call("onMoveToPos", -459.5, 1126.1, 2, 5, 1, true)
	-- self:call("onMoveToPos", 0, 1126.1, 2, 5, 1, true)

	local scale = 0.6
	if CCCommonUtilsForLua:call("isIosAndroidPad") == true then
		scale = 1
	end

	local _t1, _t2, _t3, _t4 = 4, 0.5, 3, 5
	if CCCommonUtilsForLua:isFunOpenByKey("new_story_guide") then
		_t1 = 0.5
		_t3 = 1
		_t4 = 1
		self:addTouchMask(true)
	else
		self:addTouchMask()
	end

	-- 移动
	self:call("onMoveToPos", 100, 1332.9, 2, _t1, scale, true)

	local delay1 = cc.DelayTime:create(_t1)

	local fun1 = function (  )
		-- 移除架子
		self:fixBuildFenChengCartoon()

		-- 加上架子的炸光 npc
		local head = "CrownDown_"
		for i=1,7 do
			local particle = ParticleController:call("createParticle", head .. tostring(i))
			particle:setPosition(cc.p(-25.1, 1332.9))
			particle:setScale(2)
			self.fenChengCartoonNode:addChild(particle)
		end

		-- 加上npc	
		self:addKaiChengNpc()
	end
	local callfun1 = cc.CallFunc:create(fun1)

	local delay2 = cc.DelayTime:create(_t2)

	local fun2 = function (  )
		-- 移除粒子
		self:fixBuildFenChengCartoon()

		-- 移动
		self:call("onMoveToPos", -400, 1000, 2, 3, scale, true)

		-- 士兵
		CCSafeNotificationCenter:call("postNotification", "msg_sqersoldier_animation", CCInteger:create(100))
		SoundController:call("sharedSound"):call("playEffects", "city_train")
	end
	local callfun2 = cc.CallFunc:create(fun2)

	local delay3 = cc.DelayTime:create(_t3)

	local fun3 = function (  )
		-- 显示炸烟花
		local dict = CCDictionary:create()
		dict:setObject(CCInteger:create(200680), "itemId")
		CCSafeNotificationCenter:call("postNotification", "showFirework", dict)

	end
	local callfun3 = cc.CallFunc:create(fun3)

	local delay4 = cc.DelayTime:create(_t4)

	local fun4 = function (  )
		-- 移除小人
		self:removeKaiChengNpc()
	end
	local callfun4 = cc.CallFunc:create(fun4)


	-- 开始runaction
	self:runAction(cc.Sequence:create(delay1, callfun1, delay2, callfun2, delay3, callfun3, delay4, callfun4))
end
function ImperialScene:onGetOpenLeftSceneMsg(  )
	-- 重新设置边界
	self:configHFViewPort()
	local scale = 0.6
	if CCCommonUtilsForLua:call("isIosAndroidPad") == true then
		scale = 1
	end
	-- 移动
	self:call("onMoveToPos", 100, 1332.9, 2, 4, scale, true)
	local delay1 = cc.DelayTime:create(4)
	local fun2 = function (  )
		-- 移动
		self:call("onMoveToPos", -1400, 2000, 2, 3, scale, true)
		SoundController:call("sharedSound"):call("playEffects", "city_train")
	end
	local callfun2 = cc.CallFunc:create(fun2)
	-- 开始runaction
	self:runAction(cc.Sequence:create(delay1, callfun2))
	-- 蒙板
	self:addTouchMask()
end

function ImperialScene:addKaiChengNpc(  )
	self:removeKaiChengNpc()
	local touchLayer = self:call("getTouchLayer")
	if nil == touchLayer then
		return 
	end
	if nil == DynamicResourceController
		or DynamicResourceController2:call("checkDynamicResource", "Npc_Citizen_face") == false
		then
		-- return
	end
	CCLoadSprite:call("loadDynamicResourceByName", "Npc_Citizen_face")
	if nil == self.kaichengnode then
		self.kaichengnode = cc.Node:create()
		touchLayer:addChild(self.kaichengnode)
		self.kaichengnode:setLocalZOrder(1000)
	end

	-- 下面的巨型
	-- cc.size(690, 120)
	-- 左上角顶点(-191, 922)

	local tmpTable = {}
	for i=1,92 do
		tmpTable[i] = i - 1
	end
	self:XiPai(tmpTable)
	for i=1,BottomKaiChengNpcCnt do
		local npc = KaiChengNpc.new(1)
		local hang, _ = math.modf(tmpTable[i] / 23)
		local lie = tmpTable[i] % 23 
		local pos = cc.p(-191 + lie * 30 + 15, 922 - hang * 30 - 15)
		local dx = math.random(1, 29)
		dx = 15 - dx
		local dy = math.random(1, 29)
		dy = 15 - dy
		pos = cc.pAdd(pos, cc.p(dx, dy))
		npc:setPosition(pos)
		npc:setLocalZOrder((ImperialData.TopSceneHeight - pos.y / 2) / 2)
		self.kaichengnode:addChild(npc)
	end

	-- 上面的巨型
	-- cc.size(140, 80)
	-- 左上角顶点(15, 1259)
	tmpTable = {}
	for i=1,28 do
		tmpTable[i] = i - 1
	end
	self:XiPai(tmpTable)
	for i=1,TopKaiChengNpcCnt do
		local npc = KaiChengNpc.new(0)
		local hang, _ = math.modf(tmpTable[i] / 7)
		local lie = tmpTable[i] % 7 
		local pos = cc.p(15 + lie * 20 + 10, 1259 - hang * 20 - 10)
		local dx = math.random(1, 19)
		dx = 10 - dx
		local dy = math.random(1, 19)
		dy = 10 - dy
		pos = cc.pAdd(pos, cc.p(dx, dy))
		npc:setPosition(pos)
		npc:setLocalZOrder((ImperialData.TopSceneHeight - pos.y / 2) / 2)
		self.kaichengnode:addChild(npc)
	end
end

function ImperialScene:removeKaiChengNpc(  )
	if nil ~= self.kaichengnode then
		self.kaichengnode:removeFromParent()
		self.kaichengnode = nil
	end
end

function ImperialScene:addTouchMask( isHero )
	local layer = SceneController:call("getCurrentLayerByLevel", 8)
	local mask = cc.Layer:create()
	mask:setAnchorPoint(cc.p(0,0))
	mask:setPositionX(0)
	mask:setPositionY(0)
	layer:addChild(mask)

	local function touchHandle( eventType, x, y )
		if eventType == "began" then
			return true
		end
	end
	mask:registerScriptTouchHandler(touchHandle)
	mask:setTouchEnabled(true)
	mask:setSwallowsTouches(true)

	local function removeMask(  )
		mask:delayRemoveFromParent()
	end

	local _t = 11
	if isHero then
		_t = 3
	end
	local delay = cc.DelayTime:create(_t)
	local callfunc = cc.CallFunc:create(removeMask)
	mask:runAction(cc.Sequence:create(delay, callfunc))
end

function ImperialScene:fixBuildFenChengCartoon( )
	self.fenChengCartoonNode:removeAllChildren()
	if self.RACE_TYPE ~= 0 then
		return
	end
	if ImperialSceneLuaManager.getInstance():isShowBuildFenCheng() == true
		and nil ~= DynamicResourceController2 
		and DynamicResourceController2:call("checkDynamicResource", "fenCheng") == true
		then

		local utils = cc.FileUtils:getInstance()
		local dpath = cc.FileUtils:getInstance():getWritablePath() .. "dresource/"

		local json, atlas

		json = dpath .. "zhu_cheng_1.json"
		atlas = dpath .. "fenCheng.atlas"
		if utils:isFileExist(json) and utils:isFileExist(atlas) then
			local animationObj = IFSkeletonAnimation:call("create", json, atlas)
		    self.fenChengCartoonNode:addChild(animationObj)
		    animationObj:setToSetupPose()
		    animationObj:setAnimation(0, "animation", true)
		    animationObj:setPosition(cc.p(-120, 1190))
		end
		
		json = dpath .. "zhucheng2.json"
		atlas = dpath .. "fenCheng.atlas"
		if utils:isFileExist(json) and utils:isFileExist(atlas) then
			local animationObj = IFSkeletonAnimation:call("create", json, atlas)
		    self.fenChengCartoonNode:addChild(animationObj)
		    animationObj:setToSetupPose()
		    animationObj:setAnimation(0, "gaoji", true)
		    animationObj:setPosition(cc.p(-120, 1190))
		end

		json = dpath .. "zhucheng.json"
		atlas = dpath .. "fenCheng.atlas"
		if utils:isFileExist(json) and utils:isFileExist(atlas) then
			local animationObj = IFSkeletonAnimation:call("create", json, atlas)
		    self.fenChengCartoonNode:addChild(animationObj)
		    animationObj:setToSetupPose()
		    animationObj:setAnimation(0, "gaoji", true)
		    animationObj:setPosition(cc.p(-120, 1190))
		end
	end
end

function ImperialScene:XiPai( t )
	if type(t) ~= "table" then
		return false 
	end

	local cnt = #t
	for i=1,cnt do
		local tidx = math.random(1, cnt)
		local tmp = t[i]
		t[i] = t[tidx]
		t[tidx] = tmp
	end

	return true
end

function ImperialScene:ShowUserLockedView()
	local layer = UiCompoentControoller.getCompoentLayer()
	if layer then
		layer:ShowUserLockedView()
	end
end

function ImperialScene:tryAddNodeOnupBuild( buildId,tNode,nodeTag,offx,offy,pa_level )
	local touchLayer = self:call("getTouchLayer")
	if nil == touchLayer then
		return
	end

	touchLayer:removeChildByTag(nodeTag)

	local buildNode = self:call("getNodeById",buildId)
	if nil == buildNode then
		return
	end

	if pa_level then
		for i=1,pa_level do
			buildNode = buildNode:getParent(  )
		end

	end

	local posX = buildNode:getPositionX()
	local posY = buildNode:getPositionY()

	offx = offx or 140
	offy = offy or 200


	tNode:setTag(nodeTag)
	tNode:setPosition(cc.p(posX+offx, posY+offy))
	tNode:setLocalZOrder(2000)
	touchLayer:addChild(tNode)

	return buildNode;
end

function ImperialScene:tryAddNodeOnupBuildByPos( mapPos,tNode,nodeTag )
	local touchLayer = self:call("getTouchLayer")
	if nil == touchLayer then
		return
	end

	touchLayer:removeChildByTag(nodeTag)

	local posX = mapPos.x
	local posY = mapPos.y


	tNode:setTag(nodeTag)
	tNode:setPosition(cc.p(posX, posY))
	touchLayer:addChild(tNode)
end

function ImperialScene:ShowLongYu( )
	self:getScheduler():unscheduleScriptEntry(self.m_entryId)
	local touchLayer = self:call("getTouchLayer")
	if nil == touchLayer then
		return
	end
	touchLayer:removeChildByTag(123567)

	local knightbdNode = self:call("getNodeById",431000)
	if nil == knightbdNode then
		return
	end
	local posX = knightbdNode:getPositionX()
	local posY = knightbdNode:getPositionY()
	local offx = 140
	local offy = 200
	if self.RACE_TYPE==3 then
		offx = 200
		offy = 200
	elseif self.RACE_TYPE == 4 then	--阿拉伯文明
		offx = 100
		offy = 230
	end

	local longyuNode = cc.Node:create()
	longyuNode:setTag(123567)
	longyuNode:setPosition(ccp(posX+offx, posY+offy))
	longyuNode:setLocalZOrder(2000)
	touchLayer:addChild(longyuNode)

	local curInfo = KnightTitleController:call("getCurrentOnInfo")
	if (curInfo) then
		local mateVec = curInfo:getProperty("mateVec")
		local dura = 1.0
		for i = 1, #mateVec do
			if i > 4 then
				break
			end
			local iconStr = CCCommonUtilsForLua:call("getPropById", tostring(mateVec[i]), "icon")
			iconStr = iconStr .. "_a" .. ".png"
			local icon = CCLoadSprite:call("createSprite", iconStr, CCLoadSpriteType_GOODS)
			local node1 = cc.Node:create()
			longyuNode:addChild(node1)

			for j=1,2 do
				local particle = ParticleController:call("createParticle", "longyunshi_"..tostring(j)) --Collection_expF_ 
				if j == 2 then
	                particle:setPositionType(kCCPositionTypeFree)
	            else
	                particle:setPositionType(kCCPositionTypeRelative)
	            end
				node1:addChild(particle)
			end

			node1:addChild(icon)

			local posTab = {ccp(0, -80), ccp(160, 0), ccp(0, 80), ccp(-160, 0)}
			if i==2 then
				posTab = {ccp(-160, 0), ccp(0, -80), ccp(160, 0), ccp(0, 80)}
			elseif i == 3 then
				posTab = {ccp(0, 80), ccp(-160, 0), ccp(0, -80), ccp(160, 0)}
			elseif i == 4 then
				posTab = {ccp(160, 0), ccp(0, 80), ccp(-160, 0), ccp(0, -80)}
			end
			local act1 = cc.MoveTo:create(dura, posTab[1])
			local act2 = cc.MoveTo:create(dura, posTab[2])
		    local act3 = cc.MoveTo:create(dura, posTab[3])
		    local act4 = cc.MoveTo:create(dura, posTab[4])
		    local sequene = cc.Sequence:create(act1, act2, act3, act4)
		    node1:runAction(cc.RepeatForever:create(sequene))
		end
	end
end

function ImperialScene:createCityCartoon()
	local touchLayer = self:call("getTouchLayer")
	if not touchLayer then
		return
	end

	local view = Drequire("game.city.CityCartoonAniLayer"):create(touchLayer:getContentSize())
	if not view then
		return
	end

	local nTag = 19816

	if touchLayer:getChildByTag(nTag) then
		touchLayer:removeChildByTag(nTag)
	end
	touchLayer:addChild(view, 2110)
	view:setTag(nTag)
	self.cityCartoonNodeTag = nTag
end

function ImperialScene:createCityTouchCartoon()
	local touchLayer = self:call("getTouchLayer")
	if not touchLayer then return end

	local funLayer = touchLayer:getChildByName("m_funLayer")
	
	local cartoonLayer = require("game.city.CityCartoonTouchLayer"):create(touchLayer:getContentSize())
	if not cartoonLayer then return end

	local nTag = 16878

	if funLayer then 
		funLayer:removeChildByTag(nTag)
		funLayer:addChild(cartoonLayer, -1)
		cartoonLayer:setTag(nTag)
	 end
end

function ImperialScene:refreshBankFinanceTips()
	onEnterLuaHandler["438000"](self)
end

function ImperialScene:showForcedView()
	local ctr = require("game.activity.firstPop.firstForcedController").getInstance()
	ctr:checkForcedView()
end

function ImperialScene:getSignLayer(  )
	local touchLayer = self:call("getTouchLayer")
	if not touchLayer then
		return
	end


	local signLayer = table.find(touchLayer:getChildren(  ),function ( cur )
		return cur.getLocalZOrder and cur:getLocalZOrder() == 2050
	end)
	return signLayer
end

function ImperialScene:createEventCenter()
	if not CCCommonUtilsForLua:isFunOpenByKey("contest_center") then 
		return
	end

	local touchLayer = self:call("getTouchLayer")
	if not touchLayer then
		return
	end

	local EVENTCENTER_TAG = 99999999
	if not touchLayer:getChildByTag(EVENTCENTER_TAG) then
		local eventCenter = Drequire("game.EventCenter.EventCenter"):create(self.RACE_TYPE)
		if eventCenter then
			touchLayer:addChild(eventCenter)
			eventCenter:setTag(EVENTCENTER_TAG)		
		end
	end
end
