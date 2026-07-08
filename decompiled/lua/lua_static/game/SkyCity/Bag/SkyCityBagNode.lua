
local SkyCityBagNode = class("SkyCityBagNode")


function SkyCityBagNode:create(node, viewSize)
    local n = SkyCityBagNode.new()
    n.viewSize = viewSize
    n:init(node)
    return n
end

function SkyCityBagNode:init(node)
    self.ui = node.ui
    self:createList()
    self:createEditInput()

    gNotifierCenter:listen("SkyCityBagSwitchType", self.switchType, self)
    gNotifierCenter:listen("SkyCityBagCellExpand", self.cellExpand, self)

    self:updateList()
    return true
end

function SkyCityBagNode:reqData()
    self.curExpandCellIndex = nil
    self:forceUpdate();
end

function SkyCityBagNode:forceUpdate()
    self.searchText = tolua.cast(self.searchText, "InputFieldMultiLine")
    local text = ""
    if self.searchText ~= nil then 
        self.searchText:call("getText")
    end
    self:updateList(text)
end

function SkyCityBagNode:onClickSearch()
    self.searchText = tolua.cast(self.searchText, "InputFieldMultiLine")
    local text = self.searchText:call("getText")
    if string.isNilOrEmpty(text) then return end
    self:updateList(text)
end

function SkyCityBagNode:onClickClear()
    self.searchText = tolua.cast(self.searchText, "InputFieldMultiLine")
    self.searchText:call("setText", "")
    self:updateList()
end

function SkyCityBagNode:updateList(searchName)
    --箱子的类型为 116
    --其他道具类型为 102
    local boxItemArr = ToolController:call("getToolIdsByType", 116)
    local boxItemIdTbl = arrayToLuaTable(boxItemArr)
    local otherItemArr = ToolController:call("getToolIdsByType", 102)
    local otherItemTbl = arrayToLuaTable(otherItemArr)

    -- dump(boxItemIdTbl)
    -- dump(otherItemTbl)
    local allIds = {}
    for k, v in pairs(boxItemIdTbl) do
        local tinfo = ToolController:call("getToolInfoForLua", v)
        if tinfo then
            if tinfo:call("getCNT") > 0 then 
                local obj = {}
                obj.id = v
                obj.name = ""
                local toolInfo = ToolController:call("getToolInfoForLua", tonumber(v))
                if toolInfo then
                    local name = toolInfo:getProperty("name")
                    obj.name = getLang(name)
                end
                
                table.insert(allIds, obj)
            end
        end
    end

    for k, v in pairs(otherItemTbl) do
        local tinfo = ToolController:call("getToolInfoForLua", v)
        if tinfo then
            if tinfo:call("getCNT") > 0 then 
                local name = CCCommonUtilsForLua:call("getPropByIdGroup","goods",v,"name")
                local obj = {}
                obj.id = v
                obj.name = ""
                local toolInfo = ToolController:call("getToolInfoForLua", tonumber(v))
                if toolInfo then
                    local name = toolInfo:getProperty("name")
                    obj.name = getLang(name)
                end
                table.insert(allIds, obj)
            end
        end
    end

    self.curExpandCellIndex = nil
    self.tempGoodDatas = nil
    if searchName == nil or string.isNilOrEmpty(searchName) then 
        self.tempGoodDatas = allIds
    else
        self.tempGoodDatas = {}
        for k, v in pairs(allIds) do
            if string.match(v.name,  searchName) then
                table.insert(self.tempGoodDatas, v)
            end
        end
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
    self.listView:reloadData()
end

function SkyCityBagNode:clean()
    gNotifierCenter:ignore("SkyCityBagCellExpand", self.cellExpand, self)
    gNotifierCenter:ignore("SkyCityBagItemChanged", self.bagItemChanged, self)
end

function SkyCityBagNode:createEditInput()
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
    self.ui.m_bageditNode:addChild(tolua.cast(self.searchText, "cc.Node"))
end

