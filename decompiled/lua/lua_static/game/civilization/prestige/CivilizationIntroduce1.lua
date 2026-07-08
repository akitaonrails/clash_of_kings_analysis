local CivilizationIntroduce1 = class("CivilizationIntroduce1", 
	function() 
		return cc.Node:create() 
	end
)
CivilizationIntroduce1.__index = CivilizationIntroduce1

function CivilizationIntroduce1:create(callback)
	-- body
	local view = CivilizationIntroduce1.new()
    Drequire("game.civilization.prestige.CivilizationIntroduce1_ui"):create(view, 1)
	if view:initView(callback) then
		return view
	end
end

function CivilizationIntroduce1:initView(callback)
	self.ui.m_titleLabel:setString(getLang("149902"))
	self.ui.m_buildNameLabel1:setString(getLang("149910"))
	self.ui.m_buildDesLabel1:setString(getLang("149911"))
	self.ui.m_buildNameLabel2:setString(getLang("149912"))
	self.ui.m_buildDesLabel2:setString(getLang("149913"))
	self.ui.m_buildNameLabel3:setString(getLang("149914"))
	self.ui.m_buildDesLabel3:setString(getLang("149915"))
	self.callback = callback
	if (CCLoadSprite:call("loadDynamicResourceByName", "glory6_ext")) then
	end
	CCCommonUtilsForLua:call("setButtonTitle", self.ui.m_returnBtn, getLang("149907"))
	return true
end

function CivilizationIntroduce1:onEnter()
end

function CivilizationIntroduce1:onExit()
end

function CivilizationIntroduce1:onReturnBtnClick()
	if self.callback then self.callback() end
	self:removeFromParent()
end

return CivilizationIntroduce1
 