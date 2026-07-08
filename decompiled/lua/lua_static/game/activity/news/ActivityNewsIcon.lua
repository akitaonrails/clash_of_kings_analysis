-- @Author: yanwei
-- @Date: 2022-03-31 11:57:01
-- @Last Modified by:   yanwei
-- @Last Modified time: 2022-03-31 11:57:01
-- 每日要闻Icon
local ActivityNewsIcon = class('ActivityNewsIcon', Drequire("game.UIComponent.CommonTouchScaleNode"))

function ActivityNewsIcon.create( iconSize, contentSize )
	local node = ActivityNewsIcon.new(iconSize)
	if node:initView(iconSize, contentSize) then
		return node
	end
end

function ActivityNewsIcon:initView( iconSize, contentSize )
	self.control = require('game.activity.news.ActivityNewsController'):getInstance()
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
	CCLoadSprite:call("loadDynamicResourceByName", "activity_news")
    local imgPath = 'actNews_icon.png'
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

	local nameStr = getLang("52513421")
	local labelName = cc.Marquee:createEasy(nameStr, {x=0, y=0, width=iconSize.width, height=25}, 16, 8)
    labelName:setPosition(ccp(iconSize.width * 0.5,  -10))
    labelName:setAnchorPoint(ccp(0.5, 0))
    self:addChild(labelName, 2)
    utils.attachBgToLabel(labelName)

	return true
end

function ActivityNewsIcon:touchEvent( ... )
	--点击
	local view = Drequire('game.activity.news.ActivityNewsView'):create()
	PopupViewController:addPopupView(view)
end

function ActivityNewsIcon:onSceneChanged(sceneId)
	--切换场景
	
end

-- function LuckyPlatinumNodeIcon:updateEvent()
-- 	-- 每秒执行
-- 	-- self:checkVisible()
-- end

function ActivityNewsIcon:onRedPoint()
	-- 检查红点
    if not self.m_sprPoint then
		self.m_sprPoint = CCLoadSprite:call("createSprite", "unlock_tipPt.png")
		self.m_sprPoint:setPosition(cc.p(72, 72))
		self:addChild(self.m_sprPoint)
	end
	local have = self.control:checkRed()
	self.m_sprPoint:setVisible(have)
end

function ActivityNewsIcon:onEnter(  )
	gNotifierCenter:listen(Events.ActivityNewsCheckRed, self.onRedPoint, self)
	self:onRedPoint()
	self.control:setShowIcon(true)
end

function ActivityNewsIcon:onExit(  )
	gNotifierCenter:ignore(Events.ActivityNewsCheckRed, self.onRedPoint, self)
end

return ActivityNewsIcon