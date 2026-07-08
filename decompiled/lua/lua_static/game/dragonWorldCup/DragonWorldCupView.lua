local DragonWorldCupView = class("DragonWorldCupView",
	function()
		return PopupBaseView:create()
	end
)
DragonWorldCupView.__index = DragonWorldCupView

local dragonWorldCupManager = require("game.dragonWorldCup.DragonWorldCupManager")
local EXCHANGE_ID = "765466"

function DragonWorldCupView:create()
	local view = DragonWorldCupView.new()
	Drequire("game.dragonWorldCup.DragonWorldCupView_ui"):create(view, 0)
	if view:initView() then
		return view
	end
end

function DragonWorldCupView:initView()
	if self:init(true, 0) then
		self:setHDPanelFlag(true)

		self.isBan = false
		self.chooseJobIdx = 0
		self.requestTime = 0
		if (CCLoadSprite:call("loadDynamicResourceByName", "worldCup_rule_face")) then
			local newBg = CCLoadSprite:call("createSprite", "world_cup_main_bg.png")
			local size = self.ui.m_dragonBg:getContentSize()
			local clipNode = CCClipNode:call("create", size.width, size.height)
			clipNode:setAnchorPoint(ccp(0, 0))
			clipNode:setPosition(0, 0)
			self.ui.m_dragonBg:addChild(clipNode)
			clipNode:addChild(newBg)
			newBg:setPosition(size.width / 2, size.height / 2)
		end

		if (DynamicResourceController2:call("checkDynamicResource", "dragonGlobal") and CCLoadSprite:call("loadDynamicResourceByName", "dragonGlobal")) then 
			local sf = CCLoadSprite:call("getSF", "dragonWorldCupDesktop.png")
			if sf then self.ui.m_fixbg:setSpriteFrame(sf) end
		end
		
		local serverType = GlobalData:call("shared"):getProperty("serverType")
		-- CCCommonUtilsForLua:setButtonTitle(self.ui.m_signUpBtn, getLang("9201245"))
		CCCommonUtilsForLua:setButtonTitle(self.ui.m_selectTimeBtn, getLang("5200029"))
		CCCommonUtilsForLua:setButtonTitle(self.ui.m_engageInfoBtn, getLang("140021"))

		if serverType == ServerType.SERVER_DRAGON_BATTLE_GLOBAL then
			CCCommonUtilsForLua:setButtonTitle(self.ui.m_enterBattleBtn, getLang("140061"))
		else
			CCCommonUtilsForLua:setButtonTitle(self.ui.m_enterBattleBtn, getLang("140013"))
		end
		
		CCCommonUtilsForLua:setButtonTitle(self.ui.m_helpBtn, getLang("132483"))
		CCCommonUtilsForLua:setButtonTitle(self.ui.m_historyBtn, getLang("140007"))
		CCCommonUtilsForLua:setButtonTitle(self.ui.m_manageBtn, getLang("140043"))

		local addHeight = self:call("getExtendHeight")
		MyPrint("addHeight", addHeight)
		if CCCommonUtilsForLua:isIosAndroidPad() then
			self.ui.m_topNode:setScale(2.4)
			self.ui.m_topNode:setPositionY(self.ui.m_topNode:getPositionY() + 80)
			self.ui.m_titleNode:setPositionY(self.ui.m_titleNode:getPositionY() - 25)
			self.ui.m_bottomNode:setScale(2.4)
			self.ui.m_detailsNode:setPositionY(self.ui.m_detailsNode:getPositionY() + 80)
			self.ui.m_hdbg:setVisible(false)
			self.ui.m_selectInfoNode:setPositionY(self.ui.m_selectInfoNode:getPositionY() - 20)
			self.ui.m_infoNode:setPositionY(self.ui.m_infoNode:getPositionY() - 40)
			self.ui.m_zoneNode:setPositionY(self.ui.m_zoneNode:getPositionY() - 64)
		else
			--self.ui.m_detailsNode:setPositionY(self.ui.m_detailsNode:getPositionY() - 80)
		end
		self.ui.m_missLabel:setDimensions(470, 0)

		self:hideAllStageView()
		-- self:addCrad()		
		--请求数据
		--dragonWorldCupManager.requestActivityData()
		--self:getDataBack()
		--加载动画
		--self:addLoadingAni()
		self:addWorldCupRedPot()
		self:addBPView()

		return true
	end

	return false
end

function DragonWorldCupView:addWorldCupRedPot()
    dragonWorldCupManager.addWorldCupRedPot(self.ui.m_signUpBtn, ccp(240, 64), 3)
	dragonWorldCupManager.addWorldCupRedPot(self.ui.m_selectTimeBtn, ccp(240, 64), 4)
	dragonWorldCupManager.addWorldCupRedPot(self.ui.m_btnShowChoose, ccp(210, 30), 5)
	dragonWorldCupManager.addWorldCupRedPot(self.ui.m_enterBattleBtn, ccp(240, 64), 6)
end

function DragonWorldCupView:addBPView()
    CCLoadSprite:call("loadDynamicResourceByName", "worldCup_face")
	CCLoadSprite:call("loadDynamicResourceByName", "DragonBattleSeasonEight_face")
    self.bpCtl = require("game.dragonWorldCup.S4.BattlePass.S4BPController").getInstance()
    local sprBP = CCLoadSprite:call("createSprite","wcs4_bp_icon.png")
    local btnSize = self.ui.m_btnBP:getContentSize()
    sprBP:setPosition(ccp(btnSize.width/2,btnSize.height/2))
    self.ui.m_btnBP:addChild(sprBP)
    self.ui.m_btnBP:setVisible(self.bpCtl:checkIsOpen())
end

function DragonWorldCupView:onClickBP()
	self.bpCtl:gotoBPView()
end

function DragonWorldCupView:addCrad()
	local cardNode = Drequire("game.dragonWorldCup.DragonWorldCupCardNode"):create()
	if cardNode then
		self.ui.m_cardNode:addChild(cardNode)
	end
