-- @Author:fenghaibin 
-- @Date: 2019-11-29
-- @Description: 黄金探宝-抽奖池奖励预览cell

local GoldDigTreasureController = require("game.activity.GoldDigTreasure.GoldDigTreasureController").getInstance()
local GoldDigTreasurePreviewCell = class("GoldDigTreasurePreviewCell",
    function()
        return cc.Layer:create()
    end
)
GoldDigTreasurePreviewCell.__index = GoldDigTreasurePreviewCell
local cellWidth = 540
local cellHeight = 150
local iconCellWidth = 80
local lineNums = 5
local LibaoCommonFunc = Drequire("game.LiBao.LibaoCommonFunc")

function GoldDigTreasurePreviewCell:create(idx, viewSize)
    local ret = GoldDigTreasurePreviewCell.new()
    Drequire("game.activity.GoldDigTreasure.GoldDigTreasurePreviewCell_ui"):create(ret, 0, viewSize)
    ret.viewSize = viewSize
    ret:initSize()
    ret:initOffset()
    return ret
end

function GoldDigTreasurePreviewCell:refreshCell(info , idx)
    self.info = info
    local rwdData = GoldDigTreasureController:getRewards(self.info.lotteryReward)
    local rewardNum = #rwdData
    local offset = 0
    if rewardNum > 0 then
        offset = math.floor((rewardNum -1)/lineNums) * iconCellWidth
    end
    self.ui.m_bg1:setContentSize(cc.size(self.bg1Size.width, self.bg1Size.height + offset))
    self.ui.m_LvPreviewDes:setPositionY(self.namePosY + offset)

    -- 奖励物品
    self.ui.m_iconNode:removeAllChildren()
    local cellOffset = 20

    for i, reward in pairs(rwdData.data) do
        local itemNode = self:createItemNode(reward)
        local x = iconCellWidth * 0.5 + (i-1) % lineNums * (iconCellWidth + cellOffset)
        local y = self.itemNodeSize.height * 0.5 + offset - math.floor((i - 1)/lineNums) * (iconCellWidth + cellOffset)
        itemNode:setPosition(cc.p(x, y))
        self.ui.m_iconNode:addChild(itemNode)
    end

    self.ui.m_LvPreviewDes:setString(getLang("9461201", math.tonumber(self.info.level) + 1))
end

function GoldDigTreasurePreviewCell:createItemNode(reward)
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
        --touchParentNode = self.info.parent,
        })

    return baseNode
end

function GoldDigTreasurePreviewCell:initSize()
    self.ui.m_bg1:setContentSize( self.viewSize )
    self.ui.m_rootNode:setPositionY( self.viewSize.height )
end

function GoldDigTreasurePreviewCell:initOffset()
    self.bg1Size = self.ui.m_bg1:getContentSize()
    self.namePosY = self.ui.m_LvPreviewDes:getPositionY()
    self.itemNodeSize = self.ui.m_iconNode:getContentSize()
end

return GoldDigTreasurePreviewCell