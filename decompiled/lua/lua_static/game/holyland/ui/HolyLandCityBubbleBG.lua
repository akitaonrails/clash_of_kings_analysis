HolyLandCityBubbleBG = class("HolyLandCityBubbleBG", cc.Node)

function HolyLandCityBubbleBG:create()
    local node = HolyLandCityBubbleBG.new()
    node:initNode()
    return node
end

function HolyLandCityBubbleBG:initNode()
    self.bubbleBG = CCLoadSprite:call("createScale9Sprite", "qipao1.png")
    self.bubbleBG:setAnchorPoint(0.5, 0.1)
    self.bubbleBG:setPositionY(50)

    self.arrow = CCLoadSprite:createSprite("qipao2.png")
    self.arrow:setAnchorPoint(0.5, 1)
    self.arrow:setPositionY(50)

    self:addChild(self.bubbleBG)
    self:addChild(self.arrow)
end

function HolyLandCityBubbleBG:setContentWidth(width)
    if width < 1 then
        self.bubbleBG:setVisible(false)
        self.arrow:setVisible(false)
        return
    end
    self.bubbleBG:setVisible(true)
    self.arrow:setVisible(true)
    self.bubbleBG:setContentSize(cc.size(width + 60, 70))
end

return HolyLandCityBubbleBG