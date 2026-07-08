-- 巨龙s8 冠军竞猜view
local DragonBattleS8QuizBetChampionView = class("DragonBattleS8QuizBetChampionView", PopupBaseView)

function DragonBattleS8QuizBetChampionView:create(isFinalBetEnd)
    local view = DragonBattleS8QuizBetChampionView.new()
    Drequire("game.dragonBattle.S8.QuizBet.DragonBattleS8QuizBetChampionView_ui"):create(view, 0)
    view:initView(isFinalBetEnd)
    return view
end

function DragonBattleS8QuizBetChampionView:initView(isFinalBetEnd)
	self.isFinalBetEnd = isFinalBetEnd
    self.goods = {}
    local listSize = self.ui.m_nodeTable:getContentSize()
	local delegate = {}
	delegate.gridAtIndex = function(tab, idx) return self:gridAtIndex(tab, idx) end
	delegate.numberOfCellsInTableView = function(tab) return self:numberOfCellsInTableView(tab) end
	delegate.numberOfGridsInCell = function(tab) return self:numberOfGridsInCell(tab) end
	delegate.gridSizeForTable = function(tab, idx) return self:gridSizeForTable(tab, idx) end

	self.m_tableView = require("game.utility.TableViewMultiCol").new(listSize)
	self.m_tableView:setDelegate(delegate)
	self.m_tableView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
	self.m_tableView:setVerticalFillOrder(cc.TABLEVIEW_FILL_TOPDOWN)
    self.ui.m_nodeTable:addChild(self.m_tableView)
    
    self:sendCmdGetData()
end

function DragonBattleS8QuizBetChampionView:sendCmdGetData()
    utils.requestServer('dragonBattleGamble.championInfo', 
    nil, nil, function ( tbl )
            -- dump(tbl, "dragonBattleGamble.championInfo", 10)
            self:refreshView(tbl)
    end )
end

function DragonBattleS8QuizBetChampionView:refreshView(tbl)
    self.m_data = tbl.teams or {}
    if (self.m_tableView ~= nil) then
        self.m_tableView:setTouchEnabled(true)
        self.m_tableView:reloadData()
    end

    self.ui.m_desLabel2:setString(getLang("10200695", tbl.rate or 1))

    self.goods = tbl.goods or {} 
end

function DragonBattleS8QuizBetChampionView:onClickDonate()
    if not table.isNilOrEmpty(self.goods) then
        local view = Drequire("game.dragonBattle.S8.QuizBet.DragonBattleS8QuizBetDonateView"):create(self.goods)
        PopupViewController:addPopupView(view)
    end
end

function DragonBattleS8QuizBetChampionView:onEnter()
    UIComponent:call("showPopupView", 1)
    registerScriptObserver(self, self.sendCmdGetData, "MsgDragonBattleS8QuizBetChampionView")
end

function DragonBattleS8QuizBetChampionView:onExit()
    unregisterScriptObserver(self, "MsgDragonBattleS8QuizBetChampionView")
end

function DragonBattleS8QuizBetChampionView:onClickBtnBack()
	PopupViewController:call("removePopupView", self)
end

function DragonBattleS8QuizBetChampionView:gridAtIndex(tab, idx)
	if (idx >= #self.m_data) then return end
	local cell = tab:dequeueGrid()
	local data = self.m_data[idx + 1]
	data.isFinalBetEnd = self.isFinalBetEnd

	if (cell) then
		local node = cell:getChildByTag(666)
		if node then node:refreshCell(data, idx) end
	else
	 	local node = Drequire("game.dragonBattle.S8.QuizBet.DragonBattleS8QuizBetAllianceCell"):create(data, idx)
		node:setTag(666)
		cell = cc.TableViewCell:create()
		node.newParentNode = self.ui.m_nodeTable
		cell:addChild(node)
	end

	return cell
end

function DragonBattleS8QuizBetChampionView:numberOfCellsInTableView(tab)
	local cellNum = #self.m_data
	return math.floor(cellNum / 3 + (cellNum % 3 == 0 and 0 or 1))
end

function DragonBattleS8QuizBetChampionView:numberOfGridsInCell(tab)
	return 3
end

function DragonBattleS8QuizBetChampionView:gridSizeForTable(tab)
	return 213, 185
end

return DragonBattleS8QuizBetChampionView