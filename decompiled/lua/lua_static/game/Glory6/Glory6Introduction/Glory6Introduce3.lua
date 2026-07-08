local Glory6Introduce3 = class("Glory6Introduce3", 
	function() 
		return cc.Node:create() 
	end
)
Glory6Introduce3.__index = Glory6Introduce3

function Glory6Introduce3:create(callback)
	-- body
	local view = Glory6Introduce3.new()
    Drequire("game.Glory6.Glory6Introduction.Glory6Introduce3_ui"):create(view, 1)
	if view:initView(callback) then
		return view
	end
end

function Glory6Introduce3:initView(callback)
	self.callback = callback
	self.ui.m_titleLabel:setString(getLang("149903"))
	self.ui.m_armyNameLabel1:setString(getLang("149917"))
	self.ui.m_armyNameLabel2:setString(getLang("149919"))
	self.ui.m_armyNameLabel3:setString(getLang("149921"))
	self.ui.m_armyNameLabel4:setString(getLang("149923"))

	if (CCLoadSprite:call("loadDynamicResourceByName", "glory6")) then
		self.ui.m_armySprite1:setSpriteFrame(CCLoadSprite:call("loadResource", "ico107010_big.png"))
		self.ui.m_armySprite2:setSpriteFrame(CCLoadSprite:call("loadResource", "ico107110_big.png"))
		self.ui.m_armySprite3:setSpriteFrame(CCLoadSprite:call("loadResource", "ico107210_big.png"))
		self.ui.m_armySprite4:setSpriteFrame(CCLoadSprite:call("loadResource", "ico107310_big.png"))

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
		--CCCommonUtilsForLua:call("setButtonSprite", self.ui.m_returnBtn, "glory6BlackBtn.png")
	end

	CCCommonUtilsForLua:call("setButtonTitle", self.ui.m_returnBtn, getLang("149907"))
 
	return true
end

function Glory6Introduce3:onEnter()
	-- body
end

function Glory6Introduce3:onExit()
	-- body
end

function Glory6Introduce3:onArmyBtn1( ... )
	self.ui.nodeccb:setVisible(false)
	local function callback() self.ui.nodeccb:setVisible(true) end

	local luaPath = "game.Glory6.Glory6Introduction.Glory6Introduce4"
	package.loaded[luaPath] = nil
	local introNode = require(luaPath):create("107010", callback)
	local parent = self.ui.nodeccb:getParent()
	parent:addChild(introNode)
end

function Glory6Introduce3:onArmyBtn2( ... )
	self.ui.nodeccb:setVisible(false)
	local function callback() self.ui.nodeccb:setVisible(true) end

	local luaPath = "game.Glory6.Glory6Introduction.Glory6Introduce4"
	package.loaded[luaPath] = nil
	local introNode = require(luaPath):create("107110", callback)
	local parent = self.ui.nodeccb:getParent()
	parent:addChild(introNode)
end

function Glory6Introduce3:onArmyBtn3( ... )
	self.ui.nodeccb:setVisible(false)
	local function callback() self.ui.nodeccb:setVisible(true) end

	local luaPath = "game.Glory6.Glory6Introduction.Glory6Introduce4"
	package.loaded[luaPath] = nil
	local introNode = require(luaPath):create("107210", callback)
	local parent = self.ui.nodeccb:getParent()
	parent:addChild(introNode)
end

function Glory6Introduce3:onArmyBtn4( ... )
	self.ui.nodeccb:setVisible(false)
	local function callback() self.ui.nodeccb:setVisible(true) end

	local luaPath = "game.Glory6.Glory6Introduction.Glory6Introduce4"
	package.loaded[luaPath] = nil
	local introNode = require(luaPath):create("107310", callback)
	local parent = self.ui.nodeccb:getParent()
	parent:addChild(introNode)
end


function Glory6Introduce3:onReturnBtnClick()
	-- body
	if self.callback then self.callback() end
	self:removeFromParent()
end

return Glory6Introduce3
 