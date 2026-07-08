-- 巨龙排行table-node
local DragonBattleS8RankNode = class("DragonBattleS8RankNode", cc.Node)

local RANKTYPE = {
    ALL = 0, -- 0:巨龙榜总榜
    TOP = 1, -- 1:巨龙榜（前64名）
    BEHIND = 2, -- 2:巨龙榜荣耀（64名后）
    NORMAL = 3 -- 3:普通荣耀榜
}

function DragonBattleS8RankNode:create(contentNode, type, parent)
    local node = DragonBattleS8RankNode.new(contentNode, type, parent)
    node:initNode()
    return node
end

function DragonBattleS8RankNode:ctor(contentNode, type, parent)
    self.dbs8Ctrl = require("game.dragonBattle.S8.DragonBattleS8Controller").getInstance()
    self.page = 0
    self.viewSize = contentNode:getContentSize()
    self.type = type -- 0:巨龙榜总榜，1:巨龙榜（前64名） 2:巨龙榜荣耀（64名后） 3:普通荣耀榜
    self.haveMore = true
    self.isSending = false 
    self.parent = parent
    self.contentNode = contentNode
    self.requetNum = self.dbs8Ctrl.allPlayerNum -- 每页请求的数据量
    self.gloryRankConfig = self.dbs8Ctrl.m_gloryRankConfig
end

function DragonBattleS8RankNode:initNode()  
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

