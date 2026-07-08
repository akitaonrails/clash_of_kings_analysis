--主题导航 敦煌
local superClass = require("game.CommonPopup.UiCompoentIcon")
local ThemeGuideIcon = class("ThemeGuideIcon",superClass)
local  ThemeGuideCtl = require("game.ThemeGuide.ThemeGuideCtl").getInstance()
function ThemeGuideIcon.create(iconSize, contentSize)
    local view = ThemeGuideIcon.new(iconSize)
    if view:initView(iconSize, contentSize) then
        return view
    end
end

function ThemeGuideIcon:initView(iconSize, contentSize)
	self.m_iconSize = iconSize
	self:setContentSize(iconSize)
	self:setVisible(false)
	
	CCLoadSprite:call("loadDynamicResourceByName", "ThemeGuide_common_face")
	local _,id = ThemeGuideCtl:getFirstOnPage() 
	local mainConfig = ThemeGuideCtl:getMainConfig()
	self.curConfig = mainConfig[id]
	
	local param = {}
	param.defaultPar = true 
	self:refreshUI(param)
	registerNodeEventHandler(self)
	return true
end


function ThemeGuideIcon:refreshUI(param) 
    local bgName = ""--icon背景
    local textBg = ""--文字背景
    local bgSize = 0 -- 背景尺寸
	local bgOffsetY = 0 -- icon背景偏移y
	local bgScale = 1
	local iconPos = ccp(self.m_iconSize.width * 0.5, self.m_iconSize.height * 0.25) 
	local iconScale = 1
	-- 看敦煌和bgscale融合
	local scaleNum = 1 

	local posX =  self.m_iconSize.width/2
    local posY =  self.m_iconSize.height/2

	local labelName = ''
	local labelOffSetY = 0
	local curConfigId = (self.curConfig and self.curConfig.id) or ThemeGuideCtl.MainId.zhaiyue
	param.iconName = (self.curConfig and self.curConfig.group_icon) or ""

    if curConfigId == ThemeGuideCtl.MainId.ytlds then
		labelOffSetY = -20

		-- ytlds
        bgName = "icon_BG"
		bgOffsetY = -20
		bgScale = 0.8
        -- textBg = "technology_11"
        bgSize = 80/bgScale 
		iconScale = 0.6
		scaleNum = 0.8
    else
		bgName = "new_iconBg"
        textBg = "frame_02png"
        bgSize = 80
		iconPos = ccp(posX, posY - 5)

		if curConfigId == ThemeGuideCtl.MainId.anniversary then
			iconScale = 0.6
			labelOffSetY = -10
			iconPos = ccp(posX, posY)
		elseif curConfigId == ThemeGuideCtl.MainId.dunhuang2 then
			labelOffSetY = -10
		end
    end
    self:setScale(scaleNum)
    self:setAnchorPoint(ccp(0.5, 0.5))

	local name = string.split(self.curConfig.activity_name,"|")
	param.labelName = getLang(name[1])
	param.labelOffSetY = labelOffSetY

    local bg = CCLoadSprite:createSprite(bgName..".png")
	bg:setPosition(ccp(posX, posY + bgOffsetY))
	bg:setScale(bgScale)
    self:addChild(bg,1)
    CCCommonUtilsForLua:call("setSpriteMaxSize", bg, bgSize, true)
	
    local icon = getSafeSprite(param.iconName..".png", "ativity_icon_beiyong.png")
    icon:setPosition(iconPos)
	icon:setScale(iconScale)
    self:addChild(icon,1)
    
    if param.labelName then
        --标题背景
        local labelName = cc.Marquee:createEasy(param.labelName, {x=0, y=0, width =  bgSize, height=25}, 16, 8)
        labelName:setPosition(ccp(posX,  0+param.labelOffSetY))
        labelName:setAnchorPoint(ccp(0.5, 0))
		if curConfigId == ThemeGuideCtl.MainId.zhaiyue then
			icon:addChild(labelName, 2)
		else
			self:addChild(labelName, 2)
		end
		
		if textBg ~= "" then
			local labelBg = CCLoadSprite:call("createSprite", textBg..".png")
			labelBg:setAnchorPoint(ccp(0.5,0))
			labelBg:setPosition(ccp(posX,  0))
			labelBg:setScale(bgSize/labelBg:getContentSize().width,25/labelBg:getContentSize().height)
			icon:addChild(labelBg,1)
		end
    end
    if param.defaultPar then
        for i = 0, 2 do
            local resName = string.format("QueueGlow_%d", i)
            local particle = ParticleController:call("createParticle", resName)
            if particle then
                self:addChild(particle,1)
                particle:setPosition(ccp(posX, posY))
            end
        end
    end

	self:setVisible(true)
	self:updateRed() 
end
function ThemeGuideIcon:updateRed()
	if not self.redSpr then
		self.redSpr =  getSafeSprite("mail_unread_Icon.png")
		self:addChild(self.redSpr)
		self.redSpr:setPosition(ccp(self.m_iconSize.width-15,self.m_iconSize.height-20))
		self.redSpr:setScale(0.5)
		self.redSpr:setZOrder(99)
	end
	self.redSpr:setVisible(ThemeGuideCtl:getAllRed())
end
function ThemeGuideIcon:onSceneChanged(sceneId)
	if atoi(self.iconType) ~= 1 then
		if sceneId == SCENE_ID_WORLD then
			self:setVisible(false)
		else
			self:setVisible(true)
		end
	end
end
function ThemeGuideIcon:touchEvent()
	ThemeGuideCtl:showPopView()
	LogController:postEventLog("BI_THEME_ACTIVITY_ENTER")
end
function ThemeGuideIcon:onEnter()

	ThemeGuideCtl:getEvent('ThemeGuideCtl_refresh'):add(self.updateRed,self)
	ThemeGuideCtl:reqData()

	local  ThemeGuideKingCtl = require("game.ThemeGuide.ThemeGuideKing.ThemeGuideKingCtl").getInstance() 
	ThemeGuideKingCtl:requestRedData()

	ThemeGuideCtl:requestThemePveMain()
end
function ThemeGuideIcon:onExit()
	ThemeGuideCtl:getEvent('ThemeGuideCtl_refresh'):remove(self.updateRed,self)
end
return ThemeGuideIcon
