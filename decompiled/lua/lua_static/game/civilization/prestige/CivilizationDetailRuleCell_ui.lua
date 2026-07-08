----------------------------
-- Author: Elex
-- Date: 2018-03-29 Thursday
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
local CivilizationDetailRuleCell_ui = class("CivilizationDetailRuleCell_ui")

--#ui propertys


--#function
function CivilizationDetailRuleCell_ui:create(owner, viewType)
	local ret = CivilizationDetailRuleCell_ui.new()
	CustomUtility:LoadUi("CivilizationDetailRuleCell.ccbi", ret, owner, false, viewType, viewSize, params)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function CivilizationDetailRuleCell_ui:initLang()
end

function CivilizationDetailRuleCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function CivilizationDetailRuleCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return CivilizationDetailRuleCell_ui

