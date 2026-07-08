local FavorabilityBuffView = class("FavorabilityBuffView", PopupBaseView)

function FavorabilityBuffView:create(actId)
    local view = FavorabilityBuffView.new(actId)
    Drequire("game.CommonPopup.CommonEmptyView_ui"):create(view, 1)
    if view:initView() then return view end
end

function FavorabilityBuffView:ctor(actId)
    self.actId = actId
    self.ctrl = require("game.FestivalActivities.Favorability.FavorabilityController").getInstance()
end

function FavorabilityBuffView:initView()
    local size = self.ui.m_listNode:getContentSize()
    self.m_tableView = CCTableView:create(size)
	self.m_tableView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
	self.m_tableView:setVerticalFillOrder(cc.TABLEVIEW_FILL_TOPDOWN)
	self.m_tableView:setDelegate()
	self.m_tableView:registerScriptHandler(function(tab, idx) return self:cellSizeForTable(tab, idx) end, cc.TABLECELL_SIZE_FOR_INDEX)
	self.m_tableView:registerScriptHandler(function(tab) return self:numberOfCellsInTableView(tab) end, cc.NUMBER_OF_CELLS_IN_TABLEVIEW)
	self.m_tableView:registerScriptHandler(function(tab, idx) return self:tableCellAtIndex(tab, idx) end, cc.TABLECELL_SIZE_AT_INDEX)
    self.ui.m_listNode:addChild(self.m_tableView)

    self.ui.m_titleTxt:setString(getLang("650165"))
    self.ui.m_tipBtn:setVisible(false)

    self.showData = {}

    local data = self.ctrl:getData(self.actId)
    local config = self.ctrl:getFavorabilityConfig()
    local curLv = atoi(data and data.level or -1)
    dump(data.allConfigObj, "allConfigObj")
    for k, v in ipairs4ScatteredT(config) do
        if data.allConfigObj then
            v.effectStr = data.allConfigObj[k] and data.allConfigObj[k].effectStr or ""
        end
        v.curLv = curLv
        table.insert(self.showData, v)
    end

    self.m_tableView:reloadData()

    local min = self.m_tableView:minContainerOffset()
    self.m_tableView:setContentOffset(cc.p(min.x, min.y + curLv * 240))
    checkTableViewOffsetRange(self.m_tableView)

    self.descNode = CommonItemDescNode:call("create", "", "", false)
    self.descNode:setVisible(false)
    self.ui.m_listNode:addChild(self.descNode)

    return true
end

function FavorabilityBuffView:showDes(ref)
    local data = dictToLuaTable(ref)
    if data then
        local title = data.title
        local content = data.content
        local x = atoi(data.x)
        local y = atoi(data.y)
        local pos = self.ui.m_listNode:convertToNodeSpace(ccp(atoi(data.x), atoi(data.y)))
        self.descNode:setVisible(data.show == "true")
        self.descNode:call("setItemNameAndContent", title, content)

        local contentSize = self.descNode:getContentSize()
        if pos.x - contentSize.width * 0.5 < 10 then
            pos.x = contentSize.width * 0.5 + 10
        elseif  x + contentSize.width * 0.5 > 630 then
            pos.x = 630 - contentSize.width * 0.5
        end
        pos.y = pos.y + contentSize.height * 0.7
        if pos.y < 40 then pos.y = 40 end
        self.descNode:setPosition(pos)
    else
        self.descNode:setVisible(false)
    end
end

function FavorabilityBuffView:onEnter()
    registerScriptObserver(self, self.showDes, "FavorabilityBuffView:showDes")
end

function FavorabilityBuffView:onExit()
    unregisterScriptObserver(self, "FavorabilityBuffView:showDes")
end

function FavorabilityBuffView:cellSizeForTable(tab, idx)
    return 640, 240
end

function FavorabilityBuffView:numberOfCellsInTableView(tab)
    return #self.showData
end

function FavorabilityBuffView:tableCellAtIndex(tab, idx)
    if idx >= table.getn(self.showData) then return end
    
    local cell = tab:dequeueCell()
    if not cell then
        cell = Drequire("game.FestivalActivities.Favorability.FavorabilityBuffCell"):create()
    end
    cell:refreshCell(self.showData[idx + 1], idx)
    return cell
end

return FavorabilityBuffView