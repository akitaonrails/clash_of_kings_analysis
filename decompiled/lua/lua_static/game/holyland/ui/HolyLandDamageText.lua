HolyLandDamageText = class("HolyLandDamageText", cc.Node)

function HolyLandDamageText:ctor()
    local x, y, angle = getRandomDirection()
    local distance = math.random(100)
    self.startNode = cc.Node:create()
    self.startNode:setPosition(x*distance, y*distance)
    self.text = cc.Label:createWithSystemFont("", "Helvetica", math.random(24,32), cc.size(0.0,0))  
    self.text:setTextColor(cc.c3b(255,0,0,255)) 
    self.startNode:addChild(self.text)
    self:addChild(self.startNode)

    self.yOffset = math.random(200,250)
    self.xOffset = math.random(100, 200)
    if math.random(0, 1) < 0.5 then
        self.xOffset = -1 * self.xOffset
    end

    self.scaleFactor = 2
end

function HolyLandDamageText:setDamage(damage)
    self.text:setString(string.format("-%d", damage))
end

function HolyLandDamageText:normalizedYOffset(lerp)
    return math.pow(lerp, 3)
end

function HolyLandDamageText:normalizedXOffset(lerp)
    return math.pow(lerp, 0.3)
end

function HolyLandDamageText:normalizedScale(lerp)
    local p = math.pow(lerp, 0.5)
    return p * (1 - p)
end

function HolyLandDamageText:fly()
    local deltaTime = 0.5
    scheduleForTime(self, function(_time)
        local lerp = _time / deltaTime
        -- local x = self:normalizedXOffset(lerp) * self.xOffset
        local x = 0
        local y = self:normalizedYOffset(lerp) * self.yOffset
        self.text:setScale(self:normalizedScale(lerp) * self.scaleFactor + 1)
        self.text:setPosition(x, y)
	end,
	function()
		self:removeFromParent()
	end,
	deltaTime)
end

return HolyLandDamageText