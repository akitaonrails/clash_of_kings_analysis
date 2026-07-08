-- @Author: xinlei.zhang
-- @Date: 2022-05-12
-- 周年捐献活动--漫游东大路 （开门）ICON

local NightEastRoadIcon = class("NightEastRoadIcon", Drequire("game.UIComponent.CommonTouchScaleNode"))

function NightEastRoadIcon.create( iconSize, contentSize )
	local node = NightEastRoadIcon.new(iconSize)
	if node:initView(iconSize, contentSize) then
		return node
	end
end

function NightEastRoadIcon:initView( iconSize, contentSize )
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

    -- CCLoadSprite:call("doResourceByCommonIndex", 506, true)
	self.iconSpr = CCLoadSprite:call("createSprite","EastRoad_icon.png")

	if self.iconSpr then
		CCCommonUtilsForLua:setSpriteMaxSize(self.iconSpr, iconSize.width, true)
		self.iconSpr:setPosition(cc.p(iconSize.width * 0.5-15, iconSize.height * 0.5))
		self:addChild(self.iconSpr)
	end

	return true
end

function NightEastRoadIcon:touchEvent( ... )
	--点击
	require("game.EastRoad.EastRoadCtl"):getInstance():showPopView()
end

function NightEastRoadIcon:onSceneChanged(sceneId)
	--切换场景
	
end

function NightEastRoadIcon:onEnter(  )

end

function NightEastRoadIcon:onExit(  )
	NightCityController:getInstance():ignoreScope(self)
end

return NightEastRoadIcon