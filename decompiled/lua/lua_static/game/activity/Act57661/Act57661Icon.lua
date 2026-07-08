--57661 活动图片入口 
local superClass = require("game.CommonPopup.UiCompoentIcon")
local Act57661Icon = class("Act57661Icon",superClass)

function Act57661Icon.create(iconSize, contentSize)
    local view = Act57661Icon.new(iconSize)
    if view:initView(iconSize, contentSize) then
        return view
    end
end

function Act57661Icon:initView(iconSize, contentSize)
	self.m_iconSize = iconSize
	self:setContentSize(iconSize)
	self:setVisible(false)
	self:refreshUI()
	registerNodeEventHandler(self)
	return true
end


function Act57661Icon:refreshUI()
    local bg = CCLoadSprite:createSprite("Common666_new_iconBg_BG.png")
	bg:setPosition(ccp(self.m_iconSize.width * 0.5, self.m_iconSize.height * 0.5))
    self:addChild(bg)

    CCLoadSprite:call("loadDynamicResourceByName", "57661_face")
    local icon = getSafeSprite("57661_enter.png", "ativity_icon_beiyong.png")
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
	local name = CCCommonUtilsForLua:call("getPropByIdGroup","activity_panel", "57661", "name")  
	local nameStr = getLang(name)
	local labelName = cc.Marquee:createEasy(nameStr, {x=0, y=0, width=self.m_iconSize.width, height=25}, 16, 8)
    labelName:setPosition(ccp(self.m_iconSize.width * 0.5,  -10))
    labelName:setAnchorPoint(ccp(0.5, 0))
    self:addChild(labelName, 2)
    utils.attachBgToLabel(labelName)
    self:setVisible(true)
end
function Act57661Icon:onSceneChanged(sceneId)
	if atoi(self.iconType) ~= 1 then
		if sceneId == SCENE_ID_WORLD then
			self:setVisible(false)
		else
			self:setVisible(true)
		end
	end
end
function Act57661Icon:touchEvent()
	local ctl = require("game.activity.Act57661.Act57661Ctl").getInstance()
    ctl:showPopView()
end


return Act57661Icon
