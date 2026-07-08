--[[ 
    荣耀之路主界面
 ]]
local HonorRoadMainView = class("HonorRoadMainView",function ()
    return PopupBaseView:create()
end)

function HonorRoadMainView:create()
    local view = HonorRoadMainView.new()
    Drequire("game.activity.HonorRoad.HonorRoadMainView_ui"):create(view, 0)
    if view:initView() then
        return view
    end
end

function HonorRoadMainView:initView()
    local view = Drequire("game.activity.HonorRoad.HonorRoadMainLayer"):create()
    self:addChild(view)
    return true
end

function HonorRoadMainView:onEnter()
    UIComponent:call("showPopupView", 1)
    self.ui.m_titleTxt:setString(getLang("571019"))    --571019=荣耀之路
end

return HonorRoadMainView