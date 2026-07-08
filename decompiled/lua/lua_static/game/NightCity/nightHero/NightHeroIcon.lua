-- @Author: yanwei
-- @Date: 2021-06-02 11:06:24
-- @Last Modified by:   yanwei
-- @Last Modified time: 2021-06-02 11:06:24
-- 永夜英雄领取Icon
local NightHeroIcon = class('NightHeroIcon', Drequire("game.UIComponent.CommonTouchScaleNode"))

function NightHeroIcon.create( iconSize, contentSize )
	local node = NightHeroIcon.new(iconSize)
	if node:initView(iconSize, contentSize) then
		return node
	end
end

function NightHeroIcon:initView( iconSize, contentSize )
	iconSize = cc.size(100, 100)
	self.m_iconSize = iconSize
	local function onNodeEvent(event)
		if event == "enter" then
			self:onEnter()
		elseif event == "exit" then
			self:onExit()
		end
	end
  	self:registerScriptHandler(onNodeEvent)	

	self:setAnchorPoint(ccp(0.5, 0.5))
    self:setContentSize(iconSize)
    -- bg
    -- local bg = CCLoadSprite:call("createScale9Sprite", "icon_night_hero.png")
	-- if bg then 
	-- 	self:addChild(bg)
	-- 	bg:setPosition(cc.p(iconSize.width*0.5, iconSize.width*0.5))
    -- end
    local imgPath = 'icon_night_hero.png'
	local sf = CCLoadSprite:call("getSF",imgPath)
	if sf == nil then
		CCLoadSprite:call("doResourceByCommonIndex", 506, true)
		self.iconSpr = CCLoadSprite:call("createSprite","ativity_icon_beiyong.png")
	else
        self.iconSpr = CCLoadSprite:call("createSprite", imgPath)
	end	
	if self.iconSpr then
		CCCommonUtilsForLua:setSpriteMaxSize(self.iconSpr, iconSize.width, true)
		self.iconSpr:setPosition(cc.p(iconSize.width * 0.5, iconSize.height * 0.5))
		self:addChild(self.iconSpr)
	end

	return true
end

function NightHeroIcon:touchEvent( ... )
	--点击
	local activityId = self.m_fileData.activityId
	local view = Drequire('game.NightCity.nightHero.NightHeroView'):create(activityId)
	PopupViewController:addPopupView(view)
end

function NightHeroIcon:onSceneChanged(sceneId)
	--切换场景
	
end

-- function LuckyPlatinumNodeIcon:updateEvent()
-- 	-- 每秒执行
-- 	-- self:checkVisible()
-- end

function NightHeroIcon:onRedPoint()
	-- 检查红点
	local activityId = self.m_fileData.activityId
	local NCHeroGetController = require('game.NightCity.control.NCHeroGetController')
	local isShow = NCHeroGetController:getInstance():checkFinished(activityId)
	if not self.m_sprPoint then
		self.m_sprPoint = CCLoadSprite:call("createSprite", "unlock_tipPt.png")
		self.m_sprPoint:setPosition(cc.p(72, 72))
		self:addChild(self.m_sprPoint)
	end
	self.m_sprPoint:setVisible(isShow)
end

function NightHeroIcon:onEnter(  )
	NightCityController:getInstance():listen(NightCityEvents.NightHeroFinishActivity, self.onRedPoint, self)
	self:onRedPoint()
end

function NightHeroIcon:onExit(  )
	NightCityController:getInstance():ignoreScope(self)
end

return NightHeroIcon