local SkyTreeInfoView = class("SkyTreeInfoView", PopupBaseView)

local iconCellWidth = 70
local cellOffset = 10

function SkyTreeInfoView:create(baseView) 
    local view = SkyTreeInfoView.new()
    Drequire("game.WelfareIntegrate.SkyTree.SkyTreeInfoView_ui"):create(view, 1)
    if view:initView(baseView) == false then
        return nil
    end
    return view
end

function SkyTreeInfoView:initView(view)
    self.m_view = view
    self.ctrl = require("game.WelfareIntegrate.SkyTree.SkyTreeController").getInstance()
    self:initHeadTableView()
    
    local list = {}
    local map = {}
    for i,v in ipairs(self.ctrl.m_treeReward) do
        for k,v2 in ipairs(v.rewards) do
            if v2.rewards then
                for k3,v3 in ipairs(v2.rewards) do
                    if not map[v3] then
                        table.insert(list, v3)
                        map[v3] = true
                    end
                end
            else
                if not map[v2] then
                    table.insert(list, v2)
                    map[v2] = true
                end
            end
        end
    end
    self.m_rewards = list
    self:getRewardDetailBack()
    self:getReward()
    self.m_cells[1]:onClickBtn()
    return true
end

function SkyTreeInfoView:onClickCloseBtn()
    self:closeSelf()
end

function SkyTreeInfoView:initHeadTableView()
    self.m_idx = 1
    self.m_cells = {}
    self.m_data = self.ctrl:getTreeInfoData()
    for i,v in ipairs(self.m_data) do
        v.isSelectTemp = fasle
        v.isSelect = fasle
        -- if v.isSelect then
        --     self.m_idx = i
        -- end
    end
    local size = self.ui.m_contentNode1:getContentSize()
    self.m_tableView = CCTableView:create(cc.size(size.width, size.height))
	self.m_tableView:setDirection(cc.SCROLLVIEW_DIRECTION_HORIZONTAL)
	self.m_tableView:setVerticalFillOrder(cc.TABLEVIEW_FILL_TOPDOWN)
	self.m_tableView:setDelegate()
	self.m_tableView:registerScriptHandler(function(tab, idx) return self:cellSizeForTable(tab, idx) end, cc.TABLECELL_SIZE_FOR_INDEX)
	self.m_tableView:registerScriptHandler(function(tab) return self:numberOfCellsInTableView(tab) end, cc.NUMBER_OF_CELLS_IN_TABLEVIEW)
	self.m_tableView:registerScriptHandler(function(tab, idx) return self:tableCellAtIndex(tab, idx) end, cc.TABLECELL_SIZE_AT_INDEX)
    self.ui.m_contentNode1:addChild(self.m_tableView)
    self.m_tableView:reloadData()
end

function SkyTreeInfoView:cellSizeForTable(tab, idx)
    return 150, 140
end

function SkyTreeInfoView:numberOfCellsInTableView(tab)
    return #self.m_data
end

function SkyTreeInfoView:tableCellAtIndex(tab, idx)    
    local cell = tab:dequeueCell()
    if not cell then
        cell = Drequire("game.WelfareIntegrate.SkyTree.SkyTreeTabCell"):create()
        table.insert(self.m_cells, cell)
    end
    cell:refreshCell(self, self.m_data[idx+1], idx)
    return cell
end

function SkyTreeInfoView:setCurrentTree(idx, isSelect)
    if not isSelect then
        return false
    end
    if self.m_idx ~= idx and self.m_idx ~= -1 then
        self.m_data[self.m_idx].isSelectTemp = false
    end
    if isSelect then
        self.m_idx = idx
    else
        self.m_idx = -1
    end
    for i,v in ipairs(self.m_cells) do
        v:setSelectState(false)
    end
    self:refreshView()
    return true
end

function SkyTreeInfoView:getReward()
    if #self.m_rewards > 0 then
        local request = false
        if self.m_rewardsMap then
            for i,v in ipairs(self.m_rewards) do
                if not self.m_rewardsMap[v] then
                    request = true
                    break
                end
            end
        end
        if request then
            GlobalData:call("shared"):call("requestMultiRewardData", self.m_rewards)
        end
    end
end

function SkyTreeInfoView:onEnter()
    -- registerScriptObserver(self, self.getRewardDetailBack, MSG_GET_REWARD_DETAIL_BACK)
end

function SkyTreeInfoView:onExit( ... )
    -- unregisterScriptObserver(self, MSG_GET_REWARD_DETAIL_BACK)
end

