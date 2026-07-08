-- 世界争霸排行table-node
local WorldCraftRankNode = class("WorldCraftRankNode", cc.Node)

function WorldCraftRankNode:create(size, parent)
    local node = WorldCraftRankNode.new(size, parent)
    node:initNode()
    return node
end

function WorldCraftRankNode:ctor(size, parent)
    self.ctrl = require("game.worldCraft.match.MatchController").getInstance()
    self.page = 0
    self.viewSize = size
    self.haveMore = true
    self.isSending = false 
    self.parent = parent
    self.requetNum = 100
end

function WorldCraftRankNode:initNode()  
    self.m_tableView = CCTableView:create(cc.size(self.viewSize.width, self.viewSize.height ))
	self.m_tableView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
	self.m_tableView:setVerticalFillOrder(cc.TABLEVIEW_FILL_TOPDOWN)
    self.m_tableView:setDelegate()
    self.m_tableView:registerScriptHandler(function(table, cell) self:tableCellTouched(table, cell) end, cc.TABLECELL_TOUCHED)
	self.m_tableView:registerScriptHandler(function(tab, idx) return self:cellSizeForTable(tab, idx) end, cc.TABLECELL_SIZE_FOR_INDEX)
	self.m_tableView:registerScriptHandler(function(tab) return self:numberOfCellsInTableView(tab) end, cc.NUMBER_OF_CELLS_IN_TABLEVIEW)
    self.m_tableView:registerScriptHandler(function(tab, idx) return self:tableCellAtIndex(tab, idx) end, cc.TABLECELL_SIZE_AT_INDEX)
    self.m_tableView:registerScriptHandler(function(view) return self:scrollViewDidScroll(view) end, cc.SCROLLVIEW_SCRIPT_SCROLL)

    self:setAnchorPoint(ccp(0, 0))
    self:setContentSize(self.viewSize)
    self:addChild(self.m_tableView)

    registerNodeEventHandler(self)

    self:updateNode()
end

function WorldCraftRankNode:updateNode()
    self.page = 0
    self.m_data = self.ctrl:getRankTabData(0, self.parent)
    if #self.m_data == 0 then
        self:sendCmdGetRankData()
    else
        self.page = math.floor( #self.m_data / self.requetNum )
        self.m_tableView:reloadData()
    end
end

function WorldCraftRankNode:sendCmdGetRankData()
    local now = GlobalData:call("getTimeStamp")
    if self.requestTime ~= nil and now - self.requestTime < 1 then
        return
    end
    self.isSending = true
    self.requestTime = now
    local cmdStr = "nrank.info"
    if self.page > 0 then
        cmdStr = "nrank.page"
    end
    utils.requestServer(cmdStr, 
    {
        {"type",CCString:create("craft_high_org")}, 
        {"selfId",CCString:create(utils.getSelfUid())}, 
        {"pageSize",CCInteger:create(self.requetNum)}, 
        {"group",CCString:create("group")}, 
        {"page",CCInteger:create(self.page)}
    }, nil, function ( tbl )
        -- dump( tbl, 'sendCmdGetRankData,,,' , 10)
        self:updateData(tbl)
    end, true)
end

function WorldCraftRankNode:updateData(tbl)
    self.ctrl:setPreRankData(tbl)
    self.ctrl:setSelfRankData(tbl)
    self.isSending = false
    if #tbl.rank == 0 then
        self.haveMore = false
    end
    self.m_data = self.ctrl:getRankTabData(0, self.parent)
    local page = self.page
    self:updateTableView((page)*self.requetNum)
    self.page = self.page + 1
    
    postNotification("MsgUpdateWorldCraftRankView")
end

function WorldCraftRankNode:onEnter()
    
end

function WorldCraftRankNode:onExit()
    
end

function WorldCraftRankNode:scrollViewDidScroll(view)
    local dy = self.m_tableView:getContentOffset().y
    if dy >= 0 and not self.isSending and self.haveMore then
        self:sendCmdGetRankData()
    end
end

function WorldCraftRankNode:cellSizeForTable(tab, idx)
    local width, height = 640, 170
	return width, height
end

function WorldCraftRankNode:numberOfCellsInTableView(tab)
    return #self.m_data
end

function WorldCraftRankNode:tableCellAtIndex(tab, idx)
    if idx >= table.getn(self.m_data) then return end
    
    local cell = tab:dequeueCell()
    if not cell then
        cell = Drequire("game.worldCraft.match.WorldCraftRankCell"):create()
    end
    cell:refreshCell(self.m_data[idx + 1], idx)
    return cell
end

function WorldCraftRankNode:tableCellTouched(table, cell)
    
end

function WorldCraftRankNode:updateTableView(idx)
    local addHeight = 0
    for k=1, #self.m_data do
        local v = self.m_data[k]
        if idx + 1 > k then
            addHeight = addHeight + 160
        end
    end
    self.m_tableView:reloadData()
    local contentSizeH = self.m_tableView:getContentSize().height
    local offset = ccp(0, addHeight - contentSizeH + self.viewSize.height)
    self.m_tableView:setContentOffset(offset)
end

return WorldCraftRankNode