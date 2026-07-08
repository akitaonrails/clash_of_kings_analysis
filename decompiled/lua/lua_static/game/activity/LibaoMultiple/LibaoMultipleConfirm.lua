-- @Author:fenghaibin 
-- @Date: 2021-05-14
-- @Description: 周年庆礼包双倍 信息确认框

local LibaoMultipleConfirm = class('LibaoMultipleConfirm', PopupBaseView)

function LibaoMultipleConfirm:ctor(data)
    utils.getExtendClass( "Template_ui" ):create(self,"LibaoMultipleConfirm.ccbi",0,nil,true,
    {'onClickBtnOK', 'onCloseButtonClick', 'onOkClick'})
    self:initView(data)
end

function LibaoMultipleConfirm:initView(data)
    self:registerTouchFuncs()
    self.ui.m_titleLabel:setString(getLang('380107'))  --380107=提示
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_okBtn, getLang("380109"))
    self.ui.m_desInfo:setString(getLang('380108'))
end

function LibaoMultipleConfirm:closeSelf()
    PopupViewController:call("removePopupView", self)
end

function LibaoMultipleConfirm:onClickBtnOK()
    PopupViewController:call("removeLevel4PopupView")
end

function LibaoMultipleConfirm:onTouchBegan(x, y)
    self.touchedInView = true
    return true
end

function LibaoMultipleConfirm:onTouchMoved(x, y)
    self.touchedInView = false
end

function LibaoMultipleConfirm:onTouchEnded(x, y)
    if self.touchedInView and not touchInside(self.ui.m_sprBg, x, y) then 
        self:closeSelf()
    end
end

function LibaoMultipleConfirm:onCloseButtonClick()
    self:closeSelf()
end

function LibaoMultipleConfirm:onOkClick()
    self:closeSelf()
end

return LibaoMultipleConfirm