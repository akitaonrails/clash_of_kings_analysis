local HistoryView = class("HistoryView", PopupBaseView)

function HistoryView:create(pointId, externData)
    local view = HistoryView.new(pointId, externData)
    Drequire("game.worldCraft.duel.HistoryView_ui"):create(view, 1)
    if view:initView() then return view end
end

function HistoryView:ctor(pointId, externData)
    self.pointId = pointId
    self.externData = externData
    self.ctrl = require("game.worldCraft.battle.WorldCraftController").getInstance()
end

function HistoryView:initView()
    registerTouchHandler(self)
    self.ctrl:reqDuelHistory(self.pointId)
    self:showBase()
    self:showDuelEffect()
    return true
end

local function sort(r1, r2)
    return atoi(r2.time) < atoi(r1.time)
end

function HistoryView:showBase()
    local build = self.ctrl:getBuildConfig(self.pointId)
    if build then
        self.ui.m_nameText:setString(getLang(build.name))
        self.ui.m_descText:setString(getLang(build.desc))
    end
end

function HistoryView:showDuelEffect()
    local effect = self.ctrl:getDuelEffect(self.pointId, self.externData.win)
    if table.getn(effect) == 2 then
        replaceRichText(self.ui.m_duelText1, effect[1], 666, true, false)
        replaceRichText(self.ui.m_duelText2, effect[2], 888, true, false)
    end
end

function HistoryView:refreshView(param)
    local data = dictToLuaTable(param)
    dump(data.history, "HistoryView")
    if data.history and table.getn(data.history) > 0 then
        table.sort(data.history, sort)
        self.ui:setTableViewDataSource("m_listView", data.history)
    else
        self.ui.m_noDataText:setString(getLang("45000362"))
    end
end

function HistoryView:onEnter()
    registerScriptObserver(self, self.refreshView, "msg.craft.duelHistory")
end

function HistoryView:onExit()
    unregisterScriptObserver(self, "msg.craft.duelHistory")
end

function HistoryView:onTouchBegan(x, y)
    if not isTouchInside(self.ui.m_bg, x, y) then
        self.touchPoint = ccp(x, y)
        return true
    end
end

function HistoryView:onTouchEnded(x, y)
    if ccpDistance(self.touchPoint, ccp(x, y)) > 10 then return end

    self:call("closeSelf")
end

return HistoryView