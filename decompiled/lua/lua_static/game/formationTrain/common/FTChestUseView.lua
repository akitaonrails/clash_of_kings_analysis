-- @Author: yanwei
-- @Date:   2020-09-16 15:23:22
-- @Last Modified by:   yanwei
-- @Last Modified time: 2020-09-17 15:38:29
-- lua 的开宝箱界面  目前只支持单个类型
local FTChestUseViewCell = Drequire('game.formationTrain.common.FTChestUseViewCell')
local FTChestUseView = class('FTChestUseView', PopupBaseView)

local ChestType = {
	FormationTrain = 1, -- 阵法
	HeroBadge = 2, -- 信物
	Goods = 7, -- 道具
}

function FTChestUseView:create( listData, tpe, callback)
	if tpe == ChestType.FormationTrain then
		CCLoadSprite:call("loadDynamicResourceByName", "tactical_face")
		CCLoadSprite:call("loadDynamicResourceByName", "FormationTrain_face")
	elseif tpe == ChestType.HeroBadge then
		HeroBadgeController:getInstance():loadBadgeRes()
	end
	local view = FTChestUseView.new()
	 Drequire("game.formationTrain.common.FTChestUseView_ui"):create(view, 0)
	 if view:initView(listData, tpe, callback) then
	 	return view
	 end
end

function FTChestUseView:initView( listData, tpe, callback )
	registerTouchHandler(self)
	self.m_listData = listData
	self.m_tpe = tpe or ChestType.FormationTrain --展示的大类型 比如阵法等
	self.callback = callback
	self.m_tableView = self:createTableView()

	self.ui.m_titleLabel:setString(getLang("115216"));
	LuaScriptGuideController:getInstance():addUI("SkyHome_Bag_DrawClose_Btn", self.ui.m_closeBtn)
	return true
end

function FTChestUseView:createTableView(  )
	local tableView = cc.TableView:create(self.ui.m_tableNode:getContentSize())
	tableView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
	tableView:setVerticalFillOrder(cc.TABLEVIEW_FILL_TOPDOWN)
	tableView:setDelegate()
	tableView:registerScriptHandler(function(tab, idx) return self:cellSizeForTable(tab, idx) end, cc.TABLECELL_SIZE_FOR_INDEX)
	tableView:registerScriptHandler(function(tab, idx) return self:tableCellAtIndex(tab, idx) end, cc.TABLECELL_SIZE_AT_INDEX)
	tableView:registerScriptHandler(function(tab) return self:numberOfCellsInTableView(tab) end, cc.NUMBER_OF_CELLS_IN_TABLEVIEW)
	self.ui.m_tableNode:addChild(tableView)
	return tableView
end

function FTChestUseView:tableCellAtIndex( tab, idx )
	local cell = tab:dequeueCell()
	local tabIdx = idx+1
	if(not cell) then
		cell = FTChestUseViewCell:create()
	end
	cell:refreshCell(self.m_listData[tabIdx], idx, self.m_tpe)
	return cell
end

function FTChestUseView:cellSizeForTable( tab, idx )
	return 500, 80
end

function FTChestUseView:numberOfCellsInTableView( tab )
	return #self.m_listData
end

function FTChestUseView:onTouchBegan( x,y )
    self.touchType = 0
    if isTouchInside(self.ui.m_touchLayer,x,y) then
        self.touchType = 1
    end
    return true
end

function FTChestUseView:onTouchMoved(x,y)
    
end

function FTChestUseView:onTouchEnded( x,y )
    if not isTouchInside(self.ui.m_touchLayer,x,y) and self.touchType ~= 1 then
        self:call("closeSelf")
    end
end

function FTChestUseView:onEnter( ... )
	self.m_tableView:reloadData()
end

function FTChestUseView:onExit(  )
	
end

function FTChestUseView:onCloseClick(  )
	self:call("closeSelf")
	if self.callback then 
        self.callback()
    end
end
return FTChestUseView