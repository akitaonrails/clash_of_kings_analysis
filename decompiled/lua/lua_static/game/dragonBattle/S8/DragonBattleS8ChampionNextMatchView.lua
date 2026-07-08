-- s8冠军场 二级界面第三页
local DragonBattleS8ChampionNextMatchView = class("DragonBattleS8ChampionNextMatchView",
	function()
		return PopupBaseView:create()
	end
)
DragonBattleS8ChampionNextMatchView.__index = DragonBattleS8ChampionNextMatchView

function DragonBattleS8ChampionNextMatchView:create(params)
	local view = DragonBattleS8ChampionNextMatchView.new()
	Drequire("game.dragonBattle.S8.DragonBattleS8ChampionNextMatchView_ui"):create(view, 0)
	if view:initView(params) then
		return view
	else
		return nil
	end
end

function DragonBattleS8ChampionNextMatchView:initView(params)
	local touchLayer = cc.Layer:create()
	self:addChild(touchLayer)
	local function touchHandle( eventType, x, y )
		if eventType == "began" then
			return self:onTouchBegan(x, y)
		elseif eventType == "moved" then
			self:onTouchMoved(x, y)
		else
			self:onTouchEnded(x, y)
		end
	end
	touchLayer:registerScriptTouchHandler(touchHandle)
	touchLayer:setTouchEnabled(true)
	touchLayer:setSwallowsTouches(false)

	self.dbs8Ctrl = require("game.dragonBattle.S8.DragonBattleS8Controller").getInstance()
	self.page = params.page
	self.state = params.state
	self.dbs8Ctrl:setTabPoint(self.ui.m_nodePage, self.page)
	self.m_tab = 0
	self.winData = {}
	self.loseData = {}
	self.innerState = 0
	self.canFight = 0
	self:getData()
	return true
end

function DragonBattleS8ChampionNextMatchView:onEnter()
	UIComponent:call("showPopupView", 1)
	if self.entery ~= nil then
        self.entery = nil
    end      
    self.entery = tonumber(self:getScheduler():scheduleScriptFunc(function(dt) self:updateTime(dt) end, 1, false))   
end

function DragonBattleS8ChampionNextMatchView:onExit()
	if self.entery then
		self:getScheduler():unscheduleScriptEntry(self.entery)
		self.entery = nil
    end 
end

function DragonBattleS8ChampionNextMatchView:getData()
	if self.state == DragonBattleState.champion_final then -- 总决赛
		utils.requestServer('dragonBattle8.finalMatch', 
		nil, nil, function ( tbl )
			-- dump(tbl, "dragonBattle8.finalMatch", 10)
			self:setFinalMatchView(tbl)
		end)
	else
		utils.requestServer('dragonBattle8.nextMatch', 
		nil, nil, function ( tbl )
			-- dump(tbl, "dragonBattle8.nextMatch", 10)
			self:setNormalMatchView(tbl)
		end )
	end
end

function DragonBattleS8ChampionNextMatchView:setNormalMatchView(tbl)
	self.winData = tbl.winMatches or {}
	self.loseData = tbl.loseMatches or {}
	self.innerState = atoi(tbl.state)
	self.alive = atoi(tbl.alive)
	self.category = atoi(tbl.category)
	self.endTime = tonumber(tbl.endTime) or 0
	self.battleTime = tonumber(tbl.battleTime) or 0
	self.battleEndTime = tonumber(tbl.battleEndTime) or 0
	self.chooseTime = tbl.chooseTime or ""
	self.canFight = atoi(tbl.canFight)
	self.ui.m_btnSelectTime:setVisible(self.alive == 1)
	self.ui.m_btnManager:setVisible(self.alive == 1)
	self.ui.m_btnJoin:setVisible(self.alive == 1)
	
	if table.isNilOrEmpty(self.loseData) 
		and not table.isNilOrEmpty(self.winData) then
		self.ui.m_layerContent2:setVisible(true)
		self.ui:setTableViewDataSource("m_listTableView2", self.winData)
	elseif table.isNilOrEmpty(self.loseData) 
	and table.isNilOrEmpty(self.winData) then
		self.ui.m_layerContent2:setVisible(true)
		self.ui:setTableViewDataSource("m_listTableView2", {})
		self.ui.m_lblTitle3:setVisible(true)
	else
		self.ui.m_layerContent1:setVisible(true)
		self.ui.m_nodeTab:setVisible(true)
		self:setMainTabView(1)
	end
end