end

function DragonWorldCupView:getTestData()
	local now = LuaController:call("getTimeStamp")
	self.worldCupInfo = dragonWorldCupManager.getWorldCupData()
	self.worldCupInfo.mainStage = 2
	self.worldCupInfo.subStage = 2
	self.worldCupInfo.applyState = true
	self.worldCupInfo.chooseTimeState = false
	self.worldCupInfo.applyStartTime = now + 1800
	self.worldCupInfo.applyEndTime = now + 3600
	self.worldCupInfo.applyPower = 10000000
	self.worldCupInfo.matchStartTime = now + 3600
	self.worldCupInfo.managerTime = 60
	self.worldCupInfo.battleBeginTime = now + 20
	self.worldCupInfo.battleEndTime = now + 40
	self.worldCupInfo.miss = false
	self.worldCupInfo.showNoJoinTag = false
end

function DragonWorldCupView:addLoadingAni()
	self:removeLoadingAni()

	self.m_loadingIcon = CCLoadSprite:call("createSprite", "loading_1.png")
	self.m_loadingIcon:setAnchorPoint(ccp(0.5, 0.5))

	local cSize = self.ui.m_listNode:getContentSize()
	self.m_loadingIcon:setPosition(ccp(cSize.width / 2, cSize.height / 2))

	local rotateAction = cc.RotateTo:create(0.5, 720)
	local rotateForever = cc.RepeatForever:create(rotateAction)
	self.m_loadingIcon:runAction(rotateForever)
	self.ui.m_listNode:addChild(self.m_loadingIcon, 1000000)
	self.ui.m_listNode:setVisible(true)
end

function DragonWorldCupView:removeLoadingAni()
	if (self.m_loadingIcon) then
		self.ui.m_listNode:removeChild(self.m_loadingIcon)
		self.m_loadingIcon = nil
	end
end

function DragonWorldCupView:getDataBack()
	MyPrint("DragonWorldCupView:getDataBack")
	self.worldCupInfo = dragonWorldCupManager.getWorldCupData()
	self:refreshView()
end

function DragonWorldCupView:signupSuccess()
	self:removeLoadingAni()
	self.worldCupInfo = dragonWorldCupManager.getWorldCupData()
	self:refreshView()
end

function DragonWorldCupView:refreshView()
	if self.worldCupInfo == nil then return end

	self:unscheduleUpdate()
	self:scheduleUpdate()
	self:removeLoadingAni()

	--test
	-- self.worldCupInfo.mainStage = 1
	-- self.worldCupInfo.subStage = 1
	-- self.worldCupInfo.miss = false
	-- self.worldCupInfo.showNoJoinTag = false
	-- self.worldCupInfo.applyState = true
	-- self.worldCupInfo.chooseTimeState = true

	local zone = self.worldCupInfo.zone
	local zoneName = dragonWorldCupManager.getZoneName(zone)
	self.ui.m_zoneLabel:setString(getLang(zoneName))

	if self.worldCupInfo.seasonOver then
		self:showSeasonOverView()
	-- elseif self.worldCupInfo.missZone then
	-- 	self:showMissZoneView()
	elseif self.worldCupInfo.showNoJoinTag then
		self:showNoSignUpStageView()	
	--轮空
	elseif self.worldCupInfo.miss then
		self:showMissStageView()
	elseif self.worldCupInfo.mainStage == DRAGON_WORLDCUP_SIGNUP_STAGE then
		self:showSignUpStageView()
	elseif self.worldCupInfo.mainStage == DRAGON_WORLDCUP_GROUP_STAGE then
		self:showGroupStageView()
	elseif self.worldCupInfo.mainStage == DRAGON_WORLDCUP_GROUPEND_STAGE then
		self:showGroupEndStageView()
	elseif self.worldCupInfo.mainStage == DRAGON_WORLDCUP_KNOCKSIGN_STAGE then
		self:showKnockSignStageView()
	elseif self.worldCupInfo.mainStage == DRAGON_WORLDCUP_KNOCK_STAGE then -- 淘汰赛
		self:showGroupStageView()
	elseif self.worldCupInfo.mainStage == DRAGON_WORLDCUP_PLAYOFF_STAGE then -- 决赛
		self:showGroupStageView()
	end
	self:onEnterFrame()
	self:refreshGotoBtn()
end

function  DragonWorldCupView:refreshGotoBtn()
	local exchangeData = LiBaoController.getInstance():getGoldExchangeItemById(EXCHANGE_ID)
	if exchangeData then
		self.ui.m_gotoNode:setVisible(true)
	else
		self.ui.m_gotoNode:setVisible(false)
	end
end

