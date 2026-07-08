--[[ 
    kpi整合界面 通用弹窗
 ]]

local kpiCenterPopupView = class("kpiCenterPopupView",
    function()
        return PopupBaseView:create()
    end
)

kpiCenterPopupView.__index = kpiCenterPopupView
function kpiCenterPopupView:create()
    local view = kpiCenterPopupView.new()
    CCLoadSprite:call("loadDynamicResourceByName", "ActivityPage_face")
    CCLoadSprite:call("loadDynamicResourceByName", "manual")

     Drequire("game.kpiCenter.kpiCenterPopupView_ui"):create(view, 0)
    if view:initView(height) then
        return view
    end
end

function kpiCenterPopupView:initView(height)
    -- if  height ~= 0 then
    --     self.ui.m_rootNode:setPositionY(height)
    --  end
    --GlobalDataCtr.setViewCokPaymentLayerOffestY(self.ui.m_rootNode,66)
    --ipad 适配
    if CCCommonUtilsForLua:call("isIosAndroidPad") then
        self:setHDPanelFlag(true)
        self.ui.nodeccb:setScale(2)
    end

    return true
end

function kpiCenterPopupView:onEnter()
end

function kpiCenterPopupView:onExit()
end

function kpiCenterPopupView:update(dt)
end

function kpiCenterPopupView:onTouchBegan(x, y)
    return false
end

function kpiCenterPopupView:onTouchMoved(x, y)

end

function kpiCenterPopupView:onTouchEnded(x, y)
end

function kpiCenterPopupView:onCloseBtnClick()
    SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
    PopupViewController:call("removeLastPopupView")
end

return kpiCenterPopupView



