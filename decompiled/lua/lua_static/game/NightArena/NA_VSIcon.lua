--[[ 
    决战暗影岛蓄力图标
    @author: Awen
 ]]
local superClass = require("game.CommonPopup.UiCompoentIcon")
local NA_VSIcon = class("NA_VSIcon",superClass)

function NA_VSIcon.create(iconSize, contentSize)
    local view = NA_VSIcon.new(iconSize)
    view:initView(iconSize, contentSize)
    return view
end

function NA_VSIcon:initView(iconSize, contentSize)
	self.m_iconSize = iconSize
	self:setContentSize(iconSize)
	self:setVisible(false)
	self:refreshUI()
	registerNodeEventHandler(self)
end

function NA_VSIcon:refreshUI()
    CCLoadSprite:call("loadDynamicResourceByName", "NightArenaUI_face")
	local halfWidth = self.m_iconSize.width * 0.5
	local halfHeight = self.m_iconSize.height * 0.5
    local icon = CCLoadSprite:createSprite("nightarena_19.png")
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

function NA_VSIcon:touchEvent()
	require("game.NightArena.NA_Controller").getInstance():openVSView()
end

return NA_VSIcon