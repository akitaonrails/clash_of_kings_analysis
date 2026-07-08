local SkyTreeSelectView = class("SkyTreeSelectView", PopupBaseView)

function SkyTreeSelectView:create(treeView) 
    local view = SkyTreeSelectView.new()
    Drequire("game.WelfareIntegrate.SkyTree.SkyTreeSelectView_ui"):create(view, 1)
    if view:initView(treeView) == false then
        return nil
    end
    return view
end

function SkyTreeSelectView:initView(view)
    self.m_view = view
    self.ctrl = require("game.WelfareIntegrate.SkyTree.SkyTreeController").getInstance()
    self:initTouchLayer()
    self:initHeadTableView()
    return true
end

function SkyTreeSelectView:initTouchLayer()
    self.touchLayer = cc.Layer:create()
    self:addChild(self.touchLayer)

    local function touchHandle( eventType, x, y )
        if eventType == "began" then
            return self:onTouchBegan(x, y)
        elseif eventType == "moved" then
            self:onTouchMoved(x, y)
        else
            self:onTouchEnded(x, y)
        end
    end

    self.touchLayer:registerScriptTouchHandler(touchHandle)
    self.touchLayer:setTouchEnabled(true)
    self.touchLayer:setSwallowsTouches(false)
end

function SkyTreeSelectView:onTouchBegan(x, y)
    if not isTouchInside(self.ui.m_touchNode,x,y) then
        return true
    end

    return false
end

function SkyTreeSelectView:onTouchMoved(x, y)
end

function SkyTreeSelectView:onTouchEnded(x, y)
    if not isTouchInside(self.ui.m_touchNode,x,y) then
        self:closeSelf()
    end
end

function SkyTreeSelectView:initHeadTableView()
    self.m_idx = -1
    self.m_cells = {}
    self.m_data = self.ctrl:getTreeInfoData()
    for i,v in ipairs(self.m_data) do
        v.isSelectTemp = v.isSelect
        if v.isSelect then
            self.m_idx = i
        end
    end
    local size = self.ui.m_contentNode1:getContentSize()
    self.m_tableView = CCTableView:create(cc.size(size.width - 20, size.height))
    self.m_tableView:setPositionX(10)
	self.m_tableView:setDirection(cc.SCROLLVIEW_DIRECTION_HORIZONTAL)
	self.m_tableView:setVerticalFillOrder(cc.TABLEVIEW_FILL_TOPDOWN)
	self.m_tableView:setDelegate()
	self.m_tableView:registerScriptHandler(function(tab, idx) return self:cellSizeForTable(tab, idx) end, cc.TABLECELL_SIZE_FOR_INDEX)
	self.m_tableView:registerScriptHandler(function(tab) return self:numberOfCellsInTableView(tab) end, cc.NUMBER_OF_CELLS_IN_TABLEVIEW)
	self.m_tableView:registerScriptHandler(function(tab, idx) return self:tableCellAtIndex(tab, idx) end, cc.TABLECELL_SIZE_AT_INDEX)
    self.ui.m_contentNode1:addChild(self.m_tableView)
    self.m_tableView:reloadData()
end

function SkyTreeSelectView:cellSizeForTable(tab, idx)
    return 150, 180
end

function SkyTreeSelectView:numberOfCellsInTableView(tab)
    return #self.m_data
end

function SkyTreeSelectView:tableCellAtIndex(tab, idx)    
    local cell = tab:dequeueCell()
    if not cell then
        cell = Drequire("game.WelfareIntegrate.SkyTree.SkyTreeTabCell"):create()
        table.insert(self.m_cells, cell)
    end
    cell:refreshCell(self, self.m_data[idx+1], idx)
    return cell
end

function SkyTreeSelectView:setCurrentTree(idx, isSelect)
    if self.m_idx ~= idx and self.m_idx ~= -1 then
        self.m_data[self.m_idx].isSelectTemp = false
    end
    if isSelect then
        self.m_idx = idx
    else
        self.m_idx = -1
    end
    for i,v in ipairs(self.m_cells) do
        v:setSelectState(false)
    end
    return true
end

function SkyTreeSelectView:setCurrentTreeOver()
    self.m_view:setCurrentTree(self.m_idx)
end

function SkyTreeSelectView:onClickBtn()
    self:setCurrentTreeOver()
    self:closeSelf()
end

return SkyTreeSelectView