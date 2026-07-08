local AllianceResourceView = class("AllianceResourceView", PopupBaseView)

function AllianceResourceView:create()
    local view = AllianceResourceView.new()
    Drequire("game.CommonPopup.CommonEmptyView_ui"):create(view, 1)
    view:initView()
    return view
end

function AllianceResourceView:ctor()
    --是否有联盟仓库
    self.hasWarehouse = false
    --联盟仓库状态
    self.warehouseStat = -1
    --联盟仓库位置
    self.warehousePointId = 0
    --是否可以捐献
    self.canDonate = false
    --展示数据
    self.showData = {}
end

function AllianceResourceView:initView()
    Drequire("game.alliance.AllianceCommandHelper").requestAllianceBuilding()

    local size = self.ui.m_listNode:getContentSize()
    self.m_tableView = CCTableView:create(size)
	self.m_tableView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
	self.m_tableView:setVerticalFillOrder(cc.TABLEVIEW_FILL_TOPDOWN)
	self.m_tableView:setDelegate()
	self.m_tableView:registerScriptHandler(function(tab, idx) return self:cellSizeForTable(tab, idx) end, cc.TABLECELL_SIZE_FOR_INDEX)
	self.m_tableView:registerScriptHandler(function(tab) return self:numberOfCellsInTableView(tab) end, cc.NUMBER_OF_CELLS_IN_TABLEVIEW)
	self.m_tableView:registerScriptHandler(function(tab, idx) return self:tableCellAtIndex(tab, idx) end, cc.TABLECELL_SIZE_AT_INDEX)
    self.ui.m_listNode:addChild(self.m_tableView)

    if size.height > 1000 then self.m_tableView:setTouchEnabled(false) end

    self.ui.m_titleTxt:setString(getLang("134114"))
    self.ui.m_tipBtn:setVisible(false)

    self:addLoadingAni()
end

function AllianceResourceView:addLoadingAni()
	local loading = CCLoadSprite:call("createSprite", "loading_1.png")
    loading:setAnchorPoint(ccp(0.5, 0.5))
    loading:setTag(6868)

	local cSize = self.ui.m_listNode:getContentSize()
	loading:setPosition(ccp(cSize.width / 2, cSize.height / 2))

	local rotateAction = cc.RotateTo:create(0.5, 720)
	local rotateForever = cc.RepeatForever:create(rotateAction)
	loading:runAction(rotateForever)
	self.ui.m_listNode:addChild(loading, 1000000)
end

function AllianceResourceView:removeLoadingAni()
	self.ui.m_listNode:removeChildByTag(6868)
end

function AllianceResourceView:updateView(params)
    self:removeLoadingAni()
    self.sourceData = dictToLuaTable(params)
    self.showData = {}
    self:checkWareHouse()

    local warehouseData = {
        dataType = "warehouse",
        res = self.sourceData.res,
        hasBuild = self.hasWarehouse,
        stat = self.warehouseStat,
        canDonate = self.canDonate,
        mainTitle = "134115",
        subTitle = "134116",
        btnTitle = "134119",
        pointId = self.warehousePointId,
    }
    table.insert(self.showData, warehouseData)

    local mineData = {
        dataType = "mine",
        res = clone(self.sourceData.res),
        mainTitle = "134117",
        subTitle = "134118",
        btnTitle = "115018",    --115018=查看
    }
    table.insert(self.showData, mineData)
    self.m_tableView:reloadData()
end

function AllianceResourceView:checkWareHouse()
    for _, build in ipairs(self.sourceData.territory or {}) do
        if atoi(build.type) == WorldCityType.tile_wareHouse then
            if build.stat and build.pointId and atoi(build.pointId) > 0 then 
                self.hasWarehouse = true
                self.warehouseStat = atoi(build.stat)
                self.warehousePointId = atoi(build.pointId)
                self.canDonate = (self.warehouseStat == 3)
            end
            break
        end
    end
end

function AllianceResourceView:onEnter()
    UIComponent:call("showPopupView", 1)
    registerScriptObserver(self, self.updateView, "al.territory.data.back")
end

function AllianceResourceView:onExit()
    unregisterScriptObserver(self, "al.territory.data.back")
end

function AllianceResourceView:cellSizeForTable(tab, idx)
    return 640, 500
end

function AllianceResourceView:numberOfCellsInTableView(tab)
    return #self.showData
end

function AllianceResourceView:tableCellAtIndex(tab, idx)
    if idx >= table.getn(self.showData) then return end
    
    local cell = tab:dequeueCell()
    if not cell then
        cell = Drequire("game.alliance.AllianceResourceCell"):create()
    end
    cell:refreshCell(self.showData[idx + 1], idx)
    return cell
end

function AllianceResourceView:onClickTip()

end

return AllianceResourceView