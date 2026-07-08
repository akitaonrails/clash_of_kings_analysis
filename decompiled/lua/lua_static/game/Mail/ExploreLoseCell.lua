local ExploreLoseCell = class("ExploreLoseCell", function()
    return cc.Node:create()
end)

function ExploreLoseCell:create(type, num, about)
    local ret = ExploreLoseCell.new()
    if ret:init(type, num, about) == false then
        return nil
    end
    return ret
end

function ExploreLoseCell:init(type, num, about)
    self:setContentSize(CCSize(640,50))
    self.m_type = type
    self.m_num = num


    local pic = ArmyController:call("getArmyIconById", tostring(self.m_type)) --"ico"..tostring(self.m_type).."_small.png" ss
    if math.tonumber(self.m_type) >= 107900 then
        pic = "ico" .. tostring(self.m_type) .. ".png"
    end
    local spr = CCLoadSprite:call("createSprite", pic)
    self:addChild(spr)
    spr:setAnchorPoint(cc.p(0.5, 0.5))
    spr:setPosition(cc.p(75, 25))
    CCCommonUtilsForLua:call("setSpriteMaxSize", spr, 40, true)

    local nameStr = CCCommonUtilsForLua:call("getNameById", tostring(self.m_type))
    local nameLabel = cc.Label:createWithSystemFont(nameStr, "Helvetica", 22, cc.size(0.0,0))
    nameLabel:setColor(cc.c3b(130, 99, 56))
    nameLabel:setPosition(cc.p(150, 25))
    nameLabel:setAnchorPoint(cc.p(0, 0.5))
    self:addChild(nameLabel)

    local numStr = CC_CMDITOA(self.m_num)
    if about == true then
        numStr = "~"..CC_CMDITOA(self.m_num)
    end
    local numLabel = cc.Label:createWithSystemFont(numStr, "Helvetica", 22, cc.size(0.0,0))
    numLabel:setColor(cc.c3b(127, 35, 29))
    numLabel:setPosition(cc.p(600, 25))
    numLabel:setAnchorPoint(cc.p(1, 0.5))
    self:addChild(numLabel)
    return true
end

return ExploreLoseCell
