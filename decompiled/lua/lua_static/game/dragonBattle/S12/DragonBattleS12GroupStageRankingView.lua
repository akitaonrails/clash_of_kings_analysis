-- s8巨龙商店界面
local DragonBattleS12GroupStageRankingView = class("DragonBattleS12GroupStageRankingView",
	function()
		return PopupBaseView:create()
	end
)
DragonBattleS12GroupStageRankingView.__index = DragonBattleS12GroupStageRankingView

function DragonBattleS12GroupStageRankingView:create(battlInfo)
	CCLoadSprite:call("loadDynamicResourceByName", "DragonBattleS11_julongyure_face")
	local view = DragonBattleS12GroupStageRankingView.new()
	Drequire("game.dragonBattle.S12.DragonBattleS12GroupStageRankingView_ui"):create(view, 0)
	if view:initView() then
		return view
	else
		return nil
	end
end

function DragonBattleS12GroupStageRankingView:initView()
	self.dbs11Ctrl = require("game.dragonBattle.S11.DragonBattleS11Controller").getInstance()
	self.m_battleInfo = self.dbs11Ctrl:getBattleInfo()
	self.m_tab = 0
	-- self:setNoData(true)
	if self:isAdditional() then
		self:onBtnRight()
	else
		self:onBtnLeft()
	end
	return true
end

function DragonBattleS12GroupStageRankingView:onEnter()
	UIComponent:call("showPopupView", 1)
	registerScriptObserver(self, self.refreshRanking, "MsgDragonBattleGroupRankBack")
	registerScriptObserver(self, self.refreshVS, "MsgDragonBattleAdditionDetailBack")
end

function DragonBattleS12GroupStageRankingView:onExit()
	unregisterScriptObserver(self, "MsgDragonBattleGroupRankBack")
	unregisterScriptObserver(self, "MsgDragonBattleAdditionDetailBack")
end

function DragonBattleS12GroupStageRankingView:setViewByTab(tab)
	if tab == self.m_tab then 
		return
	end

	self.m_tab = tab
	self.ui.m_btnLeft:setEnabled(self.m_tab == 2)
	self.ui.m_btnRight:setEnabled(self.m_tab == 1)
	self.ui.m_layerTab1:setVisible(self.m_tab == 1)
	self.ui.m_layerTab2:setVisible(self.m_tab == 2)
	self.ui.m_lbCurTurn1:setVisible(self.m_tab == 1)
	self.ui.m_lbCurTurn2:setVisible(self.m_tab == 2)

	if self.m_tab == 1 then
		if not self.m_rankingReq then
			self.m_rankingReq = true
			self.dbs11Ctrl:reqRroupRank()
		end
	else
		if not self.m_vsReq then
			self.m_vsReq = true
			self.dbs11Ctrl:reqAdditionDetail()
		end
	end

	if self:isAdditional() then
		self.ui.m_btnRight:setEnabled(self.m_tab == 1)
		self.ui.m_btnRightHint:setVisible(false)
	else
		self.ui.m_btnRight:setEnabled(false)
		self.ui.m_btnRightHint:setVisible(true)
	end
end

function DragonBattleS12GroupStageRankingView:isAdditional()
	return self.m_battleInfo and self.m_battleInfo.isAdditional == "1"
end

function DragonBattleS12GroupStageRankingView:onBtnLeft()
	local x, y = self.ui.m_btnLeft:getPosition()
	self.ui.m_btnSprite:setPosition(cc.p(x, y))
	self:setViewByTab(1)
end

function DragonBattleS12GroupStageRankingView:onBtnRight()
	local x, y = self.ui.m_btnRight:getPosition()
	self.ui.m_btnSprite:setPosition(cc.p(x, y))
	self:setViewByTab(2)
end

function DragonBattleS12GroupStageRankingView:onBtnInfo()
	self.dbs11Ctrl:openDragonBattleCommonInfoView("52665923", "52665926")
end

function DragonBattleS12GroupStageRankingView:refreshTurn(dict)
	if self:isAdditional() then
		local state = tonumber(self.m_battleInfo.championState)
		if state >= DragonBattleState.champion_group_end and state >= DragonBattleState.champion_final then
			self.ui.m_lbCurTurn1:setString(getLang("52665951"))
		else
			self.ui.m_lbCurTurn1:setString(getLang("52665951"))
		end
	else
		self.ui.m_lbCurTurn1:setString(getLang("52665927")..dict.curTurn.."/"..dict.maxTurn)
	end
end

function DragonBattleS12GroupStageRankingView:setNoData(isNo)
	self.ui.m_lbTip:setVisible(isNo)
	self.ui.m_nodeButtom:setVisible(not isNo)
end

