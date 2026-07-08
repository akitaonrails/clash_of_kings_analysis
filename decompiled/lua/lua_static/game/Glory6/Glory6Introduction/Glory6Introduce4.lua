local Glory6Introduce4 = class("Glory6Introduce4", 
	function() 
		return cc.Layer:create() 
	end
)
Glory6Introduce4.__index = Glory6Introduce4

local SKILLNUM = 4
local DIRCTION = "SW"
local ACTION = "move"
local FRAMES = 27
local INTERVAL = 0.15

local ARMY_NAME = {
	["107010"] = "Knight",
	["107110"] = "GreffinF",
	["107210"] = "Zhidanbing",
	["107310"] = "Chongche",
}


function Glory6Introduce4:create(armyId, callback)
	-- body
	local view = Glory6Introduce4.new()
    Drequire("game.Glory6.Glory6Introduction.Glory6Introduce4_ui"):create(view, 1)
	if view:initView(armyId, callback) then
		return view
	end
end

function Glory6Introduce4:initView(armyId, callback)
	self.callback = callback
	self.armyId = armyId

	registerTouchHandler(self)
	self:setTouchEnabled(true)

	local nameStr = CCCommonUtilsForLua:call("getNameById", armyId)
	self.ui.m_titleLabel:setString(nameStr)
	self.ui.m_introLabel:setString(getLang("149908"))

	self.skillInfos = {}

	local featureicon = CCCommonUtilsForLua:call("getPropById", armyId, "featureicon")
	local featuredescription = CCCommonUtilsForLua:call("getPropById", armyId, "featuredescription")
	Dprint("featureicon, featuredescription", featureicon, featuredescription)
	local skillIcons = splitString(featureicon, ";")
	local skillInfos = splitString(featuredescription, "|")

	for index = 1, SKILLNUM do
		local info = splitString(skillInfos[index], ";")
		local skillName = info[1]
		local skillDesc = info[2]
		self.skillInfos[#self.skillInfos + 1] = {
				icon = skillIcons[index] .. ".png",
				name = skillName,
				desc = skillDesc
			}
	end
	
	CCLoadSprite:call("doResourceByCommonIndex", 11, true)
	CCLoadSprite:call("doResourceByCommonIndex", 510, true)
	if (CCLoadSprite:call("loadDynamicResourceByName", "glory6")) then
		local icon = "ico" .. armyId .. ".png"
		self.ui.m_armyBg:setSpriteFrame(CCLoadSprite:call("loadResource", icon))
		self.ui.m_armyIcon:setSpriteFrame(CCLoadSprite:call("loadResource", icon))
		self.ui.m_armyIcon:setScale(0.6)

		for index = 1, SKILLNUM do
			local skillIcon = self.skillInfos[index].icon
			self.ui["m_skill" .. index .. "Icon"]:setSpriteFrame(CCLoadSprite:call("loadResource", skillIcon))
			self.ui["m_skill" .. index .. "NameLabel"]:setString(getLang(self.skillInfos[index].name))
		end
	end

	if (CCLoadSprite:call("loadDynamicResourceByName", "glory6_ext")) then
		-- CCCommonUtilsForLua:call("setButtonSprite", self.ui.m_introduceBtn, "glory6RedBtn.png")
		-- CCCommonUtilsForLua:call("setButtonSprite", self.ui.m_returnBtn, "glory6BlackBtn.png")
	end

	if (CCLoadSprite:call("loadDynamicResourceByName", "glory6_ext1")) then
		local frameTable = {}
		local name = ARMY_NAME[armyId]
		for frameIdx = 0, FRAMES do
			local iconName = string.format("%s_introduce_%d.png", name, frameIdx)
			local sf = CCLoadSprite:call("getSF", iconName)
			if sf == nil then break end
			frameTable[#frameTable + 1] = sf
			if frameIdx == 0 then
				self.ui.m_armyIcon:setSpriteFrame(sf)
			end
		end

		local frameAnimation = cc.Animation:createWithSpriteFrames(frameTable, INTERVAL)
		local frameAnimate = cc.Animate:create(frameAnimation)
		local frameRepeat = cc.RepeatForever:create(frameAnimate)
		self.ui.m_armyIcon:runAction(frameRepeat)
		self.ui.m_armyIcon:setScale(2.0)

		if (self.armyId == "107310") then
			self.ui.m_armyIcon:setScale(1.0)
		end
	end

	CCCommonUtilsForLua:call("setButtonTitle", self.ui.m_returnBtn, getLang("149907"))

	return true
end

function Glory6Introduce4:onEnter()
	-- body
end

function Glory6Introduce4:onExit()
	-- body
end

function Glory6Introduce4:showDesNode(index)
	if index < 0 or index > SKILLNUM then
		return
	end

	self.ui.m_desName:setString(getLang(self.skillInfos[index].name))
	self.ui.m_desLabel:setString(getLang(self.skillInfos[index].desc))

	local scale = self.ui.m_desNode:getScale()

	local x, y = self.ui["m_skill" .. index .. "Node"]:getParent():getPosition()
	if (index == 1 or index == 2) then		
		self.ui.m_desNode:setPosition(x + 190 * scale, y - 105 * scale)
	elseif (index == 3 or index == 4) then
		self.ui.m_desNode:setPosition(x + 190 * scale, y + 105 * scale)
	end

	local function delayAction() 
		self.ui.m_desNode:setVisible(true)
	end
	
	performWithDelay(self, delayAction, 0.2)
end

function Glory6Introduce4:onTouchBegan(x, y)
	for index = 1, SKILLNUM do
		local icon = self.ui["m_skill" .. index .. "Icon"]
		if (icon and isTouchInside(icon, x, y)) then
			self:showDesNode(index)
			return true
		end
	end

	return false
end

function Glory6Introduce4:onTouchEnded(x, y)
	self:stopAllActions()
	self.ui.m_desNode:setVisible(false)
end

function Glory6Introduce4:onIntroBtnClick()
	Dprint("Glory6Introduce4:onIntroBtnClick")
	local luaPath = "game.Glory6.Glory6Introduction.Glory6Introduce6"
	package.loaded[luaPath] = nil
	local function callback() self.ui.nodeccb:setVisible(true) end
	local pageType = 2
	if (self.armyId == "107010") then
		pageType = 2
	elseif (self.armyId == "107110") then
		pageType = 3
	elseif (self.armyId == "107210") then
		pageType = 4
	else
		pageType = 5
	end

	local introNode = require(luaPath):create(pageType, 1, callback)
	local parent = self.ui.nodeccb:getParent()
	parent:addChild(introNode)
	self.ui.nodeccb:setVisible(false)
end

function Glory6Introduce4:onReturnBtnClick()
	if self.callback then self.callback() end
	self:removeFromParent()
end

return Glory6Introduce4