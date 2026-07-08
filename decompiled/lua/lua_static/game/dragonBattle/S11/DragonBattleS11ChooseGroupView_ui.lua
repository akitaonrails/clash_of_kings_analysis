----------------------------
-- Author: Elex
-- Date: 2023-10-18 Wednesday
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
local DragonBattleS11ChooseGroupView_ui = class("DragonBattleS11ChooseGroupView_ui")

--#ui propertys


--#function
function DragonBattleS11ChooseGroupView_ui:create(owner, viewType, paramTable)
	local ret = DragonBattleS11ChooseGroupView_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("DragonBattleS11ChooseGroupView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function DragonBattleS11ChooseGroupView_ui:initLang()
	LabelSmoker:setText(self.m_titleLabel1, "52525533")
	LabelSmoker:setText(self.m_titleLabel2, "52525534")
	ButtonSmoker:setText(self.m_btnConfirm, "101274")
end

function DragonBattleS11ChooseGroupView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function DragonBattleS11ChooseGroupView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function DragonBattleS11ChooseGroupView_ui:onClickConfirm(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickConfirm", pSender, event)
end

function DragonBattleS11ChooseGroupView_ui:onCloseButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCloseButtonClick", pSender, event)
end

function DragonBattleS11ChooseGroupView_ui:initTableView()
	TableViewSmoker:createView(self, "m_listTableView", "game.dragonBattle.S11.DragonBattleS11ChooseGroupCell", 1, 4, "DragonBattleS11ChooseGroupCell")
end

function DragonBattleS11ChooseGroupView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return DragonBattleS11ChooseGroupView_ui

