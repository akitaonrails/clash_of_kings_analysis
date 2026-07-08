-- s8冠军场战绩界面
local DragonBattleS8ChampionRecordView = class("DragonBattleS8ChampionRecordView",
	function()
		return PopupBaseView:create()
	end
)
DragonBattleS8ChampionRecordView.__index = DragonBattleS8ChampionRecordView

function DragonBattleS8ChampionRecordView:create(phase)
	local view = DragonBattleS8ChampionRecordView.new()
	Drequire("game.dragonBattle.S8.DragonBattleS8ChampionRecordView_ui"):create(view, 0)
	if view:initView(phase) then
		return view
	else
		return nil
	end
end

function DragonBattleS8ChampionRecordView:initView(phase)
	self.phase = phase or 1
	self.dbs8Ctrl = require("game.dragonBattle.S8.DragonBattleS8Controller").getInstance()
	self.dbs11Ctrl = require("game.dragonBattle.S11.DragonBattleS11Controller").getInstance()
	self.m_tab = 0
	self.m_subTab = 0
	self.m_data = {}
	-- CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnLeft, getLang("10200422", self.dbs8Ctrl.allPlayerNum))
	-- CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnRight, getLang("10200422", self.dbs8Ctrl.allPlayerNum/2))
	self.startTime = self.dbs8Ctrl:getS8BeginTime()
	self.showTitle = getLang("52139114", -1)
	self.curWeekNum = -1
	self.championState = -1
	self.winVersion = -1
	local playerInfo = GlobalData:call("getPlayerInfo")
    self.selfAllianceId = playerInfo:call("getAllianceId")
	local battleInfo = self.dbs11Ctrl:getBattleInfo()
	if battleInfo then
		self.championState = atoi(battleInfo.championState)
		self.winVersion = atoi(battleInfo.championWinVersion)
		if self.championState < DragonBattleState.champion_draw then
			if battleInfo.isAdditional == "1" then
				self.m_isAdditional = battleInfo.isAdditional == "1"
				self.m_subTab = 2
			end
			self.curWeekNum = atoi(battleInfo.groupTurn)
		end
	end
	self.phase = self.championState >= DragonBattleState.champion_draw and 2 or 1
	self:addTableView(self.ui.m_layerTab1)
	self:setMainTabView(self.phase, self.m_subTab)
	
	return true
end

function DragonBattleS8ChampionRecordView:sendCmdGetData(tabType, group)
	-- groupType 初赛0;附加赛1
	local param = tabType == 1 and {"groupType",CCInteger:create(group-1)} or {"area",CCInteger:create(group-1)}
	-- 决赛单独tabType = 4
	local paramType = tabType 
	if tabType == 2 and group == 4 then
		paramType = 4
	end
	utils.requestServer('dragonBattle8.table', 
	{
	   {"type",CCInteger:create(paramType)},
	   param
	}, nil, function ( tbl )
		-- dump(tbl, "dragonBattle8.table", 10)
		self:getShowData(tbl, self.m_tab)
		self:dealData(1, tbl)
		-- self.ui:setTableViewDataSource("m_listTableView" .. tabType, self.m_data)
	end )
end

-- 未结束已定的比赛
function DragonBattleS8ChampionRecordView:sendCmdGetDataMatch()
	if self.championState == DragonBattleState.champion_final then -- 总决赛
		self.dbs11Ctrl:reqFinalMatch()
	else
		self.dbs11Ctrl:reqNextMatch()
	end
end

function DragonBattleS8ChampionRecordView:nextMatchBack(dict)
	local tbl = dictToLuaTable(dict)
	self:dealData(2, tbl)
end

function DragonBattleS8ChampionRecordView:finalMatchBack(dict)
	local tbl = dictToLuaTable(dict)
	self:dealData(3, tbl)
end

