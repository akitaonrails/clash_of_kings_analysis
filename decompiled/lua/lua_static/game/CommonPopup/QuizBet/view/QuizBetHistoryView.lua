
-- 竞猜投注历史view
local QuizBetHistoryView = class("QuizBetHistoryView", PopupBaseView)

local showType = {
	{640, 70},
	{640, 100},
	{640, 200},
}

function QuizBetHistoryView:create()
	local view = QuizBetHistoryView.new()
	Drequire("game.CommonPopup.QuizBet.view.QuizBetHistoryView_ui"):create(view, 0)
	if view:initView() then
		return view
	end
end

function QuizBetHistoryView:initView()
	self.qbCtrl = require("game.CommonPopup.QuizBet.QuizBetController").getInstance()
	self:createTableView()
	self:initUi()
	self.qbCtrl:reqGameGambleHistory()
	return true
end

function QuizBetHistoryView:initUi()
	self.dialogTbl = self.qbCtrl.betDialogTbl[2] or {}
	if not table.isNilOrEmpty(self.dialogTbl) then
		self.ui.m_titleTxt:setString(getLang(self.dialogTbl[1]))
		self.ui.m_lblItemDes:setString(getLang(self.dialogTbl[2]))
	end
	self.qbCtrl:setItemIcon(self.ui.m_sprCoin, 40)
	self.ui.m_lblItemNum:setString(0)
end

function QuizBetHistoryView:createTableView()
	self.showData = {}
	local viewSize = self.ui.m_listNode:getContentSize()
	local cellSizeForTable = function(tab, idx) return self:cellSizeForTable(tab, idx) end
    local tableCellAtIndex = function(tab, idx) return self:tableCellAtIndex(tab, idx) end
    local tableCellTouched = function(tab, cell) self:tableCellTouched(tab, cell) end
    local numberOfCellsInTableView = function(tab) return self:numberOfCellsInTableView(tab) end
    
    self.m_tabView = cc.TableView:create(viewSize)
    self.m_tabView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
    self.m_tabView:setVerticalFillOrder(cc.TABLEVIEW_FILL_TOPDOWN)
    self.m_tabView:setDelegate()
    self.m_tabView:registerScriptHandler(cellSizeForTable,cc.TABLECELL_SIZE_FOR_INDEX)
    self.m_tabView:registerScriptHandler(numberOfCellsInTableView,cc.NUMBER_OF_CELLS_IN_TABLEVIEW)
    self.m_tabView:registerScriptHandler(tableCellAtIndex,cc.TABLECELL_SIZE_AT_INDEX)
    self.m_tabView:registerScriptHandler(tableCellTouched, cc.TABLECELL_TOUCHED)
    self.ui.m_listNode:addChild(self.m_tabView)
end

function QuizBetHistoryView:getHistoryData(tbl)
	self.timeTbl = {}
	self.historyData = tbl.history or {}
	self.ui.m_lblItemNum:setString(CC_CMDITOA(atoi(tbl.benefit)))
	self.ui.m_sprCoin:setPositionX(self.ui.m_lblItemNum:getPositionX() + self.ui.m_lblItemNum:getContentSize().width + 25)
	if not table.isNilOrEmpty(self.historyData) then
		for key, value in pairs(self.historyData) do
			for k, v in ipairs(value) do 
				if k == 1 then
					local date = os.date("!%Y-%m-%d",tonumber(v.betEndTime)/1000)
					self.timeTbl[atoi(key)] = date
				end
			end
		end
	end
	self:refreshAllView()
end

function QuizBetHistoryView:refreshAllView()
	self.showData = {}
	for k, v in pairs(self.timeTbl) do
		local cellTitle1 = v
		local cellOpen1 = self.showTitle==cellTitle1
		local versionData = self.historyData[tostring(k)]
		local getReward = true
		for key, value in ipairs(versionData) do
			if value.choose ~= value.result then
				getReward = false
			end
		end

		local insertData1 = {type=1, title=cellTitle1, getReward= getReward, open=cellOpen1, time=v, des=getLang(self.dialogTbl[3])}
		table.insert(self.showData, insertData1)
		
		if cellOpen1 then
			for key, value in ipairs(versionData) do
				if value.choose ~= value.result then
					getReward = false
				end
				local insertData3 = {type=3, title=v.questionLang, data = value}
				table.insert(self.showData, insertData3)
			end
			local getNum = getReward and self.qbCtrl:getItemNumByBets(#versionData) or 0
			local insertData2 = {type=2, num=getNum, des=getLang(self.dialogTbl[4]) }
			table.insert(self.showData, insertData2)
		end
	end
	self.m_tabView:reloadData()
end

function QuizBetHistoryView:cellSizeForTable(tab, idx)
    if self.showData[idx + 1] then
		local type = self.showData[idx + 1].type
		
		local width, height = unpack(showType[type] or {0, 0})
		return width, height
    end
    return 0, 0
end

function QuizBetHistoryView:numberOfCellsInTableView(tab)
    return #self.showData
end

function QuizBetHistoryView:tableCellAtIndex(tab, idx)
    if idx >= #self.showData then return end

    local cell = tab:dequeueCell()
    if not cell then
        cell = Drequire("game.CommonPopup.QuizBet.view.QuizBetHistoryCell"):create()
    end
    cell:refreshCell(self.showData[idx + 1], idx)
    return cell
end

function QuizBetHistoryView:tableCellTouched(tab, cell)
	if cell.data.type == 1 then
		if cell.data.open == true then
			self.showTitle = ""
		else 
			self.showTitle = cell.data.title
		end
		self:refreshAllView()
	end
end

function QuizBetHistoryView:onEnter()
	UIComponent:call("showPopupView", 1)
	gNotifierCenter:listen("MsgQuizBetUpdateHistoryView", self.getHistoryData, self)
end

function QuizBetHistoryView:onExit()
	gNotifierCenter:ignoreScope(self)
end

function QuizBetHistoryView:onPopupReturnClick()
	PopupViewController:call("removePopupView", self)
end

return QuizBetHistoryView