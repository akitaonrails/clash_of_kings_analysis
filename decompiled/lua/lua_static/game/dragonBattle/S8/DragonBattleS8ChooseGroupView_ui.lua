----------------------------
-- Author: Elex
-- Date: 2020-09-18 Friday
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
local DragonBattleS8ChooseGroupView_ui = class("DragonBattleS8ChooseGroupView_ui")

--#ui propertys


--#function
function DragonBattleS8ChooseGroupView_ui:create(owner, viewType, paramTable)
	local ret = DragonBattleS8ChooseGroupView_ui.new()
	CustomUtility:LoadUi("DragonBattleS8ChooseGroupView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function DragonBattleS8ChooseGroupView_ui:initLang()
	LabelSmoker:setText(self.m_titleLabel1, "140274")
	LabelSmoker:setText(self.m_titleLabel2, "140361")
	ButtonSmoker:setText(self.m_btnConfirm, "101274")
end

function DragonBattleS8ChooseGroupView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function DragonBattleS8ChooseGroupView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function DragonBattleS8ChooseGroupView_ui:onCloseButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCloseButtonClick", pSender, event)
end

function DragonBattleS8ChooseGroupView_ui:onClickConfirm(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickConfirm", pSender, event)
end

function DragonBattleS8ChooseGroupView_ui:initTableView()
	TableViewSmoker:createView(self, "m_listTableView", "game.dragonBattle.S8.DragonBattleS8ChooseGroupCell", 1, 5, "DragonBattleS8ChooseGroupCell")
end

function DragonBattleS8ChooseGroupView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return DragonBattleS8ChooseGroupView_ui

