-- @Author: yanwei
-- @Date:   2020-01-09 21:27:55
-- @Last Modified by:   yanwei
-- @Last Modified time: 2020-01-16 17:58:37
-- 主界面上的点

local DarkCivilizationCtr = require('game.darkCivilization.DarkCivilizationCtr')
local DarkCivNodeIcon = class('DarkCivNodeIcon', Drequire("game.UIComponent.CommonTouchScaleNode"))

function DarkCivNodeIcon.create( iconSize, contentSize )
	local node = DarkCivNodeIcon.new(iconSize)
	CCLoadSprite:call("loadDynamicResourceByName", "DarkCivilization_face")
	if node:initView(iconSize, contentSize) then
		return node
	end
end

function DarkCivNodeIcon:initView( iconSize, contentSize )
	iconSize = cc.size(100, 100)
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
	local sf = CCLoadSprite:call("getSF","darkciv_door.png")
	if sf == nil then
		CCLoadSprite:call("doResourceByCommonIndex", 506, true)
		self.iconSpr = CCLoadSprite:call("createSprite","ativity_icon_beiyong.png")
	else
		self.iconSpr = CCLoadSprite:call("createSprite","darkciv_door.png")
	end	
	if self.iconSpr then
		CCCommonUtilsForLua:setSpriteMaxSize(self.iconSpr, iconSize.width, true)
		self.iconSpr:setPosition(cc.p(iconSize.width * 0.5, iconSize.height * 0.5))
		self:addChild(self.iconSpr)
	end
	self:setPosition(cc.p(contentSize.width-100-iconSize.width/2, -60))
	self:checkVisible()
	return true
end

function DarkCivNodeIcon:checkVisible(  )
	-- body
	local control = DarkCivilizationCtr:getInstance()
	local entranceInfo = control.entranceInfo
	local startTime = tonumber(entranceInfo.startTime or 0)/1000
	local endTime = tonumber(entranceInfo.endTime or 0)/1000
	local nowTime = getTimeStamp()
	if nowTime>=startTime and nowTime<=endTime then
		self:setVisible(true)
	else
		self:setVisible(false)
	end
end

function DarkCivNodeIcon:touchEvent( ... )
	--点击
	local DarkCivListView = Drequire('game.darkCivilization.DarkCivListView')
	local view = DarkCivListView:create(0)
    PopupViewController:addPopupView(view)
end

-- function DarkCivNodeIcon:onSceneChanged(sceneId)
-- 	--切换场景
-- 	-- self:checkVisible()
-- end

-- function DarkCivNodeIcon:updateEvent()
-- 	-- 每秒执行
-- 	-- self:checkVisible()
-- end

function DarkCivNodeIcon:onEnter(  )
end

function DarkCivNodeIcon:onExit(  )
end

return DarkCivNodeIcon