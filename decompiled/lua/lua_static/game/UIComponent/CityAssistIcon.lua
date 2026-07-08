--[[ 
	领地辅助入口
	2019.9.17	Awen
 ]]
local CityAssistIcon = class("CityAssistIcon", Drequire("game.UIComponent.CommonTouchScaleNode"))
local CityAssistController = require("game.city.CityAssistController").getInstance()

function CityAssistIcon.create(iconSize, contentSize)
	if not CityAssistController:isOpen() then
		return nil
	end
	local view = CityAssistIcon.new(iconSize)
	if view:initView(iconSize, contentSize) then
		return view
	end
end

function CityAssistIcon:initView(iconSize, contentSize)
	-- cc.UserDefault:getInstance():setIntegerForKey("CityAssistView_lastOpenTime", 0)
    CCLoadSprite:call("loadDynamicResourceByName", "CityAssist_face")    
	self:setContentSize(iconSize)
	self:setVisible(false)
	self.v_isOpen = true

	local _pos = cc.p(iconSize.width*0.5, iconSize.height*0.5)
	local _iconName = "icon_city_assist.png"
	self.m_bgSpr = CCLoadSprite:createSprite(_iconName)
	self.m_bgSpr:setPosition(_pos)
	self:addChild(self.m_bgSpr)

	self.m_tip_sprite = CCLoadSprite:call("createSprite", "unlock_tipPt.png")
	self:addChild(self.m_tip_sprite)
	-- self.m_tip_sprite:setTag(666)
	self.m_tip_sprite:setScale(0.7)
	self.m_tip_sprite:setVisible(false)
	self.m_tip_sprite:setPosition(iconSize.width * 0.75, iconSize.height * 0.815)

	self:checkTodayClicked()
	return true
end

function CityAssistIcon:onEnter()
end

function CityAssistIcon:onExit()
end

function CityAssistIcon:checkTodayClicked()
	local last_time = cc.UserDefault:getInstance():getIntegerForKey("CityAssistView_lastOpenTime")
	local today_end = GlobalDataCtr.getTomorrowTime()
	local visible = last_time >= today_end or last_time < today_end - 86400
	self.m_tip_sprite:setVisible(visible)
end

function CityAssistIcon:updateUI()
	-- self:removeAllChildren()
	self:setVisible(false)

	if self.v_isOpen then
		local _iconName = "icon_city_assist.png"
		if CCLoadSprite:call("getSF", _iconName) then
			self.m_bgSpr:setSpriteFrame(CCLoadSprite:call("loadResource", _iconName))
			self.m_bgSpr:setScale(1)
		else
			self.m_bgSpr:setSpriteFrame(CCLoadSprite:call("loadResource", "new_iconBg.png"))
			self.m_bgSpr:setScale(0.8)
		end
		self:setVisible(true)
	end
end

function CityAssistIcon:touchEvent()
	if self.m_tip_sprite:isVisible() then
		cc.UserDefault:getInstance():setIntegerForKey("CityAssistView_lastOpenTime", getTimeStamp())
		self.m_tip_sprite:setVisible(false)
	end
	CityAssistController:openView()
	LogController:sendUserBehaviorEvent("cityLeft", 1, "cityAssist")
end

function CityAssistIcon:onSceneChanged(sceneId)
	if sceneId == SCENE_ID_WORLD then
		self:setVisible(false)
	else
		self.v_isOpen = CityAssistController:isOpen()
		-- Dprint('UiCompoentLuaLayer CityAssistIcon:onSceneChanged '..tostring(self.v_isOpen))
		if self.v_isOpen and self:isVisible() == false then
			self:updateUI()
		end
	end
end

-- 检查小红点
function CityAssistIcon:checkRedPotVisible()
	return self.m_tip_sprite:isVisible()
end

return CityAssistIcon