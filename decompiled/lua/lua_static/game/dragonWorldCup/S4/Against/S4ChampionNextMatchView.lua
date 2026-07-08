-- 世界杯S4冠军场 二级界面第二页
local S4ChampionNextMatchView = class("S4ChampionNextMatchView",
	function()
		return PopupBaseView:create()
	end
)
S4ChampionNextMatchView.__index = S4ChampionNextMatchView
local dragonWorldCupManager = require("game.dragonWorldCup.DragonWorldCupManager")

function S4ChampionNextMatchView:create(params)
	local view = S4ChampionNextMatchView.new()
	Drequire("game.dragonWorldCup.S4.Against.S4ChampionNextMatchView_ui"):create(view, 0)
	if view:initView(params) then
		return view
	else
		return nil
	end
end

function S4ChampionNextMatchView:initView(params)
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

	self.dwcs4Ctrl = require("game.dragonWorldCup.S4.DragonWorldCupS4Controller").getInstance()
	self.worldCupInfo = dragonWorldCupManager.getWorldCupData()
	self.page = params.page
	self.dwcs4Ctrl:setTabPoint(self.ui.m_nodePage, self.page)
	self.m_tab = 0
	self.winData = {}
	self.loseData = {}
	self:getData()
	return true
end

function S4ChampionNextMatchView:onEnter()
	UIComponent:call("showPopupView", 1)
end

function S4ChampionNextMatchView:onExit()
	
end

function S4ChampionNextMatchView:getData()
	utils.requestServer('worldcup.areaMatchInfo', 
	nil, nil, function ( tbl )
		-- dump(tbl, "worldcup.areaMatchInfo", 10)
		if self.worldCupInfo.mainStage == DRAGON_WORLDCUP_PLAYOFF_STAGE then -- 决赛
			if not table.isNilOrEmpty(tbl) then
				self:setFinalMatchView(tbl)
			end
		else
			self:setNormalMatchView(tbl)
		end
	end)
end

function S4ChampionNextMatchView:setNormalMatchView(tbl)
	self.winData = tbl.winMatches or {}
	self.loseData = tbl.loseMatches or {}
	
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

function S4ChampionNextMatchView:setFinalMatchView(tbl)
	self.ui.m_nodeFinal:setVisible(true)
	self.ui.m_effectNode:setVisible(true)
	self.alive = self:isAlive(tbl)
	self.version = atoi(tbl.version)
	self.leftAllianceId = tbl.team[1].allianceId 
	self.rightAllianceId = tbl.team[2].allianceId
	self.ui.m_liveTime:setString(getLang("10200541", self.version))
	-- self.ui.m_leftRank:setString(getLang("10200542", tbl.team[1].rank or "0"))
	self.ui.m_leftName:setString(string.format( "K%s %s", tbl.team[1].serverId or "", tbl.team[1].abbr or "" ))
	self.ui.m_leftKingdom:setString(self:getShortName(tbl.team[1].name))
	self.ui.m_leftScore:setString(getLang("10200599", atoi(tbl.team[1].score)))
	-- self.ui.m_rightRank:setString(getLang("10200542", tbl.team[2].rank or "0"))
	self.ui.m_rightName:setString(string.format( "K%s %s", tbl.team[2].serverId or "", tbl.team[2].abbr or "" ))
	self.ui.m_rightKingdom:setString(self:getShortName(tbl.team[2].name))
	self.ui.m_rightScore:setString(getLang("10200599", atoi(tbl.team[2].score)))
	self.dwcs4Ctrl:setAllianceFlag(tbl.team[1].icon, self.ui.m_leftFlag, 170)
	self.dwcs4Ctrl:setAllianceFlag(tbl.team[2].icon, self.ui.m_rightFlag, 170)
end

function S4ChampionNextMatchView:getShortName(name)
	local s_name = ""
	if not string.isNilOrEmpty(name) then
		local len = LuaController:call("getStringLength", name)
		if len > 8 then
			s_name = CCCommonUtilsForLua:call("subStrByUtf8", name, 0, 8)
			s_name = s_name.."..."
		else
			s_name = name
		end
	end
	return s_name
end

function S4ChampionNextMatchView:isAlive(tbl)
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

function S4ChampionNextMatchView:setMainTabView(tab)
	if tab == self.m_tab then 
		return
	end
	self.m_tab = tab
	self.ui.m_btnLeft:setEnabled(self.m_tab == 2)
	self.ui.m_btnRight:setEnabled(self.m_tab == 1)

	local sourceData = self.m_tab == 1 and self.winData or self.loseData
	self.ui:setTableViewDataSource("m_listTableView1", sourceData)
end

function S4ChampionNextMatchView:onBtnLeft()
	self:setMainTabView(1)
end

function S4ChampionNextMatchView:onBtnRight()
	self:setMainTabView(2)
end

function S4ChampionNextMatchView:onClickBtnBack()
	self:call("closeSelf")
end

function S4ChampionNextMatchView:onLiveClickBlue()
	self.dwcs4Ctrl:enterDragonBattle(self.leftAllianceId, true, self.dwcs4Ctrl.obSpecialItem)
end

function S4ChampionNextMatchView:onLiveClickRed()
	self.dwcs4Ctrl:enterDragonBattle(self.rightAllianceId, true, self.dwcs4Ctrl.obSpecialItem)
end

function S4ChampionNextMatchView:onBtnReward()
	self.dwcs4Ctrl:openRoundRewardView()
end

function S4ChampionNextMatchView:onTouchBegan(x, y)
    self.touchx = x
    self.touchy = y
    self.touchMoved = false
	if isTouchInsideVis(self.ui.m_layerContent, x, y) then
        return true
    end
    return false
end

function S4ChampionNextMatchView:onTouchMoved(x, y)
	if self.touchMoved == false then
		if math.abs( self.touchx - x) > math.abs( self.touchy - y) 
		and math.abs( self.touchx - x) > 50 then
            self.touchMoved = true
        end
    end
end

function S4ChampionNextMatchView:onTouchEnded(x, y)
	if self.touchMoved then
		local page = self.dwcs4Ctrl:getPageByMove(self.page, self.touchx - x > 0)
		self.dwcs4Ctrl:getChampionViewByPage(page, self.state)
		self:call("closeSelf")
        return
    end
end

function S4ChampionNextMatchView:onClickRecordBtn()
	local view = Drequire("game.dragonWorldCup.S4.Against.S4ChampionRecordView"):create(2)
	PopupViewController:addPopupInView(view)
end

return S4ChampionNextMatchView
