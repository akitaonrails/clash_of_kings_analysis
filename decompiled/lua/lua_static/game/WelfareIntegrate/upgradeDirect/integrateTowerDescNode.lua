local integrateTowerDescNode = class("integrateTowerDescNode", Drequire("game.WelfareIntegrate.upgradeDirect.integrateScienceDescNode"))

function integrateTowerDescNode:initSourceData()
    self.tableSource = {}
    
    local desConfig = self.mgr:getDesConfig()

    local hashmap = {}
    for _, data in ipairs4ScatteredT(desConfig) do
        local book = CCCommonUtilsForLua:getPropByIdGroup("saga_tower_science_base", data.sagaTowerId, "book")
        hashmap[book] = hashmap[book] or {}
        
        if not hashmap[book].book then
            hashmap[book].book = book
            hashmap[book].icon = CCCommonUtilsForLua:getPropByIdGroup("saga_tower_science_base", data.sagaTowerId, "book_icon")
            hashmap[book].name = CCCommonUtilsForLua:getPropByIdGroup("saga_tower_science_base", data.sagaTowerId, "book_name")
            hashmap[book].chapters = {}
        end

        local chapterName = CCCommonUtilsForLua:getPropByIdGroup("saga_tower_science_base", data.sagaTowerId, "chapter_name")
        hashmap[book].chapters[chapterName] = hashmap[book].chapters[chapterName] or {}

        table.insert(hashmap[book].chapters[chapterName], data)
    end

    for _, data in ipairs4ScatteredT(hashmap) do
        table.insert(self.tableSource, data)
    end

    local temp = {}
    self.showData = {}
    
    local function callback(book) self:showDetail(book) end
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

function integrateTowerDescNode:cellSizeForTable(tab, idx)
    return 600, 218
end

function integrateTowerDescNode:tableCellAtIndex(tab, idx)
    local data = self.showData[idx + 1]

    local cell = tab:dequeueCell()
    if cell then
        cell:refreshCell(data, idx)
    else
        cell = Drequire("game.WelfareIntegrate.upgradeDirect.integrateTowerDescCell").new(data, idx)
    end

	return cell
end

function integrateTowerDescNode:showDetail(book)
    self:setVisible(false)

    local node = Drequire("game.WelfareIntegrate.upgradeDirect.integrateTowerDetailNode").new(self.size, book)
    node.onExit = function() self:setVisible(true) end
    self:getParent():addChild(node)
end

return integrateTowerDescNode