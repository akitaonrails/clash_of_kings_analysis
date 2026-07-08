-- 新怀旧首充57759
local FirstRechargeView = class("FirstRechargeView", function() return PopupBaseView:create() end)
FirstRechargeView.__index =  FirstRechargeView

function FirstRechargeView:create(id, viewSize)
    local view = FirstRechargeView.new()
    utils.getExtendClass( "Template_ui" ):create(view,"FirstRechargeView.ccbi",0,nil,true,{"onClickClose"})
    if view:initView(id) then
        return view
    end
    return false
end

function FirstRechargeView:initView(id)
    self.m_id = id
    self.ctrl = require("game.WelfareIntegrate.firstRecharge.FirstRechargeCtl").getInstance()
    local viewSize = self:getContentSize()
    local centerNode = self.ctrl:createView(viewSize, "1")
    self.ui.m_content:addChild(centerNode)
    local winSize = cc.Director:getInstance():getIFWinSize()
    if winSize.height <= 1139 then
        local posY = self.ui.m_btnClose:getPositionY()
        self.ui.m_btnClose:setPositionY(posY+60)
    end

    return true
end

function FirstRechargeView:onEnter()
	UIComponent:call("showPopupView", 1)
    UIComponent:call("hideReturnBtn")
    registerScriptObserver(self, self.onClickClose, "msg.FirstRechargeNode.close")
end

function FirstRechargeView:onExit()
    unregisterScriptObserver(self, "msg.FirstRechargeNode.close")
end 

function FirstRechargeView:onClickClose()
	self:call("closeSelf")
end

return FirstRechargeView