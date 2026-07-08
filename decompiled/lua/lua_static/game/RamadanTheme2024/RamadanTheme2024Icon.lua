--十周年斋月主题页 入口
local superClass = require("game.CommonPopup.UiCompoentIcon")
local RamadanTheme2024Icon = class("RamadanTheme2024Icon",superClass)
local  RamadanTheme2024Ctl = require("game.RamadanTheme2024.RamadanTheme2024Ctl").getInstance()
local RamadanTheme2024BPCtl = require("game.RamadanTheme2024.RamadanTheme2024BPCtl").getInstance()
function RamadanTheme2024Icon.create(iconSize, contentSize)
    local view = RamadanTheme2024Icon.new(iconSize)
    if view:initView(iconSize, contentSize) then
        return view
    end
end

function RamadanTheme2024Icon:initView(iconSize, contentSize)
	self.m_iconSize = CCSize(94,94)
	self:setContentSize(iconSize)
	self:setVisible(false)
	self:refreshUI()
	registerNodeEventHandler(self)
	return true
end


function RamadanTheme2024Icon:refreshUI()
	local config = RamadanTheme2024Ctl:getConfig()

	
    -- local bg = CCLoadSprite:createSprite("Common666_new_iconBg_BG.png")
	-- bg:setPosition(ccp(self.m_iconSize.width * 0.5, self.m_iconSize.height * 0.5))
    -- self:addChild(bg)
    CCLoadSprite:call("loadDynamicResourceByName", "RamadanTheme2024_face")
	CCLoadSprite:call("loadDynamicResourceByName", "Anniversary10Years_face")
	local icon = getSafeSprite("RamadanTheme2024_icon.png", "ativity_icon_beiyong.png")
	local ret = config:checkUseNewActCfg()
	if ret and tonumber(ret) == 1 then
		icon = getSafeSprite("Anni10ThemeEntry.png", "ativity_icon_beiyong.png")
	end
    icon:setPosition(ccp(self.m_iconSize.width * 0.5, self.m_iconSize.height * 0.5))
	CCCommonUtilsForLua:call("setSpriteMaxSize", icon, self.m_iconSize.width, true)
	icon:setScale(0.8)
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
  	timeBg:setPosition(ccp(self.m_iconSize.width * 0.5, 2))
	timeBg:setScaleX(0.7)
	timeBg:setScaleY(0.9)
    self:addChild(timeBg)

    local nameStr = config:getActName()
	local labelName = cc.Marquee:createEasy(nameStr, {x=0, y=0, width=self.m_iconSize.width, height=25}, 16, 8)
    labelName:setPosition(ccp(self.m_iconSize.width * 0.5,  -10))
    labelName:setAnchorPoint(ccp(0.5, 0))
    self:addChild(labelName, 2)
 --   utils.attachBgToLabel(labelName)
    self:setVisible(true)
end
function RamadanTheme2024Icon:onSceneChanged(sceneId)
    
	local config = RamadanTheme2024Ctl:getConfig()
	local mainCityLv = FunBuildController:call("getMainCityLv")
	if config:getCastle_level() > mainCityLv then
		self:setVisible(false)
		return 
	end 
	if atoi(self.iconType) ~= 1 then
		if sceneId == SCENE_ID_WORLD then
			self:setVisible(false)
		else
			self:setVisible(true)
		end
	end
end
function RamadanTheme2024Icon:touchEvent()
	RamadanTheme2024Ctl:showPopView()
end

function RamadanTheme2024Icon:refreshRed()
	if not self.redSpr then
		self.redSpr =  getSafeSprite("mail_unread_Icon.png")
		self:addChild(self.redSpr)
		self.redSpr:setPosition(ccp(self.m_iconSize.width-15,self.m_iconSize.height-20))
		self.redSpr:setScale(0.5)
		self.redSpr:setZOrder(99)
	end
    self.redSpr:setVisible(RamadanTheme2024Ctl:getIconRedVisible())
end
function RamadanTheme2024Icon:onEnter()
	RamadanTheme2024Ctl:reqUIData()
	if RamadanTheme2024BPCtl:isOpen() then RamadanTheme2024BPCtl:reqUIData() end
	gNotifierCenter:listen("msg_RamadanTheme2024_refresh", self.refreshRed, self)
	gNotifierCenter:listen("msg_RamadanTheme2024BP_refresh", self.refreshRed, self)
	gNotifierCenter:listen("msg_RamadanTheme2024_Dice", self.refreshRed, self)
end
function RamadanTheme2024Icon:onExit()
	gNotifierCenter:ignore("msg_RamadanTheme2024_refresh", self.refreshRed, self)
	gNotifierCenter:ignore("msg_RamadanTheme2024BP_refresh", self.refreshRed, self)
	gNotifierCenter:ignore("msg_RamadanTheme2024_Dice", self.refreshRed, self)
end

return RamadanTheme2024Icon
