-- s11对阵图（原S8第一页冠军场32强）
local DragonBattleS11ChampionAreaView = class("DragonBattleS11ChampionAreaView",
	function()
		return PopupBaseView:create()
	end
)
DragonBattleS11ChampionAreaView.__index = DragonBattleS11ChampionAreaView

local CELL_HEIGHT = 160

function DragonBattleS11ChampionAreaView:create(params)
	local view = DragonBattleS11ChampionAreaView.new()
	Drequire("game.dragonBattle.S11.DragonBattleS11ChampionAreaView_ui"):create(view, 0)
	if view:initView(params) then
		return view
	else
		return nil
	end
end

function DragonBattleS11ChampionAreaView:initView(params)
	self.params = params
	self.state = atoi(params.state)

	self:addTableView(self.ui.m_layerContent)
	self.dbs8Ctrl = require("game.dragonBattle.S8.DragonBattleS8Controller").getInstance()
	self.dbs11Ctrl = require("game.dragonBattle.S11.DragonBattleS11Controller").getInstance()

	self.winVersion = -1
	local selfAllianceId = ""
	local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
	if playerInfo and playerInfo:call("isInAlliance") then
        selfAllianceId = playerInfo:call("getAllianceId")
    end
	self.selfAllianceId = selfAllianceId
	self:setData()
	self:getWinGroupData()

	local dragonBattleState = ActivityController.getInstance():getProperty("dragonBattleState")
	local redPotKeyStr = "m_s11RedPotSpr_"..dragonBattleState
	self.redPotKeyStr = redPotKeyStr
	local battleInfo = self.dbs11Ctrl:getBattleInfo()
	if battleInfo then
		local redPotCount = self.dbs11Ctrl:getRedPointCount(redPotKeyStr)
		self.m_isS8DrawNum = atoi(battleInfo.sign)
		self.m_s8Rank = atoi(battleInfo.rank)
		if self.m_isS8DrawNum <= 0 and self.m_s8Rank <= 0 then	--未抽签
			self.ui.m_redPotSprdzt:setVisible(redPotCount>0)
		end
	end
	
	local hideRecord = false
	if self.dbs8Ctrl.champion == 1 then
		self.championState = atoi(battleInfo.championState)
		hideRecord = self.championState < DragonBattleState.champion_draw and true or table.isNilOrEmpty(battleInfo.userEmployeeData)
	end
	self.ui.m_gzNode:setVisible(not hideRecord)
	if hideRecord then
		self.ui.m_drawBtnNode:setPositionX(140)
	end
	return true
end

function DragonBattleS11ChampionAreaView:onEnter()
	registerScriptObserver(self, self.updateSign, "MsgDragonBattleS8LotResult")
end

function DragonBattleS11ChampionAreaView:onExit()
	unregisterScriptObserver(self, "MsgDragonBattleS8LotResult")
end

function DragonBattleS11ChampionAreaView:updateSign(dict)
	local tbl = dictToLuaTable(dict)
	local isUpdSign = false
	local areaInfo = self.params.areaInfo
	if not table.isNilOrEmpty(areaInfo.teams) then
		local teams = areaInfo.teams
		for index, tData in ipairs(teams) do
			if tData and self.selfAllianceId == tData.allianceId then
				tData.sign = tbl.sign
				isUpdSign = true
				break
			end
		end
	end
	if not isUpdSign then return end
	self:setData()
end

