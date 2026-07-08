----------------------------
-- Author: Elex
-- Date: 2026-06-16 Tuesday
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
local SelectGiftChoiceCell_ui = class("SelectGiftChoiceCell_ui")

--#ui propertys


--#function
function SelectGiftChoiceCell_ui:create(owner, viewType, paramTable)
	local ret = SelectGiftChoiceCell_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:LoadUi("SelectGiftChoiceCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function SelectGiftChoiceCell_ui:initLang()
end

function SelectGiftChoiceCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function SelectGiftChoiceCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function SelectGiftChoiceCell_ui:onBtnClicked(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtnClicked", pSender, event)
end

return SelectGiftChoiceCell_ui

