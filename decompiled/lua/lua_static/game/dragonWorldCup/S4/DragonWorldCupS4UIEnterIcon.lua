-- 世界杯S4入口icon
local superClass = require("game.CommonPopup.UiCompoentIcon")
local DragonWorldCupS4UIEnterIcon = class("DragonWorldCupS4UIEnterIcon",superClass)
local dragonWorldCupManager = require("game.dragonWorldCup.DragonWorldCupManager")

function DragonWorldCupS4UIEnterIcon.create(iconSize, contentSize)
    local view = DragonWorldCupS4UIEnterIcon.new(iconSize)
    if view:initView(iconSize, contentSize) then
        return view
    end
end

function DragonWorldCupS4UIEnterIcon:initView(iconSize, contentSize)
	dragonWorldCupManager.requestActivityData(false)
	self.m_iconSize = iconSize
	self:setContentSize(iconSize)
	self:setVisible(false)
	self:refreshUI()
	return true
end

function DragonWorldCupS4UIEnterIcon:refreshUI()
	local halfWidth = self.m_iconSize.width * 0.5
	local halfHeight = self.m_iconSize.height * 0.5
    local bg = CCLoadSprite:createSprite("Common666_new_iconBg_BG.png")
	bg:setPosition(ccp(halfWidth, halfHeight))
    self:addChild(bg)

	CCLoadSprite:call("loadDynamicResourceByName", "worldCup_face")
    local icon = getSafeSprite("WCS4_icon_enter.png", "worldCup_face.png")
    icon:setPosition(ccp(halfWidth, halfHeight))
    self:addChild(icon)

    self.t_name = cc.LabelTTF:create(getLang("52133296"), "Helvetica", 16)	--52133296=CWC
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

	dragonWorldCupManager.addWorldCupRedPot(self, ccp(self.m_iconSize.width-10, self.m_iconSize.height-10), 1)

	self:setVisible(true)
end

function DragonWorldCupS4UIEnterIcon:touchEvent()
    local view = Drequire("game.dragonWorldCup.S4.DragonWorldCupS4EntranceView"):create()
	PopupViewController:addPopupInView(view)
	LogController:sendUserBehaviorEvent("right", 1, "dragonWorldCupS4")
end

function DragonWorldCupS4UIEnterIcon:onSceneChanged(sceneId)
	if atoi(self.iconType) ~= 1 then
		if sceneId == SCENE_ID_WORLD then
			self:setVisible(false)
		else
			self:setVisible(true)
		end
	end
end

function DragonWorldCupS4UIEnterIcon:updateWorldCupRedPot()
	dragonWorldCupManager.updateWorldCupRedPot({1})
end

function DragonWorldCupS4UIEnterIcon:onEnter()
	registerScriptObserver(self, self.updateWorldCupRedPot, "MsgUpdateWorldCupRedPot")
	registerScriptObserver(self, self.updateWorldCupRedPot, "dragon.worldcup.data.back")
end

function DragonWorldCupS4UIEnterIcon:onExit()
	unregisterScriptObserver(self, "MsgUpdateWorldCupRedPot")
	unregisterScriptObserver(self, "dragon.worldcup.data.back")
end

return DragonWorldCupS4UIEnterIcon