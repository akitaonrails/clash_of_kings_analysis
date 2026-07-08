HolyLandCityLabel = class("HolyLandCityLabel", cc.Node)

function HolyLandCityLabel:create()
    local node = HolyLandCityLabel.new()
    local bgNode = Drequire("game.holyland.ui.HolyLandCityLabelBG"):create()
    node:initNode(bgNode)
    return node, bgNode
end

function HolyLandCityLabel:initNode(bgNode)
    -- self.nameLabel = cc.Label:createWithSystemFont("name", "Helvetica", 16, cc.size(0.0,0))
    self.nameLabel = cc.Marquee:create()
    self.nameLabel:setFontSize(16)
    self.nameLabel:setHorizontalAlignment(cc.TEXT_ALIGNMENT_LEFT)
    self.nameLabel:setContentSize(cc.size(120, 30))
    self.nameLabel:setPosition(-40, 20)
    self.nameLabel:setAnchorPoint(0, 0.5)
    self.campLabel = cc.Label:createWithSystemFont("camp", "Helvetica", 16, cc.size(0.0,0))
    self.campLabel:setPosition(-60, 20)
    -- self.campLabel:enableOutline(cc.c4b(0, 0, 0, 255),1)
    self:addChild(self.nameLabel)
    self:addChild(self.campLabel)

    self.bgNode = bgNode
end

function HolyLandCityLabel:setNodePosition(pos)
    self:setPosition(pos)
    self.bgNode:setPosition(pos)
end

function HolyLandCityLabel:setNodeScale(scale)
    self:setScale(scale)
    self.bgNode:setScale(scale)
end

function HolyLandCityLabel:setNodeVisible(visible)
    self:setVisible(visible)
    self.bgNode:setVisible(visible)
end

function HolyLandCityLabel:setCamp(camp)
    local lordData = HolyLandController.getInstance():getLordData()
    self.campLabel:setString(tostring(camp))
    if lordData and lordData.user.camp == camp then
        self.bgNode:setFlagType("lan")
    else
        self.bgNode:setFlagType("hong")
    end
    self.campLabel:setVisible(camp ~= 0)
    self.bgNode:setFlagVisible(camp ~= 0)
end

function HolyLandCityLabel:setName(name)
    self.nameLabel:setString(name)
end

return HolyLandCityLabel