local Glory6Introduce2 = class("Glory6Introduce2", 
	function() 
		return cc.Node:create() 
	end
)
Glory6Introduce2.__index = Glory6Introduce2

function Glory6Introduce2:create(callback)
	-- body
	local view = Glory6Introduce2.new()
    Drequire("game.Glory6.Glory6Introduction.Glory6Introduce2_ui"):create(view, 1)
	if view:initView(callback) then
		return view
	end
end

function Glory6Introduce2:initView()
	self.callback = callback
	
	self.ui.m_nameLabel1:setString(getLang("149901"))
	self.ui.m_nameLabel2:setString(getLang("149902"))
	self.ui.m_nameLabel3:setString(getLang("149903"))
	self.ui.m_nameLabel4:setString(getLang("149904"))
	self.ui.m_nameLabel5:setString(getLang("149905"))

	fitMarqueeStyle(self.ui.m_nameLabel1)
	fitMarqueeStyle(self.ui.m_nameLabel2)
	fitMarqueeStyle(self.ui.m_nameLabel3)
	fitMarqueeStyle(self.ui.m_nameLabel4)
	fitMarqueeStyle(self.ui.m_nameLabel5)

	if (CCLoadSprite:call("loadDynamicResourceByName", "glory6_ext")) then
		-- CCCommonUtilsForLua:call("setButtonSprite", self.ui.m_nameBtn1, "glory6BlackBtn.png")
		-- CCCommonUtilsForLua:call("setButtonSprite", self.ui.m_nameBtn2, "glory6BlackBtn.png")
		-- CCCommonUtilsForLua:call("setButtonSprite", self.ui.m_nameBtn3, "glory6BlackBtn.png")
		-- CCCommonUtilsForLua:call("setButtonSprite", self.ui.m_nameBtn4, "glory6BlackBtn.png")
		-- CCCommonUtilsForLua:call("setButtonSprite", self.ui.m_nameBtn5, "glory6BlackBtn.png")
	end

	return true
end

function Glory6Introduce2:onEnter()
	-- body
end

function Glory6Introduce2:onExit()
	-- body
end

function Glory6Introduce2:showSelf()
	self.ui.nodeccb:setVisible(true)
end


function Glory6Introduce2:hideSelf()
	self.ui.nodeccb:setVisible(false)
end

function Glory6Introduce2:onNameButton1( ... )
	self:hideSelf()
	local function callback() self:showSelf() end
	local luaPath = "game.Glory6.Glory6Introduction.Glory6Introduce6"
	package.loaded[luaPath] = nil
	local introNode = require(luaPath):create(1, 1, callback)
	local parent = self.ui.nodeccb:getParent()
	parent:addChild(introNode)
end

function Glory6Introduce2:onNameButton2( ... )
	self:hideSelf()
	local function callback() self:showSelf() end
	local luaPath = "game.Glory6.Glory6Introduction.Glory6Introduce1"
	package.loaded[luaPath] = nil
	local introNode = require(luaPath):create(callback)
	local parent = self.ui.nodeccb:getParent()
	parent:addChild(introNode)
end

function Glory6Introduce2:onNameButton3( ... )
	self:hideSelf()
	local function callback() self:showSelf() end
	local luaPath = "game.Glory6.Glory6Introduction.Glory6Introduce3"
	package.loaded[luaPath] = nil
	local introNode = require(luaPath):create(callback)
	local parent = self.ui.nodeccb:getParent()
	parent:addChild(introNode)
end

function Glory6Introduce2:onNameButton4( ... )
	self:hideSelf()
	local function callback() self:showSelf() end
	local luaPath = "game.Glory6.Glory6Introduction.Glory6Introduce5"
	package.loaded[luaPath] = nil
	local introNode = require(luaPath):create(1, callback)
	local parent = self.ui.nodeccb:getParent()
	parent:addChild(introNode)
end

function Glory6Introduce2:onNameButton5( ... )
	self:hideSelf()
	local function callback() self:showSelf() end
	local luaPath = "game.Glory6.Glory6Introduction.Glory6Introduce5"
	package.loaded[luaPath] = nil
	local introNode = require(luaPath):create(2, callback)
	local parent = self.ui.nodeccb:getParent()
	parent:addChild(introNode)
end


return Glory6Introduce2
 