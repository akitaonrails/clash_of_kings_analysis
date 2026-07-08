-- @Author:fenghaibin 
-- @Date: 2021-11-18
-- @Description: 巨龙活跃活动 操作确认框

local GiantDragonYesNo = class("GiantDragonYesNo", PopupBaseView)

function GiantDragonYesNo:ctor(params)
    utils.getExtendClass( "Template_ui" ):create(self,"GiantDragonYesNo.ccbi",0,nil,true,
    {"onClickBtnCancel", "onClickBtnOK"})
	self:initView(params)
end

function GiantDragonYesNo:initView(params)
    self:registerTouchFuncs()
    self.ui.m_labelContent:setString(params.contentTxt)
    self.v_okCallback = params.callback
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnOk, getLang('confirm'))
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnCancel, getLang('cancel_btn_label'))
end

-- 点击确定
function GiantDragonYesNo:onClickBtnOK()
	if self.v_okCallback then
		self.v_okCallback()
	end
	self:closeSelf()
end

-- 点击取消
function GiantDragonYesNo:onClickBtnCancel(  )
	self:closeSelf()
end

function GiantDragonYesNo:onTouchBegan(x, y)
    self.touchType = nil
    if not touchInside(self.ui.m_bg, x, y) then
        self.touchType = 1
    end
    return true
end

function GiantDragonYesNo:onTouchMoved(x, y)
end

function GiantDragonYesNo:onTouchEnded(x, y)
    if self.touchType == 1 and touchInside(self.ui.m_bg, x, y)==false then
        self:closeSelf()
    end
end

function GiantDragonYesNo:closeSelf(  )
	PopupViewController:call("removePopupView", self)
end

return GiantDragonYesNo