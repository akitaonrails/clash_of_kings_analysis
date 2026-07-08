local PhaseNodeSmall = class("PhaseNodeSmall", cc.Node)

function PhaseNodeSmall:ctor(path)
    self.path = path
    self:initNode()
end

function PhaseNodeSmall:initNode()
    local bg = CCLoadSprite:call("createSprite", "pubg_star_bg.png")
    self:addChild(bg)

    if self.path then
        local icon = CCLoadSprite:call("createSprite", self.path .. ".png")
        -- icon:setPosition(47, 50)
        self:addChild(icon)
    end
end

return PhaseNodeSmall