function DragonBattleS8ChampionNextMatchView:setFinalMatchView(tbl)
	self.ui.m_nodeFinal:setVisible(true)
	self.ui.m_effectNode:setVisible(true)
	self.alive = self:isAlive(tbl)
	self.canFight = atoi(tbl.canFight)
	self.innerState = atoi(tbl.state)
	self.version = atoi(tbl.version)
	self.endTime = tonumber(tbl.memberChangeEndTime) or 0
	self.battleTime = tonumber(tbl.fightBeginTime) or 0
	self.battleEndTime = tonumber(tbl.fightEndTime) or 0
	self.leftAllianceId = tbl.team[1].allianceId 
	self.rightAllianceId = tbl.team[2].allianceId
	self.ui.m_btnSelectTime:setVisible(false)
	self.ui.m_btnManager:setVisible(self.alive == 1)
	self.ui.m_btnJoin:setVisible(self.alive == 1)
	self.ui.m_btnJoin:setPositionX(200)
	self.ui.m_liveTime:setString(getLang("10200541", self.version))
	self.ui.m_leftRank:setString(getLang("10200542", tbl.team[1].rank or "0"))
	self.ui.m_leftName:setString(string.format( "(%s)%s", tbl.team[1].abbr or "", tbl.team[1].name or "" ))
	self.ui.m_leftKingdom:setString(string.format( "%s(#%s)", tbl.team[1].country or "", tbl.team[1].serverId or "" ))
	self.ui.m_leftScore:setString(getLang("10200599", atoi(tbl.team[1].score)))
	self.ui.m_rightRank:setString(getLang("10200542", tbl.team[2].rank or "0"))
	self.ui.m_rightName:setString(string.format( "(%s)%s", tbl.team[2].abbr or "", tbl.team[2].name or "" ))
	self.ui.m_rightKingdom:setString(string.format( "%s(#%s)", tbl.team[2].country or "", tbl.team[2].serverId or "" ))
	self.ui.m_rightScore:setString(getLang("10200599", atoi(tbl.team[2].score)))
	self.dbs8Ctrl:setAllianceFlag(tbl.team[1].icon, self.ui.m_leftFlag, 170)
	self.dbs8Ctrl:setAllianceFlag(tbl.team[2].icon, self.ui.m_rightFlag, 170)
end

function DragonBattleS8ChampionNextMatchView:isAlive(tbl)
	local isAlive = 0
	local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
	local selfAllianceId = playerInfo:call("getAllianceId")
	if selfAllianceId then
		for k, v in ipairs(tbl.team or {}) do
			if v.allianceId == selfAllianceId then
				isAlive = 1
			end
		end
	end
		
	return isAlive
end

function DragonBattleS8ChampionNextMatchView:setMainTabView(tab)
	if tab == self.m_tab then 
		return
	end
	self.m_tab = tab
	self.ui.m_btnLeft:setEnabled(self.m_tab == 2)
	self.ui.m_btnRight:setEnabled(self.m_tab == 1)

	local sourceData = self.m_tab == 1 and self.winData or self.loseData
	self.ui:setTableViewDataSource("m_listTableView1", sourceData)
end

function DragonBattleS8ChampionNextMatchView:onBtnLeft()
	self:setMainTabView(1)
end

function DragonBattleS8ChampionNextMatchView:onBtnRight()
	self:setMainTabView(2)
end

function DragonBattleS8ChampionNextMatchView:updateTime(t)
	local now = WorldController:call("getInstance"):call("getTime")
	if self.innerState == 8 then
		self.ui.m_btnManager:setEnabled(true)
		if self.state ~= DragonBattleState.champion_final then
			self.ui.m_btnSelectTime:setEnabled(true)
			local timeLeft = self.endTime - now > 0 and self.endTime - now or 0
			self.ui.m_lblDes1:setString(getLang("151678", CC_SECTOA(timeLeft/1000)))
		end
	elseif self.innerState == 9 then
		self.ui.m_btnManager:setEnabled(true)
		local timeLeft1 = self.endTime - now > 0 and self.endTime - now or 0
		self.ui.m_lblDes1:setString(getLang("10200534", CC_SECTOA(timeLeft1/1000)))
		local timeLeft2 = self.battleTime - now > 0 and self.battleTime - now or 0
		self.ui.m_lblDes2:setString(getLang("5200030", CC_SECTOA(timeLeft2/1000)))
	elseif self.innerState == 10 then
		self.ui.m_btnJoin:setEnabled(true)
		self.ui.m_btnManager:setEnabled(true)
		local timeLeft = self.battleEndTime - now > 0 and self.battleEndTime - now or 0
		self.ui.m_lblDes1:setString(getLang("10200503"))
		self.ui.m_lblDes2:setString(getLang("5200102") .. CC_SECTOA(timeLeft/1000))
		if self.state == DragonBattleState.champion_final and self.alive == 0 then
			self.ui.m_btnLiveBlue:setVisible(true)
			self.ui.m_btnLiveRed:setVisible(true)
		end
	end
end

function DragonBattleS8ChampionNextMatchView:onClickBtnBack()
	self:call("closeSelf")
end

function DragonBattleS8ChampionNextMatchView:onClickJoinBtn()
	if self.canFight == 0 then
		CCCommonUtilsForLua:call("flyHint", "", "", getLang("5200032"))
		return
	end

	--伤兵
	local serverType = GlobalData:call("shared"):getProperty("serverType")
	local totalDead = ArmyController:call("getTotalDead")
	local queueNum = QueueController:call("getQueueNumByType", QueueType.TYPE_HOSPITAL)
	if ( (serverType ~= ServerType.SERVER_DRAGON_BATTLE) and (totalDead > 0 or queueNum > 0)) then
		local function callback() DragonBattleS8ChampionNextMatchView:healSoldier() end
		local callfunc = cc.CallFunc:create(callback)
		local diaglog = YesNoDialog:call("show", getLang("140146"), callfunc)
		diaglog:call("setYesButtonTitle", getLang("138113"))
		return
	end
	self.dbs8Ctrl:enterDragonBattle(nil, false)
