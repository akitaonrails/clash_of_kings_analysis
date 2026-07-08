-- @Author:fenghaibin 
-- @Date: 2022-06-06
-- @Description: 决战暗影岛 崇拜功能入口
local superClass = require("game.CommonPopup.UiCompoentIcon")
local NA_AdoreIcon = class("NA_AdoreIcon",superClass)

function NA_AdoreIcon.create(iconSize, contentSize)
    local view = NA_AdoreIcon.new(iconSize)
    view:initView(iconSize, contentSize)
    return view
end

function NA_AdoreIcon:initView(iconSize, contentSize)
    self.m_iconSize = iconSize
    self:setContentSize(iconSize)
    self:setVisible(false)
    self:refreshUI()
    registerNodeEventHandler(self)
end

function NA_AdoreIcon:refreshUI()
    CCLoadSprite:call("loadDynamicResourceByName", "NightArenaUI_face")
    local halfWidth = self.m_iconSize.width * 0.5
    local halfHeight = self.m_iconSize.height * 0.5
    local icon = CCLoadSprite:createSprite("nightarena_27.png")
    icon:setPosition(ccp(halfWidth, halfHeight))
    self:addChild(icon)
    for i = 0, 2 do
        local particle = ParticleController:call("createParticle", string.format("QueueGlow_%d", i))
        if particle then
            particle:setPosition(ccp(halfWidth, halfHeight)) 
            self:addChild(particle)
        end
    end

    self:setVisible(true)
end

function NA_AdoreIcon:touchEvent()
    require("game.NightArena.NA_Controller").getInstance():openAdoreView()
end

return NA_AdoreIcon