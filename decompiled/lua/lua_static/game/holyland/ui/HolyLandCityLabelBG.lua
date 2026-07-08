HolyLandCityLabelBG = class("HolyLandCityLabelBG", cc.Node)

function HolyLandCityLabelBG:create()
    local node = HolyLandCityLabelBG.new()
    node:initNode()
    return node
end

function HolyLandCityLabelBG:initNode()
    local bgSprite = CCLoadSprite:createSprite("shengyu_biandui_mingzidi.png")
    bgSprite:setScaleX(0.58)
    bgSprite:setScaleY(0.6)
    bgSprite:setPositionX(-5)
    bgSprite:setPositionY(20)

    self.flagSprite = CCLoadSprite:createSprite("shengyu_icon_guishu_lan.png")
    self.flagSprite:setScale(0.6)
    self.flagSprite:setPosition(-60, 20)

    self:addChild(bgSprite)
    self:addChild(self.flagSprite)
end

function HolyLandCityLabelBG:setFlagType(flag)
    self.flagSprite:setSpriteFrame(string.format("shengyu_icon_guishu_%s.png", flag))
end

function HolyLandCityLabelBG:setFlagVisible(visible)
    self.flagSprite:setVisible(visible)
end

return HolyLandCityLabelBG