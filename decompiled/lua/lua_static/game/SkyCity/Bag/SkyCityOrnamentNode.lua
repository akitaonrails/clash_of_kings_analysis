

local SkyCityOrnamentNode = class("SkyCityOrnamentNode")

function SkyCityOrnamentNode:create(node, viewSize, onSelectCallback)
    local n = SkyCityOrnamentNode.new()
    n.viewSize = viewSize
    n:init(node, onSelectCallback)
    return n
end

function SkyCityOrnamentNode:init(node, onSelectCallback)
    self.ui = node.ui
    self.ctl = require("game.SkyCity.Ornament.SkyCityOrnamentController").getInstance()
    self.onSelectCallback = onSelectCallback
    self:createList()
    self:createEditInput()
    self:addFilterLayer(node)

    self:reqData()

    gNotifierCenter:listen("SkyCityUpdateAllData", self.updateAllData, self)
    gNotifierCenter:listen("SkyCityOrnamentExpand", self.cellExpand, self)
end

function SkyCityOrnamentNode:reqData()
    self.curExpandCellIndex = nil
    local function callback(tbl)
        self.tempGoodDatas = tbl
        self:updateList("all")
        
        self:filterUpdate(true)
    end

    self.ctl:reqList(callback)
end

function SkyCityOrnamentNode:clean()
    gNotifierCenter:ignore("SkyCityUpdateAllData", self.updateAllData, self)
    gNotifierCenter:ignore("SkyCityOrnamentExpand", self.cellExpand, self)
end

function SkyCityOrnamentNode:cellExpand(cellIndex, isExpand, itemData)
    if self.curListPos == nil then 
        self.curListPos = ccp(0, 0)
    end
    self.curListPos.x = self.listView:getContentOffset().x
    self.curListPos.y = self.listView:getContentOffset().y

    self.cellSelectItemData = itemData
    if not isExpand then 
        if self.curListPos.y ~= 0 then 
            self.curListPos.y = self.curListPos.y + 254
        end
        for _, v in pairs(self.tempGoodDatas[cellIndex+1]) do
            v.uidata.selected = false
        end

        self.curExpandCellIndex = nil
        self.listView:reloadData()
        self.listView:setContentOffset(self.curListPos)
        return
    end

    if self.curExpandCellIndex == cellIndex then return end
    if self.curExpandCellIndex ~= nil then 
        for _, v in pairs(self.tempGoodDatas[self.curExpandCellIndex+1]) do
            v.uidata.selected = false
        end
    else
        if self.curListPos.y ~= 0 then 
            self.curListPos.y = self.curListPos.y - 254
        end
    end
    self.curExpandCellIndex = cellIndex
    self.listView:reloadData()
    self.listView:setContentOffset(self.curListPos)
end

function SkyCityOrnamentNode:updateList(selectType, excludeType, excluedUsed, searchName)
    self.tempGoodDatas = nil
    if searchName == nil or string.isNilOrEmpty(searchName) then 
        self.tempGoodDatas = self.ctl:findOrnamentDatasByType(selectType, excludeType, excluedUsed)
    else
        self.tempGoodDatas = self.ctl:findOrnamentDatasByTypeAndName(selectType, excludeType, excluedUsed, searchName)
    end
    
    local arr44 = {}
    local groupIndex = 0
    local index = 0
    for _, v in pairs(self.tempGoodDatas) do
        v.uidata = {}
        v.uidata.selected = false
        local i = math.floor(index/4)
        if i ~= groupIndex then 
            groupIndex = i
        end
        if arr44[groupIndex+1] == nil then 
            arr44[groupIndex+1] = {}
        end
        table.insert(arr44[groupIndex+1], v)
        index = index+1
    end
    self.tempGoodDatas = arr44
    -- dump(self.tempGoodDatas)
    self.tempGoodDatasCache = self.tempGoodDatas
    self.listView:reloadData()
end

function SkyCityOrnamentNode:filterUpdate(isSort, showState)
    if not self.filter then return end
    local callback = function(data)
        self:updateFilterData(data)
    end
    self.filter:setData(self.tempGoodDatasCache, callback)
    if isSort then
        self.filter:sortData()
    end
    if showState ~= nil then
        self.filter:setVisible(showState)
    end
end

function SkyCityOrnamentNode:onShaixuanClick()
    self:filterUpdate(false, true)
end

function SkyCityOrnamentNode:updateAllData()
    self.curExpandCellIndex = nil
    self.resetAllData = true

    self.searchText = tolua.cast(self.searchText, "InputFieldMultiLine")
    local text = self.searchText:call("getText")

    self:updateList("all", nil, false, text)

    self:filterUpdate(true)
end

