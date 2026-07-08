local VoidBattlefieldProfitDetailNode = class("VoidBattlefieldProfitDetailNode", cc.Node)

function VoidBattlefieldProfitDetailNode:create(viewSize)
    local node = VoidBattlefieldProfitDetailNode.new(viewSize)
    node:initNode()    
    return node
end

function VoidBattlefieldProfitDetailNode:ctor(viewSize)
    self.viewSize = viewSize
    self.sourceData = {}
    self.showData = {}
    self.showType = 1
    self.showTitle = ""
end

function VoidBattlefieldProfitDetailNode:initNode()
    local cellSizeForTable = function(tab, idx) return self:cellSizeForTable(tab, idx) end
    local tableCellAtIndex = function(tab, idx) return self:tableCellAtIndex(tab, idx) end
    local tableCellTouched = function(tab, cell) self:tableCellTouched(tab, cell) end
    local numberOfCellsInTableView = function(tab) return self:numberOfCellsInTableView(tab) end
    
    self.m_tabView = cc.TableView:create(self.viewSize)
    self.m_tabView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
    self.m_tabView:setVerticalFillOrder(cc.TABLEVIEW_FILL_TOPDOWN)
    self.m_tabView:setDelegate()
    self.m_tabView:registerScriptHandler(cellSizeForTable,cc.TABLECELL_SIZE_FOR_INDEX)
    self.m_tabView:registerScriptHandler(numberOfCellsInTableView,cc.NUMBER_OF_CELLS_IN_TABLEVIEW)
    self.m_tabView:registerScriptHandler(tableCellAtIndex,cc.TABLECELL_SIZE_AT_INDEX)
    self.m_tabView:registerScriptHandler(tableCellTouched, cc.TABLECELL_TOUCHED)
    self:addChild(self.m_tabView)

    registerNodeEventHandler(self)
end

function VoidBattlefieldProfitDetailNode:requestData()
    local cmd = Drequire("game.command.VoidBattlefieldProfitInfoCmd"):create()
    cmd:send()
end

function VoidBattlefieldProfitDetailNode:refreshNode(pObj)
    if pObj then
        self.sourceData = dictToLuaTable(pObj)
    end

    dump(self.sourceData, "VoidBattlefieldProfitDetailNode:refreshNode", 10)
    self:removeLoadingAni()
    self.showData = {}

    if self.sourceData.info then
        for _, value in ipairs(self.sourceData.info) do
            local title = ""
            title = getLang(value.name)
            table.insert(self.showData, { title2 = title, showType =1, open = (self.showTitle == title), info = value})
            if self.showTitle == title then
                for i = 1, 11 do
                   local desArr = {}
                   desArr["showType"] = 2
                   desArr["desc"] = value.desc
                   desArr["totalvalue"] = tonumber(value.addvalue) * (i -1) + tonumber(value.basevalue)
                   desArr["destype"] = value.type
                   desArr["count"] = i - 1
                   
                   table.insert(self.showData, desArr)
                end
            end
        end
    end

    self.m_tabView:reloadData()
end

function VoidBattlefieldProfitDetailNode:addLoadingAni()
	self:removeLoadingAni()

	self.m_loadingIcon = CCLoadSprite:call("createSprite", "loading_1.png")
	self.m_loadingIcon:setAnchorPoint(ccp(0.5, 0.5))
	self.m_loadingIcon:setPosition(ccp(self.viewSize.width / 2, self.viewSize.height / 2))

	local rotateAction = cc.RotateTo:create(0.5, 720)
	local rotateForever = cc.RepeatForever:create(rotateAction)
	self.m_loadingIcon:runAction(rotateForever)
	self:addChild(self.m_loadingIcon, 1000000)
end

function VoidBattlefieldProfitDetailNode:removeLoadingAni()
	if self.m_loadingIcon then
		self.m_loadingIcon:removeFromParent()
		self.m_loadingIcon = nil
	end
end

function VoidBattlefieldProfitDetailNode:onEnter()
    self:requestData()
    self:addLoadingAni()

    local function callback1(pObj) self:refreshNode(pObj) end
	local handler1 = self:registerHandler(callback1)
    CCSafeNotificationCenter:registerScriptObserver(self, handler1, "VoidBattlefieldProfitDetailNode:refreshNode")
end

function VoidBattlefieldProfitDetailNode:onExit()
    CCSafeNotificationCenter:call("unregisterScriptObserver", self, "VoidBattlefieldProfitDetailNode:refreshNode")
end

function VoidBattlefieldProfitDetailNode:cellSizeForTable(tab, idx)
    if self.showData[idx + 1] then
        if self.showData[idx + 1].showType == 1 then
            return 640, 115
        else
            return 640, 90
        end
    end

    return 0, 0
end

function VoidBattlefieldProfitDetailNode:numberOfCellsInTableView(tab)
    return #self.showData
end

function VoidBattlefieldProfitDetailNode:tableCellAtIndex(tab, idx)
    if idx >= #self.showData then return end

    local cell = tab:dequeueCell()
    if not cell then
        cell = Drequire("game.VoidBattlefield.VoidBattlefieldProfitCell"):create()
    end
    cell:refreshCell(self.showData[idx + 1], idx)
    return cell
end

function VoidBattlefieldProfitDetailNode:tableCellTouched(tab, cell)
    if cell and cell.info and cell.info.showType == 1 then
        self.showType = cell.info.showType
        if cell.info.open == true then
            self.showTitle = ""
        else
            self.showTitle = cell.info.title2
        end
        self:refreshNode()
    end
end

return VoidBattlefieldProfitDetailNode
