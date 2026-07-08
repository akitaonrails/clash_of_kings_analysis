-- @Author:fenghaibin 
-- @Date: 2020-12-11
-- @Description: 皮肤缩放功能 特权说明

local superClass = require('game.DressIntroduction.CommonInfoViewNew')
local SkinScaleDesView = class('SkinScaleDesView', superClass)

function SkinScaleDesView:create(params, callback)
    local view = SkinScaleDesView.new()
    utils.getExtendClass( "Template_ui" ):create(view,"SkinScaleDesView.ccbi",0,viewSize,true
    ,{'onCloseButtonClick','onBtnGoto'})
    if view:initView(params, callback) then
        return view
    end
    return ret
end

function SkinScaleDesView:initView(params, callback)
    superClass.initView(self, params)
    self.m_callback = callback
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnGoto, getLang("650158"))       --650158=前往
    return true
end

function SkinScaleDesView:onBtnGoto()
    self.m_gotoMothnCard = true
    PopupViewController:call("removeAllPopupView")
    CCCommonUtilsForLua.jumpToTarget(117, 'integrateMonthCard')
    LogController:sendBiEvent("SkinScaleClickGoto")
end

function SkinScaleDesView:onCleanup()
    if not self.m_gotoMothnCard and self.m_callback then
        self.m_callback()
    end
end

return SkinScaleDesView