local PersonlyWLRewardNode = class("PersonlyWLRewardNode", cc.Node)

function PersonlyWLRewardNode:create(viewSize, type)
    return PersonlyWLRewardNode.new(viewSize, type)
end

function PersonlyWLRewardNode:ctor(viewSize, type)
    self.type = type
    self.viewSize = viewSize
    self.sourceData = {}
    self.showData = {}
    self.showTitle = ""
    self.showTag = ""
    self:initNode()
end

function PersonlyWLRewardNode:initNode()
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

function PersonlyWLRewardNode:requestData()
    local cmd = Drequire("game.command.DragonBattlePersonalRewardCmd"):create()
    cmd:send()
end

function PersonlyWLRewardNode:refreshNode(pObj)
    if pObj then
        self.sourceData = dictToLuaTable(pObj)
    end

    self:removeLoadingAni()
    self.showData = {}

    local winTitile = { title1 = getLang("115236") }
    local loseTitle = { title1 = getLang("115237") }

    if self.sourceData.win then
        table.insert(self.showData, winTitile)
        for _, value in ipairs(self.sourceData.win) do
            local title = ""
            if atoi(value.max) > 20000 or atoi(value.max) < 0 then
                title = getLang("140199", value.min)
            else
                title = getLang("140200", value.min, value.max)
            end
            table.insert(self.showData, { title2 = title, tag = "win", open = (self.showTitle == title and self.showTag == "win") })
            if self.showTitle == title and self.showTag == "win" then
                for _, reward in ipairs(value.reward or {} ) do
                    table.insert(self.showData, reward)
                end
            end
        end
    end

    if self.sourceData.lose then
        table.insert(self.showData, loseTitle)
        for _, value in ipairs(self.sourceData.lose) do
            local title = ""
            if atoi(value.max) > 20000 or atoi(value.max) < 0 then
                title = getLang("140199", value.min)
            else
                title = getLang("140200", value.min, value.max)
            end
            table.insert(self.showData, { title2 = title, tag = "lose", open = (self.showTitle == title and self.showTag == "lose") })
            if self.showTitle == title and self.showTag == "lose" then
                for _, reward in ipairs(value.reward or {} ) do
                    table.insert(self.showData, reward)
                end
            end
        end
    end
    self.m_tabView:reloadData()
end

function PersonlyWLRewardNode:refreshNodeNew(pObj)
    self.showData = {}
    local winTitile = { showType = 1, title1 = getLang("115236") , tag = "win", open = self.showTag == "win"}
    local loseTitle = { showType = 1, title1 = getLang("115237") , tag = "lose", open = self.showTag == "lose"}

    if self.sourceData.win then
        table.insert(self.showData, winTitile)
        if self.showTag == "win" then
            for _, value in ipairs(self.sourceData.win) do
                value.showType = 1
                table.insert(self.showData, value)
            end
        end
    end

    if self.sourceData.lose then
        table.insert(self.showData, loseTitle)
        if self.showTag == "lose" then
            for _, value in ipairs(self.sourceData.lose) do
                value.showType = 1
                table.insert(self.showData, value)
            end
        end
    end
    self.m_tabView:reloadData()
end

function PersonlyWLRewardNode:addLoadingAni()
	self:removeLoadingAni()

	self.m_loadingIcon = CCLoadSprite:call("createSprite", "loading_1.png")
	self.m_loadingIcon:setAnchorPoint(ccp(0.5, 0.5))
	self.m_loadingIcon:setPosition(ccp(self.viewSize.width / 2, self.viewSize.height / 2))

	local rotateAction = cc.RotateTo:create(0.5, 720)
	local rotateForever = cc.RepeatForever:create(rotateAction)
	self.m_loadingIcon:runAction(rotateForever)
	self:addChild(self.m_loadingIcon, 1000000)
end

function PersonlyWLRewardNode:removeLoadingAni()
	if self.m_loadingIcon then
		self.m_loadingIcon:removeFromParent()
		self.m_loadingIcon = nil
	end
end

function PersonlyWLRewardNode:onEnter()
    if self.type == 1 then -- 巨龙优化
        local rwdStr = require("game.dragonBattle.S8.DragonBattleS8Controller").getInstance():getS8WinAndLoseReward()
        local tbl = string.split(rwdStr, ";")
        self.sourceData = {}
        self.m_rewardTbl = tbl
        self:checkRewardData(tbl)
    else
        self:requestData()
        self:addLoadingAni()
    end
    
    local function callback1(pObj) self:refreshNode(pObj) end
	local handler1 = self:registerHandler(callback1)
    CCSafeNotificationCenter:registerScriptObserver(self, handler1, "PersonlyWLRewardNode:refreshNode")
end

function PersonlyWLRewardNode:checkRewardData(array)
    local rewardArray = {}
    for i,v in ipairs(array) do
        local rwd = GlobalData:call("getCachedRewardData", v)
        local rwdData = arrayToLuaTable(rwd)
        if #rwdData == 0 then
            table.insert(rewardArray, v)
        end
    end
    if #rewardArray > 0 then
        local function onGetRwdDetailBack(param) self:getRewardDetailBack(param) end
        local handler1 = self:registerHandler(onGetRwdDetailBack)
        CCSafeNotificationCenter:registerScriptObserver(self, handler1, "MSG_GET_REWARD_DETAIL_BACK")
        GlobalData:call("shared"):call("requestMultiRewardData", rewardArray)
    else
        self:getRewardDetailBack(array)
    end
end
function PersonlyWLRewardNode:getRewardDetailBack(data)
    tbl = self.m_rewardTbl
    local function doRefresh()
        self:refreshNodeNew()
    end
    XEvtTimer:getRewardById(tbl[1], function(rwdData)
        self.sourceData.win = rwdData
        XEvtTimer:getRewardById(tbl[2], function(rwdData)
            self.sourceData.lose = rwdData
            doRefresh()
        end)
    end)
end

function PersonlyWLRewardNode:onExit()
    CCSafeNotificationCenter:call("unregisterScriptObserver", self, "PersonlyWLRewardNode:refreshNode")
    CCSafeNotificationCenter:unregisterScriptObserver(self, "MSG_GET_REWARD_DETAIL_BACK")
end

function PersonlyWLRewardNode:cellSizeForTable(tab, idx)
    if self.showData[idx + 1] then
        if self.showData[idx + 1].title1 then
            return 640, 60
        elseif self.showData[idx + 1].title2 then
            return 640, 70
        else
            return 640, 65
        end
    end

    return 0, 0
end

function PersonlyWLRewardNode:numberOfCellsInTableView(tab)
    return #self.showData
end

function PersonlyWLRewardNode:tableCellAtIndex(tab, idx)
    if idx >= #self.showData then return end

    local cell = tab:dequeueCell()
    if not cell then
        cell = Drequire("game.dragonBattle.DragonBattleRewardCell1"):create()
    end
    cell:refreshCell(self.showData[idx + 1], idx)
    return cell
end

function PersonlyWLRewardNode:tableCellTouched(tab, cell)
    if self.type == 1 then
        if cell and cell.info and cell.info.tag then
            if cell.info.open == true then
                self.showTitle = ""
                self.showTag = ""
            else
                self.showTag = cell.info.tag
            end
            self:refreshNodeNew()
        end
    else
        if cell and cell.info and cell.info.title2 then
            if cell.info.open == true then
                self.showTitle = ""
                self.showTag = ""
            else
                self.showTitle = cell.info.title2
                self.showTag = cell.info.tag
            end
            self:refreshNode()
        end
    end
end

return PersonlyWLRewardNode
