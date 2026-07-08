

local SimpleBitmapLabel = class("SimpleBitmapLabel", cc.Node)

function SimpleBitmapLabel:setFontPrefix(prefix)
    self.prefix = prefix
end

function SimpleBitmapLabel:setSpace(s)
    self.space = s
end

function SimpleBitmapLabel:setString(str)
    self:removeAllChildren()
    local w = 0
    for i = 1, #str do
        local c = str:sub(i,i)
        local charSpr = CCLoadSprite:createSprite(string.format("%s%s.png", self.prefix, c))
        charSpr:setAnchorPoint(0,0)
        charSpr:setPositionX(w)
        self:addChild(charSpr)
        local sprSize = charSpr:getContentSize()
        w = w + sprSize.width + self.space
    end
    self.w = w
end

function SimpleBitmapLabel:getWidth()
    return self.w
end

return SimpleBitmapLabel