local GroupRankRewardNode = class("GroupRankRewardNode", cc.Node)

function GroupRankRewardNode:create(viewSize)
    local node = GroupRankRewardNode.new(viewSize)
    node:initNode()    
    return node
end

function GroupRankRewardNode:ctor(viewSize)
    self.viewSize = viewSize
    self.sourceData = {}
    self.showData = {}
    self.xmlData = {}
    self.rankMap = {}
end

function GroupRankRewardNode:initNode()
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

    local xmlData = CCCommonUtilsForLua:getGroupByKey("wa_rank")
    if xmlData then
        for k,v in pairs(xmlData) do
            self.xmlData[v.min_A] = v
        end
    end
end

function GroupRankRewardNode:getTitileByRank(min, max)
    local key = min
    if atoi(key) < 100 then key = "1" end
    if self.xmlData[key] then
        if self.xmlData[key].rank == "1" then
            if min == max then
                return getLang("140029") .. "(" .. min .. ")"
            else
                return getLang("140029") .. "(" .. min .. "-" .. max .. ")"
            end
        elseif self.xmlData[key].rank == "2" then
            return getLang("140028", self.xmlData[key].level)
        elseif self.xmlData[key].rank == "3" then
            return getLang("140027", self.xmlData[key].level)
        elseif self.xmlData[key].rank == "4" then
            return getLang("140026", self.xmlData[key].level)
        elseif self.xmlData[key].rank == "5" then
            return getLang("140025", self.xmlData[key].level)
        elseif self.xmlData[key].rank == "6" then
            return getLang("140024", self.xmlData[key].level)
        else
            return getLang("140024", "5")
        end
    end

    return "occur error"
end

function GroupRankRewardNode:getTotalTitle(rank)
    if rank == 1 then
        return getLang("140029")
    elseif rank == 2 then
        return getLang("140028", "")
    elseif rank == 3 then
        return getLang("140027", "")
    elseif rank == 4 then
        return getLang("140026", "")
    elseif rank == 5 then
        return getLang("140025", "")
    else
        return getLang("140024", "")
    end
end

function GroupRankRewardNode:makeRankMap()
    for k, v in ipairs(self.sourceData.rank or {} ) do
        local rank = self.xmlData[v.min] and atoi(self.xmlData[v.min].rank) or 1
        if atoi(v.min) < 100 then rank = 1 end
        self.rankMap[rank] = self.rankMap[rank] or {}
        table.insert(self.rankMap[rank], v)
    end
end

function GroupRankRewardNode:requestData()
    local cmd = Drequire("game.command.DragonBattleRankRewardCmd"):create()
    cmd:send()
end

function GroupRankRewardNode:refreshNode(pObj)
    if pObj then
        self.sourceData = dictToLuaTable(pObj)
        self:makeRankMap()
    end

    self:removeLoadingAni()
    self.showData = {}

    for k, v in ipairs(self.rankMap) do
        local totalTitle = self:getTotalTitle(k)
        table.insert(self.showData, { title2 = totalTitle, rank = k, open = (self.showRank == k), fontSize = 20 })

        if self.showRank == k then
            for index, value in ipairs(v) do
                local title = self:getTitileByRank(value.min, value.max)
                table.insert(self.showData, { title2 = title, open = (self.showTitle == title), rank = k, offset = true, fontSize = 18 })

                if self.showTitle == title then
                    for _, reward in ipairs(value.reward or {} ) do
                        table.insert(self.showData, reward)
                    end
                end
            end
        end
    end

    self.m_tabView:reloadData()
end

function GroupRankRewardNode:addLoadingAni()
	self:removeLoadingAni()

	self.m_loadingIcon = CCLoadSprite:call("createSprite", "loading_1.png")
	self.m_loadingIcon:setAnchorPoint(ccp(0.5, 0.5))
	self.m_loadingIcon:setPosition(ccp(self.viewSize.width / 2, self.viewSize.height / 2))

	local rotateAction = cc.RotateTo:create(0.5, 720)
	local rotateForever = cc.RepeatForever:create(rotateAction)
	self.m_loadingIcon:runAction(rotateForever)
	self:addChild(self.m_loadingIcon, 1000000)
end

function GroupRankRewardNode:removeLoadingAni()
	if self.m_loadingIcon then
		self.m_loadingIcon:removeFromParent()
		self.m_loadingIcon = nil
	end
end

function GroupRankRewardNode:onEnter()
    self:requestData()
    self:addLoadingAni()

    local function callback1(pObj) self:refreshNode(pObj) end
	local handler1 = self:registerHandler(callback1)
    CCSafeNotificationCenter:registerScriptObserver(self, handler1, "GroupRankRewardNode:refreshNode")
end

function GroupRankRewardNode:onExit()
    CCSafeNotificationCenter:call("unregisterScriptObserver", self, "GroupRankRewardNode:refreshNode")
end

function GroupRankRewardNode:cellSizeForTable(tab, idx)
    if self.showData[idx + 1] then
        if self.showData[idx + 1].title1 then
            return 640, 60
        elseif self.showData[idx + 1].title2 then
            return 640, 60
        else
            return 640, 70
        end
    end

    return 0, 0
end

function GroupRankRewardNode:numberOfCellsInTableView(tab)
    return #self.showData
end

function GroupRankRewardNode:tableCellAtIndex(tab, idx)
    if idx >= #self.showData then return end

    local cell = tab:dequeueCell()
    if not cell then
        cell = Drequire("game.dragonBattle.DragonBattleRewardCell1"):create()
    end
    cell:refreshCell(self.showData[idx + 1], idx)
    return cell
end

function GroupRankRewardNode:tableCellTouched(tab, cell)
    if cell and cell.info and cell.info.title2 then
        if cell.info.open == true then
            self.showTitle = ""
            if not cell.info.offset then
                self.showRank = ""
            end
        else
            self.showTitle = cell.info.title2
            self.showRank = cell.info.rank
        end
        self:refreshNode()
    end
end


return GroupRankRewardNode

