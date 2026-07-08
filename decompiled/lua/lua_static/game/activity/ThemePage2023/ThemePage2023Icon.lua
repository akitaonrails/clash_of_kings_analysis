----2023双旦主题页 入口
local superClass = require("game.CommonPopup.UiCompoentIcon")
local ThemePage2023Icon = class("ThemePage2023Icon",superClass)
local  ThemePage2023Ctl = require("game.activity.ThemePage2023.ThemePage2023Ctl").getInstance()
function ThemePage2023Icon.create(iconSize, contentSize)
    local view = ThemePage2023Icon.new(iconSize)
    if view:initView(iconSize, contentSize) then
        return view
    end
end

function ThemePage2023Icon:initView(iconSize, contentSize)
	self.m_iconSize = CCSize(80,80)
	self:setContentSize(iconSize)
	self:setVisible(false)
	self:refreshUI()
	registerNodeEventHandler(self)
	return true
end


function ThemePage2023Icon:refreshUI()
    local bg = CCLoadSprite:createSprite("Common666_new_iconBg_BG.png")
	bg:setPosition(ccp(self.m_iconSize.width * 0.5, self.m_iconSize.height * 0.5))
    self:addChild(bg)
    CCLoadSprite:call("loadDynamicResourceByName", "ThemePage2023_face")
	local icon = getSafeSprite("shuangdan_roukouicon.png", "ativity_icon_beiyong.png")
    icon:setPosition(ccp(self.m_iconSize.width * 0.5, self.m_iconSize.height * 0.5))
	CCCommonUtilsForLua:call("setSpriteMaxSize", icon, self.m_iconSize.width, true)
    self:addChild(icon)
	
	for i = 0, 2 do
		local resName = string.format("QueueGlow_%d", i)
		local particle = ParticleController:call("createParticle", resName)
		if particle then
			particle:setPosition(ccp(self.m_iconSize.width * 0.5, self.m_iconSize.height * 0.5)) 
			self:addChild(particle)
		end
	end
	local config = ThemePage2023Ctl:getMainConfig()
	local name = config and config.theme_name
	local nameStr = getLang(name)
	local labelName = cc.Marquee:createEasy(nameStr, {x=0, y=0, width=self.m_iconSize.width, height=25}, 16, 8)
    labelName:setPosition(ccp(self.m_iconSize.width * 0.5,  -10))
    labelName:setAnchorPoint(ccp(0.5, 0))
    self:addChild(labelName, 2)
    utils.attachBgToLabel(labelName)
    self:setVisible(true)
end
function ThemePage2023Icon:onSceneChanged(sceneId)
	if atoi(self.iconType) ~= 1 then
		if sceneId == SCENE_ID_WORLD then
			self:setVisible(false)
		else
			self:setVisible(true)
		end
	end
end
function ThemePage2023Icon:touchEvent()
	ThemePage2023Ctl:showPopView()
end

function ThemePage2023Icon:refreshRed()
	if not self.redSpr then
		self.redSpr =  getSafeSprite("mail_unread_Icon.png")
		self:addChild(self.redSpr)
		self.redSpr:setPosition(ccp(self.m_iconSize.width-15,self.m_iconSize.height-20))
		self.redSpr:setScale(0.5)
		self.redSpr:setZOrder(99)
	end
	self.redSpr:setVisible(ThemePage2023Ctl.isSign == false)
end
function ThemePage2023Icon:onEnter()
	gNotifierCenter:listen("msg_ThemePage2023_refresh", self.refreshRed, self)
end
function ThemePage2023Icon:onExit()
	gNotifierCenter:ignore("msg_ThemePage2023_refresh", self.refreshRed, self)
end

return ThemePage2023Icon