function DragonWorldCupView:onEnterFrame(dt)
	dragonWorldCupManager.updateWorldCupRedPot({3,4,5,6})

	if self.worldCupInfo == nil then return end
	--轮空不刷新状态
	if self.worldCupInfo.miss == true then return end
	--赛季结束
	if self.worldCupInfo.seasonOver == true then return end
	--没报名
	if self.worldCupInfo.showNoJoinTag == true then return end

	local now = LuaController:call("getTimeStamp")
	-- 没报名的时候到小组赛阶段都能报名
	if self.worldCupInfo.mainStage == DRAGON_WORLDCUP_SIGNUP_STAGE 
	or self:isNotSign() then
		local applyStartTime = self.worldCupInfo.applyStartTime
		local applyEndTime = self.worldCupInfo.applyEndTime
		-- if applyStartTime > now then
		-- 	local remainTime = applyStartTime - now
		-- 	self.ui.m_signUpTimeLabel2:setString(getLang("140162", format_time(remainTime)))
		-- 	self.ui.m_signUpBtn:setEnabled(false)
		-- else
		if applyEndTime >= now then
			local remainTime = applyEndTime - now
			self.ui.m_signUpTimeNumLabel:setString(format_time(remainTime))
			self.ui.m_signUpTimeLabel:setString(getLang("9201244"))
			self.ui.m_signUpBtn:setEnabled(true)
		else
			if self:isNotSign() then
				self.ui.m_signUpBtn:setEnabled(true)
			else
				self.ui.m_signUpBtn:setEnabled(false)
			end
		end

		self.ui.m_tileLabel:setString(getLang("9201242"))
		
	elseif (self.worldCupInfo.mainStage == DRAGON_WORLDCUP_GROUP_STAGE 
	or self.worldCupInfo.mainStage == DRAGON_WORLDCUP_KNOCK_STAGE
	or self.worldCupInfo.mainStage == DRAGON_WORLDCUP_PLAYOFF_STAGE)
	and not self:isNotSign() then
		if self.worldCupInfo.restState then
			local remainTime = self.worldCupInfo.turnEndTime - now
			if remainTime > 0 then
				self.ui.m_missLabel:setString(getLang("5200139", format_time(remainTime)))
			else
				self.worldCupInfo.restState = false
				if self.requestTime < 5 then
					self.requestTime = self.requestTime + 1
					dragonWorldCupManager.requestActivityData()
				end
			end
		elseif self.worldCupInfo.subStage == DRAGON_WORLDCUP_READY_SUBSTAGE then
			--local managerRemainTime = self.worldCupInfo.battleManagerEndTime - now
			local matchRemainTime = self.worldCupInfo.matchStartTime - now
			self.ui.m_matchTimeLabel:setString(format_time(matchRemainTime))
			--是否可以选择时间
			if matchRemainTime > 0 then
				self.ui.m_selectTimeBtn:setVisible(true)
			elseif matchRemainTime == 0 then
				if self.requestTime < 5 then
					self.requestTime = self.requestTime + 1
					dragonWorldCupManager.requestActivityData()
				end
			else
				--self.ui.m_selectTimeBtn:setVisible(false)
				self.ui.m_matchTimeLabel:setString("")
				self.ui.m_matchBg:setVisible(false)
			end
		elseif self.worldCupInfo.subStage == DRAGON_WORLDCUP_MATCH_SUBSTAGE 
		or self.worldCupInfo.subStage == DRAGON_WORLDCUP_CHOOSE_SUBSTAGE
		or self.worldCupInfo.subStage == DRAGON_WORLDCUP_BATTLE_SUBSTAGE 
		or self.worldCupInfo.subStage == DRAGON_WORLDCUP_REWARD_SUBSTAGE
		or self.worldCupInfo.subStage == DRAGON_WORLDCUP_WAIT_SUBSTAGE then
			local battleBeginTime = self.worldCupInfo.battleBeginTime
			local battleEndTime = self.worldCupInfo.battleEndTime
			if (battleBeginTime > 0  and now < battleBeginTime)then
				-- self.ui.m_signUpTimeLabel:setString(getLang("5200103"))
				-- self.ui.m_signUpTimeNumLabel:setString(format_time(battleBeginTime - now))
				self.ui.m_enterBattleBtn:setEnabled(false)
			elseif (battleEndTime > 0 and now < battleEndTime) then
				-- self.ui.m_signUpTimeLabel:setString(getLang("5200102"))
				-- self.ui.m_signUpTimeNumLabel:setString(format_time(battleEndTime - now))
				self.ui.m_enterBattleBtn:setEnabled(true)
			else
				self.ui.m_enterBattleBtn:setEnabled(false)
				-- self.worldCupInfo.restState = true
				-- self:showRestView()
				--self.ui.m_enterBattleBtn:setEnabled(true)
			end
		end

		self:setJobViewByTimeAndState()
	elseif self.worldCupInfo.mainStage == DRAGON_WORLDCUP_KNOCKSIGN_STAGE then

	end

	if self.worldCupInfo.mainStage == DRAGON_WORLDCUP_GROUP_STAGE 
	or self.worldCupInfo.mainStage == DRAGON_WORLDCUP_GROUPEND_STAGE then
		self.ui.m_tileLabel:setString(getLang("9201252"))
	elseif self.worldCupInfo.mainStage == DRAGON_WORLDCUP_KNOCKSIGN_STAGE 
	or self.worldCupInfo.mainStage == DRAGON_WORLDCUP_KNOCK_STAGE then
		self.ui.m_tileLabel:setString(getLang("9201257"))
		if self.worldCupInfo.areaIndex > 0 then
			self.ui.m_zoneLabel:setString(getLang("52133135", self.worldCupInfo.areaIndex))
			self.ui.m_btnKnockOutSign:setEnabled(false)
		end
	elseif self.worldCupInfo.mainStage == DRAGON_WORLDCUP_PLAYOFF_STAGE 
	or self.worldCupInfo.mainStage == DRAGON_WORLDCUP_SLEEP_STAGE then
		self.ui.m_tileLabel:setString(getLang("9201258"))
		if self.worldCupInfo.areaIndex > 0 then
			self.ui.m_zoneLabel:setString(getLang("52133135", self.worldCupInfo.areaIndex))
		end
	end

	self.ui.m_manageBtn:setVisible(self.worldCupInfo.applyState)

	if self.worldCupInfo.mainStage >= DRAGON_WORLDCUP_KNOCKSIGN_STAGE 
	and (atoi(self.worldCupInfo.finalRank) ~= -1 or self.worldCupInfo.zone == "-1")then
		self:showSeasonOverView()
	end
end

--隐藏所有界面状态
function DragonWorldCupView:hideAllStageView()
	self.ui.m_signUpAndBattleNode:setVisible(false)
	self.ui.m_selectNode:setVisible(false)
	self.ui.m_listNode:setVisible(false)
	self.ui.m_knockOutNode:setVisible(false)
	--self.ui.m_threeButton:setVisible(false)
end

--显示zone丢失界面
function DragonWorldCupView:showMissZoneView()
	self:hideAllStageView()
	self.ui.m_zoneBg:setVisible(false)
	self.ui.m_missNode:setVisible(true)
	self.ui.m_missLabel:setString(getLang("5200130"))
	self.ui.m_manageBtn:setVisible(false)
