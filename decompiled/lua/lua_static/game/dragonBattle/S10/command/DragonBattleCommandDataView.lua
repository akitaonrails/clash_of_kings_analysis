-- 巨龙S10 指挥界面数据

local DragonBattleCommandDataView = class("DragonBattleCommandDataView",
	function()
		return PopupBaseView:create()
	end
)

local reqInterval = 60
local rankType = {
	[2] = "all_player_kill",
	[3] = "building_kill",
	[4] = "building_AtkWin",
	[5] = "building_DefWin",
}

function DragonBattleCommandDataView:create(params)
	local view = DragonBattleCommandDataView.new()
	Drequire("game.dragonBattle.S10.command.DragonBattleCommandDataView_ui"):create(view, 1)
	if view:initView(params) then
		return view
	end
end

function DragonBattleCommandDataView:initView(params)
	CCLoadSprite:call("loadDynamicResourceByName", "DragonBattleS10_face")

	self:setHDPanelFlag(true)
	if CCCommonUtilsForLua:isIosAndroidPad() then
		self.ui.nodeccb:setScale(2.0)
	end

	local touchLayer = cc.Layer:create()
	self:addChild(touchLayer)
	self.params = params
	self.isOb = GlobalData:call("shared"):getProperty("obing")
	self.obAId1 = GlobalData:call("shared"):getProperty("obAId1") --blue -- 140063 守序
	self.obAId2 = GlobalData:call("shared"):getProperty("obAId2")
	self.chooseBlue = false
	self.ui.m_lblFaction:setString(getLang("140064"))
	self:setButtonBgState(self.ui.m_btnOB)

	local function TouchEvent(eventType, x, y)
        if eventType == "began" then
            return self:onTouchBegan(x, y)
        elseif eventType == "moved" then
            return self:onTouchMoved(x, y)
        else
            return self:onTouchEnded(x, y)
        end
    end
    self.ui.m_touchNode:setTouchEnabled(true)
    self.ui.m_touchNode:registerScriptTouchHandler(TouchEvent)
    self.ui.m_touchNode:setSwallowsTouches(true)

	self.dbs10Ctrl = require("game.dragonBattle.S10.DragonBattleS10Controller").getInstance()
	self:initTab1Config()
	self.tab = 0
	self:clickTab(1)

	return true
end

function DragonBattleCommandDataView:clickTab(tag)
	if tag == self.tab then
		return
	end
	
	self:refreshViewByTab(tag)
	self.tab = tag

	if tag == 1 then
		self:setTab1Data()
	else
		self:setOtherData(tag)
	end
end

function DragonBattleCommandDataView:onClickBtnTab(pSender, event)
	local tag = pSender:getTag()
	self:clickTab(tag)
end

function DragonBattleCommandDataView:setTab1Data()
	self:reqTab1Data()
end

function DragonBattleCommandDataView:reqTab1Data()
	require("game.dragonWorldCup.DragonWorldCupManager").reqComparisonData()
end

function DragonBattleCommandDataView:updateTab1()
	if self.tab == 1 then
		self:reqTab1Data()
	end
end

