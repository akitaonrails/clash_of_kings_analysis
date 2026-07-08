--[[
    StrongestLordRewardCell
    最强领主-今日目标-奖励Cell
]]

local StrongestLordController = require("game.WelfareIntegrate.StrongestLord.StrongestLordController")

local StrongestLordRewardCell = class("StrongestLordRewardCell",
    function()
        return cc.Layer:create()
    end
)

local iconCellWidth = 75
local lineNums = 5
local LibaoCommonFunc = Drequire("game.LiBao.LibaoCommonFunc")

StrongestLordRewardCell.__index = StrongestLordRewardCell

function StrongestLordRewardCell:create(idx)
    local ret = StrongestLordRewardCell.new()
    Drequire("game.WelfareIntegrate.StrongestLord.StrongestLordRewardCell_ui"):create(ret)
    ret.ctl = require("game.WelfareIntegrate.StrongestLord.StrongestLordController").getInstance()
    ret:initOffset()
    return ret
end

function StrongestLordRewardCell:refreshCell(itemData , idx)
    self.itemData = itemData

    local needScore = atoi(self.itemData["score"])
    self.ui.m_labelName:setString(getLang("572015", tostring(needScore))) -- 572015=积分达到{0}
    local score = StrongestLordController.getInstance().m_score
    self.ui.m_labelProgress:setString(getLang("663510", string.format("%d/%d", score, needScore))) --663510=进度:{0}
    self.ui.m_getReward:setEnabled(true)

    if score >= needScore then
        self.ui.m_labelState:setColor(cc.c3b(0, 255, 0))
        self.ui.m_labelState:setString(getLang("133087")) -- 133087=已达成
    else
        self.ui.m_labelState:setColor(cc.c3b(255, 255, 255))
        self.ui.m_labelState:setString(getLang("133088")) -- 133088=未达成
    end

    -- 奖励物品
    self.ui.m_iconNode:removeAllChildren()
    local p_arr = self.itemData.reward
    local rewardData = {}
    for _, v in ipairs(p_arr) do
        local rewardtype = -1
        if tonumber(v.type) == RewardTypeConfig.R_GOODS then
            rewardtype = 0
        end

        local data = {}
        data.type = rewardtype
        
        if type(v.value) == "string" then
            data.num = v.value
        elseif type(v.value) == "table" then
            data.itemId = v.value.id or ""
            data.num = v.value.num or "0"
        end
        if data.type == -1 then
            data.realType = tonumber(v.type)
        end
        table.insert(rewardData,data)
    end

    local rewardNum = #rewardData
    local offset = 0
    if rewardNum > 0 then
        offset = math.floor((rewardNum -1)/lineNums) * iconCellWidth - 10
    end
    local cellOffset = 5
    for i, reward in pairs(rewardData) do
        local itemNode = self:createItemNode(reward)
        local x = iconCellWidth * 0.5 + (i-1) % lineNums * (iconCellWidth + cellOffset)
        local y = 50 -- self.itemNodeSize.height * 0.5 + offset - math.floor((i - 1)/lineNums) * (iconCellWidth + cellOffset)
        itemNode:setPosition(cc.p(x, y))
        self.ui.m_iconNode:addChild(itemNode)
    end
end

function StrongestLordRewardCell:createItemNode(reward)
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
    LibaoCommonFunc.createItemInfoShow(reward, iconNode, iconCellWidth-10, nil, numLabel, nil, true)

    return baseNode
end

function StrongestLordRewardCell:onEnter()
    self:setTouchEnabled(true)
    self:setSwallowsTouches(false)

end

function StrongestLordRewardCell:onExit()

end

function StrongestLordRewardCell:onRewardButtonClick()

end

function StrongestLordRewardCell:initOffset()
    self.itemNodeSize = self.ui.m_iconNode:getContentSize()
end 

return StrongestLordRewardCell


