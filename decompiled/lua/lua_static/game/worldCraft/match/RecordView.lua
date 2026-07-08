local RecordView = class("RecordView", PopupBaseView)

function RecordView:create()
    local node = RecordView.new()
    Drequire("game.worldCraft.match.RecordView_ui"):create(node, 1)
    if node:initNode() then return node end
end

function RecordView:ctor()
    self.ctrl = require("game.worldCraft.match.MatchController").getInstance()
end

function RecordView:initNode()
    registerTouchHandler(self)
    self.ctrl:reqTeamRecord()

    return true
end

function RecordView:refreshNode(param)
    local data = dictToLuaTable(param)
    if data.records and table.getn(data.records) > 0 then
        self.ui:setTableViewDataSource("m_listView", records)
    else
        self.ui.m_noDataText:setString(getLang("138130"))
    end
end

function RecordView:onEnter()
    registerScriptObserver(self, self.refreshNode, "msg.craft.teamRecord")
end

function RecordView:onExit()
    unregisterScriptObserver(self, "msg.craft.teamRecord")
end

function RecordView:onTouchBegan(x, y)
    if not isTouchInside(self.ui.m_bg, x, y) then
        self.touchPoint = ccp(x, y)
        return true
    end

    return false
end

function RecordView:onTouchEnded(x, y)
    if ccpDistance(self.touchPoint, ccp(x, y)) > 10 then return end

    self:call("closeSelf")
end

return RecordView
