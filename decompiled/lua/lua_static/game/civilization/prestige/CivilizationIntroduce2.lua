local CivilizationIntroduce2 = class("CivilizationIntroduce2", 
	function() 
		return cc.Node:create() 
	end
)
CivilizationIntroduce2.__index = CivilizationIntroduce2

function CivilizationIntroduce2:create(callback)
	local view = CivilizationIntroduce2.new()
    Drequire("game.civilization.prestige.CivilizationIntroduce2_ui"):create(view, 1)
	if view:initView(callback) then
		return view
	end
end

function CivilizationIntroduce2:initView()
	self.callback = callback
	self.ui.m_nameLabel1:setString(getLang("5530101"))
	self.ui.m_nameLabel3:setString(getLang("5530104"))
	self.ui.m_nameLabel4:setString(getLang("5530124"))
	self.ui.m_nameLabel5:setString(getLang("5530119"))
	fitMarqueeStyle(self.ui.m_nameLabel1)
	fitMarqueeStyle(self.ui.m_nameLabel2)
	fitMarqueeStyle(self.ui.m_nameLabel3)
	fitMarqueeStyle(self.ui.m_nameLabel4)
	fitMarqueeStyle(self.ui.m_nameLabel5)
	if (CCLoadSprite:call("loadDynamicResourceByName", "glory6_ext")) then
	end
	return true
end

function CivilizationIntroduce2:onEnter()
end

function CivilizationIntroduce2:onExit()
end

function CivilizationIntroduce2:showSelf()
	self.ui.nodeccb:setVisible(true)
end

function CivilizationIntroduce2:hideSelf()
	self.ui.nodeccb:setVisible(false)
end

function CivilizationIntroduce2:onNameButton1( ... )
	self:hideSelf()
	local function callback() self:showSelf() end
	local luaPath = "game.civilization.prestige.CivilizationIntroduce6"
	package.loaded[luaPath] = nil
	local introNode = require(luaPath):create(1, 1, callback)
	local parent = self.ui.nodeccb:getParent()
	parent:addChild(introNode)
end

function CivilizationIntroduce2:onNameButton2( ... )
	self:hideSelf()
	local function callback() self:showSelf() end
	local luaPath = "game.civilization.prestige.CivilizationIntroduce1"
	package.loaded[luaPath] = nil
	local introNode = require(luaPath):create(callback)
	local parent = self.ui.nodeccb:getParent()
	parent:addChild(introNode)
end

function CivilizationIntroduce2:onNameButton3( ... )
	self:hideSelf()
	local function callback() self:showSelf() end
	local luaPath = "game.civilization.prestige.CivilizationIntroduce3"
	package.loaded[luaPath] = nil
	local introNode = require(luaPath):create(callback , 1)
	local parent = self.ui.nodeccb:getParent()
	parent:addChild(introNode)
end

function CivilizationIntroduce2:onNameButton4( ... )
	self:hideSelf()
	local function callback() self:showSelf() end
	local luaPath = "game.civilization.prestige.CivilizationIntroduce3"
	package.loaded[luaPath] = nil
	local introNode = require(luaPath):create(callback , 2)
	local parent = self.ui.nodeccb:getParent()
	parent:addChild(introNode)
end

function CivilizationIntroduce2:onNameButton5( ... )
	self:hideSelf()
	local function callback() self:showSelf() end
	local luaPath = "game.civilization.prestige.CivilizationIntroduce5"
	package.loaded[luaPath] = nil
	local introNode = require(luaPath):create(2, callback)
	local parent = self.ui.nodeccb:getParent()
	parent:addChild(introNode)
end

return CivilizationIntroduce2
 