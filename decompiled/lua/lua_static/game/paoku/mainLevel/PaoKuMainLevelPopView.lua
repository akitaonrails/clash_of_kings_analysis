local PaoKuMainLevelPopView = class("PaoKuMainLevelPopView", PopupBaseView)
local PaoKuController = require("game.paoku.PaoKuController").getInstance()


function PaoKuMainLevelPopView:create(data, bAttack)
	local view = PaoKuMainLevelPopView.new()
    Drequire("game.paoku.mainLevel.PaoKuMainLevelPopView_ui"):create(view, 0)
	if view:initView(data, bAttack) then
		return view
	end
end

function PaoKuMainLevelPopView:onEnter()
    registerScriptObserver(self, self.refreshView, "MSG_GET_MULTY_REWARD_DETAIL_BACK")
end

function PaoKuMainLevelPopView:onExit()
    unregisterScriptObserver(self, "MSG_GET_MULTY_REWARD_DETAIL_BACK")
end

function PaoKuMainLevelPopView:initView(data, bAttack)
    self.m_data = data
    self.m_rewardId = data.reward
    self.m_sRewardId = data.s_reward

    local mainData = PaoKuController:getMainData()
    if mainData.serverReward == 0 then
        self.m_rewardId = data.reward_1
        self.m_sRewardId = data.s_reward_1
    end

    local list = {}
    local reward = GlobalData:call("getCachedRewardData", self.m_rewardId)
    if not reward then
        table.insert(list, self.m_rewardId)
    end
    if self.m_sRewardId then
        local s_reward = GlobalData:call("getCachedRewardData", self.m_sRewardId)
        if not s_reward then
            table.insert(list, self.m_sRewardId)
        end
    end

    if #list > 0 then
        GlobalData:call("shared"):call("requestMultiRewardData", list)
    else 
        self:refreshView()
    end 


    local bCur = self.m_data.id == mainData.curId and not mainData.bReward
    self.ui.m_attackBtn:setEnabled(bCur and bAttack)

    self.ui.m_titleLabel:setString(getLang("52803094", tostring(self.m_data.level)))

    return true
end

function PaoKuMainLevelPopView:refreshView()
    if not self.m_sRewardId then
        self.ui.m_bg1:setPreferredSize(cc.size(298, 551))
        self.ui.m_bg2:setPreferredSize(cc.size(298, 551))
        self.ui.m_node2:setVisible(false)
        self:initListNode1()
    else
        self.ui.m_bg1:setPreferredSize(cc.size(298, 720))
        self.ui.m_bg2:setPreferredSize(cc.size(298, 720))
        self:initListNode1()
        self:initListNode2()
        self.ui.m_node2:setVisible(true)
        self.ui.m_attackBtn:setPositionY(self.ui.m_attackBtn:getPositionY() - 160)
    end
end

function PaoKuMainLevelPopView:initListNode1()
	local scrollView = cc.ScrollView:create()
    local viewSize = self.ui.m_listNode1:getContentSize()
    scrollView:setViewSize(viewSize)
    scrollView:ignoreAnchorPointForPosition(true)
    scrollView:setPosition(cc.p(0,0))
    scrollView:setScale(1.0)
    scrollView:setDirection(cc.SCROLLVIEW_DIRECTION_HORIZONTAL)
    scrollView:setBounceable(false)
    self.ui.m_listNode1:addChild(scrollView)

    local rewards = GlobalData:call("getCachedRewardData", self.m_rewardId)
    local rewardArr = arrayToLuaTable(rewards)

    local itemWidth = 110
    local width = #rewardArr * itemWidth
    local totalWidth = #rewardArr * itemWidth

    -- 设置内容大小
    scrollView:setContentSize(cc.size(totalWidth, viewSize.height))

    if totalWidth < viewSize.width then
        -- 当内容总宽度小于视图宽度时，设置内容宽度等于视图宽度
        -- 这样可以实现居中的效果
        scrollView:setContentSize(cc.size(viewSize.width, viewSize.height))
        scrollView:setBounceable(false)
        -- 计算起始x坐标，使所有item居中显示
        local startX = (viewSize.width - totalWidth) / 2
        for i = 1, #rewardArr do
            local node = self:createItemNode(rewardArr[i])
            -- 计算每个item的位置，使它们居中显示
            local x = startX + (i - 1) * itemWidth
            node:setPosition(cc.p(x, 10))
            scrollView:addChild(node)
        end
    else
        -- 当内容总宽度大于视图宽度时，正常从左到右排列
        scrollView:setContentSize(cc.size(totalWidth, viewSize.height))
        for i = 1, #rewardArr do
            local node = self:createItemNode(rewardArr[i])
            -- 原来的位置计算方式
            node:setPosition(cc.p(110 * (i - 1) + 20, 10))
            scrollView:addChild(node)
        end
    end
end

