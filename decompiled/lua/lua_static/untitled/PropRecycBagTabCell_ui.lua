----------------------------
-- Author: Elex
-- Date: 2025-06-03 Tuesday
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
local PropRecycBagTabCell_ui = class("PropRecycBagTabCell_ui")

--#ui propertys


--#function
function PropRecycBagTabCell_ui:create(owner, viewType, paramTable)
	local ret = PropRecycBagTabCell_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:LoadUi("PropRecycBagTabCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function PropRecycBagTabCell_ui:initLang()
end

function PropRecycBagTabCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function PropRecycBagTabCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function PropRecycBagTabCell_ui:onClickBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtn", pSender, event)
end

function PropRecycBagTabCell_ui:onSwitchClicked(pSender, event)
	ButtonSmoker:forwardFunction(self, "onSwitchClicked", pSender, event)
end

return PropRecycBagTabCell_ui

