----------------------------
-- Author: Elex
-- Date: 2023-01-16 Monday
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
local DragonBattleCommandDataView_ui = class("DragonBattleCommandDataView_ui")

--#ui propertys


--#function
function DragonBattleCommandDataView_ui:create(owner, viewType, paramTable)
	local ret = DragonBattleCommandDataView_ui.new()
	CustomUtility:DoRes(516, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("DragonBattleCommandDataView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function DragonBattleCommandDataView_ui:initLang()
	LabelSmoker:setText(self.m_lbl1, "52525386")
	LabelSmoker:setText(self.m_lbl2, "52525370")
	LabelSmoker:setText(self.m_lbl3, "52525372")
	LabelSmoker:setText(self.m_lbl4, "52525387")
	LabelSmoker:setText(self.m_lbl5, "52525388")
	LabelSmoker:setText(self.m_lbl6, "52525389")
	LabelSmoker:setText(self.m_lbl7, "52525390")
	LabelSmoker:setText(self.m_lbl8, "52525391")
	LabelSmoker:setText(self.m_lbl9, "52525392")
	LabelSmoker:setText(self.m_lbl10, "52525389")
	LabelSmoker:setText(self.m_lbl11, "52525393")
	LabelSmoker:setText(self.m_lbl12, "52525394")
	LabelSmoker:setText(self.m_lbl13, "52525389")
	LabelSmoker:setText(self.m_lbl14, "52525393")
	LabelSmoker:setText(self.m_lblFaction, "140064")
	ButtonSmoker:setText(self.m_btnCell1, "140063")
	ButtonSmoker:setText(self.m_btnCell2, "140064")
end

function DragonBattleCommandDataView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function DragonBattleCommandDataView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function DragonBattleCommandDataView_ui:onClickBtnTab(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnTab", pSender, event)
end

function DragonBattleCommandDataView_ui:onClickBtnTab(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnTab", pSender, event)
end

function DragonBattleCommandDataView_ui:onClickBtnTab(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnTab", pSender, event)
end

function DragonBattleCommandDataView_ui:onClickBtnTab(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnTab", pSender, event)
end

function DragonBattleCommandDataView_ui:onClickBtnTab(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnTab", pSender, event)
end

function DragonBattleCommandDataView_ui:onClickOB(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickOB", pSender, event)
end

function DragonBattleCommandDataView_ui:onClickCell1(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickCell1", pSender, event)
end

function DragonBattleCommandDataView_ui:onClickCell2(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickCell2", pSender, event)
end

function DragonBattleCommandDataView_ui:onCloseButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCloseButtonClick", pSender, event)
end

function DragonBattleCommandDataView_ui:initTableView()
	TableViewSmoker:createView(self, "m_listTableView", "game.dragonBattle.S10.command.DragonBattleCommandDataCell", 1, 5, "DragonBattleCommandDataCell")
end

function DragonBattleCommandDataView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return DragonBattleCommandDataView_ui

