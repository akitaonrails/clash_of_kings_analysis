local PaoKuResulteView = class('PaoKuResulteView', PopupBaseView)
local PaoKuController = require("game.paoku.PaoKuController").getInstance()

function PaoKuResulteView:create(resultData, gameView)
    local view = PaoKuResulteView.new()
    Drequire("game.paoku.View.PaoKuResulteView_ui"):create(view, 1)
    if view:initView(resultData, gameView) then
        return view
    end
end

function PaoKuResulteView:onEnter()
    registerScriptObserver(self, self.refreshRewardList, "MSG_GET_MULTY_REWARD_DETAIL_BACK")
    registerScriptObserver(self, self.onReward, "PaoKuResulteView_onReward")
    CCCommonUtilsForLua:call("setHardExitEnabled", false)
end

function PaoKuResulteView:onExit()
    unregisterScriptObserver(self, "MSG_GET_MULTY_REWARD_DETAIL_BACK")
    unregisterScriptObserver(self, "PaoKuResulteView_onReward")
    CCCommonUtilsForLua:call("setHardExitEnabled", true)
end

function PaoKuResulteView:onReward()
    self:call("closeSelf")
    self.m_view:onCloseBtnClick()
end

function PaoKuResulteView:initView(resultData, view)
    self.m_view = view
    self.m_resultData = resultData
    self.m_guideId = PaoKuController:getGuideId()
    self.ui.m_winNode1:setVisible(false)
    self.ui.m_winNode2:setVisible(false)
    self.ui.m_failNode:setVisible(false)

    if not string.isNilOrEmpty(self.m_guideId) then
        CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnRetry, getLang("10010047"))

        if resultData.isWin then
            self.ui.m_winNode2:setVisible(true)
        else
            self.ui.m_failNode:setVisible(true)
        end
    else
        if resultData.isWin then
            self.ui.m_winNode1:setVisible(true)
            CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnRetry, getLang("138029"))
            self.m_actId = PaoKuController:getGameActivityId()
            self:refreshReward()
            if self.m_actId == "ParkourGame_3" then
                if PaoKuController:checkMainNextLevelChangeType() then
                    CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnRetry, getLang("52803107"))
                end
            end
        else
            self.ui.m_failNode:setVisible(true)
            CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnRetry, getLang("10010047"))
        end
    end

    return true
end

function PaoKuResulteView:refreshReward()
    self.m_rewardList = PaoKuController:getRewardListByActivityId(self.m_actId)

    local list = {}
    for _, rewardId in ipairs(self.m_rewardList) do
        local reward = GlobalData:call("getCachedRewardData", rewardId)
        if not reward then
            table.insert(list, rewardId)
        end
    end

    if #list > 0 then
        GlobalData:call("shared"):call("requestMultiRewardData", list)
    else 
        self:refreshRewardList()
    end 
end

function PaoKuResulteView:refreshRewardList()
	local scrollView = cc.ScrollView:create()
    local viewSize = self.ui.m_rewardList:getContentSize()
    scrollView:setViewSize(viewSize)
    scrollView:ignoreAnchorPointForPosition(true)
    scrollView:setPosition(cc.p(0,0))
    scrollView:setScale(1.0)
    scrollView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
    scrollView:setBounceable(false)
    self.ui.m_rewardList:addChild(scrollView)

    local dataList = {}

    for i, rewardId in ipairs(self.m_rewardList) do
        local reward = GlobalData:call("getCachedRewardData", rewardId)
        local rewardArr = arrayToLuaTable(reward)
        if rewardArr and #rewardArr > 0 then
            for i, value in ipairs(rewardArr) do
                table.insert(dataList, value)
            end
        end
    end

    local itemWidth = 80      -- 每个item的宽度
    local itemHeight = 80     -- 每个item的高度
    local padding = 15        -- 内边距
    local spacingX = 20       -- 水平间距
    local spacingY = 20       -- 垂直间距
    local colCount = 5
    
    -- 确保至少显示1列
    if colCount < 1 then colCount = 1 end
    
    -- 计算总行数
    local rowCount = math.ceil(#dataList / colCount)
    
    -- 计算内容总高度
    local totalHeight = rowCount * (itemHeight + spacingY) + padding * 2
    
    -- 设置内容大小
    scrollView:setContentSize(cc.size(viewSize.width, totalHeight))
    
    -- 计算起始位置（左下角锚点）
    local startX = padding  -- 10
    local startY = totalHeight - padding - itemHeight

    for i = 1, #dataList do
        local col = (i - 1) % colCount
        local row = math.floor((i - 1) / colCount)

        local x = startX + col * (itemWidth + spacingX)
        local y = startY - row * (itemHeight + spacingY)

        local node = self:createItemNode(dataList[i])
        node:setPosition(cc.p(x, y))
        scrollView:addChild(node)
    end

    local offsetY = totalHeight - viewSize.height
    if offsetY < 0 then
        offsetY = 0
    end
    scrollView:setContentOffset(cc.p(0, viewSize.height - totalHeight))
end

function PaoKuResulteView:createItemNode(itemData)
    local iconCellWidth = 80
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
    LibaoCommonFunc.createRewardItemInfo(itemData, iconNode, 80, nil, numLabel, nil, true)
    --baseNode:setScale(0.84)
    local headBG2 = CCLoadSprite:createSprite("BG_zhuangbeiwaikuang.png")
    headBG2:setScale(0.8)
    headBG2:setPosition(cc.p(nodeSize.width/2, nodeSize.height/2))
    baseNode:addChild(headBG2)
    
    return baseNode
end

function PaoKuResulteView:onClickRetry()
    if not string.isNilOrEmpty(self.m_guideId) then
        self:call("closeSelf")
        self.m_view:onCloseBtnClick()
        return
    end

    if self.m_resultData.isWin then
        self.ui.m_btnRetry:setEnabled(false)
        PaoKuController:reqReward(self.m_actId, PaoKuController:getCurLevelIdByActivityId(self.m_actId))
    else
        self:call("closeSelf")
        self.m_view:onCloseBtnClick()
    end
end


return PaoKuResulteView