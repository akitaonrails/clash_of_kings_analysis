----------------------------
-- Author: Elex
-- Date: 2025-07-16 Wednesday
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
local StarrySkyAttributeCell_ui = class("StarrySkyAttributeCell_ui")

--#ui propertys


--#function
function StarrySkyAttributeCell_ui:create(owner, viewType, paramTable)
	local ret = StarrySkyAttributeCell_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:DoRes(8, true)
	CustomUtility:LoadUi("NightCityStarrySkyAttributeCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function StarrySkyAttributeCell_ui:initLang()
end

function StarrySkyAttributeCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function StarrySkyAttributeCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function StarrySkyAttributeCell_ui:onLevelUpClicked(pSender, event)
	ButtonSmoker:forwardFunction(self, "onLevelUpClicked", pSender, event)
end

function StarrySkyAttributeCell_ui:onAddItemClicked(pSender, event)
	ButtonSmoker:forwardFunction(self, "onAddItemClicked", pSender, event)
end

return StarrySkyAttributeCell_ui