function SkyCityBagNode:setSearchVisible(value)
    if self.searchText ~= nil then 
        tolua.cast(self.searchText, "cc.Node"):setVisible(value)
    end
    if self.listView ~= nil then 
        self.listView:setVisible(value)
    end
end

function SkyCityBagNode:bagItemChanged()
    self.searchText = tolua.cast(self.searchText, "InputFieldMultiLine")
    local text = self.searchText:call("getText")
    self:updateList(text)
end

function SkyCityBagNode:cellExpand(cellIndex, isExpand)
    if self.curListPos == nil then 
        self.curListPos = ccp(0, 0)
    end
    self.curListPos.x = self.listView:getContentOffset().x
    self.curListPos.y = self.listView:getContentOffset().y

    if not isExpand then 
        if  self.curListPos.y ~= 0 then 
            self.curListPos.y = self.curListPos.y + 254
        end
        -- self.needRetractCellIndex = self.curExpandCellIndex
        for _, v in pairs(self.tempGoodDatas[self.curExpandCellIndex+1]) do
            v.uidata.selected = false
        end

        self.curExpandCellIndex = nil
        self.listView:reloadData()
        self.listView:setContentOffset(self.curListPos)
        return
    end
    
    if self.curExpandCellIndex == cellIndex then return end
    if self.curExpandCellIndex ~= nil then 
        -- self.needRetractCellIndex = self.curExpandCellIndex
        for _, v in pairs(self.tempGoodDatas[self.curExpandCellIndex+1]) do
            v.uidata.selected = false
        end

    else
        if  self.curListPos.y ~= 0 then 
            self.curListPos.y = self.curListPos.y - 254
        end
    end
    self.curExpandCellIndex = cellIndex
    self.listView:reloadData()
    self.listView:setContentOffset(self.curListPos)
end

function SkyCityBagNode:createList()
    local viewSize = self.viewSize
    viewSize.height = viewSize.height - 250
    self.listSize = self.viewSize
    
    self.listView = cc.TableView:create(viewSize)
    self.listView:setViewSize(viewSize)
    self.listView:setPosition(CCPoint(0,0))
    self.listView:setScale(1.0)
    self.listView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
    self.listView:setVerticalFillOrder(cc.TABLEVIEW_FILL_TOPDOWN)
    self.listView:setDelegate()
    -- self.listView:registerScriptHandler(function(tab) return self:scrollViewDidScroll(tab) end, cc.SCROLLVIEW_SCRIPT_SCROLL)
    self.listView:registerScriptHandler(function(tab, idx) return self:cellSizeForTable(tab, idx) end, cc.TABLECELL_SIZE_FOR_INDEX)
    self.listView:registerScriptHandler(function(tab, idx) return self:tableCellAtIndex(tab, idx) end, cc.TABLECELL_SIZE_AT_INDEX)
    self.listView:registerScriptHandler(function(tab) return self:numberOfCellsInTableView(tab) end, cc.NUMBER_OF_CELLS_IN_TABLEVIEW)
    self.ui.m_baglistNode:addChild(self.listView)
end

function SkyCityBagNode:cellSizeForTable(tabView, idx)
    if self.curExpandCellIndex == idx then 
        return 640, 380
    else
        return 640, 126
    end
end

function SkyCityBagNode:tableCellAtIndex(tabView, idx)
    if idx >= table.getn(self.tempGoodDatas) then return end
    local cell = tabView:dequeueCell()
    if not cell then
        local node = Drequire("game.SkyCity.Bag.SkyCityBagGoodsCell"):create()
        node:setTag(666)
        cell = cc.TableViewCell:create()
        cell:addChild(node)
    end

    local node = cell:getChildByTag(666)
    if node then node:refreshCell(self.tempGoodDatas[idx + 1], idx) end
    return cell
end

function SkyCityBagNode:numberOfCellsInTableView(table)
    if self.tempGoodDatas == nil then return 0 end
    return #self.tempGoodDatas
end


return SkyCityBagNode