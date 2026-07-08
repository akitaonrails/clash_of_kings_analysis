--[[ 
    领主死斗：投票记录界面
    2020-3-16   Awen
 ]]
local FightDeathVoteListView = class("FightDeathVoteListView", function() return PopupBaseView:create() end)
local FightDeathController = require("game.fightDeath.FightDeathController").getInstance()

function FightDeathVoteListView.create(uuid)
    local view = FightDeathVoteListView.new()
    Drequire("game.fightDeath.FightDeathVoteListView_ui"):create(view, 0)
    if view:initView(uuid) == false then
        return nil
    end
    return view
end

function FightDeathVoteListView:initView(uuid)
    registerTouchHandler(self)

    require("game.fightDeath.FightDeathController").getInstance():reqSupportList(uuid)
    return true
end

function FightDeathVoteListView:refresh(dict)
    local data = dictToLuaTable(dict)
    if data and data.supportList then
        self.ui:setTableViewDataSource("m_tableView", data.supportList)
    end
end

function FightDeathVoteListView:onEnter()
    registerScriptObserver(self, self.refresh, "FightDeathVoteListView:refresh")
end

function FightDeathVoteListView:onExit()
    unregisterScriptObserver(self, "FightDeathVoteListView:refresh")
end

function FightDeathVoteListView:onClickBtnOk()
    self:closeSelf()
end

-------------------------------------------------------------- 
function FightDeathVoteListView:onTouchBegan(x, y)
    if not isTouchInsideVis(self.ui.m_sprBg, x, y) then
        return true
    end
    return false
end

function FightDeathVoteListView:onTouchMoved(x, y)
end

function FightDeathVoteListView:onTouchEnded(x, y)
    if not isTouchInsideVis(self.ui.m_sprBg, x, y) then
        self:onClickBtnOk()
    end
end

return FightDeathVoteListView