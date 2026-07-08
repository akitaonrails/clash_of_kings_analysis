local superClass = require("game.CommonPopup.UiCompoentIcon")
local UIMatchIcon = class("UIMatchIcon",superClass)

function UIMatchIcon.create(iconSize, contentSize)
    local view = UIMatchIcon.new(iconSize)
    if view:initView(iconSize, contentSize) then
        return view
    end
end

-- function UIMatchIcon:ctor()

-- end

function UIMatchIcon:initView(iconSize, contentSize)
	self.m_iconSize = iconSize
	self:setContentSize(iconSize)
	self:setVisible(false)
	self:refreshUI()
	return true
end

function UIMatchIcon:onEnterFrame(dt)

end

function UIMatchIcon:refreshUI()
	local halfWidth = self.m_iconSize.width * 0.5
	local halfHeight = self.m_iconSize.height * 0.5
    local bg = CCLoadSprite:createSprite("Common666_new_iconBg_BG.png")
	bg:setPosition(ccp(halfWidth, halfHeight))
    self:addChild(bg)

    CCLoadSprite:call("loadDynamicResourceByName", "WorldCraft_face")
    local icon = CCLoadSprite:createSprite("icon_craft.png")
    icon:setPosition(ccp(halfWidth, halfHeight))
    self:addChild(icon)

    self.t_name = cc.LabelTTF:create(getLang("52133297"), "Helvetica", 16)	--52133297=CWD
    self.t_name:setPosition(ccp(halfWidth,  2))
    self.t_name:setAnchorPoint(ccp(0.5, 0) )
	self:addChild(self.t_name, 2)
    utils.attachBgToLabel(self.t_name)
	
	for i = 0, 2 do
		local resName = string.format("QueueGlow_%d", i)
		local particle = ParticleController:call("createParticle", resName)
		if particle then
			particle:setPosition(ccp(halfWidth, halfHeight)) 
			self:addChild(particle)
		end
	end

	self:setVisible(true)
end

function UIMatchIcon:touchEvent()
    require("game.worldCraft.match.MatchController").getInstance():showOverView()
end

function UIMatchIcon:onSceneChanged(sceneId)
	if atoi(self.iconType) ~= 1 then
		if sceneId == SCENE_ID_WORLD then
			self:setVisible(false)
		else
			self:setVisible(true)
		end
	end
end

return UIMatchIcon