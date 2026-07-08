-- 新海域阵营tableview
local DragonBattleTeamChooseTable = class("DragonBattleTeamChooseTable", function()
    return cc.Layer:create()
end)

function DragonBattleTeamChooseTable:create(params)
    local view = DragonBattleTeamChooseTable.new()
    Drequire("game.dragonBattle.S10.command.DragonBattleTeamChooseTable_ui"):create(view)
    view:initView(params)
    return view
end

function DragonBattleTeamChooseTable:initView(params)
    registerTouchHandler(self)
    self:setTouchEnabled(true)
    self:setSwallowsTouches(false)
    self.dbs10Ctrl = require("game.dragonBattle.S10.DragonBattleS10Controller").getInstance()
    
    local data = params.data or {}
    local size = cc.size(90*#data, 107)
    self.ui.m_tableView:setContentSize(size)
    self.ui.m_bg:setContentSize(size)
    self.ui.m_btnBlock:setContentSize(size)
	self.ui:setTableViewDataSource("m_tableView", data)
end

return DragonBattleTeamChooseTable