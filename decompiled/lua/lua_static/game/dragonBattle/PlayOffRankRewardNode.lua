local PlayOffRankRewardNode = class("PlayOffRankRewardNode", cc.Node)

function PlayOffRankRewardNode:create(params)
    return PlayOffRankRewardNode.new(params)
end

function PlayOffRankRewardNode:ctor(params)
    self.viewSize = params.viewSize
    self.type = params.type
    self.playoff = params.playoff
    self.sourceData = {}
    self.showData = {}
    self.showTitle = ""
    self.showTag = ""
    self.showIdx = -1
    self:initNode()
end

function PlayOffRankRewardNode:initNode()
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

    self:getData()

    registerNodeEventHandler(self)
end

function PlayOffRankRewardNode:getData()
    self:requestData()
    self:addLoadingAni()
end

function PlayOffRankRewardNode:requestData()
    if self.type == 1 then --轮次奖励
        local cmd = Drequire("game.command.DragonBattlePlayOffRoundRewardCmd"):create()
        cmd:send()
    else --排名奖励
        local cmd = Drequire("game.command.DragonBattlePlayOffRankRewardCmd"):create()
        cmd:send()
    end
end

function PlayOffRankRewardNode:refreshRankNode(pObj)
    if self.type == 2 then
        dump("PlayOffRankRewardNode:refreshRankNode")
        if pObj then
            self.sourceData = dictToLuaTable(pObj)
            dump(self.sourceData, "PlayOffRankRewardNode:refreshRankNode", 10)
        end
        self:removeLoadingAni()
        self:getGroupRankData()
        self.m_tabView:reloadData()
    end
end

function PlayOffRankRewardNode:refreshRoundNode(pObj)
    if self.type == 1 then
        if pObj then
            self.sourceData = dictToLuaTable(pObj)
        end
        self:removeLoadingAni()
        self:getSingleRoundData()
        self.m_tabView:reloadData()

        if self.showIdx > 12 then
            local max = self.m_tabView:maxContainerOffset()
            self.m_tabView:setContentOffset(max)
        end
    end
end

-- 单轮奖励
function PlayOffRankRewardNode:getSingleRoundData()
    self.showData = {}
    local configRewards = {}
    if self.sourceData.teamAwards ~=nil then
        for k, v in pairs(self.sourceData.teamAwards or {}) do
            local index = tonumber(v.turns)
            table.insert(configRewards, index, v)
        end
    end
    if self.sourceData.teamAwards2 ~=nil then
        for k, v in pairs(self.sourceData.teamAwards2 or {}) do
            local index = tonumber(v.turns)
            table.insert(configRewards, index, v)
        end
    end

    local textArr = {getLang("9710604"), getLang("9710605"), getLang("9710606"), getLang("9710607"), getLang("9710608"), getLang("9710609")}
    for i = 1, #textArr do
        local title = textArr[i]
        table.insert(self.showData, { title2 = title, open = self.showTitle == title })

        if self.showTitle == title and i <= #configRewards then
            for _, reward in ipairs(configRewards[i].reward or {}) do
                table.insert(self.showData, reward)
            end
        end
    end 
end

-- 排名奖励
function PlayOffRankRewardNode:getGroupRankData()
    self.showData = {}
    for k, v in ipairs(self.sourceData.rank or {}) do
        local title = v.min == v.max and getLang("140782", v.min) or getLang("140782", v.min .. "-" .. v.max)
        table.insert(self.showData, { title2 = title, open = self.showTitle == title })

        if self.showTitle == title then
            for _, reward in ipairs(v.reward or {}) do
                table.insert(self.showData, reward)
            end
        end
    end
end

function PlayOffRankRewardNode:addLoadingAni()
	self:removeLoadingAni()

	self.m_loadingIcon = CCLoadSprite:call("createSprite", "loading_1.png")
	self.m_loadingIcon:setAnchorPoint(ccp(0.5, 0.5))
	self.m_loadingIcon:setPosition(ccp(self.viewSize.width / 2, self.viewSize.height / 2))

	local rotateAction = cc.RotateTo:create(0.5, 720)
	local rotateForever = cc.RepeatForever:create(rotateAction)
	self.m_loadingIcon:runAction(rotateForever)
	self:addChild(self.m_loadingIcon, 1000000)
end

function PlayOffRankRewardNode:removeLoadingAni()
	if self.m_loadingIcon then
		self.m_loadingIcon:removeFromParent()
		self.m_loadingIcon = nil
	end
end

function PlayOffRankRewardNode:onEnter()
    local function callback1(pObj) self:refreshRankNode(pObj) end
	local handler1 = self:registerHandler(callback1)
    CCSafeNotificationCenter:registerScriptObserver(self, handler1, "DragonBattlePlayOffRewardView:refreshView")

    local function callback2(pObj) self:refreshRoundNode(pObj) end
	local handler2 = self:registerHandler(callback2)
    CCSafeNotificationCenter:registerScriptObserver(self, handler2, "DragonBattlePlayOffRewardView:refreshRoundView")
end

function PlayOffRankRewardNode:onExit()
    CCSafeNotificationCenter:call("unregisterScriptObserver", self, "DragonBattlePlayOffRewardView:refreshView")
    CCSafeNotificationCenter:call("unregisterScriptObserver", self, "DragonBattlePlayOffRewardView:refreshRoundView")
end

function PlayOffRankRewardNode:cellSizeForTable(tab, idx)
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

function PlayOffRankRewardNode:numberOfCellsInTableView(tab)
    return #self.showData
end

function PlayOffRankRewardNode:tableCellAtIndex(tab, idx)
    if idx >= #self.showData then return end

    local cell = tab:dequeueCell()
    if not cell then
        cell = Drequire("game.dragonBattle.DragonBattleRewardCell1"):create()
    end
    cell:refreshCell(self.showData[idx + 1], idx)
    return cell
end

function PlayOffRankRewardNode:tableCellTouched(tab, cell)
    if cell and cell.info and cell.info.title2 then
        if cell.info.open == true then
            self.showTitle = ""
            self.showIdx = -1
        else
            self.showTitle = cell.info.title2
            self.showIdx = cell.idx
        end
        if self.type == 1 then
            self:refreshRoundNode()
        else
            self:refreshRankNode()
        end
    end
end

return PlayOffRankRewardNode