function DragonBattleCommandDataView:initTab1Config()
	local tempT = dictToLuaTable(LocalController:call("DBXMLManager"):call("getGroupByKey", "wa_data"))
	self.tab1Config = {}
	for k, v in ipairs4ScatteredT(tempT) do
		self.tab1Config[#self.tab1Config + 1] = v
	end

	local function sort(pre, next)
		if atoi(pre.sort) < atoi(next.sort) then
			return true
		end
		return false
	end
	table.sort(self.tab1Config, sort)
end

function DragonBattleCommandDataView:refreshTab1View(params)
	local tbl = dictToLuaTable(params)
	if not tbl.vs and self.tab ~= 1 then return end 
	for k, v in ipairs(tbl.vs or {}) do
		local abbr = v.abbr or "no data"
		local kingdom = v.kingdom or "no data"
		local teamName = abbr .. "(#" .. kingdom .. ")"
		if self.ui["m_camp" .. k] then
			self.ui["m_camp" .. k]:setString(teamName)
		end
	end

	for key, value in ipairs(self.tab1Config) do
		for k, v in ipairs(tbl.vs or {}) do
			for _, v2 in ipairs(v.comparison) do
				if value.id == v2.t then
					if not value.num then
						value.num = {}
					end
					value.num[k] = v2.v
				end
			end
		end
		value.type = atoi(value.type)
		value.cellType = 1
	end

	self.ui:setTableViewDataSource("m_listTableView", self.tab1Config)
	
end

function DragonBattleCommandDataView:setOtherData(tab)
	self.rankTypeStr = rankType[tab] 
	self.dbs10Ctrl:reqComparisondetail(self.rankTypeStr)
end

function DragonBattleCommandDataView:getOtherTabData(tbl)
	self.otherTabData = tbl
	self:refreshOtherTabView(tbl)
end

function DragonBattleCommandDataView:refreshOtherTabView(tbl)
	if tbl.rankArr then
		local showData = {}
		local allianceId = self:getNowAllianceId()
		for k, v in ipairs(tbl.rankArr) do
			if allianceId == v.allianceId 
			or string.isNilOrEmpty(v.allianceId) then
				v.cellType = self.tab
				table.insert(showData, v)
			end
		end
		table.sort(showData, function (a, b)
			if atoi(a.killNum) == atoi(b.killNum) then
				if atoi(a.attWinNum) == atoi(b.attWinNum) then
					return atoi(a.defWinNum) > atoi(b.defWinNum)
				else
					return atoi(a.attWinNum) > atoi(b.attWinNum)
				end
			else
				return atoi(a.killNum) > atoi(b.killNum)
			end
			
		end)
		self.ui:setTableViewDataSource("m_listTableView", showData)
	end
end

function DragonBattleCommandDataView:refreshViewByTab(tab)
	for k=1, 5 do
		self.ui["m_bgNormal" .. k]:setVisible(k == tab)
		self.ui["m_tabSelected" .. k]:setVisible(k == tab)
		self.ui["m_subTab" .. k]:setVisible(k == tab)
		
	end
	self.ui.m_nodeTab:setVisible(tab~=1)
	self.ui.m_subTab1:setVisible(tab==1)
	self.ui.m_nodeOb:setVisible(tab~=1 and self.isOb)
end

function DragonBattleCommandDataView:getNowAllianceId( )
	local allianceId = ""
	if self.isOb then
		allianceId = self.chooseBlue and self.obAId1 or self.obAId2
	else
		allianceId = PlayerInfoController:getAllianceId()
	end
	return allianceId
end

function DragonBattleCommandDataView:onEnter( )
	registerScriptObserver(self, self.refreshTab1View, "dragon.battle.comparison.data")
	registerScriptObserver(self, self.updateTab1, "db.score.change")
	gNotifierCenter:listen("MsgDragonBattleS10Comparisondetail", self.getOtherTabData, self)
end

function DragonBattleCommandDataView:onExit( )
	unregisterScriptObserver(self, "dragon.battle.comparison.data")
	unregisterScriptObserver(self, "db.score.change")
	gNotifierCenter:ignoreScope(self)
end

function DragonBattleCommandDataView:onTouchBegan(x, y)
	if not isTouchInside(self.ui.m_touchNode, x, y) then
		self.m_tp = ccp(x, y)
		self.m_tt = GlobalData:call("getTimeStamp")
		return true
	end

	return false
end

function DragonBattleCommandDataView:onTouchMoved(x, y)
	
end

function DragonBattleCommandDataView:onTouchEnded(x, y)
	if ccpDistance(self.m_tp, ccp(x, y)) > 10 then return end
	if self.m_tt - GlobalData:call("getTimeStamp") > 0 then return end
	self:closeSelfView()
end

function DragonBattleCommandDataView:onCloseButtonClick()
	self:closeSelfView()
end

function DragonBattleCommandDataView:closeSelfView()
	self:call("closeSelf")
	if self.params and atoi(self.params.openType) == 1 then
		UIComponent:call("getInstance"):call("setMainUiState",false)
	end
end

function DragonBattleCommandDataView:onClickOB()
	self.ui.m_nodeCell:setVisible(not self.ui.m_nodeCell:isVisible())
end

function DragonBattleCommandDataView:onClickCell1(pSender, event)
	self.ui.m_nodeCell:setVisible(false)
	self.chooseBlue = true
	self.ui.m_lblFaction:setString(getLang("140063")) --守序
	self:setButtonBgState(self.ui.m_btnOB)
	self:refreshOtherTabView(self.otherTabData)
end

function DragonBattleCommandDataView:onClickCell2(pSender, event)
	self.ui.m_nodeCell:setVisible(false)
	self.chooseBlue = false
	self.ui.m_lblFaction:setString(getLang("140064"))--混沌

	self:setButtonBgState(self.ui.m_btnOB)
	self:refreshOtherTabView(self.otherTabData)
end


function DragonBattleCommandDataView:setButtonBgState(button)

	self.ui.chose1:setVisible(not self.chooseBlue)
	self.ui.chose2:setVisible(self.chooseBlue)
end 
return DragonBattleCommandDataView