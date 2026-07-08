-- 先祖赐福奖励预览
local AncestorsBlessingRewardPreView = class("AncestorsBlessingRewardPreView",
	function()
		return PopupBaseView:create()
	end
)

function AncestorsBlessingRewardPreView:create(rwdData, title)
	local view = AncestorsBlessingRewardPreView.new(rwdData, title)
	Drequire("game.civilization.Blessing.AncestorsBlessingRewardPreView_ui"):create(view, 1)
	if view:initView() then return view end
end

function AncestorsBlessingRewardPreView:ctor(rwdData, title)
	self.m_rewardData = rwdData
	self.m_title = title

	self.ctrl = require("game.civilization.Blessing.AncestorsBlessingController").getInstance()
	self.isHighPayed = self.ctrl.isHighUnlock
	self.isSuperPayed = self.ctrl.isSuperUnlock
end

function AncestorsBlessingRewardPreView:initView()
	CCLoadSprite:call("loadDynamicResourceByName", "57394_face")
	self.ui.m_titleLabel:setString(getLang(self.m_title))
	
	registerTouchHandler(self)

	local list_size = self.ui.m_nodeList:getContentSize()
    self.m_tabView = cc.TableView:create(list_size)
    self.m_tabView:setTag(1234)
    self.m_tabView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
    self.m_tabView:setVerticalFillOrder(cc.TABLEVIEW_FILL_TOPDOWN)
    self.m_tabView:setDelegate()
    self.m_tabView:registerScriptHandler(function(tview, cell) self:tableCellTouched(tview, cell)           end, cc.TABLECELL_TOUCHED)
    self.m_tabView:registerScriptHandler(function(tview, idx)  return self:cellSizeForTable(tview, idx)     end, cc.TABLECELL_SIZE_FOR_INDEX)
    self.m_tabView:registerScriptHandler(function(tview)       return self:numberOfCellsInTableView(tview)  end, cc.NUMBER_OF_CELLS_IN_TABLEVIEW)
    self.m_tabView:registerScriptHandler(function(tview, idx)  return self:tableCellAtIndex(tview, idx)     end, cc.TABLECELL_SIZE_AT_INDEX)
	self.ui.m_nodeList:addChild(self.m_tabView, 1)
	self.m_tabView:reloadData()

	return true
end

-- TableView
function AncestorsBlessingRewardPreView:cellSizeForTable(tview, idx)
	local width, height = 556, 50
	if idx < #self.m_rewardData then
		local data = self.m_rewardData[idx+1].data
		local keys = table.keys(data)
		width, height = 556, 50 + math.ceil(#keys/5) * 90
	end
	return width, height
end

function AncestorsBlessingRewardPreView:tableCellAtIndex(tview, idx)
    if idx >= #self.m_rewardData then
        return nil
    end
    
    local cell = tview:dequeueCell()
    if idx < #self.m_rewardData then
        local data = self.m_rewardData[idx+1]
		local payed = true
		if idx + 1 == 2 then payed = self.isHighPayed end
		if idx + 1 == 3 then payed = self.isSuperPayed end

        if cell then
            cell:setData(data, idx + 1, payed)
        else
            cell = Drequire("game.civilization.Blessing.AncestorsBlessingRewardPreCell"):create(data, idx + 1, payed)
        end
    end
    return cell
end

function AncestorsBlessingRewardPreView:tableCellTouched(tview, cell)
    
end

function AncestorsBlessingRewardPreView:numberOfCellsInTableView(tview)
    return #self.m_rewardData
end

function AncestorsBlessingRewardPreView:onEnter( )

end

function AncestorsBlessingRewardPreView:onExit( )
	
end

function AncestorsBlessingRewardPreView:onTouchBegan(x, y)
	if not isTouchInside(self.ui.m_touchNode, x, y) then
		self.m_tp = ccp(x, y)
		self.m_tt = GlobalData:call("getTimeStamp")
		return true
	end

	return false
end

function AncestorsBlessingRewardPreView:onTouchEnded(x, y)
	if ccpDistance(self.m_tp, ccp(x, y)) > 10 then return end
	if self.m_tt - GlobalData:call("getTimeStamp") > 0 then return end
	self:call("closeSelf")
end

function AncestorsBlessingRewardPreView:onClickBtnClose()
	self:call("closeSelf")
end

return AncestorsBlessingRewardPreView