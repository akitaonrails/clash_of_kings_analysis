----------------------------
-- Author: Elex
-- Date: 2026-02-11 Wednesday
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
local AllianceHelpViewCell_ui = class("AllianceHelpViewCell_ui")

--#ui propertys


--#function
function AllianceHelpViewCell_ui:create(owner, viewType, paramTable)
	local ret = AllianceHelpViewCell_ui.new()
	CustomUtility:LoadUi("AllianceHelpCellNew.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function AllianceHelpViewCell_ui:initLang()
end

function AllianceHelpViewCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function AllianceHelpViewCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return AllianceHelpViewCell_ui