function PaoKuMainLevelPopView:initListNode2()
	local scrollView = cc.ScrollView:create()
    local viewSize = self.ui.m_listNode2:getContentSize()
    scrollView:setViewSize(viewSize)
    scrollView:ignoreAnchorPointForPosition(true)
    scrollView:setPosition(cc.p(0,0))
    scrollView:setScale(1.0)
    scrollView:setDirection(cc.SCROLLVIEW_DIRECTION_HORIZONTAL)
    scrollView:setBounceable(false)
    self.ui.m_listNode2:addChild(scrollView)

    local rewards = GlobalData:call("getCachedRewardData", self.m_sRewardId)
    local rewardArr = arrayToLuaTable(rewards)

    local itemWidth = 110
    local width = #rewardArr * itemWidth
    local totalWidth = #rewardArr * itemWidth

    -- 设置内容大小
    scrollView:setContentSize(cc.size(totalWidth, viewSize.height))

    if totalWidth < viewSize.width then
        -- 当内容总宽度小于视图宽度时，设置内容宽度等于视图宽度
        -- 这样可以实现居中的效果
        scrollView:setContentSize(cc.size(viewSize.width, viewSize.height))
        scrollView:setBounceable(false)
        -- 计算起始x坐标，使所有item居中显示
        local startX = (viewSize.width - totalWidth) / 2
        for i = 1, #rewardArr do
            local node = self:createItemNode(rewardArr[i])
            -- 计算每个item的位置，使它们居中显示
            local x = startX + (i - 1) * itemWidth
            node:setPosition(cc.p(x, 10))
            scrollView:addChild(node)
        end
    else
        -- 当内容总宽度大于视图宽度时，正常从左到右排列
        scrollView:setContentSize(cc.size(totalWidth, viewSize.height))
        for i = 1, #rewardArr do
            local node = self:createItemNode(rewardArr[i])
            -- 原来的位置计算方式
            node:setPosition(cc.p(110 * (i - 1) + 20, 10))
            scrollView:addChild(node)
        end
    end
end

function PaoKuMainLevelPopView:createItemNode(itemData)
    local iconCellWidth = 90
    local baseNode = cc.Node:create()
    local nodeSize = cc.size(iconCellWidth, iconCellWidth)
    local itemkuang = CCLoadSprite:call("createSprite", "icon_kuang.png")
    itemkuang:setPosition(cc.p(nodeSize.width/2, nodeSize.height/2))
    baseNode:addChild(itemkuang)
    CCCommonUtilsForLua:call("setSpriteMaxSize", itemkuang, iconCellWidth, true)
    -- 物品node
    local iconNode = cc.Node:create()
    iconNode:setPosition(cc.p(nodeSize.width/2, nodeSize.height/2))
    iconNode:setTag(2)
    baseNode:addChild(iconNode)
    local bg = CCLoadSprite:call("createScale9Sprite", "frame_03.png")
    bg:setAnchorPoint(cc.p(0, 0))
    bg:setContentSize(cc.size(176, 22))
    local scale = iconCellWidth / bg:getContentSize().width
    bg:setScaleX(-scale)
    bg:setPosition(cc.p(nodeSize.width, 0))
    -- bg:setFlipX(true)
    baseNode:addChild(bg)
    local numLabel = cc.Label:createWithSystemFont("", "Helvetica", 18, cc.size(0.0,0))
    numLabel:setColor(cc.c3b(254, 255, 217))
    numLabel:setPosition(cc.p(nodeSize.width-5, 2))
    numLabel:setAnchorPoint(cc.p(1, 0))
    numLabel:setTag(4)
    baseNode:addChild(numLabel)
    LibaoCommonFunc.createRewardItemInfo(itemData, iconNode, 90, nil, numLabel, nil, true)
    --baseNode:setScale(0.84)
    local headBG2 = CCLoadSprite:createSprite("BG_zhuangbeiwaikuang.png")
    headBG2:setScale(0.9)
    headBG2:setPosition(cc.p(nodeSize.width/2, nodeSize.height/2))
    baseNode:addChild(headBG2)
    
    return baseNode
end

function PaoKuMainLevelPopView:onCloseButtonClick()
    self:closeSelf()
end

function PaoKuMainLevelPopView:onClickAttack()
    self:closeSelf()

    local fileName = PaoKuController:getLevelById(self.m_data.base_id)
    if string.isNilOrEmpty(fileName) then
        fileName = "111"
    end
    local rootPath = CCFileUtils:sharedFileUtils():getWritablePath() .. "dresource/" .. fileName .. ".json"
    local json = "Spine/Paoku/"..fileName..".json"
    if not cc.FileUtils:getInstance():isFileExist(rootPath) and not cc.FileUtils:getInstance():isFileExist(json) then
        fileName = "111"
    end 

    PaoKuController:setGameActivityId("ParkourGame_3")
    PaoKuController:playGameWithFileName(fileName)
end


return PaoKuMainLevelPopView