end

function DragonBattleS8ChampionNextMatchView:healSoldier( )
	local buildId = FunBuildController:call("getMaxLvBuildByType", FUN_BUILD_HOSPITAL)
	if buildId <= 0 then return end

	if QueueController:call("getQueueNumByType", QueueType.TYPE_HOSPITAL) > 0 then
		local buildType = math.floor(buildId / 1000)
		local qid = 0
		local qType = CCCommonUtilsForLua:call("getQueueTypeByBuildType", buildType)
		if qType ~= -1 then
			qid = QueueController:call("getMinTimeQidByType", qType)
		end

		local qInfos = GlobalData:call("shared"):getProperty("allQueuesInfo")
		local qInfo = qInfos[qid]
		if qInfo then
			local lastTime = qInfo:getProperty("finishTime") - qInfo:getProperty("startTime")
			local costGold = CCCommonUtilsForLua:call("getGoldByTime", lastTime)

			if PopupViewController:call("getCanPopPushView") then
				local function callback() DragonBattleS8ChampionNextMatchView:onCostGoldBack(qid, costGold) end
				local callfunc = cc.CallFunc:create(callback)
				YesNoDialog:call("showTime", getLang("140147"), callfunc, lastTime, getLang("104903"), false)
			else
				if costGold > 0 then
					local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
					local gold = playerInfo:getProperty("gold")
					if gold < costGold then
						YesNoDialog:call("gotoPayTips")
						return
					end
				end
				
				QueueController:call("startCCDQueue", qid, "", false, costGold "", 1)
			end

			return
		end
	else
		local buildInfo = FunBuildController:call("getFunbuildForLua", buildId)
		PopupViewController:call("removeAllPopupView")
		
		local dict = CCDictionary:create()
		dict:setObject(buildInfo, "buildInfo")
		dict:setObject(CCString:create("BuildingHospitalPopUpView"), "name")
		LuaController:call("openPopViewInLua", dict) 
	end	
end

function DragonBattleS8ChampionNextMatchView:onCostGoldBack(qid, costGold)
	if costGold > 0 then
		local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
		local gold = playerInfo:getProperty("gold")
		if gold < costGold then
			YesNoDialog:call("gotoPayTips")
			return
		end
	end

	QueueController:call("startCCDQueue", qid, "", false, costGold, "", 1)
end

function DragonBattleS8ChampionNextMatchView:onClickManagerBtn()
	if CCCommonUtilsForLua:isFunOpenByKey("dc_new_battlemanage") then
		local view = Drequire("game.dragonBattle.S10.command.DragonManageViewLua"):create({isPlayOff=false, champion=self.dbs8Ctrl.champion})
		PopupViewController:addPopupView(view)
	else
		local dict = CCDictionary:create()
		dict:setObject(CCString:create("DragonManageView"), "name")
		LuaController:call("openPopViewInLua", dict)
	end
end

function DragonBattleS8ChampionNextMatchView:onClickSelectTimeBtn()
	-- local dict = CCDictionary:create()
	-- dict:setObject(CCString:create("DragonPlayoffFightTimeView"), "name")
	-- LuaController:call("openPopViewInLua", dict)
	local view = Drequire("game.dragonBattle.DragonPlayoffFightTimeViewLua"):create()
	PopupViewController:addPopupView(view) 
end

function DragonBattleS8ChampionNextMatchView:onLiveClickBlue()
	self.dbs8Ctrl:enterDragonBattle(self.leftAllianceId, true, self.dbs8Ctrl.obSpecialItem)
end

function DragonBattleS8ChampionNextMatchView:onLiveClickRed()
	self.dbs8Ctrl:enterDragonBattle(self.rightAllianceId, true, self.dbs8Ctrl.obSpecialItem)
end

function DragonBattleS8ChampionNextMatchView:onBtnReward()
	self.dbs8Ctrl:openRoundRewardView()
end

function DragonBattleS8ChampionNextMatchView:onTouchBegan(x, y)
    self.touchx = x
    self.touchy = y
    self.touchMoved = false
	if isTouchInsideVis(self.ui.m_layerContent, x, y) then
        return true
    end
    return false
end

function DragonBattleS8ChampionNextMatchView:onTouchMoved(x, y)
	if self.touchMoved == false then
		if math.abs( self.touchx - x) > math.abs( self.touchy - y) 
		and math.abs( self.touchx - x) > 50 then
            self.touchMoved = true
        end
    end
end

function DragonBattleS8ChampionNextMatchView:onTouchEnded(x, y)
	if self.touchMoved then
		local page = self.dbs8Ctrl:getPageByMove(self.page, self.touchx - x > 0)
		self.dbs8Ctrl:getChampionViewByPage(page, self.state)
		self:call("closeSelf")
        return
    end
end

return DragonBattleS8ChampionNextMatchView