function SkyCityOrnamentNode:updateFilterData(data)
    self.curExpandCellIndex = nil
    self.resetAllData = true

    self.searchText = tolua.cast(self.searchText, "InputFieldMultiLine")
    local text = self.searchText:call("getText")

    self.tempGoodDatas = data
    local arr44 = {}
    local groupIndex = 0
    local index = 0
    for _, v in pairs(self.tempGoodDatas) do
        v.uidata = {}
        v.uidata.selected = false
        local i = math.floor(index/4)
        if i ~= groupIndex then 
            groupIndex = i
        end
        if arr44[groupIndex+1] == nil then 
            arr44[groupIndex+1] = {}
        end
        table.insert(arr44[groupIndex+1], v)
        index = index+1
    end
    self.tempGoodDatas = arr44
    self.listView:reloadData()

    self.resetAllData = nil
end

function SkyCityOrnamentNode:addFilterLayer(node) 
    if self.filter == nil then 
        self.filter = Drequire("game.SkyCity.Bag.SkyCityOrnamentFilterLayer"):create()
        self.filter:setPositionX(120)
        local viewSize = node:getContentSize()

        self.filter:setPositionY(viewSize.height - 630)
        self.ui.m_ornamentNode:addChild(self.filter)
        self.filter:setVisible(false)
    end
end

function SkyCityOrnamentNode:onClickClear()
    self.searchText = tolua.cast(self.searchText, "InputFieldMultiLine")
    self.searchText:call("setText", "")
    self:updateAllData()
end

function SkyCityOrnamentNode:onClickSearch()
    self.searchText = tolua.cast(self.searchText, "InputFieldMultiLine")
    local text = self.searchText:call("getText")
    if string.isNilOrEmpty(text) then return end
    self:updateAllData()
end

function SkyCityOrnamentNode:createEditInput()
     --输入框
     local editSize = self.ui.m_editNode:getContentSize()
     self.searchText = InputFieldMultiLine:call("create", editSize, "", 20)
     self.searchText:call("setAddH", 5)
     self.searchText:call("setMaxChars", 35)
     self.searchText:call("setLineNumber", 1)
     self.searchText:call("setFontColor", cc.c3b(255,255,255))	
     self.searchText:call("setSwallowsTouches", true)
     self.searchText:call("setMoveFlag", true)
     self.searchText:call("setcalCharLen", true)
     self.searchText:call("setOnlySingleLine", true)
     self.searchText:call("setPlaceHolder", getLang("134110"))	-- 134110=请输入文本……
     tolua.cast(self.searchText, "cc.Node"):setPosition(ccp(0, 10))
     tolua.cast(self.searchText, "cc.Node"):setAnchorPoint(ccp(0, 0))
     self.ui.m_editNode:addChild(tolua.cast(self.searchText, "cc.Node"))
end

function SkyCityOrnamentNode:setSearchVisible(value)
    if self.searchText ~= nil then 
        tolua.cast(self.searchText, "cc.Node"):setVisible(value)
    end
    if self.listView ~= nil then 
        self.listView:setVisible(value)
    end
end

function SkyCityOrnamentNode:createList()
    local viewSize = self.viewSize
    viewSize.height = viewSize.height - 250
    self.listSize = self.viewSize

    self.listView = cc.TableView:create(self.listSize)
    self.listView:setViewSize(self.listSize)
    self.listView:setPosition(CCPoint(0, 0))
    self.listView:setScale(1.0)
    self.listView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
    self.listView:setVerticalFillOrder(cc.TABLEVIEW_FILL_TOPDOWN)
    self.listView:setDelegate()
    -- self.listView:registerScriptHandler(function(tab) return self:scrollViewDidScroll(tab) end, cc.SCROLLVIEW_SCRIPT_SCROLL)
    self.listView:registerScriptHandler(function(tab, idx) return self:cellSizeForTable(tab, idx) end, cc.TABLECELL_SIZE_FOR_INDEX)
    self.listView:registerScriptHandler(function(tab, idx) return self:tableCellAtIndex(tab, idx) end, cc.TABLECELL_SIZE_AT_INDEX)
    self.listView:registerScriptHandler(function(tab) return self:numberOfCellsInTableView(tab) end, cc.NUMBER_OF_CELLS_IN_TABLEVIEW)
    self.ui.m_listNode:addChild(self.listView)
end

function SkyCityOrnamentNode:cellSizeForTable(tabView, idx)
    if self.curExpandCellIndex == idx then 
        return 640, 380
    else
        return 640, 126
    end
end

function SkyCityOrnamentNode:tableCellAtIndex(tabView, idx)
    if idx >= table.getn(self.tempGoodDatas) then return end
    local cell = tabView:dequeueCell()
    if not cell then
        local node = Drequire("game.SkyCity.Ornament.SkyCityOrnamentCell"):create(self.onSelectCallback)
        node:setTag(666)
        cell = cc.TableViewCell:create()
        cell:addChild(node)
    end

    local node = cell:getChildByTag(666)
    if node then node:refreshCell(self.tempGoodDatas[idx + 1], idx) end
    return cell
end

function SkyCityOrnamentNode:numberOfCellsInTableView(table)
    if self.tempGoodDatas == nil then return 0 end
    return #self.tempGoodDatas
end

return SkyCityOrnamentNode