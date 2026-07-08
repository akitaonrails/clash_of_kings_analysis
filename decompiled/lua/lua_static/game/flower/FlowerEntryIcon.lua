local superClass = require("game.CommonPopup.UiCompoentIcon")
local FlowerEntryIcon = class("FlowerEntryIcon",superClass)

function FlowerEntryIcon.create(iconSize, contentSize)
    local view = FlowerEntryIcon.new(iconSize)
    if view:initView(iconSize, contentSize) then
        return view
    end
end

-- function FlowerEntryIcon:ctor()

-- end

function FlowerEntryIcon:initView(iconSize, contentSize)
	self.m_iconSize = iconSize
	self:setContentSize(iconSize)
	self:setVisible(false)
	self:refreshUI()
	registerNodeEventHandler(self)
	return true
end

function FlowerEntryIcon:onEnterFrame(dt)

end

function FlowerEntryIcon:onEnter()
	self:onEnterFrame(0)
	local function update(dt) self:onEnterFrame(dt) end
	self.entry = self:getScheduler():scheduleScriptFunc(update, 1, false)
end

function FlowerEntryIcon:onExit()
	self:getScheduler():unscheduleScriptEntry(self.entry)
end

function FlowerEntryIcon:getMgrIns(  )
	local mgrIns = self.m_mgrIns
	if not mgrIns then
	    mgrIns = require("game.flower.FlowerController").getInstance()
	    self.m_mgrIns = mgrIns
	end
	return mgrIns
end

function FlowerEntryIcon:refreshUI()
    local bg = CCLoadSprite:createSprite("Common666_new_iconBg_BG.png")
	bg:setPosition(ccp(self.m_iconSize.width * 0.5, self.m_iconSize.height * 0.5))
    self:addChild(bg)

    CCLoadSprite:call("loadDynamicResourceByName", "AllServerRank_face")
    local icon = CCLoadSprite:createSprite("icon_flower.png")
    icon:setPosition(ccp(self.m_iconSize.width * 0.5, self.m_iconSize.height * 0.5))
    self:addChild(icon)
	
	for i = 0, 2 do
		local resName = string.format("QueueGlow_%d", i)
		local particle = ParticleController:call("createParticle", resName)
		if particle then
			particle:setPosition(ccp(self.m_iconSize.width * 0.5, self.m_iconSize.height * 0.5)) 
			self:addChild(particle)
		end
	end

	self:setVisible(true)
end

function FlowerEntryIcon:touchEvent()
	self:getMgrIns():showPopView()
end

function FlowerEntryIcon:onSceneChanged(sceneId)
	if atoi(self.iconType) ~= 1 then
		if sceneId == SCENE_ID_WORLD then
			self:setVisible(false)
		else
			self:setVisible(true)
		end
	end
end

function FlowerEntryIcon:onCleanup(  )

end

return FlowerEntryIcon