end

--报名界面状态
function DragonWorldCupView:showSignUpStageView()
	if self.worldCupInfo.applyState == DRAGON_WORLDCUP_NOT_SIGNUP then	
		CCCommonUtilsForLua:setButtonTitle(self.ui.m_signUpBtn, getLang("9201245"))
	else
		CCCommonUtilsForLua:setButtonTitle(self.ui.m_signUpBtn, getLang("9201282"))
	end

	self.ui.m_signUpAndBattleNode:setVisible(true)
	self.ui.m_signUpNode:setVisible(true)
	self.ui.m_selectNode:setVisible(false)
	self.ui.m_battleNode:setVisible(false)
	--self.ui.m_textLabel:setString(getLang("5200016"))
	self.ui.m_eventLabel:setString(getLang("5200017"))
end

--轮空界面
function DragonWorldCupView:showMissStageView()
	self:hideAllStageView()
	self.ui.m_missNode:setVisible(true)
	self.ui.m_missLabel:setString(getLang("140137"))
end

--报名结束未报名界面
function DragonWorldCupView:showNoSignUpStageView()
	-- body
	self:hideAllStageView()
	self.ui.m_missNode:setVisible(true)
	self.ui.m_missLabel:setString(getLang("140138"))
	self.ui.m_manageBtn:setVisible(false)
end

-- 小组赛结束
function DragonWorldCupView:showGroupEndStageView()
	self:hideAllStageView()
	self.ui.m_missNode:setVisible(true)
	self.ui.m_missLabel:setString(getLang("52133162"))
	self.ui.m_manageBtn:setVisible(false)
end

-- 淘汰赛抽签
function DragonWorldCupView:showKnockSignStageView()
	self:hideAllStageView()
	self.ui.m_knockOutNode:setVisible(true)
	self.ui.m_knockOutSignLbl:setString(getLang("52133133"))
	self.ui.m_helpBtn:setVisible(false)
	self.ui.m_btnKnockOut:setVisible(true)
	self.ui.m_btnKnockOut:setEnabled(false)
end

--休息界面
function DragonWorldCupView:showRestView()
	self:hideAllStageView()
	self.ui.m_missNode:setVisible(true)
end

--赛季结束页面
function DragonWorldCupView:showSeasonOverView()
	self.ui.m_knockOutNode:setVisible(false)
	self.ui.m_signUpAndBattleNode:setVisible(false)
	self.ui.m_selectTimeNode:setVisible(false)
	self.ui.m_selectNode:setVisible(false)
	self.ui.m_matchLabelNew1:setString("")
	self.ui.m_matchLabelNew2:setString("")
	self.ui.m_matchLabelNew3:setString("")
	self.ui.m_nodeJob:setVisible(false)

	self.ui.m_missNode:setVisible(true)
	self.ui.m_missLabel:setString(getLang("52133145"))
	self.ui.m_missLabel:setPositionY(-340)
	self.ui.m_missLabel2:setString(dragonWorldCupManager.getFinalRankDes(self.worldCupInfo.finalRank))
	self.ui.m_manageBtn:setVisible(false)
	self.ui.m_battleProgress:setVisible(true)
end

--小组赛界面状态
function DragonWorldCupView:showGroupStageView()
	if self:isNotSign() then
		self:showSignUpStageView()
		return
	end
	if self.worldCupInfo.mainStage == DRAGON_WORLDCUP_KNOCK_STAGE 
	or self.worldCupInfo.mainStage == DRAGON_WORLDCUP_PLAYOFF_STAGE 
	or self.worldCupInfo.mainStage == DRAGON_WORLDCUP_SLEEP_STAGE then
		self.ui.m_helpBtn:setVisible(false)
		self.ui.m_btnKnockOut:setVisible(true)
	end
	-- body
	if self.worldCupInfo.restState then
		self:showRestView()
	elseif self.worldCupInfo.subStage == DRAGON_WORLDCUP_READY_SUBSTAGE then
		self.ui.m_signUpAndBattleNode:setVisible(false)
		self.ui.m_selectNode:setVisible(true)
		if self.worldCupInfo.chooseTimeState == DRAGON_WORLDCUP_NOT_CHOOSE then
			self.ui.m_selectTimeNode:setVisible(true)
			self.ui.m_matchNode:setVisible(false)
			CCCommonUtilsForLua:setButtonTitle(self.ui.m_selectTimeBtn, getLang("5200029"))
			self:setAllianceRankView(self.ui.m_sprTimeYes, self.ui.m_btnTimeYesChoose, 1)
		else
			self.ui.m_selectTimeNode:setVisible(false)
			self.ui.m_selectTimeBtn:retain()
			self.ui.m_selectTimeBtn:removeFromParent()
			self.ui.m_matchNode:setVisible(true)
			CCCommonUtilsForLua:setButtonTitle(self.ui.m_selectTimeBtn, getLang("52133120"))
			self.ui.m_matchNode:addChild(self.ui.m_selectTimeBtn)
			self.ui.m_selectTimeBtn:release()
		end
		self:setJobViewByState()
		-- self.ui.m_managerLabel:setString(getLang("5200104", tostring(self.worldCupInfo.managerTime)))
		self.ui.m_matchLabel:setString(getLang("5200028"))
	elseif self.worldCupInfo.subStage == DRAGON_WORLDCUP_MATCH_SUBSTAGE -- 匹配
	or self.worldCupInfo.subStage == DRAGON_WORLDCUP_CHOOSE_SUBSTAGE -- 选职业
	or self.worldCupInfo.subStage == DRAGON_WORLDCUP_BATTLE_SUBSTAGE -- 战斗
	or self.worldCupInfo.subStage == DRAGON_WORLDCUP_REWARD_SUBSTAGE -- 发奖
	or self.worldCupInfo.subStage == DRAGON_WORLDCUP_WAIT_SUBSTAGE then -- 等待开启
		self.ui.m_signUpAndBattleNode:setVisible(true)
		self.ui.m_selectNode:setVisible(false)
		self.ui.m_battleNode:setVisible(true)
		self.ui.m_signUpNode:setVisible(false)

		self.ui.m_engageInfoBtn:setEnabled(true)
		self.ui.m_enterBattleBtn:setEnabled(true)

		--self.ui.m_textLabel:setString(getLang("5200016"))
		-- self.ui.m_eventLabel:setString(getLang("5200017"))
		-- self.ui.m_signUpTimeLabel:setString(getLang("5200102"))

		self:setJobViewByState()
	end
