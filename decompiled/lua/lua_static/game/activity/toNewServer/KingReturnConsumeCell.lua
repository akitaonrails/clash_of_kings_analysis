
local KingReturnConsumeCell = class("KingReturnConsumeCell",
    function ()
        return cc.Layer:create()
    end
)
KingReturnConsumeCell.__index = KingReturnConsumeCell
local cellWidth = 640
local cellHeight = 150
local iconCellWidth = 80
local lineNums = 5
local LibaoCommonFunc = Drequire("game.LiBao.LibaoCommonFunc")

function KingReturnConsumeCell:create (idx)
    local ret = KingReturnConsumeCell.new()
    Drequire("game.activity.toNewServer.KingReturnConsumeCell_ui"):create(ret)
    ret:initOffset()
    return ret
end

function KingReturnConsumeCell:ctor ()
    self.ctl = ToNewServerController.getInstance()
    self.consumeCtl = self.ctl.consumeCtl
end

function KingReturnConsumeCell:onEnter ()
    local function onRewardReturn (ref)
        if not ref then
            MyPrint("reward is nil")
            return
        end
        local rwdId = ref:getCString()
        if rwdId == "" then
            MyPrint("reward id is lost ")
            return
        end

        if rwdId ~= self.rewardId then return end
        
        local rwd = GlobalData:call("getCachedRewardData", rwdId)
        local m_rwdData = arrayToLuaTable(rwd)
        dump(m_rwdData, "KingReturnConsumeCell:onRewardDetailBack")
        self:refreshRewardList(m_rwdData)
        -- dump(self.rewardDict,"self.rewardDict")

        CCSafeNotificationCenter:postNotification('ToNewServerController:refreshFromData')
    end
    local handler = self:registerHandler(onRewardReturn)
    CCSafeNotificationCenter:registerScriptObserver(self, handler, 'MSG_GET_REWARD_DETAIL_BACK')
end

function KingReturnConsumeCell:onExit ()
    CCSafeNotificationCenter:unregisterScriptObserver(self, 'MSG_GET_REWARD_DETAIL_BACK')
end

function KingReturnConsumeCell:refreshCell (info, idx)
    -- dump(info, 'KingReturnConsumeCell:refreshCell ' .. idx)
    self.info = info
    self.rewardId = info.rewardId

    local rwd = GlobalData:call("getCachedRewardData", self.rewardId)
    rwdData = arrayToLuaTable(rwd)
    self:refreshRewardList(rwdData)

    local rewardNum = #rwdData
    local offset = 0
    if rewardNum > 0 then
        offset = math.floor((rewardNum -1)/lineNums) * iconCellWidth
    end
    self.ui.m_bg1:setContentSize(cc.size(self.bg1Size.width, self.bg1Size.height + offset))
    self.ui.m_bg2:setContentSize(cc.size(self.bg2Size.width, self.bg2Size.height + offset))
    self.ui.m_labelTitle:setPositionY(self.namePosY + offset)

    self.ui.m_labelTitle:setString(_lang_1('176206', tostring(self.info.target_num))) -- 累计消费{0}金币

    self.ui.m_labelProg:setString(info.finish_num .. '/' .. info.target_num)
    if info.finish_num < info.target_num then
        self.ui.m_labelProg:setColor(cc.RED)
    end
    
    self:refreshButton()
end

function KingReturnConsumeCell:refreshButton ()
    self.ui.m_getButton:setEnabled(false)
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_getButton, getLang('164234')) --领取

    if self.info.claimed then
        CCCommonUtilsForLua:setButtonTitle(self.ui.m_getButton, getLang('164236')) --已领取
    elseif self.info.finish_num >= self.info.target_num then
        self.ui.m_getButton:setEnabled(true)
    end
end

function KingReturnConsumeCell:refreshRewardList (rwdData)
    -- dump(rwdData, 'KingReturnConsumeCell:refreshRewardList ' .. self.rewardId)
    if not rwdData then return end

    local rewardNum = #rwdData
    local offset = 0
    if rewardNum > 0 then
        offset = math.floor((rewardNum -1)/lineNums) * iconCellWidth
    end

    -- 奖励物品
    self.ui.m_iconNode:removeAllChildren()
    local cellOffset = 0

    for i, reward in pairs(rwdData) do
        local itemNode = self:createItemNode(reward)
        local x = iconCellWidth * 0.5 + (i-1) % lineNums * (iconCellWidth + cellOffset)
        local y = self.itemNodeSize.height * 0.5 + offset - math.floor((i - 1)/lineNums) * (iconCellWidth + cellOffset)
        itemNode:setPosition(cc.p(x, y))
        self.ui.m_iconNode:addChild(itemNode)
    end
end

function KingReturnConsumeCell:createItemNode (reward)
    local baseNode = cc.Node:create()

    local itemkuang = CCLoadSprite:call("createSprite", "icon_kuang.png")
    baseNode:addChild(itemkuang)
    CCCommonUtilsForLua:call("setSpriteMaxSize", itemkuang, iconCellWidth, true)

    -- 物品node
    local iconNode = cc.Node:create()
    baseNode:addChild(iconNode)

    local bg = CCLoadSprite:call("createScale9Sprite", "technology_11.png")
    bg:setContentSize(cc.size(100, 24))
    bg:setPositionY(14-iconCellWidth*0.5)
    baseNode:addChild(bg)

    local numLabel = cc.Label:createWithSystemFont("", "Helvetica", 18, cc.size(0.0,0))
    numLabel:setColor(cc.c3b(254, 255, 217))
    numLabel:setPosition(cc.p(iconCellWidth*0.5 - 5, 14 - iconCellWidth*0.5))
    numLabel:setAnchorPoint(cc.p(1, 0.5))
    baseNode:addChild(numLabel)

    LibaoCommonFunc.createRewardItemTouchNode({
        reward = reward,
        iconNode = iconNode,
        iconSize = iconCellWidth - 10,
        numLabel = numLabel,
        -- beTouch = true,   默认可以触摸
        touchParentNode = self.info.parent,
        })

    return baseNode
end

function KingReturnConsumeCell:initOffset ()
    self.bg1Size = self.ui.m_bg1:getContentSize()
    self.bg2Size = self.ui.m_bg2:getContentSize()
    self.namePosY = self.ui.m_labelTitle:getPositionY()
    self.itemNodeSize = self.ui.m_iconNode:getContentSize()
    local scrollSkillView = cc.ScrollView:create()
    scrollSkillView:setViewSize(self.ui.m_iconNode:getContentSize())
    scrollSkillView:ignoreAnchorPointForPosition(true)
    scrollSkillView:setDirection(0)
    scrollSkillView:setClippingToBounds(true)
    scrollSkillView:setBounceable(true)
    self.ui.m_iconNode:addChild(scrollSkillView)
    self.m_scrollSkillView = scrollSkillView
end

function KingReturnConsumeCell:onGetButtonClick ()
    self.ui.m_getButton:setEnabled(false)
    self.ctl:claimReward(self.info.task_id)
end

return KingReturnConsumeCell

