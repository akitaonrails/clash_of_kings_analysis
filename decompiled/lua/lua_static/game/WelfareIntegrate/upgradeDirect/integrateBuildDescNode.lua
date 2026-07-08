local integrateBuildDescNode = class('integrateBuildDescNode', cc.Layer)

function integrateBuildDescNode:ctor(size, desc, mgr)
    self.size = size
    self.desc = desc
    self.mgr = mgr

    self:setContentSize(size)
    self:initDesc()
end

function integrateBuildDescNode:initDesc()
    local tempLabel = cc.Label:createWithSystemFont(self.desc, "Helvetica", 18, cc.size(560, 0))
    self.descHeight = tempLabel:getContentSize().height

    self.tableSource = {}
    table.insert(self.tableSource, 
    {
        desc = self.desc,
        height = self.descHeight,
    })

    local configData = self.mgr:getConfigData()
    local panel_title_2 = splitString(configData.panel_title_2, "|")
    table.insert(self.tableSource,
        {
            title = panel_title_2,
        }
    )

    local desConfig = self.mgr:getDesConfig()
    for _, data in ipairs4ScatteredT(desConfig) do
        table.insert(self.tableSource, data)        
    end
    
    dump(self.tableSource, "self.tableSource")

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

function integrateBuildDescNode:cellSizeForTable(tab, idx)
    local data = self.tableSource[idx + 1]
    if data.desc then
        return 600, self.descHeight + 18
    elseif data.title then
        return 600, 38
    else
        return 600, 38
    end
end

function integrateBuildDescNode:tableCellAtIndex(tab, idx)
    local data = self.tableSource[idx + 1]

    local cell = tab:dequeueCell()
    if cell then
        cell:refreshCell(data, idx)
    else
        cell = Drequire("game.WelfareIntegrate.upgradeDirect.integrateBuildDescCell").new(data, idx)
    end

	return cell
end

function integrateBuildDescNode:numberOfCellsInTableView(tab)
    return #self.tableSource
end

return integrateBuildDescNode