end

--冠军赛界面状态
function DragonWorldCupView:showChampionStageView()
	local function delay()
		-- body
		PopupViewController:call("removePopupView", self)

		local lua_path = "game.dragonWorldCup.DragonWorldCupAgainstView"
		package.loaded[lua_path] = nil
		local againistView = require(lua_path):create()
		PopupViewController:addPopupInView(againistView)
	end

	local node = cc.Node:create()
	self:addChild(node)
	performWithDelay(node, delay, 0.2)
end

--决赛界面状态
function DragonWorldCupView:showPlayOffStageView()
	local function delay()
		-- body
		PopupViewController:call("removePopupView", self)

		local lua_path = "game.dragonWorldCup.DragonWorldCupPlayOffView"
		package.loaded[lua_path] = nil
		local playOffView = require(lua_path):create()
		PopupViewController:addPopupInView(playOffView)
	end

	local node = cc.Node:create()
	self:addChild(node)
	performWithDelay(node, delay, 0.2)
end

function DragonWorldCupView:scheduleUpdate()
    local function updatefunc(dt) self:onEnterFrame(dt) end 
    self.entry = cc.Director:getInstance():getScheduler():scheduleScriptFunc(updatefunc, 1.0, false)
end

function DragonWorldCupView:unscheduleUpdate()
    if self.entry then
        cc.Director:getInstance():getScheduler():unscheduleScriptEntry(self.entry)
        self.entry = nil
    end
end

function DragonWorldCupView:onEnter()
	UIComponent:call("showPopupView", 1)
	self:refreshView()
	self.ui.m_titleTxt:setString(getLang("5200016"))
	local function callback1() self:getDataBack() end
	local function callback2() self:signupSuccess() end
	local function callback3() self:refreshView() end
	local handler1 = self:registerHandler(callback1)
	local handler2 = self:registerHandler(callback2)
	local handler3 = self:registerHandler(callback3)
	CCSafeNotificationCenter:registerScriptObserver(self, handler1, "dragon.worldcup.data.back")
	CCSafeNotificationCenter:registerScriptObserver(self, handler2, "msg.worldcup.signup")
	CCSafeNotificationCenter:registerScriptObserver(self, handler3, "dragon.worldcup.signup.time.done")
	registerScriptObserver(self, self.refreshGotoBtn, "GOLDEXCHANGE_REFRESH_COMMAND")
	registerScriptObserver(self, self.onClickChooseJob, "MsgHideChooseJobNode")
	registerScriptObserver(self, self.setBanOrChooseJob, "MsgChooseJobCell")
end

function DragonWorldCupView:onExit()
	CCSafeNotificationCenter:unregisterScriptObserver(self, "dragon.worldcup.data.back")
	CCSafeNotificationCenter:unregisterScriptObserver(self, "msg.worldcup.signup")
	CCSafeNotificationCenter:unregisterScriptObserver(self, "dragon.worldcup.signup.time.done")
	self:unscheduleUpdate()
	unregisterScriptObserver(self, "GOLDEXCHANGE_REFRESH_COMMAND")
	unregisterScriptObserver(self,"MsgHideChooseJobNode")
	unregisterScriptObserver(self, "MsgChooseJobCell")
end

--报名按钮
function DragonWorldCupView:onClickSignUpBtn()
	MyPrint("DragonWorldCupView:onClickSignUp")
	if self.worldCupInfo == nil then return end
	if self.worldCupInfo.mainStage ~= DRAGON_WORLDCUP_SIGNUP_STAGE 
	and not self:isNotSign() then 
		return 
	end
	-- if self.worldCupInfo.applyState == DRAGON_WORLDCUP_SIGNUPED then return end

	local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
	if playerInfo:call("isInAlliance") then
		local allianceInfo = playerInfo:getProperty("allianceInfo")
		local rank = allianceInfo:getProperty("rank")
		if rank < 5 then
			YesNoDialog:show(getLang("52133293"))
			return
		end
	else
		YesNoDialog:show(getLang("52133293"))
		return
	end

	--todo
	--if self.worldCupInfo.canApply then 

	-- local function confirmCallback()
	-- 	--self:addLoadingAni()
	-- 	local signUpCommand = require("game.command.DragonWorldCupSignUpCmd").create()
	-- 	signUpCommand:send()
	-- end

	-- --确认报名dialog
	-- local dialog = YesNoDialog:show(getLang("5200019"), confirmCallback)
	-- dialog:call("setYesButtonTitle", getLang("5200020"))
	local view = Drequire("game.dragonWorldCup.DragonWorldCupSelectZoneView"):create()
	PopupViewController:addPopupInView(view)
	-- else
	-- 	--您的联盟不满足参与条件，需要联盟战力达到{0}
	-- 	CCCommonUtilsForLua:call("flyText", getLang("5200021", CC_CMDITOA(self.worldCupInfo.applyPower)))
	-- end
end

--选择时间按钮
function DragonWorldCupView:onClickSelectTime()
	MyPrint("DragonWorldCupView:onClickSelectTime")

	if self.worldCupInfo == nil then return end
	--if self.worldCupInfo.chooseTimeState == DRAGON_WORLDCUP_CHOOSED then return end

	local enabled = not (self.worldCupInfo.chooseTimeState == DRAGON_WORLDCUP_CHOOSED)
	--MyPrint("enabled", enabled, self.worldCupInfo.chooseTimeState)
	local lua_path = "game.dragonWorldCup.DragonWorldCupRoomListView"
	package.loaded[lua_path] = nil

	local roomListView = require(lua_path):create(nil, enabled, self.worldCupInfo.mainStage)
	PopupViewController:addPopupInView(roomListView)
