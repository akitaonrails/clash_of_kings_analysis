local BaseFilter = class("BaseFilter", cc.Layer)

function BaseFilter:ctor(data, size, cellHeight)
    self.data = data or {}
    self.size = size or cc.size(270, 540)
    self.cellHeight = cellHeight or 48
    self:initFilter()
end

function BaseFilter:initFilter()
    self:setContentSize(self.size)

    self.bg = CCLoadSprite:call("createScale9Sprite", "BG_tanchukuang02.png")
    self.bg:setPreferredSize(self.size)
    self.bg:setAnchorPoint(ccp(0, 0))
    self:addChild(self.bg)

    self:initTableView()

    registerTouchHandler(self)
    self:setSwallowsTouches(true)
end

function BaseFilter:initTableView()
    self.tableView = cc.TableView:create(self.size)
    self.tableView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
    self.tableView:setVerticalFillOrder(cc.TABLEVIEW_FILL_TOPDOWN)
    self.tableView:setAnchorPoint(ccp(0, 0))
    self.tableView:setDelegate()
    self.tableView:registerScriptHandler(function(tab, idx) return self:cellSizeForTable(tab, idx) end, cc.TABLECELL_SIZE_FOR_INDEX)
    self.tableView:registerScriptHandler(function(tab, idx) return self:tableCellAtIndex(tab, idx) end, cc.TABLECELL_SIZE_AT_INDEX)
    self.tableView:registerScriptHandler(function(tab) return self:numberOfCellsInTableView(tab) end, cc.NUMBER_OF_CELLS_IN_TABLEVIEW)
    self.tableView:registerScriptHandler(function(tab, cell) self:tableCellTouched(tab, cell) end, cc.TABLECELL_TOUCHED)
    self.tableView:reloadData()
    self:addChild(self.tableView)
end

function BaseFilter:getCellPath()
    --override me if necessary
    return "game.components.BaseFilterCell"
end

function BaseFilter:cellSizeForTable(tab, idx)
    --override me if necessary
    return self.size.width, self.cellHeight
end

function BaseFilter:tableCellAtIndex(tab, cIdx)
    local luaIdx = cIdx + 1
    
    if luaIdx > table.getn(self.data) then return end
    
    local cell = tab:dequeueCell()
    if not cell then
        local cellPath = self:getCellPath()
		cell = Drequire(cellPath).new(self.size.width, self.cellHeight)
    end

    cell:refreshCell(self.data[luaIdx], luaIdx)

	return cell
end

function BaseFilter:numberOfCellsInTableView(tab)
    return table.getn(self.data)
end

function BaseFilter:tableCellTouched(tab, cell)
    if tab and cell then
        self:removeFromParent()
        self:notifyView(cell.info)
    end
end

function BaseFilter:notifyView(data)
    --override me if necessary
    local postKey = data.postKey
    local pDict = luaToDict(data)
    CCSafeNotificationCenter:postNotification(postKey, pDict)
end

function BaseFilter:notifyClose()
    CCSafeNotificationCenter:postNotification("msg.filter.close")
end

function BaseFilter:onTouchBegan(x, y)
    if not isTouchInside(self.bg, x, y) then
        self.touchStartPoint = ccp(x, y)
        return true
    end
end

function BaseFilter:onTouchEnded(x, y)
    if ccpDistance(self.touchStartPoint, ccp(x, y)) > 14 then return end

    self:removeFromParent()
    self:notifyClose()
end 

return BaseFilter

