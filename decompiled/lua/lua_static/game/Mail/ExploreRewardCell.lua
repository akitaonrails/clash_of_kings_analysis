local ExploreRewardCell = class("ExploreRewardCell", function()
    return cc.Node:create()
end)

function ExploreRewardCell:create(type, num, itemId)
    local ret = ExploreRewardCell.new()
    if ret:init(type, num, itemId) == false then
        return nil
    end
    return ret
end

function ExploreRewardCell:init(type, num, itemId)
    self:setContentSize(CCSize(640,50))
    self.m_type = type
    self.m_num = num
    self.m_itemId = itemId

    local pic = RewardController:call("getPicByType", tonumber(self.m_type), tonumber(self.m_itemId))
    local spr = CCLoadSprite:call("createSprite", pic)
    self:addChild(spr)
    spr:setAnchorPoint(cc.p(0.5, 0.5))
    spr:setPosition(cc.p(75, 25))
    CCCommonUtilsForLua:call("setSpriteMaxSize", spr, 40, true)

    local nameStr = RewardController:call("getNameByType", tonumber(self.m_type), tonumber(self.m_itemId))
    local nameLabel = cc.Label:createWithSystemFont(nameStr, "Helvetica", 22, cc.size(0.0,0))
    nameLabel:setColor(cc.c3b(130, 99, 56))
    nameLabel:setPosition(cc.p(150, 25))
    nameLabel:setAnchorPoint(cc.p(0, 0.5))
    self:addChild(nameLabel)

    local numLabel = cc.Label:createWithSystemFont(CC_CMDITOA(self.m_num), "Helvetica", 22, cc.size(0.0,0))
    numLabel:setColor(cc.c3b(127, 35, 29))
    numLabel:setPosition(cc.p(600, 25))
    numLabel:setAnchorPoint(cc.p(1, 0.5))
    self:addChild(numLabel)
    return true
end

return ExploreRewardCell