end

--对阵信息按钮
function DragonWorldCupView:onClickEngage()
	local lua_path = "game.dragonWorldCup.DragonWorldCupMatchInfoView"
	package.loaded[lua_path] = nil
	local engageView = require(lua_path):create()
	PopupViewController:addPopupView(engageView)
end

--进入战场
function DragonWorldCupView:onClickEnter()
	local serverType = GlobalData:call("shared"):getProperty("serverType")
	if serverType == ServerType.SERVER_DRAGON_BATTLE_GLOBAL then
		if dragonWorldCupManager.isInBattle() then
			local function callback() dragonWorldCupManager.leaveBattle() end
			YesNoDialog:show(getLang("140157"), callback)
		else
			dragonWorldCupManager.leaveBattle()
		end
		--GameController:call("showWaitInterface1", self.ui.m_enterBattleBtn)
	else
		if self.worldCupInfo.canEnter then
			local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
			if playerInfo:call("isInAlliance") then
				local selfAllianceId = playerInfo:call("getAllianceId") 
				dragonWorldCupManager.enterDragonBattle(selfAllianceId)
			end
		else
			LuaController:flyHint("", "", getLang("5200224"))
		end
	end
end

--其他对阵按钮
function DragonWorldCupView:onClickHelp()
	local obListView = Drequire("game.dragonWorldCup.DragonWorldCupObListView"):create()
	PopupViewController:addPopupInView(obListView)
end

--帮忙按钮
function DragonWorldCupView:onTipBtnClick()
	MyPrint("DragonWorldCupView:onTipBtnClick")
	FaqHelper:call("showSingleFAQ", "45265")
end


--当前排名按钮
function DragonWorldCupView:onWarRankClick()
	local lua_path = "game.dragonWorldCup.DragonWorldCupRankView"
	package.loaded[lua_path] = nil
	local rankView = require(lua_path):create()
	PopupViewController:addPopupInView(rankView)
end

--出战管理按钮
function DragonWorldCupView:onClickManager()
	local managerViewPath = "game.dragonWorldCup.DragonWorldCupManagerView"
	package.loaded[managerViewPath] = nil
	local canNot = dragonWorldCupManager.canNotModifyBattleList()
	local view = require(managerViewPath):create(canNot)
	PopupViewController:addPopupInView(view)
end

-- 抽签按钮
function DragonWorldCupView:onClickKnockOutSign()
	if dragonWorldCupManager.getSelfRank() < 5 then
		LuaController:flyHint("", "", getLang("10200383"))
		return
	end
	local view = Drequire("game.dragonWorldCup.S4.Against.S4LotView"):create()
	if view then 
		PopupViewController:addPopupView(view) 
	end
end

--奖励展示
function DragonWorldCupView:onBoxButtonClick()
	local view = Drequire("game.dragonWorldCup.DwcRewardView"):create()
	PopupViewController:addPopupInView(view)
end

function DragonWorldCupView:onGotoButtonClick()
	CCCommonUtilsForLua.jumpToTarget( 116, EXCHANGE_ID )
end

function DragonWorldCupView:onHistoryClick()
	local view = Drequire("game.dragonWorldCup.S4.Against.S4HistoryRecordView"):create()
	PopupViewController:addPopupView(view)
end

-- 职业
function DragonWorldCupView:onClickShowChoose()
	self.ui.m_btnShowChoose:setVisible(false)
	self.ui.m_nodeChoose:setVisible(true)
end

function DragonWorldCupView:onClickChooseJob()
	self.ui.m_nodeJobChoose:setVisible(not self.ui.m_nodeJobChoose:isVisible())
	if self.ui.m_nodeJobChoose:isVisible() == true then
		self:refreshJowChooseView()
	end
end

function DragonWorldCupView:onClickHideChoose()
	self.ui.m_btnShowChoose:setVisible(true)
	self.ui.m_nodeChoose:setVisible(false)
end

function DragonWorldCupView:setBanOrChooseJob(dict)
	local tbl = dictToLuaTable(dict)
    local idx = atoi(tbl.idx)
	self.chooseJobIdx = idx
	self.ui.m_lblDes4:setString(getLang(dragonWorldCupManager.getJobDes(idx)))
	self:setChooseDetail()
end

function DragonWorldCupView:onClickSureChoose()
	if self.isBan then -- 禁职业
		if self.chooseJobIdx > 0 then
			local function confirmFunc()        
				utils.requestServer('worldcup.banProfession', 
				{
					{"profession",CCInteger:create(self.chooseJobIdx)}
				}, nil, function ( tbl )
					-- dump(tbl, "worldcup.banProfessionn", 10)
					self.worldCupInfo.chooseBan = true 
					self.worldCupInfo.banProfession = atoi(tbl.code) 
					self.worldCupInfo.opName = GlobalDataCtr.getPlayerName()
					self:setJobViewByState()
					self:refreshJowChooseView()
				end )  
			end
			YesNoDialog:call("show", getLang("52133128", getLang(dragonWorldCupManager.getJobDes(self.chooseJobIdx))), cc.CallFunc:create(confirmFunc))
		end
	else
		if self.chooseJobIdx > 0 then
			local txt = getLang("52133132", getLang(dragonWorldCupManager.getJobDes(self.chooseJobIdx)))
			local dialog = Drequire('game.CommonPopup.YesNoDialog2')
			local view = dialog.create(getLang("107527"), txt, function ( )
				utils.requestServer('worldcup.chooseProfession', 
				{
					{"profession",CCInteger:create(self.chooseJobIdx)}
				}, nil, function ( tbl )
					-- dump(tbl, "worldcup.chooseProfession", 10)
					self.worldCupInfo.chooseProfession = true
					self.worldCupInfo.profession = atoi(tbl.code) 
					self:setJobViewByState()
					self:refreshJowChooseView()
				end ) 
			end, {oneBtnOK = true})
			view:setColorTxt({txt=txt,lens=480})
			PopupViewController:addPopupView(view)
		end
	end