function SkyTreeInfoView:getRewardDetailBack()
    self.m_rewardsMap = {}
    self.m_addCount = 0
    for i,v in ipairs(self.m_rewards) do
        self.m_addCount = self.m_addCount + 1
    end
    XEvtTimer:getMultiReward(self.m_rewards, function()
        for i,v in ipairs(self.m_rewards) do
            local id = self.m_rewards[i]
            XEvtTimer:getRewardById(id, function(rwdData)
                if not self.m_rewardsMap then
                    return
                end
                self.m_rewardsMap[id] = rwdData
                self.m_addCount = self.m_addCount - 1
                if self.m_addCount == 0 then
                    self:refreshView()
                end
            end)
        end
	end)
end

function SkyTreeInfoView:refreshView()
    if self.m_addCount and self.m_addCount ~= 0 then
        return
    end
    self.ui.m_rewardList:removeAllChildren()
    local viewSize = self.ui.m_rewardList:getContentSize()
    local scrollView = cc.ScrollView:create()
    scrollView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
    scrollView:setClippingToBounds(true)
    scrollView:setBounceable(true)
    scrollView:setViewSize(viewSize)
    local height = 0
    local temp_array = {}
    local title_array = {"52665777", "52665778", "52665779"}
    local data = self.ctrl.m_treeReward[self.m_idx]
    for i,v in ipairs(data.rewards) do
        local type = 1
        if i == 2 then
            type = 2
        end
        local cell = Drequire("game.WelfareIntegrate.SkyTree.SkyTreeRewardCell"):create(type)
        local array = self.m_rewardsMap[v]
        if not array then
            array = {}
            for i2,v2 in ipairs(v.rewards) do
                table.insert(array, self.m_rewardsMap[v2])
            end 
        end
        cell:refreshCell(type, self, array, iconCellWidth, cellOffset, title_array[i])
        scrollView:addChild(cell)
        local cellSize = cell:getContentSize()
        height = height + cellSize.height + 10
        table.insert(temp_array, cell)
    end
    local contentSize = cc.size(viewSize.width, height)
    scrollView:setContentSize(cc.size(viewSize.width, height))
    self.ui.m_rewardList:addChild(scrollView)
    for i,v in ipairs(temp_array) do
        local cellSize = v:getContentSize()
        v:setPosition(cc.p(0, height - cellSize.height))
        height = height - 10 - cellSize.height
    end
    scrollView:setContentOffset(cc.p(0, viewSize.height - contentSize.height))
end

function SkyTreeInfoView:createItemNode(reward)
    local baseNode = cc.Node:create()
    local itemkuang = CCLoadSprite:call("createSprite", "icon_kuang.png")
    baseNode:addChild(itemkuang)
    CCCommonUtilsForLua:call("setSpriteMaxSize", itemkuang, iconCellWidth, true)
    -- 物品node
    local iconNode = cc.Node:create()
    baseNode:addChild(iconNode)
    local bg = CCLoadSprite:call("createSprite", "W_tongyongjianbian01.png")
    bg:setScaleX(-1)
    bg:setScaleY(0.8)
    bg:setAnchorPoint(ccp(1, 0))
    bg:setColor(cc.c3b(0,0,0))
    bg:setPosition(ccp(-iconCellWidth / 2, -iconCellWidth / 2 + 5))
    baseNode:addChild(bg)
    local numLabel = cc.Label:createWithSystemFont("", "Helvetica", 16, cc.size(0, 0))
    local labelColor = reward.__added and cc.c3b(132, 233, 170) or cc.c3b(254, 255, 217)
    numLabel:setColor(labelColor)
    numLabel:setPosition(cc.p(iconCellWidth*0.5 - 5, 14 - iconCellWidth*0.5))
    numLabel:setAnchorPoint(cc.p(1, 0.5))
    baseNode:addChild(numLabel)
    -- LibaoCommonFunc.createItemInfoShow(reward, iconNode, iconCellWidth-cellOffset, nil, numLabel, nil, true)
    LibaoCommonFunc.createRewardItemInfo(reward, iconNode, iconCellWidth-cellOffset, nil, numLabel, nil, true)
    return baseNode
end

function SkyTreeInfoView:setCurrentTreeOver()
    self.m_view:setCurrentTree(self.m_idx)
end

function SkyTreeInfoView:onClickBtn()
    self:setCurrentTreeOver()
    self:closeSelf()
end

function SkyTreeInfoView:onClickBtn()
    self:setCurrentTreeOver()
    self:closeSelf()
end

return SkyTreeInfoView