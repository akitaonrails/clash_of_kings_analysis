----------------------------
-- Author: Elex
-- Date: 2019-12-25 Wednesday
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
local FightDeathListView_ui = class("FightDeathListView_ui")

--#ui propertys


--#function
function FightDeathListView_ui:create(owner, viewType, paramTable)
	local ret = FightDeathListView_ui.new()
	CustomUtility:LoadUi("FightDeathListView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function FightDeathListView_ui:initLang()
	LabelSmoker:setText(self.m_labelTitle, "9900237")
	LabelSmoker:setText(self.m_labelEmpty, "138130")
	LabelSmoker:setText(self.m_labelTab1, "9900233")
	LabelSmoker:setText(self.m_labelTab2, "9900234")
	LabelSmoker:setText(self.m_labelTab3, "9900235")
end

function FightDeathListView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function FightDeathListView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function FightDeathListView_ui:onClickBtnClose(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnClose", pSender, event)
end

function FightDeathListView_ui:onClickBtnTab1(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnTab1", pSender, event)
end

function FightDeathListView_ui:onClickBtnTab2(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnTab2", pSender, event)
end

function FightDeathListView_ui:onClickBtnTab3(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnTab3", pSender, event)
end

function FightDeathListView_ui:initTableView()
	TableViewSmoker:createView(self, "m_tableView", "game.fightDeath.FightDeathListCell", 1, 5, "FightDeathListCell")
end

function FightDeathListView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return FightDeathListView_ui

