-- @Author: tangwen
-- @Date:   2019-05-27 13:43:21
-- @Last Modified by:   tangwen
-- @Last Modified time: 2019-06-06 16:14:20


local ThemeMonthIcon = class("ThemeMonthIcon", 
	function() return cc.Node:create() end
	)

function ThemeMonthIcon.create(nodeSize, contentSize)
	local view = ThemeMonthIcon.new()
	if view:initView(nodeSize, contentSize) then
		return view
	end

	return false
end

function ThemeMonthIcon:onSceneChanged(sceneId)
	self:setVisible(self:canShow(sceneId))
end

function ThemeMonthIcon:canShow( sceneId )
	--等级限制,新手屏蔽
	local monthInfo = ThemeMonthControllerInst:getMonthActConfig()
	local mainCityLv = FunBuildController:call("getMainCityLv")	
	local limitLv = tonumber(monthInfo.show_lv) or 4--默认是4级,不然体验很差
	if mainCityLv < limitLv then
		return false
	end

	return sceneId == SCENE_ID_MAIN
end

function ThemeMonthIcon:initView(nodeSize, contentSize)
	MyPrint("ThemeMonthIcon:initView")

	ThemeMonthControllerInst:firstNeedDyRes()

	local monthInfo = ThemeMonthControllerInst:getMonthActConfig()
	if not monthInfo then
		self:setVisible(false)
		return
	end

	self:setContentSize(nodeSize)
	local iconName = monthInfo.theme_icon or "ativity_icon_beiyong"
	local sf = CCLoadSprite:call("getSF",iconName..".png")
	if sf == nil then
		iconName = "ativity_icon_beiyong"
		CCLoadSprite:call("doResourceByCommonIndex", 506, true)
	end
	local spr = CCLoadSprite:createSprite(iconName..".png")
	 spr:setScale(0.6)
	local hw,hh = nodeSize.width/2,nodeSize.height/2
	if CCCommonUtilsForLua:isIosAndroidPad() then
		self:setPosition(220 - hw, contentSize.height + 4 - hh - 75)
	else
		-- self:setPosition(220, contentSize.height + 153)
		self:setPosition(200 - hw, contentSize.height + 4 - hh - 40)
	end
	spr:setPosition(cc.p(hw,hh))
	self:addChild(spr)


	local deltaY = nodeSize.height / 2 

	local dstx,dsty = self:getPosition()

	local starty = dsty + deltaY

	self:setPositionY(starty)

	local dt1 = 0.2
	local dt2 = 0.5

	self:setVisible(false)
	local sceneid = SceneController:call("getCurrentSceneId")
	if self:canShow(sceneid) then
		self:runAction(cc.Sequence:create(cc.Hide:create(),cc.DelayTime:create(dt1),cc.Show:create(),cc.MoveBy:create(dt2,cc.p(0,-deltaY))))
	end
	
	return true
end

function ThemeMonthIcon:onEnter(  )
end

function ThemeMonthIcon:onExit(  )
end

function ThemeMonthIcon:touchEvent()
	ThemeMonthControllerInst:showView(true)
end

return ThemeMonthIcon