end

function DragonWorldCupView:onBtnJobInfo()
	local params = {}
	params.title = getLang("140236")
	params.info = getLang("52133121") 
	local view = Drequire("game.DressIntroduction.CommonInfoViewNew"):create(params)
	PopupViewController:addPopupView(view)
end

function DragonWorldCupView:onClickJobYesChoose()
	self.ui.m_sprJobYes:setVisible(not self.worldCupInfo.allowR4Ban)
	utils.requestServer('worldcup.R4ChooseBan', 
	{
	   {"state",CCBool:create(not self.worldCupInfo.allowR4Ban)}
	}, nil, function ( tbl )
		-- dump(tbl, "worldcup.R4ChooseBan", 10)
		self.worldCupInfo.allowR4Ban = (tbl.state and tbl.state ~= "0")
	end )
end

function DragonWorldCupView:onClickRuleDes()
	local params = {}
	params.title = getLang("140236")
	params.info = getLang("52133189") 
	local view = Drequire("game.DressIntroduction.CommonInfoViewNew"):create(params)
	PopupViewController:addPopupView(view)
end

function DragonWorldCupView:isNotSign()
	return self.worldCupInfo.canApply and self.worldCupInfo.applyState == DRAGON_WORLDCUP_NOT_SIGNUP
end

function DragonWorldCupView:onClickTimeYesChoose()
	self.ui.m_sprTimeYes:setVisible(not self.worldCupInfo.allowR4ChooseTime)
	utils.requestServer('worldcup.R4ChooseTime', 
	{
	   {"state",CCBool:create(not self.worldCupInfo.allowR4ChooseTime)}
	}, nil, function ( tbl )
		-- dump(tbl, "worldcup.R4ChooseTime", 10)
		self.worldCupInfo.allowR4ChooseTime = (tbl.state and tbl.state ~= "0")
	end )
end

function DragonWorldCupView:setAllianceRankView(sprYes, btnChoose, type)
	CCCommonUtilsForLua:call("setSpriteGray", sprYes, dragonWorldCupManager.getSelfRank() < 5)
	btnChoose:setEnabled(dragonWorldCupManager.getSelfRank() == 5)
	if type == 1 then -- 选时间
		self.ui.m_sprTimeYes:setVisible(self.worldCupInfo.allowR4ChooseTime)
	else -- 选职业
		self.ui.m_sprJobYes:setVisible(self.worldCupInfo.allowR4Ban)
	end
end

function DragonWorldCupView:setJobViewByState()
	self.ui.m_nodeJob:setVisible(true)
	self:setAllianceRankView(self.ui.m_sprJobYes, self.ui.m_btnJobYesChoose, 2)
	local idx = self.worldCupInfo.beBannedProfession == 1 and 2 or 1
	self.chooseJobIdx = idx
	
	if self.worldCupInfo.subStage == DRAGON_WORLDCUP_READY_SUBSTAGE -- 准备
	or self.worldCupInfo.subStage == DRAGON_WORLDCUP_MATCH_SUBSTAGE then -- 匹配
		if self.worldCupInfo.mainStage == DRAGON_WORLDCUP_GROUP_STAGE 
		and self.worldCupInfo.subStage == DRAGON_WORLDCUP_READY_SUBSTAGE then
			self.ui.m_nodeJob:setVisible(false)
		end
		if self.worldCupInfo.banProfession > 0 then
			idx = self.worldCupInfo.banProfession
			self.chooseJobIdx = idx
		end
		self.ui.m_lblDes3:setString(getLang("52133153"))
		self.ui.m_nodeJobYes:setVisible(true)
		self.isBan = true
		if self.worldCupInfo.chooseBan then
			self.ui.m_btnSureChoose:setEnabled(false)
			CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnSureChoose, getLang("52133118"))   
		else
			self.ui.m_btnSureChoose:setEnabled(dragonWorldCupManager.canBanChoose())
			CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnSureChoose, getLang("52133116"))   
		end
		if not self.worldCupInfo.chooseBan then
			self.ui.m_nodeJobChoose:setVisible(true)
		end
	elseif self.worldCupInfo.subStage == DRAGON_WORLDCUP_CHOOSE_SUBSTAGE -- 选职业
	or self.worldCupInfo.subStage == DRAGON_WORLDCUP_BATTLE_SUBSTAGE  then -- 比赛
		if self.worldCupInfo.profession > 0 then
			idx = self.worldCupInfo.profession
			self.chooseJobIdx = idx
		end
		self.ui.m_lblDes3:setString(getLang("52133154"))
		self.ui.m_nodeJobYes:setVisible(false)
		self.isBan = false
		if self.worldCupInfo.chooseProfession then
			self.ui.m_btnSureChoose:setEnabled(false)
			CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnSureChoose, getLang("52133119"))   
		else
			self.ui.m_btnSureChoose:setEnabled(true)
			CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnSureChoose, getLang("52133116"))   
		end

		if not self.worldCupInfo.chooseProfession then
			self.ui.m_nodeJobChoose:setVisible(true)
		end
	else
		self.ui.m_btnSureChoose:setEnabled(false)
		self.ui.m_nodeJobYes:setVisible(false)
	end
	self.ui.m_lblDes4:setString(getLang(dragonWorldCupManager.getJobDes(idx)))
	self:setChooseDetail()
end

