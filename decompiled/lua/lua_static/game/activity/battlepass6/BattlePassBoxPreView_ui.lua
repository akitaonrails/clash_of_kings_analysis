----------------------------
-- Author: Elex
-- Date: 2019-08-28 Wednesday
----------------------------

--#pre
local Drequire = Drequire
local Dprint = Dprint

local CustomUtility = Drequire("Editor.CustomUtility")
local ButtonSmoker = Drequire("Editor.ButtonSmoker")
local TableViewSmoker = Drequire("Editor.TableViewSmoker")
local LabelSmoker = Drequire("Editor.LabelSmoker")
local MarqueeSmoker = Drequire("Editor.MarqueeSmoker")
local NodeSmoker = Drequire("Editor.NodeSmoker")
local ParticleSmoker = Drequire("Editor.ParticleSmoker")
local GroupSmoker = Drequire("Editor.GroupSmoker")

--#class
local BattlePassBoxPreView_ui = class("BattlePassBoxPreView_ui")

--#ui propertys


--#function
function BattlePassBoxPreView_ui:create(owner, viewType, paramTable)
	local ret = BattlePassBoxPreView_ui.new()
	CustomUtility:LoadUi("BattlePassBoxPreView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function BattlePassBoxPreView_ui:initLang()
	LabelSmoker:setText(self.m_labelTitle, "138572")
end

function BattlePassBoxPreView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function BattlePassBoxPreView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function BattlePassBoxPreView_ui:onClickBtnClose(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnClose", pSender, event)
end

function BattlePassBoxPreView_ui:initTableView()
	TableViewSmoker:createView(self, "m_tableView", "game.activity.battlepass6.BattlePassBoxPreCell", 1, 5, "BattlePassBoxPreCell")
end

function BattlePassBoxPreView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return BattlePassBoxPreView_ui

