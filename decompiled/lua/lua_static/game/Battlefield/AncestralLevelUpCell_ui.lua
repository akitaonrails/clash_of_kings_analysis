----------------------------
-- Author: Elex
-- Date: 2021-05-13 Thursday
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
local AncestralLevelUpCell_ui = class("AncestralLevelUpCell_ui")

--#ui propertys


--#function
function AncestralLevelUpCell_ui:create(owner, viewType, paramTable)
	local ret = AncestralLevelUpCell_ui.new()
	CustomUtility:LoadUi("AncestralLevelUpCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function AncestralLevelUpCell_ui:initLang()
end

function AncestralLevelUpCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function AncestralLevelUpCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return AncestralLevelUpCell_ui

