local Glory6Introduce5 = class("Glory6Introduce5", 
	function() 
		return cc.Node:create() 
	end
)
Glory6Introduce5.__index = Glory6Introduce5

local page_type_lode = 1
local page_type_kingdom = 2

function Glory6Introduce5:create(page, callback)
	-- body
	local view = Glory6Introduce5.new()
    Drequire("game.Glory6.Glory6Introduction.Glory6Introduce5_ui"):create(view, 1)
	if view:initView(page, callback) then
		return view
	end
end

function Glory6Introduce5:initView(page, callback)
	self.page = page
	self.callback = callback

	if (self.page == page_type_lode) then
		self.ui.m_titleLabel:setString(getLang("149904"))
	else
		self.ui.m_titleLabel:setString(getLang("149905"))
	end

	self.ui.m_introLabel1:setString(getLang("149908"))
	self.ui.m_introLabel2:setString(getLang("149926"))

	if (CCLoadSprite:call("loadDynamicResourceByName", "glory6")) then
		if (self.page == page_type_lode) then
			self.ui.m_bgSprite:setSpriteFrame(CCLoadSprite:call("loadResource", "glory6Lode.png"))
		else
			self.ui.m_bgSprite:setSpriteFrame(CCLoadSprite:call("loadResource", "glory6Kingdom.png"))
		end
		self.ui.m_bgSprite:setScale(1.1)
	end

	if (CCLoadSprite:call("loadDynamicResourceByName", "glory6_ext")) then
		-- CCCommonUtilsForLua:call("setButtonSprite", self.ui.m_introduceBtn1, "glory6RedBtn.png")
		-- CCCommonUtilsForLua:call("setButtonSprite", self.ui.m_introduceBtn2, "glory6RedBtn.png")
		-- CCCommonUtilsForLua:call("setButtonSprite", self.ui.m_returnBtn, "glory6BlackBtn.png")
	end
 	
 	CCCommonUtilsForLua:call("setButtonTitle", self.ui.m_returnBtn, getLang("149907"))

	return true
end

function Glory6Introduce5:onEnter()
	-- body
end

function Glory6Introduce5:onExit()
	-- body
end

function Glory6Introduce5:onIntroBtn1Click()
	self.ui.nodeccb:setVisible(false)
	local function callback() self.ui.nodeccb:setVisible(true) end
	local luaPath = "game.Glory6.Glory6Introduction.Glory6Introduce6"
	package.loaded[luaPath] = nil
	local pageType = (self.page == page_type_lode and 6 or 7)
	local introNode = require(luaPath):create(pageType, 1, callback)
	local parent = self.ui.nodeccb:getParent()
	parent:addChild(introNode)
end

function Glory6Introduce5:onIntroBtn2Click()
	self.ui.nodeccb:setVisible(false)
	local function callback() self.ui.nodeccb:setVisible(true) end
	local luaPath = "game.Glory6.Glory6Introduction.Glory6Introduce6"
	package.loaded[luaPath] = nil
	local pageType = (self.page == page_type_lode and 6 or 7)
	local introNode = require(luaPath):create(pageType, 2, callback)
	local parent = self.ui.nodeccb:getParent()
	parent:addChild(introNode)
end

function Glory6Introduce5:onReturnBtnClick()
	-- body
	if self.callback then self.callback() end
	self:removeFromParent()
end

return Glory6Introduce5
 