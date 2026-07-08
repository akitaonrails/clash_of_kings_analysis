-- @Author:fenghaibin 
-- @Date: 2020-12-11
-- @Description: 皮肤缩放功能 保存二次确认

local SkinScaleConfirm = class('SkinScaleConfirm', PopupBaseView)

function SkinScaleConfirm:ctor(dataScales, callback)
    utils.getExtendClass( "Template_ui" ):create(self,"SkinScaleConfirm.ccbi",0,viewSize,true
    ,{'onClickBtnCancel','onClickBtnOK'})
    self.m_callback = callback
    self:initView(dataScales)
end

function SkinScaleConfirm:initView(dataScales)
    self:registerTouchFuncs()
    local savePrice = self:getMgrIns():getSavePrice()
    self.ui.m_labelTitle:setString(getLang('107527'))
    self.ui.m_labelContent1:setString(getLang('52092107'))
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnCancel, getLang("108532"))
    self.ui.m_comfirmTxt:setString(getLang('2000441'))
    if savePrice > 0 then
        self.ui.m_priceNum:setString(self:getMgrIns():getSavePrice())
        self.ui.m_labelContent2:setString(getLang('52092108'))
    else
        self.ui.m_comfirmTxt:setPositionY(-15)
        self.ui.m_priceNode:setVisible(false)
    end
    self.m_dataScales = dataScales
end

function SkinScaleConfirm:closeSelf()
    PopupViewController:call("removePopupView", self)
end

function SkinScaleConfirm:getMgrIns()
    local mgrIns = self.m_mgrIns
    if not mgrIns then
        mgrIns = require("game.skinScale.SkinScaleMgr").getInstance()
        self.m_mgrIns = mgrIns
    end
    return mgrIns
end

function SkinScaleConfirm:onClickBtnCancel()
    self:closeSelf()
end

function SkinScaleConfirm:onClickBtnOK()
    PopupViewController:call("removeLevel4PopupView")
    self:getMgrIns():reqResetData(self.m_dataScales)
end

function SkinScaleConfirm:onTouchBegan(x, y)
    self.touchedInView = true
    return true
end

function SkinScaleConfirm:onTouchMoved(x, y)
    self.touchedInView = false
end

function SkinScaleConfirm:onTouchEnded(x, y)
    if self.touchedInView and not touchInside(self.ui.m_nodeBg, x, y) then 
        self:closeSelf()
    end
end

function SkinScaleConfirm:onCleanup()
    if self.m_callback then
        self.m_callback()
    end
end

return SkinScaleConfirm