--[[ 
    流亡者之塔-已召回士兵列表
 ]]
local ReviveViewHistorySoldiers = class("ReviveViewHistorySoldiers",
    function()
        return PopupBaseView:create()
    end)
ReviveViewHistorySoldiers.__index = ReviveViewHistorySoldiers
local ReviveController = require("game.revive2.ReviveController").getInstance()

function ReviveViewHistorySoldiers:create(param)
    local view = ReviveViewHistorySoldiers.new()
    Drequire("game.revive2.ReviveViewHistorySoldiers_ui"):create(view, 0)
    if view:initView(param) then
        return view
    end
    return nil
end

function ReviveViewHistorySoldiers:initView(param)
    CCLoadSprite:call("doResourceByCommonIndex", 204, true)
    self:setTitleName(getLang("550056", '0'))   --550056=召回历史
    self.ui.m_labelEmpty:setVisible(false)

    ReviveController:reqHistory()
    return true
end

function ReviveViewHistorySoldiers:refresh(dict)
    if dict then
        local _data = dictToLuaTable(dict)
        -- dump(_data, "ReviveViewHistorySoldiers:refresh")
        if _data and _data.list then
            self.ui:setTableViewDataSource('m_tableView', _data.list)
            self.ui.m_labelEmpty:setVisible(#_data.list < 1)
        else
            self.ui.m_labelEmpty:setVisible(true)
        end
    end
end

function ReviveViewHistorySoldiers:onEnter()
    registerScriptObserver(self, self.refresh, "ReviveViewHistorySoldiers:refresh")
end

function ReviveViewHistorySoldiers:onExit()
    unregisterScriptObserver(self, "ReviveViewHistorySoldiers:refresh")
end

return ReviveViewHistorySoldiers