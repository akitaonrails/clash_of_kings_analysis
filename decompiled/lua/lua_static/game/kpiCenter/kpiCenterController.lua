kpiCenterController = kpiCenterController or {}

kpiCenterIntegrateMonthCardController = require("game.kpiCenter.monthCard.kpiCenterIntegrateMonthCardController").new()  
kpiCenterController.layer = nil 
function kpiCenterController.showMainView(param)

    local view = Drequire("game.kpiCenter.kpiCenterMainView"):create(param)
    PopupViewController:addPopupInView(view)
end


function kpiCenterController.showTbale(param)
   
end

function kpiCenterController.showPopupView(actid)
    local view = Drequire("game.kpiCenter.kpiCenterPopupView"):create()
    local kpiCenterActivityPageCtrl = require("game.kpiCenter.ActivityPage.kpiCenterActivityPageController").getInstance()
    local layer, title = kpiCenterActivityPageCtrl:createPopupView(actid, view.ui.m_contentNode:getContentSize())
    if layer ~= nil then
        view.ui.m_contentNode:addChild(layer)
        PopupViewController:addPopupInView(view)

        if title ~= nil then
            view:setTitleName(title)
        end
    end
end

function kpiCenterController.isKPICenterOpen()
    return CCCommonUtilsForLua:isFunOpenByKey("KPICenter")
end

return kpiCenterController
