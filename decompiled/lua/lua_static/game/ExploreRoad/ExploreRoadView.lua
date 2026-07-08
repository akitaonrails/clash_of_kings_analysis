--[[
    ExploreRoadView
    开拓之路
]]

local ExploreRoadView = class("ExploreRoadView", PopupBaseView)

function ExploreRoadView:create()
    local view = ExploreRoadView.new()
    CCLoadSprite:call("loadDynamicResourceByName", "Common_517_face")
    Drequire("game.ExploreRoad.ExploreRoadView_ui"):create(view)
    if view:initView() then
        return view
    end

    return nil
end

function ExploreRoadView:initView()
    self.m_controller = require("game.ExploreRoad.ExploreRoadController").getInstance()
    self.ui:setTableViewDataSource("m_tableView", self.m_controller:getAllRoad())
    return true
end

function ExploreRoadView:refreshView()

end

function ExploreRoadView:onEnter()

end

function ExploreRoadView:onExit()

end

function ExploreRoadView:onClickClose()
    PopupViewController:call("removePopupView", self)
end

return ExploreRoadView