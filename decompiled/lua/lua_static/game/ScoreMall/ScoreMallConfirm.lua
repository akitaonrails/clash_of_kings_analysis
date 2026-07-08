-- @Author:fenghaibin 
-- @Date: 2021-04-09
-- @Description: 购买确认

-- local ScoreMallConfirm = class("ScoreMallConfirm", PopupBaseView)
local superClass = Drequire("game.CommonPopup.StoreBuyConfirmDialogForLua")
local ScoreMallConfirm = class("ScoreMallConfirm", superClass)
ScoreMallConfirm.__index = ScoreMallConfirm
function ScoreMallConfirm:create(params,tbl,needConfirm)
    local ret = ScoreMallConfirm.new()
    ret.changeTitle = self.changeTitle
    ret.onEnter = self.onEnter
    ret.onExit = self.onExit
    ret.onUseClick = self.onUseClick
    ret.onTouchEnded = self.onTouchEnded
	ret.m_storeData = tbl
	ret.m_needConfirm = needConfirm
    -- Drequire("game.CommonPopup.StoreBuyConfirmDialogForLua_ui"):create(ret, 1)
    utils.getExtendClass( "Template_ui" ):create(ret,"ScoreMallConfirm.ccbi",1,nil,true,
    {"onCloseButtonClick", "onUseClick", "onClickCancel", "onAddClick", "onSubClick"})
    if ret:initView(params) == false then
        return nil
    end
    return ret
end

function ScoreMallConfirm:initView(params)
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_cancelBtn, getLang('168035'))
    superClass.initView(self, params)
    return true
end

function ScoreMallConfirm:onClickCancel()
    PopupViewController:call("removePopupView", self)
end

function ScoreMallConfirm:onCloseButtonClick()
    PopupViewController:call("removePopupView", self)
end

return ScoreMallConfirm