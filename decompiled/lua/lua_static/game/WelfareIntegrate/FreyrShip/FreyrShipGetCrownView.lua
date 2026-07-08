--[[
    FreyrShipGetCrownView
    神器活动 - 获得弗雷的神船界面
]]

local FreyrShipGetCrownView = class("FreyrShipGetCrownView", PopupBaseView)

function FreyrShipGetCrownView:create()
    local view = FreyrShipGetCrownView.new()
    Drequire("game.WelfareIntegrate.FreyrShip.FreyrShipGetCrownView_ui"):create(view, 0)
    if view:initView() then
        return view
    end
    return false
end

function FreyrShipGetCrownView:initView(viewSize)

    return true
end

function FreyrShipGetCrownView:onEnter()

end

function FreyrShipGetCrownView:onClickGotoBtn()
    PopupViewController:call("removeAllPopupView")
    local view = Drequire("game.crown.CrownTopView"):create()
    PopupViewController:addPopupInView(view)
end

function FreyrShipGetCrownView:onExit()

end


return FreyrShipGetCrownView