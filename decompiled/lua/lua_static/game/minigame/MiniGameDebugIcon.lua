--小游戏测试入口

local superClass = require("game.CommonPopup.UiCompoentIcon")
local MiniGameDebugIcon = class("MiniGameDebugIcon", superClass)


function MiniGameDebugIcon.create(iconSize, contentSize)
    local view = MiniGameDebugIcon.new(iconSize)
    if view:initView(iconSize, contentSize) then
        return view
    end
end

function MiniGameDebugIcon:initView(iconSize, contentSize)
	self.m_iconSize = iconSize
	self:setContentSize(iconSize)
	self:setVisible(false)
	self:refreshUI()
	registerNodeEventHandler(self)
	return true
end


function MiniGameDebugIcon:refreshUI()
    local bg = CCLoadSprite:createSprite("Common666_new_iconBg_BG.png")
	bg:setPosition(ccp(self.m_iconSize.width * 0.5, self.m_iconSize.height * 0.5))
    self:addChild(bg)

    
    -- local icon = getSafeSprite("", "ativity_icon_beiyong.png")
    -- icon:setPosition(ccp(self.m_iconSize.width * 0.5, self.m_iconSize.height * 0.5))
    -- self:addChild(icon)
	
	for i = 0, 2 do
		local resName = string.format("QueueGlow_%d", i)
		local particle = ParticleController:call("createParticle", resName)
		if particle then
			particle:setPosition(ccp(self.m_iconSize.width * 0.5, self.m_iconSize.height * 0.5)) 
			self:addChild(particle)
		end
	end
	
	local nameStr = "小游戏查看入口"
	local labelName = cc.Label:createWithSystemFont(nameStr, "Helvetica", 16, cc.size(0.0,0))
    labelName:setAnchorPoint(cc.p(0.5, 0))
    labelName:setDimensions(80, 0)
	labelName:setPosition(ccp(self.m_iconSize.width * 0.5,  -10))
	self:addChild(labelName)
	utils.attachBgToLabel(labelName)
	self:setVisible(true)
end
function MiniGameDebugIcon:onSceneChanged(sceneId)
	if atoi(self.iconType) ~= 1 then
		if sceneId == SCENE_ID_WORLD then
			self:setVisible(false)
		else
			self:setVisible(true)
		end
	end
end
function MiniGameDebugIcon:touchEvent()
	local view = Drequire("game.minigame.MiniGameDebugView"):create()
    PopupViewController:addPopupInView(view)
end


return MiniGameDebugIcon