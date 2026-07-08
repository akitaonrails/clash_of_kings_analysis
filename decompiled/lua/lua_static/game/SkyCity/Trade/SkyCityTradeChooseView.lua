-- 交易-物品选择
local SkyCityTradeChooseView = class("SkyCityTradeChooseView",
    function()
        return PopupBaseView:create()
    end
)

function SkyCityTradeChooseView:create(posIndex, extraIds)
    local view = SkyCityTradeChooseView.new()
    Drequire("game.SkyCity.Trade.SkyCityTradeChooseView_ui"):create(view, 0)
	if view:initView(posIndex,extraIds) == false then
		return nil
	end
  	return view
end

function SkyCityTradeChooseView:initView(posIndex, extraIds)
    self.ctl = require("game.SkyCity.Trade.SkyCityTradeController").getInstance()
    self.ctlOrnament = require("game.SkyCity.Ornament.SkyCityOrnamentController").getInstance()
    
    self.choosePosIdx = posIndex
    self.extraIds = extraIds
    self.canExpand = true
    self.curExpandCellIndex = nil
    self.scTransactionCfg = self.ctl:getSCTransactionCfg()
    self.ornamentData = {}

    self:createList()
    self:createEditInput()
    self:setSearchVisible(true)
    self:updateList(nil, true)

    registerTouchHandler(self)
    return true
end

function SkyCityTradeChooseView:createList()
    local viewSize = self.ui.m_listNode:getContentSize() --cc.size(550,600) --
    
    local listView = cc.TableView:create(viewSize)
    listView:setViewSize(viewSize)
    listView:setPosition(CCPoint(0,0))
    listView:setScale(1.0)
    listView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
    listView:setVerticalFillOrder(cc.TABLEVIEW_FILL_TOPDOWN)
    listView:setDelegate()
    listView:registerScriptHandler(function(tab, idx) return self:cellSizeForTable(tab, idx) end, cc.TABLECELL_SIZE_FOR_INDEX)
    listView:registerScriptHandler(function(tab, idx) return self:tableCellAtIndex(tab, idx) end, cc.TABLECELL_SIZE_AT_INDEX)
    listView:registerScriptHandler(function(tab) return self:numberOfCellsInTableView(tab) end, cc.NUMBER_OF_CELLS_IN_TABLEVIEW)
    self.listView = listView
    self.ui.m_listNode:addChild(listView)
end

function SkyCityTradeChooseView:createEditInput()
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

function SkyCityTradeChooseView:setSearchVisible(value)
    if self.searchText ~= nil then 
        tolua.cast(self.searchText, "cc.Node"):setVisible(value)
    end
    if self.listView ~= nil then 
        self.listView:setVisible(value)
    end
end

function SkyCityTradeChooseView:forceUpdate()
    self:updateList("")
end

function SkyCityTradeChooseView:updateList(searchName, isReqData)
    local data = {}
    if isReqData then
        self:getOrnamentData(searchName)
        self:getGoodsData(searchName)
    end
    table.append(data,self.ornamentData)
    table.append(data,self.goodsIds)
    self.tempGoodDatas = self:getShowData(data, searchName)
    self.listView:reloadData()
end

-- 通过类型获取道具ids (箱子的类型为 116; 其他道具类型为 102)
function SkyCityTradeChooseView:getGoodsDataByType(tType)
    local tempAllIds = {}
    local itemArr = ToolController:call("getToolIdsByType", tType)
    local itemIdTbl = arrayToLuaTable(itemArr)
    for k, v in pairs(itemIdTbl) do
        local tinfo = ToolController:call("getToolInfoForLua", v)
        if tinfo and tinfo:call("getCNT") > 0 then 
            local obj = {}
            obj.id = v
            obj.name = getLang(tinfo:getProperty("name"))
            obj.uuid = tinfo:call("getUuid") or ""
            table.insert(tempAllIds, obj)
        end
    end
    return tempAllIds
end

function SkyCityTradeChooseView:getGoodsData(searchName)
    local boxItemIdTbl = self:getGoodsDataByType(116, 1)
    local allIds = {}
    table.append(allIds,boxItemIdTbl)
    -- 可交易ids
    self.goodsIds = {}
    for k, v in pairs(allIds) do
        local tCfgData = self.scTransactionCfg[tostring(v.id)]
        if v and not self.extraIds[v.id] and tCfgData then
            v.scItemType = tonumber(tCfgData.type)
            v.transactionCfg = tCfgData
            table.insert(self.goodsIds, v)
        end
    end
end

function SkyCityTradeChooseView:getOrnamentData(searchName)
    self.ctlOrnament:reqList(function(tbl)
        -- 堆叠
        self.ornaments = {} 
        for k, v in pairs(tbl) do
            local eKey = string.format("%s_%d",v.configId,v.level)
            local tCfgData = self.scTransactionCfg[v.configId]
            if v and not self.extraIds[eKey] and tCfgData and not self.ctlOrnament:isUseDecorations(v) then
                if not self.ornaments[eKey] then
                    local honorNum = atoi(self.ctlOrnament:findLevelConfigByLevel(v.level))
                    self.ornaments[eKey] = {
                        configId = v.configId,
                        level = v.level,
                        scItemType = tonumber(tCfgData.type),
                        transactionCfg = tCfgData,
                        quality = v.config.quality,
                        config = v.config,
                        honor = honorNum,
                    }
                    self.ornaments[eKey].list = {}
                end
                table.insert(self.ornaments[eKey].list, v)
            end
        end
        self.ornamentData = {}
        for key, value in pairs(self.ornaments) do
            value.count = #value.list
            if CCCommonUtilsForLua:isFunOpenByKey("decoration_stack") and #value.list>0 then
                value.count = value.list[1].count
            end
            table.insert(self.ornamentData, value)
        end
        
        self:updateList(searchName, false)
    end)
