--[[
    BargainKingLogView
    砍价王-我的砍价记录
]]

local BargainKingLogView = class("BargainKingLogView", PopupBaseView)

function BargainKingLogView:create()
    local view = BargainKingLogView.new()
    Drequire("game.FestivalActivities.BargainKing.BargainKingLogView_ui"):create(view)
    if view:initView() then
        return view
    end

    return nil
end

function BargainKingLogView:initView()
    self.m_control = require("game.FestivalActivities.BargainKing.BargainKingController").getInstance()
    self.m_control:sendGetLogCmd()
    return true
end

function BargainKingLogView:onEnter()
    registerScriptObserver(self, self.updateView, "BargainKingLogView:updateView")
end

function BargainKingLogView:onExit()
    unregisterScriptObserver(self, "BargainKingLogView:updateView")
end


function BargainKingLogView:updateView(paramsDict)
    local tempParams = dictToLuaTable(paramsDict)
    self.m_info = tempParams.params

    --[[
        bargainLogs Array  砍价记录
            name            String  被砍摊位摊主姓名
            bargain         int     砍价
            bargainTime     long    砍价时间
            isBargainKing   boolean 是否是砍价王 true false
    ]]
    local recordData = {}
    for index, value in ipairs(self.m_info.bargainLogs or {}) do
        value.type = "log"
        if value.isBargainKing == "1" then
            table.insert(recordData, 1, value)
        else
            table.insert(recordData, value)
        end
    end
    self.ui:setTableViewDataSource("m_tableView", recordData)
    -- self.ui:setTableViewDataSource("m_tableView", {})
end

function BargainKingLogView:onCloseButtonClick()
    PopupViewController:call("removePopupView", self)
end

return BargainKingLogView