function DragonBattleS12GroupStageRankingView:refreshRanking(dict)
	local tbl = dictToLuaTable(dict)
	if table.isNilOrEmpty(tbl) then 
		return
	end
	
	self:refreshTurn(tbl)

	if #tbl.groupRankArr <= 0 then
		self:setNoData(true)
		return
	end
	self:setNoData(false)

	for i, v in pairs(tbl.groupRankArr) do
		if v.allianceId == tbl.allianceId then
			self.ui.m_lbRanking:setString(v.rank)
			self.ui.m_lbAlliance:setString(v.abbr)
			self.ui.m_lbWin:setString(v.winTimes)
			self.ui.m_lbScore:setString(v.winScore)
			self.ui.m_lbIntegral:setString(v.totalScore)
			break
		end
	end

	if not self.m_scrollView then
		local scrollView = cc.ScrollView:create()
		local viewSize = self.ui.m_listNode:getContentSize()
		viewSize = CCSize(viewSize.width, viewSize.height)
		scrollView:setViewSize(viewSize)
		scrollView:setPosition(CCPoint(0,0))
		scrollView:ignoreAnchorPointForPosition(true)
		scrollView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
		scrollView:setClippingToBounds(true)
		scrollView:setBounceable(true)
		self.ui.m_listNode:addChild(scrollView)
		self.m_scrollView = scrollView
	end

	self.m_scrollView:getContainer():removeAllChildren()

	if #tbl.groupRankArr <= 0 then
		return
	end

	local array = {}
	for i, v in pairs(tbl.groupRankArr) do
		v.rank = tonumber(v.rank)
		table.insert(array, v)
	end
	local function sortfunc(a,b)
        return a.rank < b.rank
    end
	table.sort(array, sortfunc)
	self.m_rankingData = {
		{}, {}, {}
	}
	table.insert(self.m_rankingData[1], {
		title = getLang("52665924")
	})
	for i, v in ipairs(array) do
		if i <= tonumber(tbl.passNum) then
			table.insert(self.m_rankingData[1], v)
		end
		if i == tonumber(tbl.passNum) then
			table.insert(self.m_rankingData[2], {
				title = getLang("52665925")
			})
		end
		if i > tonumber(tbl.passNum) and i < tonumber(tbl.defeatNum) then
			table.insert(self.m_rankingData[2], v)
		end
		if i == tonumber(tbl.defeatNum) then
			table.insert(self.m_rankingData[3], {
				title = getLang("52665949")
			})
		end
		if i >= tonumber(tbl.defeatNum) then
			table.insert(self.m_rankingData[3], v)
		end
	end

	local array_node = {}
	for i=#self.m_rankingData, 1, -1 do
		local node = Drequire("game.dragonBattle.S12.DragonBattleS12GroupStageRankingNode"):create()
		node:refreshNode(self.m_rankingData[i], i)
		self.m_scrollView:addChild(node)
		table.insert(array_node, node)
	end
	local height = 0
	for index, value in ipairs(array_node) do
		value:setPositionY(height)
		height = value.m_height + height
	end
	local viewSize = self.ui.m_listNode:getContentSize()
	local sizeHeight = viewSize.height
	viewSize = CCSize(viewSize.width, height)
	self.m_scrollView:setContentSize(viewSize)
	self.m_scrollView:setContentOffset(cc.p(0, sizeHeight - height))
end

function DragonBattleS12GroupStageRankingView:refreshVS(dict)
	local tbl = dictToLuaTable(dict)
	if table.isNilOrEmpty(tbl) then 
		return
	end

	self.ui.m_lbCurTurn2:setString(getLang("52665927")..tbl.curTurn.."/"..tbl.maxTurn)

	if #tbl.additionMatchArr <= 0 then
		self:setNoData(true)
		return
	end
	self:setNoData(false)

	if not self.m_tabViewVS then
		local cellSizeForTable = function(tab, idx) return self:cellSizeForTableVS(tab, idx) end
		local tableCellAtIndex = function(tab, idx) return self:tableCellAtIndexVS(tab, idx) end
		local numberOfCellsInTableView = function(tab) return self:numberOfCellsInTableViewVS(tab) end
		
		self.m_tabViewVS = cc.TableView:create(self.ui.m_listNode2:getContentSize())
		self.m_tabViewVS:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
		self.m_tabViewVS:setVerticalFillOrder(cc.TABLEVIEW_FILL_TOPDOWN)
		self.m_tabViewVS:setDelegate()
		self.m_tabViewVS:registerScriptHandler(cellSizeForTable,cc.TABLECELL_SIZE_FOR_INDEX)
		self.m_tabViewVS:registerScriptHandler(numberOfCellsInTableView,cc.NUMBER_OF_CELLS_IN_TABLEVIEW)
		self.m_tabViewVS:registerScriptHandler(tableCellAtIndex,cc.TABLECELL_SIZE_AT_INDEX)
		self.ui.m_listNode2:addChild(self.m_tabViewVS)
	end

	local array = {}
	for i, v in pairs(tbl.additionMatchArr) do
		table.insert(array, v)
	end
	self.m_vsData = array
	self.m_vsAllianceId = tbl.allianceId or ""
	self.m_tabViewVS:reloadData()
end

function DragonBattleS12GroupStageRankingView:cellSizeForTableVS(tab, idx)
    return 640, 200
end

function DragonBattleS12GroupStageRankingView:numberOfCellsInTableViewVS(tab)
    return #self.m_vsData
end

function DragonBattleS12GroupStageRankingView:tableCellAtIndexVS(tab, idx)
    if idx >= #self.m_vsData then return end

    local cell = tab:dequeueCell()
    if not cell then
        cell = Drequire("game.dragonBattle.S12.DragonBattleS12GroupStageRankingVSCell"):create()
    end
    cell:refreshCell(self.m_vsData[idx + 1], self.m_vsAllianceId, idx)
    return cell
end

function DragonBattleS12GroupStageRankingView:onClickBtnBack()
    PopupViewController:call("removePopupView", self)
end

function DragonBattleS12GroupStageRankingView:onBtnRightHint()
    CCCommonUtilsForLua:call("flyHint", "", "", getLang("52665918"))
end

return DragonBattleS12GroupStageRankingView
