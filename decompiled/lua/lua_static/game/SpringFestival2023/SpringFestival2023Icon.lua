----2023双旦主题页 入口
local superClass = require("game.CommonPopup.UiCompoentIcon")
local SpringFestival2023Icon = class("SpringFestival2023Icon",superClass)
local  SpringFestival2023Ctl = require("game.SpringFestival2023.SpringFestival2023Ctl").getInstance()
function SpringFestival2023Icon.create(iconSize, contentSize)
    local view = SpringFestival2023Icon.new(iconSize)
    if view:initView(iconSize, contentSize) then
        return view
    end
end

function SpringFestival2023Icon:initView(iconSize, contentSize)
	self.m_iconSize = CCSize(80,80)
	self:setContentSize(iconSize)
	self:setVisible(false)
	self:refreshUI()
	registerNodeEventHandler(self)
	return true
end


function SpringFestival2023Icon:refreshUI()
	local config = SpringFestival2023Ctl:getConfig()
    -- local bg = CCLoadSprite:createSprite("Common666_new_iconBg_BG.png")
	-- bg:setPosition(ccp(self.m_iconSize.width * 0.5, self.m_iconSize.height * 0.5))
    -- self:addChild(bg)


    CCLoadSprite:call("loadDynamicResourceByName", "SpringFestival2023_face")
	local icon = getSafeSprite("SpringFestival2023_icon.png", "ativity_icon_beiyong.png")
	local ret = config:checkUseNewActCfg()
	if ret and tonumber(ret) == 1 then
		icon = getSafeSprite("ThemeSkyEntry.png", "ativity_icon_beiyong.png")
	end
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

	local timeBg = getSafeSprite("technology_11.png")
    timeBg:setPosition(ccp(self.m_iconSize.width * 0.5, 1))
	timeBg:setScaleX(0.8)
	timeBg:setScaleY(1)
    self:addChild(timeBg)
	
    local nameStr = config:getActName()
	local labelName = cc.Marquee:createEasy(nameStr, {x=0, y=0, width=self.m_iconSize.width, height=25}, 16, 8)
    labelName:setPosition(ccp(self.m_iconSize.width * 0.5,  -10))
    labelName:setAnchorPoint(ccp(0.5, 0))
    self:addChild(labelName, 2)
    --utils.attachBgToLabel(labelName)
    self:setVisible(true)
end
function SpringFestival2023Icon:onSceneChanged(sceneId)
	if atoi(self.iconType) ~= 1 then
		if sceneId == SCENE_ID_WORLD then
			self:setVisible(false)
		else
			self:setVisible(true)
		end
	end
end
function SpringFestival2023Icon:touchEvent()
	SpringFestival2023Ctl:showPopView()
end

function SpringFestival2023Icon:refreshRed()
	if not self.redSpr then
		self.redSpr =  getSafeSprite("mail_unread_Icon.png")
		self:addChild(self.redSpr)
		self.redSpr:setPosition(ccp(self.m_iconSize.width-15,self.m_iconSize.height-20))
		self.redSpr:setScale(0.5)
		self.redSpr:setZOrder(99)
	end
    self.redSpr:setVisible(SpringFestival2023Ctl:getIconRedVisible())
end
function SpringFestival2023Icon:onEnter()
	SpringFestival2023Ctl:reqUIData()
	require("game.SpringFestival2023.SpringFestival2023BPCtl").getInstance():reqUIData()
	gNotifierCenter:listen("msg_SpringFestival2023_refresh", self.refreshRed, self)
	gNotifierCenter:listen("msg_SpringFestival2023BP_refresh", self.refreshRed, self)
	gNotifierCenter:listen("msg_SpringFestival2023_Dice", self.refreshRed, self)
end
function SpringFestival2023Icon:onExit()
	gNotifierCenter:ignore("msg_TSpringFestival2023_refresh", self.refreshRed, self)
	gNotifierCenter:listen("msg_SpringFestival2023BP_refresh", self.refreshRed, self)
	gNotifierCenter:listen("msg_SpringFestival2023_Dice", self.refreshRed, self)
end

return SpringFestival2023Icon
