local DragonBattlePlayOffRewardView = class("DragonBattlePlayOffRewardView", PopupBaseView)

function DragonBattlePlayOffRewardView:create()
    local view = DragonBattlePlayOffRewardView.new()
    Drequire("game.dragonBattle.DragonBattlePlayOffRewardView_ui"):create(view, 0)
    view:initView()
    return view
end

function DragonBattlePlayOffRewardView:ctor()
    self.sourceData = {}
    self.showTitle = ""
end

function DragonBattlePlayOffRewardView:initView()
    self.ui.m_titleTxt:setString(getLang("140783"))
    self.ui.m_rankRewardTip:setString(getLang("140781"))
    self.viewSize = self.ui.m_rankNode:getContentSize()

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

function DragonBattlePlayOffRewardView:requestData()
    local cmd = Drequire("game.command.DragonBattlePlayOffRankRewardCmd"):create()
    cmd:send()
end

function DragonBattlePlayOffRewardView:addLoadingAni()
	self:removeLoadingAni()

	self.m_loadingIcon = CCLoadSprite:call("createSprite", "loading_1.png")
    self.m_loadingIcon:setAnchorPoint(ccp(0.5, 0.5))
	self.m_loadingIcon:setPosition(ccp(self.viewSize.width / 2, self.viewSize.height / 2))

	local rotateAction = cc.RotateTo:create(0.5, 720)
	local rotateForever = cc.RepeatForever:create(rotateAction)
	self.m_loadingIcon:runAction(rotateForever)
	self:addChild(self.m_loadingIcon, 1000000)
end

function DragonBattlePlayOffRewardView:removeLoadingAni()
	if self.m_loadingIcon then
		self.m_loadingIcon:removeFromParent()
		self.m_loadingIcon = nil
	end
end

function DragonBattlePlayOffRewardView:refreshView(pObj)
    if pObj then
        self.sourceData = dictToLuaTable(pObj)
    end

    self:removeLoadingAni()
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

    self.m_tabView:reloadData()
end

function DragonBattlePlayOffRewardView:onEnter()
    self:requestData()
    self:addLoadingAni()
    UIComponent:call("showPopupView", 1)
    
    local function callback1(pObj) self:refreshView(pObj) end
	local handler1 = self:registerHandler(callback1)
    CCSafeNotificationCenter:registerScriptObserver(self, handler1, "DragonBattlePlayOffRewardView:refreshView")
end

function DragonBattlePlayOffRewardView:onExit()
    CCSafeNotificationCenter:call("unregisterScriptObserver", self, "DragonBattlePlayOffRewardView:refreshView")
end

function DragonBattlePlayOffRewardView:cellSizeForTable(tab, idx)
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

function DragonBattlePlayOffRewardView:numberOfCellsInTableView(tab)
    return #self.showData
end

function DragonBattlePlayOffRewardView:tableCellAtIndex(tab, idx)
    if idx >= #self.showData then return end

    local cell = tab:dequeueCell()
    if not cell then
        cell = Drequire("game.dragonBattle.DragonBattleRewardCell1"):create()
    end
    cell:refreshCell(self.showData[idx + 1], idx)
    return cell
end

function DragonBattlePlayOffRewardView:tableCellTouched(tab, cell)
    if cell and cell.info and cell.info.title2 then
        if cell.info.open == true then
            self.showTitle = ""
        else
            self.showTitle = cell.info.title2
        end
        self:refreshView()
    end
end

return DragonBattlePlayOffRewardView