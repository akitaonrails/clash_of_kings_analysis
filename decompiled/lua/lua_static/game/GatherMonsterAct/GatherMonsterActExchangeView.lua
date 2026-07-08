-- 集结打怪 - 兑换界面
local GatherMonsterActExchangeView = class("GatherMonsterActExchangeView", function()
    return PopupBaseView:create()
end)
local GatherMonsterActController = require("game.GatherMonsterAct.GatherMonsterActController").getInstance()


function GatherMonsterActExchangeView:create()
    local view = GatherMonsterActExchangeView.new()
    Drequire("game.GatherMonsterAct.GatherMonsterActExchangeView_ui"):create(view, 0)
    if view:initView() then
        return view
    end
    return view
end

function GatherMonsterActExchangeView:onEnter()
    registerScriptObserver(self, self.refreshView, "GatherMonsterActExchangeView_refresh")
end

function GatherMonsterActExchangeView:onExit()
    unregisterScriptObserver(self, "GatherMonsterActExchangeView_refresh")
end

function GatherMonsterActExchangeView:initView()
    self:refreshView()
    return true
end

function GatherMonsterActExchangeView:onCloseButtonClick()
    self:closeSelf()
    SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
end

function GatherMonsterActExchangeView:refreshView()
    if not self.m_tableData then
        self.m_tableData = self:parseExchangeData()
    end
    self.ui:setTableViewDataSource("m_tableView", self.m_tableData)
end

function GatherMonsterActExchangeView:parseExchangeData()
    local tableData = {}
    local exchangeMap = GatherMonsterActController:getExchangeMap()

    for itemId, count in pairs(exchangeMap) do
        if tonumber(itemId) and tonumber(count) then
            table.insert(tableData, {
                itemId = tonumber(itemId) or 0,
                count = tonumber(count) or 0,
            })
        end
    end

    table.sort(tableData, function(a, b)
        return (a.itemId or 0) < (b.itemId or 0)
    end)

    return tableData
end


return GatherMonsterActExchangeView
