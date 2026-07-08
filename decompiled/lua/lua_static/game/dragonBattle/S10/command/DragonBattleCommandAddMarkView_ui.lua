----------------------------
-- Author: Elex
-- Date: 2022-11-18 Friday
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
local DragonBattleCommandAddMarkView_ui = class("DragonBattleCommandAddMarkView_ui")

--#ui propertys


--#function
function DragonBattleCommandAddMarkView_ui:create(owner, viewType, paramTable)
	local ret = DragonBattleCommandAddMarkView_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("DragonBattleCommandAddMarkView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function DragonBattleCommandAddMarkView_ui:initLang()
	LabelSmoker:setText(self.m_titleLabel1, "52525395")
	LabelSmoker:setText(self.m_lblBuildName, "52525396")
	LabelSmoker:setText(self.m_lblTitle1, "52525396")
	LabelSmoker:setText(self.m_lblTitle2, "52525399")
	LabelSmoker:setText(self.m_lblTitle3, "52525401")
	ButtonSmoker:setText(self.m_btnConfirm, "101274")
end

function DragonBattleCommandAddMarkView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function DragonBattleCommandAddMarkView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function DragonBattleCommandAddMarkView_ui:onCloseButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCloseButtonClick", pSender, event)
end

function DragonBattleCommandAddMarkView_ui:onClickConfirm(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickConfirm", pSender, event)
end

function DragonBattleCommandAddMarkView_ui:onClickTimeBlock(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickTimeBlock", pSender, event)
end

function DragonBattleCommandAddMarkView_ui:onClickCancel(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickCancel", pSender, event)
end

function DragonBattleCommandAddMarkView_ui:initTableView()
	TableViewSmoker:createView(self, "m_listTableView", "game.dragonBattle.S10.command.DragonBattleTeamChooseNode", 0, 5, "DragonBattleTeamChooseNode")
end

function DragonBattleCommandAddMarkView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return DragonBattleCommandAddMarkView_ui