function DragonBattleS8RankNode:updateNode()
    if self.type == RANKTYPE.NORMAL then -- 普通荣耀榜
        if table.isNilOrEmpty(self.dbs8Ctrl.m_gloryRankConfig) then
            return
        end
        local id = self.dbs8Ctrl.m_gloryRankConfig[1].id or ""
        local param, hasGotData = self.dbs8Ctrl:getGloryRankParam(id)
        utils.requestServer('dragon.battle.rank', {{"index_limit",CCString:create(param)}}, nil, function ( tbl )
            -- dump( tbl, 'dragon.battle.rank,,,' , 10)
            self.dbs8Ctrl:setGloryRankData(tbl, id)
            self.m_data = self.dbs8Ctrl:getGloryRankDataById(id, true)
            self.parent.ui.m_lbTip:setVisible(table.isNilOrEmpty(self.m_data))
            self.m_tableView:reloadData()
            postNotification("MsgDragonBattleS8UpdateRankView")
        end )
    elseif self.type == RANKTYPE.ALL then -- 巨龙榜总榜
        self.page = 0
        self.m_data = self.dbs8Ctrl:getDragonRankTabData(self.type, self.contentNode)
        if #self.m_data == 0 then
            self:sendCmdGetDragonRankData()
        else
            self.page = math.floor( #self.m_data / self.dbs8Ctrl.allPlayerNum )
            self.parent.ui.m_lbTip:setVisible(table.isNilOrEmpty(self.m_data))
            self.m_tableView:reloadData()
        end
    elseif self.type == RANKTYPE.TOP then -- 巨龙榜前64名
        self.page = 0
        self.m_data = self.dbs8Ctrl:getDragonRankTabData(self.type, self.contentNode)
        if #self.m_data == 0 then
            self:sendCmdGetDragonRankData()
        else
            self.parent.ui.m_lbTip:setVisible(table.isNilOrEmpty(self.m_data))
            self.m_tableView:reloadData()
        end
    else -- 巨龙榜64名之后
        self.m_data = self.dbs8Ctrl:getDragonRankTabData(self.type, self.contentNode)
        if #self.m_data == 0 then
            self.page = 1
            self:sendCmdGetDragonRankData()
        else
            self.page = math.floor( #self.m_data / self.dbs8Ctrl.allPlayerNum )
            self.parent.ui.m_lbTip:setVisible(table.isNilOrEmpty(self.m_data))
            self.m_tableView:reloadData()
        end
    end
end

function DragonBattleS8RankNode:sendCmdGetDragonRankData()
    local now = GlobalData:call("getTimeStamp")
    if self.requestTime ~= nil and now - self.requestTime < 1 then
        return
    end
    self.isSending = true
    self.requestTime = now
    local cmdStr = "nrank.info"
    if self.type == RANKTYPE.ALL or self.type == RANKTYPE.BEHIND then
        if self.type == RANKTYPE.ALL then
            self.requetNum = 64
        end
        if self.page > 0 then
            cmdStr = "nrank.page"
        end
    end
    utils.requestServer(cmdStr, 
    {
        {"type",CCString:create("dragon_battle_classify")}, 
        {"selfId",CCString:create(self.dbs8Ctrl:getSelfAllianceId())}, 
        {"pageSize",CCInteger:create(self.requetNum)}, 
        {"group",CCString:create("group")}, 
        {"page",CCInteger:create(self.page)}
    }, nil, function ( tbl )
        -- dump( tbl, 'sendCmdGetDragonRankData,,,' , 10)
        self:updateData(tbl)
    end, true)
end

function DragonBattleS8RankNode:updateData(tbl)
    self.dbs8Ctrl:setDragonPreRankData(tbl)
    self.dbs8Ctrl:setSelfRankData(tbl)
    if self.type == RANKTYPE.TOP then
        self.m_data = self.dbs8Ctrl:getDragonRankTabData(self.type, self.contentNode)
        self:updateTableView(0)
    else
        self.isSending = false
        if #tbl.rank == 0 or #tbl.rank < self.requetNum then
            self.haveMore = false
        end
        self.m_data = self.dbs8Ctrl:getDragonRankTabData(self.type, self.contentNode)
        local page = self.type == RANKTYPE.BEHIND and self.page - 1 or self.page
        local rowIdx = (page)*self.requetNum
        self:updateTableView(rowIdx)
        self.page = self.page + 1
    end
    
    postNotification("MsgDragonBattleS8UpdateRankView")
end

function DragonBattleS8RankNode:onEnter()
    
end

function DragonBattleS8RankNode:onExit()
    
end

function DragonBattleS8RankNode:scrollViewDidScroll(view)
    if self.type == RANKTYPE.ALL or self.type == RANKTYPE.BEHIND then-- 巨龙荣耀榜可以下拉请求
        local dy = self.m_tableView:getContentOffset().y
        if dy >= 0 and not self.isSending and self.haveMore then
            self:sendCmdGetDragonRankData()
        end
    end
end

function DragonBattleS8RankNode:cellSizeForTable(tab, idx)
    local width, height = 640, 80
	if idx < #self.m_data then
		local data = self.m_data[idx+1]
		if data.showType == 1 or data.showType == 2 then 
			width, height = 640, 143
		end
	end
	return width, height
end

function DragonBattleS8RankNode:numberOfCellsInTableView(tab)
    return #self.m_data
end

function DragonBattleS8RankNode:tableCellAtIndex(tab, idx)
    if idx >= table.getn(self.m_data) then return end
    
    local cell = tab:dequeueCell()
    if not cell then
        cell = Drequire("game.dragonBattle.S8.DragonBattleS8RankCell"):create()
    end
    cell:refreshCell(self.m_data[idx + 1], idx, self.type)
    return cell
end

function DragonBattleS8RankNode:tableCellTouched(table, cell)
    if cell and cell.data and cell.data.showType == 0 then -- 文本类cell点击
        local rowIdx = 0
        if cell.data.hasShow then
            self.m_data = self.dbs8Ctrl:getGloryRankDataById("", false)
            self:updateTableView(rowIdx)
        else
            local id = cell.data.id
            local param, hasGotData = self.dbs8Ctrl:getGloryRankParam(id)
            
            if hasGotData == false then
                utils.requestServer('dragon.battle.rank', {{"index_limit",CCString:create(param)}}, nil, function ( tbl )
                    -- utils.dump( tbl, 'dragon.battle.rank,,,' , 10)
                    self.dbs8Ctrl:setGloryRankData(tbl, id)
                    self.m_data = self.dbs8Ctrl:getGloryRankDataById(id, true)
                    self:updateTableView(rowIdx)
                end )
            else
                self.m_data = self.dbs8Ctrl:getGloryRankDataById(id, true)
                self:updateTableView(rowIdx)
            end
        end
    end
end

function DragonBattleS8RankNode:getRowIdx(cellIdx)
    for index = 1, #self.gloryRankConfig do
        local min_A = atoi(self.gloryRankConfig[index].min_A)
        if cellIdx >= min_A then
            return index
        end
    end
    return 0
end

function DragonBattleS8RankNode:updateTableView(idx)
    local addHeight = 0
    for k=1, #self.m_data do
        local v = self.m_data[k]
        if idx + 1 > k then
            if v.showType == 0 then
                addHeight = addHeight + 80
            else
                addHeight = addHeight + 143
            end
        end
    end
    self.parent.ui.m_lbTip:setVisible(table.isNilOrEmpty(self.m_data))
    self.m_tableView:reloadData()
    local contentSizeH = self.m_tableView:getContentSize().height
    local offset = ccp(0, addHeight - contentSizeH + self.viewSize.height)
    self.m_tableView:setContentOffset(offset)
end

return DragonBattleS8RankNode