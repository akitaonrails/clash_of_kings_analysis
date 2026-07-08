local integrateDragonGiftCell = class("integrateDragonGiftCell",
    function()
        return cc.Layer:create()
    end
)
integrateDragonGiftCell.__index = integrateDragonGiftCell
local cellWidth = 640
local cellHeight = 150
local iconCellWidth = 80
local lineNums = 5
local LibaoCommonFunc = Drequire("game.LiBao.LibaoCommonFunc")

function integrateDragonGiftCell:create(idx)
    local ret = integrateDragonGiftCell.new()
    Drequire("game.WelfareIntegrate.dragonGift.integrateDragonGiftCell_ui"):create(ret)
    ret:initOffset()
    return ret
end

local function addTestColor(node, color)
    -- if not color then
    --  color = 127
    -- end
    -- local layer = cc.LayerColor:create(cc.c4b(color, color, color, 127), IconWidth, IconHeight)
    -- node:addChild(layer, -1)
end

function integrateDragonGiftCell:refreshCell(info , idx)
    -- dump(info, "integrateDragonGiftCell:refreshCell is: ")
    self.info = info
    local rwdData = info.rewards
    local rewardNum = #rwdData
    local offset = 0
    if rewardNum > 0 then
        offset = math.floor((rewardNum -1)/lineNums) * iconCellWidth
    end
    self.ui.m_bg1:setContentSize(cc.size(self.bg1Size.width, self.bg1Size.height + offset))
    -- self.ui.m_bg2:setContentSize(cc.size(self.bg2Size.width, self.bg2Size.height + offset))
    self.ui.m_pLabelDay:setPositionY(self.namePosY + offset)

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

    local day = 9401204 + info.myDay
    self.ui.m_pLabelDay:setString(getLang(tostring(day)))
    self.ui.m_getButton:setEnabled(false)

    if not self.info.isBuy then 
        self.ui.m_getButton:setEnabled(false)
        CCCommonUtilsForLua:setButtonTitle(self.ui.m_getButton, getLang("164234")) --领取
        return
    end

    if info.flag == 1 then
        CCCommonUtilsForLua:setButtonTitle(self.ui.m_getButton, getLang("164236")) --已领取
    else
        if info.currentDay > info.myDay then
            CCCommonUtilsForLua:setButtonTitle(self.ui.m_getButton, getLang("108805")) --已过期
        elseif info.currentDay < info.myDay then
            CCCommonUtilsForLua:setButtonTitle(self.ui.m_getButton, getLang("9401347")) --时间未到
        else
            self.ui.m_getButton:setEnabled(self.info.isBuy)
            CCCommonUtilsForLua:setButtonTitle(self.ui.m_getButton, getLang("164234")) --领取
        end
    end
end

function integrateDragonGiftCell:createItemNode(reward)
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

function integrateDragonGiftCell:initOffset()
    self.bg1Size = self.ui.m_bg1:getContentSize()
    -- self.bg2Size = self.ui.m_bg2:getContentSize()
    self.namePosY = self.ui.m_pLabelDay:getPositionY()
    self.itemNodeSize = self.ui.m_iconNode:getContentSize()
end

function integrateDragonGiftCell:onGetButtonClick()
    SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
    self.ui.m_getButton:setEnabled(false)
    self.info.dataController:getReward()
end


return integrateDragonGiftCell