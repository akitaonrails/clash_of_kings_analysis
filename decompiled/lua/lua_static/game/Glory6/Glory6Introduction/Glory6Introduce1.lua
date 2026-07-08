local Glory6Introduce1 = class("Glory6Introduce1", 
	function() 
		return cc.Node:create() 
	end
)
Glory6Introduce1.__index = Glory6Introduce1

function Glory6Introduce1:create(callback)
	-- body
	local view = Glory6Introduce1.new()
    Drequire("game.Glory6.Glory6Introduction.Glory6Introduce1_ui"):create(view, 1)
	if view:initView(callback) then
		return view
	end
end

function Glory6Introduce1:initView(callback)
	self.ui.m_titleLabel:setString(getLang("149902"))
	
	self.ui.m_buildNameLabel1:setString(getLang("149910"))
	self.ui.m_buildDesLabel1:setString(getLang("149911"))

	self.ui.m_buildNameLabel2:setString(getLang("149912"))
	self.ui.m_buildDesLabel2:setString(getLang("149913"))

	self.ui.m_buildNameLabel3:setString(getLang("149914"))
	self.ui.m_buildDesLabel3:setString(getLang("149915"))

	self.callback = callback

	if (CCLoadSprite:call("loadDynamicResourceByName", "glory6_ext")) then
		--CCCommonUtilsForLua:call("setButtonSprite", self.ui.m_returnBtn, "glory6BlackBtn.png")
	end

	CCCommonUtilsForLua:call("setButtonTitle", self.ui.m_returnBtn, getLang("149907"))

	return true
end

function Glory6Introduce1:onEnter()
	-- body
end

function Glory6Introduce1:onExit()
	-- body
end

function Glory6Introduce1:onReturnBtnClick()
	-- body
	if self.callback then self.callback() end
	self:removeFromParent()
end

return Glory6Introduce1
 