function DragonBattleS8ChampionRecordView:dealData(dataType, tbl)
	if dataType == 1 then
		if self.m_tab == 1 then
			self.m_data = self.m_dataTable
			self.m_isAdditional = tbl.isAdditional == "1" -- 附加赛
		else
			table.append(self.m_data, self.m_dataTable)
		end
		self:refreshNode(true)
	elseif dataType == 2 and self.m_tab == 2 then
		local winData = tbl.winMatches or {}
		local loseData = tbl.loseMatches or {}
		local matchData = {}
		if self.m_subTab == 1 and self.winVersion <= 1 then
			table.append(winData, loseData)
			matchData = winData
		elseif self.m_subTab == 2 then
			matchData = winData
		elseif self.m_subTab == 3 then
			matchData = loseData
		end
		table.append(self.m_data, matchData)
		self:refreshNode(true)
	elseif dataType == 3 and self.m_tab == 2 and self.m_subTab == 4 then 
		local innerState = atoi(tbl.state)
		if tbl.team and (innerState>=8 and innerState<=10)then
			local matchData = {}
			table.insert(matchData, {team = tbl.team, fightTime = tbl.fightBeginTime, dataType = 3})
			self.m_data = matchData
		end
		self:refreshNode(true)
	end
end

function DragonBattleS8ChampionRecordView:getShowData(tbl, type)
	self.m_dataTable = {}
	for k, v in ipairs(tbl.match or {}) do
		v.type = type
		table.insert( self.m_dataTable, #self.m_dataTable+1, v)
	end
end

function DragonBattleS8ChampionRecordView:onEnter()
	UIComponent:call("showPopupView", 1)
	registerScriptObserver(self, self.nextMatchBack, "MsgDragonBattleNextMatchBack")
	registerScriptObserver(self, self.finalMatchBack, "MsgDragonBattleFinalMatchBack")
end

function DragonBattleS8ChampionRecordView:onExit()
	unregisterScriptObserver(self, "MsgDragonBattleNextMatchBack")
	unregisterScriptObserver(self, "MsgDragonBattleFinalMatchBack")
end

function DragonBattleS8ChampionRecordView:setMainTabView(tab, subTab)
	if tab == self.m_tab then 
		return
	end
	self.m_tab = tab
	self.ui.m_btnLeft:setEnabled(self.m_tab == 2)
	self.ui.m_btnRight:setEnabled(self.m_tab == 1)
	self.ui.m_rightLock:setVisible(self.phase == 1)
	self.ui.m_btnDetail:setVisible(false)
	-- self.ui.m_layerTab1:setVisible(self.m_tab == 1)
	-- self.ui.m_layerTab2:setVisible(self.m_tab == 2)
	self.ui.m_layerTab3:setVisible(true)
	if self.m_tab == 1 then
		for k=1, 8 do
			-- CCCommonUtilsForLua:setButtonTitle(self.ui["m_btnSub" .. k], self.dbs8Ctrl:getGroupStrByIndex(k))
			-- self.ui["m_btnSub" .. k]:setVisible(k<=self.dbs8Ctrl.groupNum)
			self.ui.m_btnSublb1:setString(getLang("52665915"))
			self.ui.m_btnSublb2:setString(getLang("52665916"))
			self.ui["m_btnSub" .. k]:setVisible(k<=self.dbs8Ctrl.groupNum)
			self.ui["m_btnSub" .. k]:setVisible(k<=2)
		end
	else
		for k=1, 8 do
			self.ui["m_btnSub" .. k]:setVisible(k<=4)
		end
		-- local str = string.format( "%d-%d",self.dbs8Ctrl.allPlayerNum / 2, self.dbs8Ctrl.allPlayerNum / 4)
		self.ui.m_btnSublb1:setString(getLang("52525605"))
		self.ui.m_btnSublb2:setString(getLang("10200402"))
		self.ui.m_btnSublb3:setString(getLang("10200403"))
		self.ui.m_btnSublb4:setString(getLang("10200436"))
	end
	self.m_subTab = 0
	subTab = (subTab and subTab > 0) and subTab or 1
	self:setSubTabView(subTab)
end

function DragonBattleS8ChampionRecordView:onBtnLeft()
	self:setMainTabView(1)
end

function DragonBattleS8ChampionRecordView:onBtnRight()
	if self.phase == 1 then
		CCCommonUtilsForLua:call("flyHint", "", "", getLang("624027"))
		return
	end
	self:setMainTabView(2)
end

function DragonBattleS8ChampionRecordView:setSubTabView(tab)
	if tab == self.m_subTab then 
		return
	end
	self.m_subTab = tab
	for k=1, 8 do
		self.ui["m_btnSub" .. k]:setEnabled(k ~= tab)
		self.ui["m_btnSubSel" .. k]:setVisible(k == tab)
		self.ui["m_btnSublb" .. k]:setColor(k ~= tab and ccc3(111, 131, 137) or ccc3(193, 226, 231))
	end

	self.m_data = {}
	self.showTitle = self.m_tab == 1 and getLang("52665917", -1) or getLang("52139114", -1)
	if self.m_tab == 1 then
		self:sendCmdGetData(self.m_tab, self.m_subTab)
	elseif self.m_tab == 2 then
		self:sendCmdGetDataMatch()
		self:sendCmdGetData(self.m_tab, self.m_subTab)
	end
end

function DragonBattleS8ChampionRecordView:onBtnSub(pSender, event)
	local tag = pSender:getTag() - 1000
	if self.m_tab == 1 and tag == 2 and (not self.m_isAdditional and self.phase==1) then
		CCCommonUtilsForLua:call("flyHint", "", "", getLang("52665918"))--52665918=阶段未开始
		return
	elseif self.m_tab == 2 then
		local state = false
		if tag == 1 then
			state = true
		elseif (tag == 2 or tag == 3) and (self.winVersion > 1) then
			state = true
		elseif tag == 4 and (self.championState == DragonBattleState.champion_final or self.championState == DragonBattleState.season_over or self.championState == DragonBattleState.season_award) then
			state = true
		end
		if not state then
			CCCommonUtilsForLua:call("flyHint", "", "", getLang("624027"))
			return
		end
	end
	self:setSubTabView(tag)
end

function DragonBattleS8ChampionRecordView:onClickDetail(pSender, event)
	local view = Drequire("game.dragonBattle.S8.DragonBattleS8RecordDetailView"):create(self.m_subTab)
	PopupViewController:addPopupView(view)
end

function DragonBattleS8ChampionRecordView:onClickSearch(pSender, event)
	CCCommonUtilsForLua:call("flyHint", "", "", getLang("102192"))
end

function DragonBattleS8ChampionRecordView:onClickBtnBack()
	self:call("closeSelf")
end

function DragonBattleS8ChampionRecordView:addTableView(parent)
	parent:setVisible(true)
	parent:removeAllChildren()
    local cellSizeForTable = function(tab, idx) return self:cellSizeForTable1(tab, idx) end
    local tableCellAtIndex = function(tab, idx) return self:tableCellAtIndex1(tab, idx) end
    local tableCellTouched = function(tab, cell) self:tableCellTouched1(tab, cell) end
    local numberOfCellsInTableView = function(tab) return self:numberOfCellsInTableView1(tab) end
    
	local viewSize = parent:getContentSize()
    self.m_tabView = cc.TableView:create(viewSize)
    self.m_tabView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
    self.m_tabView:setVerticalFillOrder(cc.TABLEVIEW_FILL_TOPDOWN)
    self.m_tabView:setDelegate()
    self.m_tabView:registerScriptHandler(cellSizeForTable,cc.TABLECELL_SIZE_FOR_INDEX)
    self.m_tabView:registerScriptHandler(numberOfCellsInTableView,cc.NUMBER_OF_CELLS_IN_TABLEVIEW)
    self.m_tabView:registerScriptHandler(tableCellAtIndex,cc.TABLECELL_SIZE_AT_INDEX)
    self.m_tabView:registerScriptHandler(tableCellTouched, cc.TABLECELL_TOUCHED)
    parent:addChild(self.m_tabView)

    registerNodeEventHandler(self)
    
end

function DragonBattleS8ChampionRecordView:getWeekNum(value)
	if self.m_tab == 1 then
		local turnNum = atoi(value.turn)
		return turnNum
	end

	local time = value.time or value.fightTime
	local num = math.max(0, math.ceil((atoi(time) - self.startTime)/(24*3600*7*1000)))
	return num
end

function DragonBattleS8ChampionRecordView:refreshNode(isSort)
    self.showData = {}
	if isSort and not table.isNilOrEmpty(self.m_data) then
		table.sort(self.m_data, function (a, b)
			if (self.m_tab == 1 and not string.isNilOrEmpty(a.turn)) and atoi(a.turn) ~= atoi(b.turn) then
				return atoi(a.turn) < atoi(b.turn)
			else
				local aTime = a.time or a.fightTime
				local bTime = b.time or b.fightTime
				return atoi(aTime) < atoi(bTime)
			end
		end)
	end
    if not table.isNilOrEmpty(self.m_data) then
		local weekNumTmp = 0
		local titleDid = self.m_tab == 1 and "52665917" or "52139114"
		local sIdx = 0
        for _, value in ipairs(self.m_data) do
			local weekNum = self:getWeekNum(value)
			local title = getLang(titleDid, weekNum)
			if self.showTitle == getLang(titleDid, -1) then
				local num = (self.curWeekNum ~= -1 and self:checkWeekNum(self.curWeekNum)) and self.curWeekNum or weekNum
				self.showTitle = getLang(titleDid, num)
				self.curWeekNum = num
			end
			if weekNum > weekNumTmp then
				weekNumTmp = weekNum
				if (self.m_tab ==1 or (self.m_tab == 2 and (self.m_subTab == 2 or self.m_subTab == 3))) then 
					table.insert(self.showData, { title = title , type = -1, open = (self.showTitle == title), weekNum = weekNum })
					sIdx = #self.showData
				end
			end

			if (title == self.showTitle and weekNum == weekNumTmp) or (self.m_tab == 2 and (self.m_subTab == 1 or self.m_subTab == 4)) 
				or (self.m_tab == 2 and weekNum == 0 and (self.m_subTab == 2 or self.m_subTab == 3))then
				if self.dbs8Ctrl:checkIsSelfAlliance(value, self.selfAllianceId) then
					table.insert(self.showData, sIdx+1, value)
				else
					table.insert(self.showData, value)
				end
			end
        end
    end
    self.m_tabView:reloadData()
end

function DragonBattleS8ChampionRecordView:checkWeekNum(num)
	for _, value in ipairs(self.m_data or {}) do
		local weekNum = self:getWeekNum(value)
		if weekNum == num then
			return true
		end
	end
	return false
end

function DragonBattleS8ChampionRecordView:checkIsSelfAlliance(tbl)
	for k, v in ipairs(tbl.team or {}) do
		if self.selfAllianceId == v.allianceId then
			return true
		end
	end
	return false
end

function DragonBattleS8ChampionRecordView:cellSizeForTable1(tab, idx)
    if self.showData[idx + 1] then
        if self.showData[idx + 1].title then
            return 640, 60
        else
            return 640, 140
        end
    end

    return 0, 0
end

function DragonBattleS8ChampionRecordView:numberOfCellsInTableView1(tab)
    return #self.showData
end

function DragonBattleS8ChampionRecordView:tableCellAtIndex1(tab, idx)
    if idx >= #self.showData then return end

    local cell = tab:dequeueCell()
    if not cell then
        cell = Drequire("game.dragonBattle.S8.DragonBattleS8ChampionRecordPVPCell"):create()
    end
    cell:refreshCell(self.showData[idx + 1], idx)
    return cell
end

function DragonBattleS8ChampionRecordView:tableCellTouched1(tab, cell)
    if cell and cell.info and cell.info.title then
        if cell.info.open == true then
            self.showTitle = ""
            self.showTag = ""
			self.curWeekNum = -1
        else
            self.showTitle = cell.info.title
            self.showTag = cell.info.tag
			self.curWeekNum = cell.info.weekNum
        end
        self:refreshNode()
    end
end

return DragonBattleS8ChampionRecordView
