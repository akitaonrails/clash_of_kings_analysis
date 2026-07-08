----------------------------
-- Author: Elex
-- Date: 2024-02-23 Friday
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
local DragonBattleS11DrawCell_ui = class("DragonBattleS11DrawCell_ui")

--#ui propertys


--#function
function DragonBattleS11DrawCell_ui:create(owner, viewType, paramTable)
	local ret = DragonBattleS11DrawCell_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("DragonBattleS11DrawCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function DragonBattleS11DrawCell_ui:initLang()
end

function DragonBattleS11DrawCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function DragonBattleS11DrawCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function DragonBattleS11DrawCell_ui:onClickChooseBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickChooseBtn", pSender, event)
end

function DragonBattleS11DrawCell_ui:onClickChooseBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickChooseBtn", pSender, event)
end

function DragonBattleS11DrawCell_ui:onClickChooseBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickChooseBtn", pSender, event)
end

function DragonBattleS11DrawCell_ui:onClickChooseBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickChooseBtn", pSender, event)
end

return DragonBattleS11DrawCell_ui

