-- @Author:fenghaibin 
-- @Date: 2020-04-15
-- @Description: 命运之子 活动说明页
local DestinyChildInfoView = class("DestinyChildInfoView", PopupBaseView)

function DestinyChildInfoView:create()
	local view = DestinyChildInfoView.new()
    utils.getExtendClass( "Template_ui" ):create(view,"DestinyChildInfoView.ccbi",0,nil,true,
    	{"onCloseButtonClick"})
    view.ctl = require("game.WelfareIntegrate.DestinyChild.DestinyChildMgr").getInstance()
	if view:initView() then 
    	return view 
    end
end

function DestinyChildInfoView:initView()
	self:registerTouchFuncs()
	return true
end

function DestinyChildInfoView:createIcons()

end

function DestinyChildInfoView:closeSelf(  )
	PopupViewController:call("removePopupView", self)
end

function DestinyChildInfoView:onCloseButtonClick()
	self:closeSelf()
end

function DestinyChildInfoView:onTouchBegan(x, y)
    self.touchType = nil
    if not touchInside(self.ui.m_bg, x, y) then
        self.touchType = 1
    end
    return true
end

function DestinyChildInfoView:onTouchMoved(x, y)
end

function DestinyChildInfoView:onTouchEnded(x, y)
    if self.touchType == 1 and touchInside(self.ui.m_bg, x, y)==false then
        self:closeSelf()
    end
end

return DestinyChildInfoView