local PaoKuRandomLevelView = class('PaoKuRandomLevelView', PopupBaseView)
local PaoKuController = require("game.paoku.PaoKuController").getInstance()

function PaoKuRandomLevelView:create(data)
    local view = PaoKuRandomLevelView.new()
    Drequire("game.paoku.View.PaoKuRandomLevelView_ui"):create(view, 1)
    if view:initView(data) then
        return view
    end
end

function PaoKuRandomLevelView:onEnter()
    registerScriptObserver(self, self.refreshReward, "MSG_GET_MULTY_REWARD_DETAIL_BACK")
end

function PaoKuRandomLevelView:onExit()
    unregisterScriptObserver(self, "MSG_GET_MULTY_REWARD_DETAIL_BACK")
    self:endSchedule()
end

function PaoKuRandomLevelView:initView(data)
    registerTouchHandler(self)
    self.m_data = data

    local curNum = tonumber(data.winTime)
    local maxNum = tonumber(data.time)
    
    self.ui.m_timesLabel:setString(getLang("52803087", tostring(maxNum - curNum), tostring(maxNum)))

    local cdTime = tonumber(data.cdTime) / 1000

    if curNum >= maxNum then
        self.ui.m_attackBtn:setEnabled(false)
    else
        local now = getTimeStamp()
        if now > cdTime then
            self.ui.m_attackBtn:setEnabled(true)
        else
            self:updateTime(0)
            self:startSchedule()
        end
    end

	self.m_scrollView = cc.ScrollView:create()
    local viewSize = self.ui.m_rewardList:getContentSize()
    self.m_scrollView:setViewSize(viewSize)
    self.m_scrollView:ignoreAnchorPointForPosition(true)
    self.m_scrollView:setPosition(cc.p(0,0))
    self.m_scrollView:setScale(1.0)
    self.m_scrollView:setDirection(cc.SCROLLVIEW_DIRECTION_HORIZONTAL)
    self.m_scrollView:setBounceable(true)
    self.ui.m_rewardList:addChild(self.m_scrollView)

    local rewardId = data.rewardId
    local list = {rewardId}
    local rewards = GlobalData:call("getCachedRewardData", self.m_data.rewardId)
    if rewards then
        self:refreshReward()
    else
        GlobalData:call("shared"):call("requestMultiRewardData", list)
    end
    
    return true
end

function PaoKuRandomLevelView:refreshReward()
    local rewards = GlobalData:call("getCachedRewardData", self.m_data.rewardId)

    local rewardData = arrayToLuaTable(rewards)
    local viewSize = self.ui.m_rewardList:getContentSize()
    local itemWidth = 120
    local width = #rewardData * itemWidth
    local totalWidth = #rewardData * itemWidth

    if totalWidth < viewSize.width then
        -- 当内容总宽度小于视图宽度时，设置内容宽度等于视图宽度
        -- 这样可以实现居中的效果
        self.m_scrollView:setContentSize(cc.size(viewSize.width, viewSize.height))
        self.m_scrollView:setBounceable(false)
        -- 计算起始x坐标，使所有item居中显示
        local startX = (viewSize.width - totalWidth) / 2
        for i = 1, #rewardData do
            local node = self:createItemNode(rewardData[i])
            -- 计算每个item的位置，使它们居中显示
            local x = startX + (i - 1) * itemWidth
            node:setPosition(cc.p(x, 30))
            self.m_scrollView:addChild(node)
        end
    else
        -- 当内容总宽度大于视图宽度时，正常从左到右排列
        self.m_scrollView:setContentSize(cc.size(totalWidth, viewSize.height))
        for i = 1, #rewardData do
            local node = self:createItemNode(rewardData[i])
            -- 原来的位置计算方式
            node:setPosition(cc.p(110 * (i - 1) + 30, 30))
            self.m_scrollView:addChild(node)
        end
    end
end

function PaoKuRandomLevelView:createItemNode(itemData)
    local iconCellWidth = 100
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
    LibaoCommonFunc.createRewardItemInfo(itemData, iconNode, 100, nil, numLabel, nil, true)
    --baseNode:setScale(0.84)
    local headBG2 = CCLoadSprite:createSprite("BG_zhuangbeiwaikuang.png")
    headBG2:setScale(1)
    headBG2:setPosition(cc.p(nodeSize.width/2, nodeSize.height/2))
    baseNode:addChild(headBG2)
    
    return baseNode
end

function PaoKuRandomLevelView:startSchedule()
    if not self.entry then
        local function updateTime(dt) self:updateTime(dt) end 
        self.entry = cc.Director:getInstance():getScheduler():scheduleScriptFunc(updateTime, 1.0, false)
    end
end

function PaoKuRandomLevelView:endSchedule()
	if self.entry then
		cc.Director:getInstance():getScheduler():unscheduleScriptEntry(self.entry)
		self.entry = nil
	end
end

function PaoKuRandomLevelView:updateTime(dt)
    local now = getTimeStamp()
    local cdTime = tonumber(self.m_data.cdTime) / 1000
    if cdTime >= now then
        local leftTime = cdTime - now
        CCCommonUtilsForLua:setButtonTitle(self.ui.m_attackBtn, CC_SECTOA(leftTime))
        self.ui.m_attackBtn:setEnabled(false)
    else
        CCCommonUtilsForLua:setButtonTitle(self.ui.m_attackBtn, getLang("10300004"))
        self.ui.m_attackBtn:setEnabled(true)
        self:endSchedule()
    end
end

function PaoKuRandomLevelView:onClickClose()
    self:closeSelf()
end

function PaoKuRandomLevelView:onClickAttack()
    local fileName = PaoKuController:getLevelById(self.m_data.curLevel)
    if not fileName then
        fileName = ""
    end
    --fileName = "text1"

    self:closeSelf()
    --PaoKuController:playGameWithGuideId("59949801", "54073563")
    PaoKuController:setGameActivityId("ParkourGame_1")
    PaoKuController:playGameWithFileName(fileName)
end

function PaoKuRandomLevelView:onTouchBegan(x, y)
    return true
end

function PaoKuRandomLevelView:onTouchEnded(x, y)
    if not touchInside(self.ui.m_bg, x, y) then
        self:closeSelf()
    end
end 

return PaoKuRandomLevelView