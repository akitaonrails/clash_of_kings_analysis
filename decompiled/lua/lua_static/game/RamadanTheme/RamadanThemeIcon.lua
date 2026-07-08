--主题导航 敦煌
local superClass = require("game.CommonPopup.UiCompoentIcon")
local RamadanThemeIcon = class("RamadanThemeIcon",superClass)
local  RamadanThemeCtl = require("game.SpringFestivalTheme.RamadanThemeCtl").getInstance()
function RamadanThemeIcon.create(iconSize, contentSize)
    local view = RamadanThemeIcon.new(iconSize)
    if view:initView(iconSize, contentSize) then
        return view
    end
end

function RamadanThemeIcon:initView(iconSize, contentSize)

	CCLoadSprite:call("loadDynamicResourceByName", "NewYearMain_face")

	self.m_iconSize = iconSize
	self:setContentSize(iconSize)
	self:setVisible(false)
	self:refreshUI()
	registerNodeEventHandler(self)
	return true
end



function RamadanThemeIcon:refreshUI()
    local bg = CCLoadSprite:createSprite("Common666_new_iconBg_BG.png")
	bg:setPosition(ccp(self.m_iconSize.width * 0.5, self.m_iconSize.height * 0.5 -20))
    bg:setScale(0.8)
    self:addChild(bg)

   

    local icon = getSafeSprite("nfy_icon.png", "ativity_icon_beiyong.png")
    icon:setPosition(ccp(self.m_iconSize.width * 0.5, self.m_iconSize.height * 0.25))

    self:addChild(icon)
	
	for i = 0, 2 do
		local resName = string.format("QueueGlow_%d", i)
		local particle = ParticleController:call("createParticle", resName)
		if particle then
			particle:setPosition(ccp(self.m_iconSize.width * 0.5, self.m_iconSize.height * 0.5)) 
			self:addChild(particle)
		end
	end

	
	local nameStr =  getLang("52512590")
	--getLang("684276")
	local labelName = cc.Marquee:createEasy(nameStr, {x=0, y=0, width=self.m_iconSize.width, height=25}, 18, 8)
    labelName:setPosition(ccp(self.m_iconSize.width * 0.5,  -25))
    labelName:setAnchorPoint(ccp(0.5, 0))
    self:addChild(labelName, 2)
    utils.attachBgToLabel(labelName)
    self:setVisible(true)
	self:updateRed()
	self:setScale(0.8)
end
function RamadanThemeIcon:updateRed()
	if not self.redSpr then
		self.redSpr =  getSafeSprite("mail_unread_Icon.png")
		self:addChild(self.redSpr)
		self.redSpr:setPosition(ccp(self.m_iconSize.width-10,self.m_iconSize.height-15))
		self.redSpr:setScale(0.5)
	end

	self.redSpr:setVisible(false)
--	self.redSpr:setVisible(ThemeGuideCtl:getAllRed())
end
function RamadanThemeIcon:onSceneChanged(sceneId)
	if atoi(self.iconType) ~= 1 then
		if sceneId == SCENE_ID_WORLD then
			self:setVisible(false)
		else
			self:setVisible(true)
		end
	end
end
function RamadanThemeIcon:touchEvent()

	RamadanThemeCtl:showPopView()
	RamadanThemeCtl:requestThemenData()
	--LogController:postEventLog("BI_DUN_HUANG_CLICK_ICON")
end
function RamadanThemeIcon:onEnter()
	
	RamadanThemeCtl:requestThemenData()
end
function RamadanThemeIcon:onExit()
	
end
return RamadanThemeIcon