end

function SkyCityTradeChooseView:getShowData(allIds, searchName)
	local listData = {}
    if searchName == nil or string.isNilOrEmpty(searchName) then 
        listData = allIds
    else
        for k, v in pairs(allIds) do
            if string.match(v.name, searchName) then
                table.insert(listData, v)
            end
        end
    end

    local function sortFunc(a, b)
        if a.scItemType == b.scItemType then
            if a.scItemType == self.ctl.SCTradeItemType.Ornament then
                if atoi(a.quality) == atoi(b.quality) then
                    if atoi(a.honor) == atoi(b.honor) then
                        return tonumber(a.configId) > tonumber(b.configId)
                    else
                        return atoi(a.honor) > atoi(b.honor)
                    end
                else
                    return atoi(a.quality) > atoi(b.quality)
                end
            else
                return tonumber(a.id) > tonumber(b.id)
            end
        else
            return a.scItemType < b.scItemType
        end
    end
    table.sort(listData, sortFunc)
    
    local showMaxCount = 4
    local arr44 = {}
    local groupIndex = 0
    local index = 0
    for _, v in pairs(listData) do
        v.uidata = {}
        v.uidata.selected = false
        v.showSelectBg = true
        local i = math.floor(index/showMaxCount)
        if i ~= groupIndex then 
            groupIndex = i
        end
        if arr44[groupIndex+1] == nil then 
            arr44[groupIndex+1] = {}
        end
        table.insert(arr44[groupIndex+1], v)
        index = index+1
    end
    listData = arr44

    return listData
end

function SkyCityTradeChooseView:cellExpand(cellIndex, isExpand, itemData)
    self.cellSelectItemData = itemData
    if self.curListPos == nil then 
        self.curListPos = ccp(0, 0)
    end
    self.curListPos.x = self.listView:getContentOffset().x
    self.curListPos.y = self.listView:getContentOffset().y
    
    if not isExpand then 
        if self.canExpand and self.curListPos.y ~= 0 then 
            self.curListPos.y = self.curListPos.y + 254
        end
        for _, v in pairs(self.tempGoodDatas[cellIndex+1]) do
            v.uidata.selected = false
        end
        self.curExpandCellIndex = nil
        self.listView:reloadData()
        if self.canExpand then 
            self.listView:setContentOffset(self.curListPos)
        end
        return
    end
    
    if self.curExpandCellIndex == cellIndex then return end
    if self.curExpandCellIndex ~= nil then 
        for _, v in pairs(self.tempGoodDatas[self.curExpandCellIndex+1]) do
            v.uidata.selected = false
        end
    else
        if self.canExpand and self.curListPos.y ~= 0 then 
            self.curListPos.y = self.curListPos.y - 254
        end
    end
    self.curExpandCellIndex = cellIndex
    self.listView:reloadData()
    if self.canExpand then 
        self.listView:setContentOffset(self.curListPos)
    end
end

function SkyCityTradeChooseView:onEnter()
    registerScriptObserver(self, self.forceUpdate, MSG_REFREASH_TOOL_DATA)
    gNotifierCenter:listen("SkyCityItemExpand", self.cellExpand, self)
    gNotifierCenter:listen("SCTradeNumConfirm", self.onCloseClick, self)
end

function SkyCityTradeChooseView:onExit()
    unregisterScriptObserver(self, MSG_REFREASH_TOOL_DATA)
    gNotifierCenter:ignore("SkyCityItemExpand", self.cellExpand, self)
    gNotifierCenter:ignore("SCTradeNumConfirm", self.onCloseClick, self)
end

function SkyCityTradeChooseView:onClickSearch()
    self.searchText = tolua.cast(self.searchText, "InputFieldMultiLine")
    local text = self.searchText:call("getText")
    if string.isNilOrEmpty(text) then return end
    self:updateList(text)
end

function SkyCityTradeChooseView:onClickClear()
    self.searchText = tolua.cast(self.searchText, "InputFieldMultiLine")
    self.searchText:call("setText", "")
    self:updateList()
end

function SkyCityTradeChooseView:onTouchBegan(x, y)
	if not isTouchInside(self.ui.m_touchNode, x, y) then
		self.m_tp = ccp(x, y)
		self.m_tt = GlobalData:call("getTimeStamp")
		return true
	end

	return false
end

function SkyCityTradeChooseView:onTouchEnded(x, y)
	if ccpDistance(self.m_tp, ccp(x, y)) > 10 then return end
	if self.m_tt - GlobalData:call("getTimeStamp") > 0 then return end
	self:call("closeSelf")
end

function SkyCityTradeChooseView:onCloseClick()
	self:call("closeSelf")
end

function SkyCityTradeChooseView:cellSizeForTable(tabView, idx)
    if not self.canExpand then 
        return 550, 126
    end
    if self.curExpandCellIndex == idx then 
        return 550, 380
    else
        return 550, 126
    end
end

function SkyCityTradeChooseView:tableCellAtIndex(tabView, idx)
    if idx >= table.getn(self.tempGoodDatas) then return end
    local cell = tabView:dequeueCell()
    if not cell then
        local node = Drequire("game.SkyCity.Trade.SkyCityTradeItemCell"):create()
        node:setTag(666)
        cell = cc.TableViewCell:create()
        cell:addChild(node)
    end

    local node = cell:getChildByTag(666)
    if node then node:refreshCell(self.tempGoodDatas[idx + 1], idx, self.canExpand, self.choosePosIdx) end
    return cell
end

function SkyCityTradeChooseView:numberOfCellsInTableView(table)
    if self.tempGoodDatas == nil then return 0 end
    return #self.tempGoodDatas
end

return SkyCityTradeChooseView