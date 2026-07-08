local integrateScienceDescNode = class('integrateScienceDescNode', cc.Layer)

function integrateScienceDescNode:ctor(size, _, mgr)
    self.size = size
    self.mgr = mgr

    self:setContentSize(size)
    self:initDesc()
end

function integrateScienceDescNode:initSourceData()
    self.tableSource = {}

    local desConfig = self.mgr:getDesConfig()

    local hashmap = {}
    for _, data in ipairs4ScatteredT(desConfig) do
        local scienceType = data.scienceType
        hashmap[scienceType] = hashmap[scienceType] or {}
        
        if not hashmap[scienceType].type then
            hashmap[scienceType].type = scienceType
            hashmap[scienceType].sciences = {}
        end

        table.insert(hashmap[scienceType].sciences, data)        
    end

    for _, data in ipairs4ScatteredT(hashmap) do
        table.insert(self.tableSource, data)
    end

    local temp = {}
    self.showData = {}
    
    local function callback(scienceType, sciences) 
        self:showDetail(scienceType, sciences) 
    end

    for _, unit in ipairs(self.tableSource) do
        unit.cb = callback
        table.insert(temp, unit)

        if table.getn(temp) == 3 then
            table.insert(self.showData, temp)
            temp = {}
        end
    end
    
    if table.getn(temp) > 0 then
        table.insert(self.showData, temp)
    end
end

function integrateScienceDescNode:initDesc()
    CCLoadSprite:call("loadDynamicResourceByName", "science")
    CCLoadSprite:call("loadDynamicResourceByName", "HighTech_face")

    CCLoadSprite:doResourceByCommonIndex(8, true)
    CCLoadSprite:doResourceByCommonIndex(502, true)
    CCLoadSprite:doResourceByCommonIndex(105, true)
    CCLoadSprite:doResourceByCommonIndex(4, true)
	CCLoadSprite:doResourceByCommonIndex(5, true)

    self:initSourceData()

    local tableView = cc.TableView:create(self.size)
    tableView:setVerticalFillOrder(cc.TABLEVIEW_FILL_TOPDOWN)
	tableView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
    tableView:setDelegate()
	tableView:registerScriptHandler(function(tab, idx) return self:cellSizeForTable(tab, idx) end, cc.TABLECELL_SIZE_FOR_INDEX)
	tableView:registerScriptHandler(function(tab, idx) return self:tableCellAtIndex(tab, idx) end, cc.TABLECELL_SIZE_AT_INDEX)
	tableView:registerScriptHandler(function(tab) return self:numberOfCellsInTableView(tab) end, cc.NUMBER_OF_CELLS_IN_TABLEVIEW)
    tableView:reloadData()
    self:addChild(tableView)
end

function integrateScienceDescNode:cellSizeForTable(tab, idx)
    return 600, 218
end

function integrateScienceDescNode:tableCellAtIndex(tab, idx)
    local data = self.showData[idx + 1]

    local cell = tab:dequeueCell()
    if cell then
        cell:refreshCell(data, idx)
    else
        cell = Drequire("game.WelfareIntegrate.upgradeDirect.integrateSciDescCell").new(data, idx)
    end

	return cell
end

function integrateScienceDescNode:numberOfCellsInTableView(tab)
    return #self.showData
end

function integrateScienceDescNode:showDetail(scienceType, sciences)
    self:setVisible(false)

    local node = Drequire("game.WelfareIntegrate.upgradeDirect.integrateSciDetailNode").new(self.size, scienceType, sciences)
    node.onExit = function() self:setVisible(true) end
    self:getParent():addChild(node)
end

return integrateScienceDescNode