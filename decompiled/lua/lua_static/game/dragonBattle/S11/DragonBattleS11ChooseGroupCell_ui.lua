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
local DragonBattleS11ChooseGroupCell_ui = class("DragonBattleS11ChooseGroupCell_ui")

--#ui propertys


--#function
function DragonBattleS11ChooseGroupCell_ui:create(owner, viewType, paramTable)
	local ret = DragonBattleS11ChooseGroupCell_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("DragonBattleS11ChooseGroupCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function DragonBattleS11ChooseGroupCell_ui:initLang()
end

function DragonBattleS11ChooseGroupCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function DragonBattleS11ChooseGroupCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function DragonBattleS11ChooseGroupCell_ui:onClickChooseBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickChooseBtn", pSender, event)
end

function DragonBattleS11ChooseGroupCell_ui:onClickChooseBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickChooseBtn", pSender, event)
end

function DragonBattleS11ChooseGroupCell_ui:onClickChooseBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickChooseBtn", pSender, event)
end

return DragonBattleS11ChooseGroupCell_ui

