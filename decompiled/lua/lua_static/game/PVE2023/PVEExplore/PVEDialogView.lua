--pve探索结果dialog

local PVEDialogView = class("PVEDialogView",
    function ( )
        return PopupBaseView:create()
    end)

function PVEDialogView:create(data)
    local view = PVEDialogView.new()
    utils.getExtendClass( "Template_ui" ):create(view,"PVEDialogView.ccbi",0,nil,true,{"onClickBtnOK"})
    if view:initView(data) then
        return view
    end
end

function PVEDialogView:initView(data)
    self.ctrl = require("game.PVE2023.PVEExplore.PVEExploreCtl")
    local eventConfig = self.ctrl:getEventConfig(data.eventId)
    self.ui.m_lb1:setString(getLang(eventConfig.result_dialog))
    self.ui.m_lbTitle:setString(getLang(eventConfig.name))
    --描述
    self.ui.m_lbDesc:setString(getLang(eventConfig.description,data.configId))
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_btn1,getLang("9400630"))
    self.eventType = tonumber(data.eventType)
  

    return true
end
-- 领奖
function PVEDialogView:onClickBtnOK()
    local PVEMapConst = Drequire("game.PVE2023.PVEMapConst")
    if self.eventType  == PVEMapConst.EVENT_TYPE.TROOP then
        --士兵满了 不播动画
        local curToops = PVEDataCtl:getCurToops()
        local maxToops = PVEDataCtl:getMaxToops()
        if curToops == maxToops then
            CCCommonUtilsForLua:call("flyHint", "", "", getLang("52630539"))
        else
            local worldPt = self.ui.m_btn1:convertToWorldSpace(cc.p(0, 0))
            gNotifierCenter:trigger("PVE_HP_BAR_FLY_ACTION",worldPt)
        end
       
    end 
   
    self.ctrl:reqExploreFinish(1)
    PopupViewController:call("removePopupView", self)
end
function PVEDialogView:onEnter()
    CCCommonUtilsForLua:call("setHardExitEnabled", false)
end
function PVEDialogView:onExit()
    CCCommonUtilsForLua:call("setHardExitEnabled", true)
end
return PVEDialogView
