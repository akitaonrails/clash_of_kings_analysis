HolyLandCityBubble = class("HolyLandCityBubble", cc.Node)

function HolyLandCityBubble:create()
    local node = HolyLandCityBubble.new()
    local bubbleBGNode = Drequire("game.holyland.ui.HolyLandCityBubbleBG"):create()
    node:initNode(bubbleBGNode)
    return node, bubbleBGNode
end

function HolyLandCityBubble:initNode(bubbleBGNode)
    self.tipLabel = cc.Label:createWithSystemFont("", "Helvetica", 16, cc.size(0.0,0))
    self.tipLabel:setTextColor(cc.c4b(0x33, 0x41, 0x51, 0xff))
    self.tipLabel:setPositionY(80)
    self:addChild(self.tipLabel)
    self.bubbleBGNode = bubbleBGNode

    self:setTips()
end

function HolyLandCityBubble:setNodePosition(pos)
    self:setPosition(pos)
    self.bubbleBGNode:setPosition(pos)
end

function HolyLandCityBubble:setNodeScale(scale)
    self:setScale(scale)
    self.bubbleBGNode:setScale(scale)
end

function HolyLandCityBubble:setNodeVisible(visible)
    self:setVisible(visible)
    self.bubbleBGNode:setVisible(visible)
end

function HolyLandCityBubble:setTips(tips)
    if string.isNilOrEmpty(tips) then
        self.bubbleBGNode:setVisible(false)
        self.tipLabel:setVisible(false)
        self.bubbleBGNode:setContentWidth(0)
    else
        self.tipLabel:setVisible(true)
        self.tipLabel:setString(tips)
        self.bubbleBGNode:setContentWidth(self.tipLabel:getContentSize().width)
    end
end

return HolyLandCityBubble