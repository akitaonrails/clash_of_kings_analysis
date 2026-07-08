local RamadanMakePilafChooseView =
    class(
    "RamadanMakePilafChooseView",
    function()
        return PopupBaseView:create()
    end
)

RamadanMakePilafChooseView.__index = RamadanMakePilafChooseView
local MakeController = require("game.FestivalActivities.FestivalActivitiesMakexxxController").getInstance()

function RamadanMakePilafChooseView:create(actId, senderUid, senderName)
    local view = RamadanMakePilafChooseView.new()
    Drequire("game.activity.RamadanActivity.RamadanMakePilafChooseView_ui"):create(view, 0)
    if view:initView(actId, senderUid, senderName) then
        return view
    end
end

function RamadanMakePilafChooseView:initView(actId, senderUid, senderName)
    self.actId = actId
    self.senderUid = senderUid
    self.senderName = senderName
    local data = MakeController:getData(actId)
    local tblData = data.tblChooseCakes
    for k, v in pairs(tblData) do
        for _k, _v in pairs(v) do
            _v.senderUid = self.senderUid
            _v.senderName = self.senderName
        end
    end
    self.ui.m_labelNoCakeTip:setVisible(#tblData<=0)
    self.ui:setTableViewDataSource("m_tableListView", tblData)
    return true
end

function RamadanMakePilafChooseView:onCloseButtonClick()
    self:call("closeSelf")
end

return RamadanMakePilafChooseView
