local OneRechargeCell = class("OneRechargeCell",
    function()
        return cc.Layer:create()
    end
)
OneRechargeCell.__index = OneRechargeCell
local LibaoCommonFunc = Drequire("game.LiBao.LibaoCommonFunc")
local cellWidth = 640
local cellHeight = 150
local iconCellWidth = 84
local lineNums = 5
function OneRechargeCell:create(idx)
    local ret = OneRechargeCell.new()
    Drequire("game.activity.OneRecharge.OneRechargeCell_ui"):create(ret)
    ret:initOffset()
    return ret
end

function OneRechargeCell:refreshCell(info , idx)
	-- dump(info, "OneRechargeCell:refreshCell is: ")
    self.m_info = info
    local data = info.info
    local newPrice = LuaController:call("getDollarString", "", data.productId)
    dump(newPrice, " OneRecharge productId["..data.productId.."] ")
    self.ui.m_nameLabel:setString(getLang("9440107", newPrice))

    self.ui.m_surplusLabel:setString(getLang("113070", (data.totalRecNum - data.hasRecNum), data.totalRecNum))

    local rwdData = info.info.rwdData
    local rewardNum = #rwdData
    local offset = 0
    if rewardNum > 0 then
        offset = math.floor((rewardNum -1)/lineNums) * iconCellWidth
    end
    self.ui.m_bg1:setContentSize(cc.size(self.bg1Size.width, self.bg1Size.height + offset))
    self.ui.m_bg2:setContentSize(cc.size(self.bg2Size.width, self.bg2Size.height + offset))
    self.ui.m_nameLabel:setPositionY(self.namePosY + offset)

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

    if data.hasRecNum < data.canRecNum then
        -- 可领奖
        self.ui.m_Button1:setVisible(false)
        self.ui.m_Button2:setVisible(true)
        self.ui.m_Button2:setEnabled(true)
        CCCommonUtilsForLua:setButtonTitle(self.ui.m_Button2, getLang("164234"))
    elseif data.hasRecNum == data.canRecNum and data.canRecNum < data.totalRecNum then
        self.ui.m_Button1:setVisible(true)
        self.ui.m_Button2:setVisible(false)
        -- 去充值
        CCCommonUtilsForLua:setButtonTitle(self.ui.m_Button1, getLang("9440106"))
    else
        -- 已领完
        self.ui.m_Button1:setVisible(false)
        self.ui.m_Button2:setVisible(true)
        self.ui.m_Button2:setEnabled(false)

        CCCommonUtilsForLua:setButtonTitle(self.ui.m_Button2, getLang("164236"))
    end
end

function OneRechargeCell:createItemNode(reward)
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
    numLabel:setColor(cc.c3b(255, 255, 255))
    numLabel:setPosition(cc.p(iconCellWidth*0.5 - 5, 14 - iconCellWidth*0.5))
    numLabel:setAnchorPoint(cc.p(1, 0.5))
    baseNode:addChild(numLabel)

    LibaoCommonFunc.createRewardItemTouchNode({
        reward = reward,
        iconNode = iconNode,
        iconSize = iconCellWidth - 10,
        numLabel = numLabel,
        -- beTouch = true,   默认可以触摸
        touchParentNode = self.m_info.parent,
        })

    return baseNode
end

function OneRechargeCell:initOffset()
    self.bg1Size = self.ui.m_bg1:getContentSize()
    self.bg2Size = self.ui.m_bg2:getContentSize()
    self.namePosY = self.ui.m_nameLabel:getPositionY()
    self.itemNodeSize = self.ui.m_iconNode:getContentSize()
end

function OneRechargeCell:onButton1Click()
    LiBaoController.getInstance():showLiBaoView("showGoldBuyPanel")
end

function OneRechargeCell:onButton2Click()
    self.ui.m_Button2:setEnabled(false)
    self.m_info.getReward(self.m_info.info)
    -- LiBaoController.getInstance():showLiBaoView("showGoldBuyPanel")
end


return OneRechargeCell