function DragonWorldCupView:setJobViewByTimeAndState()
	self.ui.m_matchLabelNew1:setString("")
	self.ui.m_matchLabelNew2:setString("")
	self.ui.m_matchLabelNew3:setString("")
	self.ui.m_centerBg:setVisible(true)
	self.ui.m_matchLabelNew1:setPositionY(-250)
	self.ui.m_matchLabelNew2:setPositionY(-210)
	local now = LuaController:call("getTimeStamp")
	if self.worldCupInfo.subStage == DRAGON_WORLDCUP_READY_SUBSTAGE then-- 准备
		local remainTime1 = math.max(self.worldCupInfo.stateEndTime - now, 0)
		self.ui.m_matchLabelNew3:setString(getLang("52133163"))
		self.ui.m_matchLabelNew1:setString(getLang("52133157", format_time(remainTime1)))
		self.ui.m_matchLabelNew1:setPositionY(-230)
	elseif self.worldCupInfo.subStage == DRAGON_WORLDCUP_MATCH_SUBSTAGE then -- 匹配
		local remainTime1 = math.max(self.worldCupInfo.stateEndTime - now, 0)
		local remainTime2 = math.max(self.worldCupInfo.battleBeginTime - now, 0)
		self.ui.m_matchLabelNew3:setString(getLang("52133164"))
		self.ui.m_matchLabelNew1:setString(getLang("52133158", format_time(remainTime1)))
		self.ui.m_matchLabelNew2:setString(getLang("52133160", format_time(remainTime2)))
	elseif self.worldCupInfo.subStage == DRAGON_WORLDCUP_CHOOSE_SUBSTAGE then-- 选职业
		local remainTime1 = math.max(self.worldCupInfo.professionEndTime - now, 0)
		local remainTime2 = math.max(self.worldCupInfo.battleBeginTime - now, 0)
		self.ui.m_matchLabelNew3:setString(getLang("52133165"))
		self.ui.m_matchLabelNew1:setString(getLang("52133159", format_time(remainTime1)))
		self.ui.m_matchLabelNew2:setString(getLang("52133160", format_time(remainTime2)))
	elseif self.worldCupInfo.subStage == DRAGON_WORLDCUP_BATTLE_SUBSTAGE  then -- 比赛
		local remainTime1 = 0
		local str1 = ""
		local str3 = ""
		if now < self.worldCupInfo.battleBeginTime then
			remainTime1 = math.max(self.worldCupInfo.battleBeginTime - now, 0)
			str1 = getLang("52133160", format_time(remainTime1))
			str3 = getLang("52133166")
		elseif now > self.worldCupInfo.battleBeginTime 
		and now < self.worldCupInfo.battleEndTime then
			remainTime1 = math.max(self.worldCupInfo.battleEndTime - now, 0)
			str1 = getLang("52133161", format_time(remainTime1))
			str3 = getLang("52133167")
		else
			str1 = getLang("52133168")
			str3 = getLang("52133166")
		end
		self.ui.m_matchLabelNew3:setString(str3)
		self.ui.m_matchLabelNew1:setString(str1)
		self.ui.m_matchLabelNew1:setPositionY(-230)
	elseif self.worldCupInfo.subStage == DRAGON_WORLDCUP_REWARD_SUBSTAGE  then -- 发奖
		self.ui.m_matchLabelNew1:setString(getLang("52133168"))
		self.ui.m_matchLabelNew1:setPositionY(-230)
		self.ui.m_engageInfoBtn:setEnabled(false)
	elseif self.worldCupInfo.subStage == DRAGON_WORLDCUP_WAIT_SUBSTAGE  then -- 等待开启
		local remainTime1 = math.max(self.worldCupInfo.stateEndTime - now, 0)
		local str = getLang("52133156", format_time(remainTime1))
		self.ui.m_matchLabelNew1:setString(str)
		self.ui.m_matchLabelNew3:setString(getLang("52133162"))
		self.ui.m_matchLabelNew1:setPositionY(-230)
		self.ui.m_engageInfoBtn:setEnabled(false)

		-- 进决赛提示
		if self.worldCupInfo.mainStage == DRAGON_WORLDCUP_KNOCK_STAGE 
		and self.worldCupInfo.winnerEnterFinal then
			self.ui.m_matchLabelNew1:setString(getLang("52133272"))
		end
	end
end

-- 查看淘汰赛
function DragonWorldCupView:onClickKnockOut()
	require("game.dragonWorldCup.S4.DragonWorldCupS4Controller").getInstance():requestChampionInfo(1)
end

-- 刷新职业选择
function DragonWorldCupView:refreshJowChooseView()
	local profession = self.isBan and self.worldCupInfo.banProfession or self.worldCupInfo.profession
	local param = {
		size = cc.size(200,100),
		data = {},
	}
	for k=1, 4 do
		local per = {
			des=dragonWorldCupManager.getJobDes(k), 
			isChoose=(k==profession)
		}
		if not self.isBan then -- 选人时有被禁的职业
			per.isBan = (k==self.worldCupInfo.beBannedProfession)
			per.isJob = (self.worldCupInfo.chooseProfession and k==self.worldCupInfo.profession)
		else
			per.isBan = (k==self.worldCupInfo.banProfession)
		end
		param.data[k] = per
	end
	local node = self.ui.m_nodeJobChoose:getChildByTag(20210427)
	if node == nil then
		local phNode = Drequire("game.dragonWorldCup.S4.Against.S4ChooseJobNode"):create(param)
		self.ui.m_nodeJobChoose:addChild(phNode)
		phNode:setTag(20210427)
	else
		node:refreshView(param)	
	end
end

function DragonWorldCupView:setChooseDetail()
	local idx = self.worldCupInfo.banProfession
	if self.worldCupInfo.opName ~= "" and idx > 0 then
		if self.worldCupInfo.opName == "-1" then
			self.ui.m_lblDes6:setString(getLang("52133304", getLang("101207"), getLang(dragonWorldCupManager.getJobDes(idx))))
		else
			self.ui.m_lblDes6:setString(getLang("52133304", self.worldCupInfo.opName, getLang(dragonWorldCupManager.getJobDes(idx))))
		end
		if not self.worldCupInfo.chooseBan and self.worldCupInfo.subStage == DRAGON_WORLDCUP_MATCH_SUBSTAGE then
			self.ui.m_lblDes6:setString("")
		end
	else
		self.ui.m_lblDes6:setString("")
	end
end

return DragonWorldCupView
