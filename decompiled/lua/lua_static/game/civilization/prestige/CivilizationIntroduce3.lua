local CivilizationIntroduce3 = class("CivilizationIntroduce3", 
	function() 
		return cc.Node:create() 
	end
)
CivilizationIntroduce3.__index = CivilizationIntroduce3

local soldierType_hero = 1
local soldierType_dragon = 2

function CivilizationIntroduce3:create(callback, soldierType)
	local view = CivilizationIntroduce3.new()
    Drequire("game.civilization.prestige.CivilizationIntroduce3_ui"):create(view, 1)
	if view:initView(callback, soldierType) then
		return view
	end
end

function CivilizationIntroduce3:initView(callback, soldierType)
	self.callback = callback
	self.soldierType = soldierType
	self.ui.m_armyNode4:setVisible(true)
	if self.soldierType and self.soldierType == soldierType_hero then
		self.ui.m_titleLabel:setString(getLang("5530104"))
		self.ui.m_armyNameLabel1:setString(getLang("5530105"))
		self.ui.m_armyNameLabel2:setString(getLang("5530106"))
		self.ui.m_armyNameLabel3:setString(getLang("5530107"))
		self.ui.m_armyNameLabel4:setString(getLang("5530138"))
	elseif self.soldierType and self.soldierType == soldierType_dragon then
		self.ui.m_titleLabel:setString(getLang("5530124"))
		self.ui.m_armyNameLabel1:setString(getLang("5530112"))
		self.ui.m_armyNameLabel2:setString(getLang("5530113"))
		self.ui.m_armyNameLabel3:setString(getLang("5530114"))
		self.ui.m_armyNameLabel4:setString(getLang("5530139"))
	end
	if CCLoadSprite:call("loadDynamicResourceByName", "newHero") and CCLoadSprite:call("loadDynamicResourceByName", "dragonCave") then
		if self.soldierType and self.soldierType == soldierType_hero then
			CCLoadSprite:call("loadDynamicResourceByName", "newHero_head")
			self.ui.m_armySprite1:setSpriteFrame(CCLoadSprite:call("loadResource", "hero_head_12.png"))
			self.ui.m_armySprite2:setSpriteFrame(CCLoadSprite:call("loadResource", "hero_head_11.png"))
			self.ui.m_armySprite3:setSpriteFrame(CCLoadSprite:call("loadResource", "hero_head_10.png"))
			self.ui.m_armySprite4:setSpriteFrame(CCLoadSprite:call("loadResource", "hero_head_9.png"))
		elseif self.soldierType and self.soldierType == soldierType_dragon then
			self.ui.m_armySprite1:setSpriteFrame(CCLoadSprite:call("loadResource", "dragon_ice.png"))
			self.ui.m_armySprite2:setSpriteFrame(CCLoadSprite:call("loadResource", "dragon_water.png"))
			self.ui.m_armySprite3:setSpriteFrame(CCLoadSprite:call("loadResource", "dragon_japan.png"))
			self.ui.m_armySprite4:setSpriteFrame(CCLoadSprite:call("loadResource", "dragon_kylin.png"))
		end
		self.ui.m_armySprite1:setScale(0.8)
		self.ui.m_armySprite2:setScale(0.8)
		self.ui.m_armySprite3:setScale(0.8)
		self.ui.m_armySprite4:setScale(0.8)
		CCCommonUtilsForLua:call("setButtonSprite", self.ui.m_armyBtn1, "glory6-kuang8.png")
		CCCommonUtilsForLua:call("setButtonSprite", self.ui.m_armyBtn2, "glory6-kuang8.png")
		CCCommonUtilsForLua:call("setButtonSprite", self.ui.m_armyBtn3, "glory6-kuang8.png")
		CCCommonUtilsForLua:call("setButtonSprite", self.ui.m_armyBtn4, "glory6-kuang8.png")
	end
	if (CCLoadSprite:call("loadDynamicResourceByName", "glory6_ext")) then
	end
	CCCommonUtilsForLua:call("setButtonTitle", self.ui.m_returnBtn, getLang("108725"))
	return true
end

function CivilizationIntroduce3:onEnter()
end

function CivilizationIntroduce3:onExit()
end

function CivilizationIntroduce3:onArmyBtn1( ... )
	self.ui.nodeccb:setVisible(false)
	local function callback() self.ui.nodeccb:setVisible(true) end
	local pageType = 1
	local luaPath = "game.civilization.prestige.CivilizationIntroduce5"
	package.loaded[luaPath] = nil
	local introNode = require(luaPath):create(3, callback, pageType , self.soldierType)
	local parent = self.ui.nodeccb:getParent()
	parent:addChild(introNode)
end

function CivilizationIntroduce3:onArmyBtn2( ... )
	self.ui.nodeccb:setVisible(false)
	local function callback() self.ui.nodeccb:setVisible(true) end
	local pageType = 2
	local luaPath = "game.civilization.prestige.CivilizationIntroduce5"
	package.loaded[luaPath] = nil
	local introNode = require(luaPath):create(3, callback, pageType , self.soldierType)
	local parent = self.ui.nodeccb:getParent()
	parent:addChild(introNode)
end

function CivilizationIntroduce3:onArmyBtn3( ... )
	self.ui.nodeccb:setVisible(false)
	local function callback() self.ui.nodeccb:setVisible(true) end
	local pageType = 3
	local luaPath = "game.civilization.prestige.CivilizationIntroduce5"
	package.loaded[luaPath] = nil
	local introNode = require(luaPath):create(3, callback, pageType , self.soldierType)
	local parent = self.ui.nodeccb:getParent()
	parent:addChild(introNode)
end

function CivilizationIntroduce3:onArmyBtn4( ... )
	self.ui.nodeccb:setVisible(false)
	local function callback() self.ui.nodeccb:setVisible(true) end
	local pageType = 4
	local luaPath = "game.civilization.prestige.CivilizationIntroduce5"
	package.loaded[luaPath] = nil
	local introNode = require(luaPath):create(3, callback, pageType , self.soldierType)
	local parent = self.ui.nodeccb:getParent()
	parent:addChild(introNode)
end

function CivilizationIntroduce3:onReturnBtnClick()
	if self.callback then self.callback() end
	self:removeFromParent()
end

return CivilizationIntroduce3
 