-- s11对战列表
local DragonBattleS11FightListView = class("DragonBattleS11FightListView",
    function()
        return PopupBaseView:create()
    end
)
DragonBattleS11FightListView.__index = DragonBattleS11FightListView

function DragonBattleS11FightListView:create(param)
	local view = DragonBattleS11FightListView.new()
	Drequire("game.dragonBattle.S11.DragonBattleS11FightListView_ui"):create(view, 0)
	if view:initView(param) == false then
		return nil
	end
  	return view
end

function DragonBattleS11FightListView:initView(param)
	CCLoadSprite:doResourceByCommonIndex(205, true)
	self.dbs11Ctrl = require("game.dragonBattle.S11.DragonBattleS11Controller").getInstance()
	self.dbs11Ctrl:reqAllFightDetail()
	return true
end

function DragonBattleS11FightListView:onClickBtnBack()
	self:call("closeSelf")
end

function DragonBattleS11FightListView:onEnter()
	registerScriptObserver(self, self.getAllFightDetailBack, "MsgDragonBattleAllFightDetailBack")
end

function DragonBattleS11FightListView:onExit()
	unregisterScriptObserver(self, "MsgDragonBattleAllFightDetailBack")
end

function DragonBattleS11FightListView:getAllFightDetailBack(dict)
	local tbl = dictToLuaTable(dict)
	if table.isNilOrEmpty(tbl) then 
		return
	end
	local listData = tbl.list
	self.ui.m_lbTip:setVisible(table.isNilOrEmpty(listData))
	if table.isNilOrEmpty(tbl.list) then 
		return
	end

	local function sort(a, b)
        return atoi(a.fightTime) > atoi(b.fightTime)
    end
    table.sort(listData, sort)

	self.ui:setTableViewDataSource("m_listTableView", listData)
end

return DragonBattleS11FightListView