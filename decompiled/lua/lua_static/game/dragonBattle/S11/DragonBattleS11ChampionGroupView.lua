-- s11冠军场小组详情页
local DragonBattleS11ChampionGroupView = class("DragonBattleS11ChampionGroupView",
	function()
		return PopupBaseView:create()
	end
)
DragonBattleS11ChampionGroupView.__index = DragonBattleS11ChampionGroupView

function DragonBattleS11ChampionGroupView:create(group, data)
	local view = DragonBattleS11ChampionGroupView.new()
	Drequire("game.dragonBattle.S11.DragonBattleS11ChampionGroupView_ui"):create(view, 0)
	if view:initView(group, data) then
		return view
	else
		return nil
	end
end

function DragonBattleS11ChampionGroupView:initView(group, data)
	CCLoadSprite:call("loadDynamicResourceByName", "DragonBattleS11_face")
	CCLoadSprite:call("loadDynamicResourceByName", "DragonBattleS11_face2")
	if not group or not data then return nil end
	self.dbs8Ctrl = require("game.dragonBattle.S8.DragonBattleS8Controller").getInstance()

	self.ui["m_labelTitle"]:setString(getLang("52045322", self.dbs8Ctrl:getGroupStrByIndex(group)))
	local tData = {}
	for index = 1, #data do
		if table.isNilOrEmpty(data[index].alliance) == false then
			tData[index] = data[index]
		end
	end
	self.ui:setTableViewDataSource("m_listTableView", tData)
	return true
end

function DragonBattleS11ChampionGroupView:onClickBtnBack()
	self:call("closeSelf")
end

return DragonBattleS11ChampionGroupView