function DragonBattleS11ChampionAreaView:setData()
	local areaInfo = self.params.areaInfo
	self.myRowIdx = -1
	self.showData = {}
	self.ui.m_drawBtnNode:setVisible(not table.isNilOrEmpty(areaInfo.teams))
	if not table.isNilOrEmpty(areaInfo.teams) then
		local teams = areaInfo.teams
		local tempTeams = {}
		local teamSigns = {}
		for index, tData in ipairs(teams) do
			local sign = atoi(tData.sign)
			if sign > 0 then
				teamSigns[sign] = tData
			else
				table.insert(tempTeams, tData)
			end
		end
		for index = 1, #teams do
			if not teamSigns[index] then
				teamSigns[index] = tempTeams[1]
				table.remove(tempTeams, 1)
			end
		end
		
		local count = 4 
		local tempTeam = {}
		for k=1, #(teamSigns or {}) do
			local rowIdx = math.floor((k - 1) / count) + 1
			local cowCellIdx = (k % count) ==0 and count or (k % count)
			local teamData = teamSigns[k] or {}
			table.insert(tempTeam, cowCellIdx, teamData)
			if k % count == 0 then
				table.insert(self.showData, #self.showData+1, tempTeam)
				tempTeam = {}
			end
			if teamData and self.selfAllianceId == teamData.allianceId then
				self.myRowIdx = rowIdx
			end
		end
	end
	local battleInfo = self.dbs11Ctrl:getBattleInfo()
	if battleInfo then
		self.winVersion = atoi(battleInfo.championWinVersion)
	end
	self:setView()
end

function DragonBattleS11ChampionAreaView:onClickBtnBack()
	self:call("closeSelf")
end

function DragonBattleS11ChampionAreaView:onClickWinBtn()
	if self.winVersion <= 1 then
		CCCommonUtilsForLua:call("flyHint", "", "", getLang("52525620"),3,0,true)
		return
	end
	local view = Drequire("game.dragonBattle.S8.DragonBattleS8ChampionMatchFlowView"):create({win=1})
	PopupViewController:addPopupView(view)
end

function DragonBattleS11ChampionAreaView:onClickLoseBtn()
	if self.winVersion <= 1 then
		CCCommonUtilsForLua:call("flyHint", "", "", getLang("52525620"),3,0,true)
		return
	end
	local view = Drequire("game.dragonBattle.S8.DragonBattleS8ChampionMatchFlowView"):create({win=0})
	PopupViewController:addPopupView(view)
end

function DragonBattleS11ChampionAreaView:onBtnReward()
	self.dbs8Ctrl:openRewardView(1)
end

function DragonBattleS11ChampionAreaView:onClickRecordBtn()
	local view = Drequire("game.dragonBattle.S8.DragonBattleS8ChampionRecordView"):create(2)
	PopupViewController:addPopupView(view)
end

function DragonBattleS11ChampionAreaView:onRuleClick() 
	self.dbs11Ctrl:openDragonBattleCommonInfoView("140236", "52525608")
end

function DragonBattleS11ChampionAreaView:onClickDrawBtn()
	self:updateRedPoint(self.ui.m_redPotSprdzt, self.redPotKeyStr, 0, 1)
	local view = Drequire("game.dragonBattle.S11.DragonBattleS11DrawView"):create(self.params)
	PopupViewController:addPopupView(view)
end

function DragonBattleS11ChampionAreaView:updateRedPoint(redSprNode,  keyStr, count, saveOpType, state, innerState)
	self.dbs11Ctrl:setRedPointCount( keyStr, count, saveOpType, state, innerState)
	redSprNode:setVisible(count ~= 0)
	CCSafeNotificationCenter:postNotification("MsgDragonBattleUpdateRed")
end

function DragonBattleS11ChampionAreaView:setView()
	-- self.ui.m_btnWin:setEnabled(self.winVersion > 1)
	-- self.ui.m_btnLose:setEnabled(self.winVersion > 1)
	self.m_tabView:reloadData()
	
	if self.myRowIdx ~= -1 then
		local vHeight = self.ui.m_layerContent:getContentSize().height
		local offY = (self.myRowIdx-1) * CELL_HEIGHT
		offY = (offY <= vHeight) and 0 or (offY-vHeight)
		if offY > 0 then
			self.m_tabView:setContentOffset(cc.p(0, offY))
		end
	end
end

function DragonBattleS11ChampionAreaView:addTableView(parent)
	parent:setVisible(true)
	parent:removeAllChildren()
    local cellSizeForTable = function(tab, idx) return self:cellSizeForTable1(tab, idx) end
    local tableCellAtIndex = function(tab, idx) return self:tableCellAtIndex1(tab, idx) end
    local numberOfCellsInTableView = function(tab) return self:numberOfCellsInTableView1(tab) end
    
	local viewSize = parent:getContentSize()
    self.m_tabView = cc.TableView:create(viewSize)
    self.m_tabView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
    self.m_tabView:setVerticalFillOrder(cc.TABLEVIEW_FILL_TOPDOWN)
    self.m_tabView:setDelegate()
    self.m_tabView:registerScriptHandler(cellSizeForTable,cc.TABLECELL_SIZE_FOR_INDEX)
    self.m_tabView:registerScriptHandler(numberOfCellsInTableView,cc.NUMBER_OF_CELLS_IN_TABLEVIEW)
    self.m_tabView:registerScriptHandler(tableCellAtIndex,cc.TABLECELL_SIZE_AT_INDEX)
    parent:addChild(self.m_tabView)

    registerNodeEventHandler(self)
end

function DragonBattleS11ChampionAreaView:cellSizeForTable1(tab, idx)
    return 640, 170
end

function DragonBattleS11ChampionAreaView:numberOfCellsInTableView1(tab)
    return #self.showData
end

function DragonBattleS11ChampionAreaView:tableCellAtIndex1(tab, idx)
    if idx >= #self.showData then return end

    local cell = tab:dequeueCell()
    if not cell then
		cell = Drequire("game.dragonBattle.S11.DragonBattleS11ChampionFlowCell1"):create()
    end
    cell:refreshCell(self.showData[idx + 1], idx)
    return cell
end

function DragonBattleS11ChampionAreaView:getWinGroupData()
	utils.requestServer('dragonBattle8.winGroup', 
	nil, nil, function ( tbl )
		if table.isNilOrEmpty(tbl) then return end
		-- dump(tbl, "dragonBattle8.winGroup", 10)
		local teams = tbl.teams or {}
		for k, v in ipairs(teams or {}) do
			table.sort( v, function (a, b)
				return atoi(a.sign) < atoi(b.sign)
			end )
		end
		self.winData = teams[1] or {}
		self:updShowData()
	end, nil)
end

function DragonBattleS11ChampionAreaView:updShowData()
	if table.isNilOrEmpty(self.winData) then return end

	for index = 1, #self.showData do
		for key, v in pairs(self.showData[index]) do
			local isWinGroup = false
			for key, winData in pairs(self.winData or {}) do
				if winData and winData.allianceId == v.allianceId then
					isWinGroup = true
					break
				end
			end
			v.isWinGroup = isWinGroup
		end
	end

	self:setView()
end

return DragonBattleS11ChampionAreaView
