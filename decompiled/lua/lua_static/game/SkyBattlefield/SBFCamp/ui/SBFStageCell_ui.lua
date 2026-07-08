----------------------------
-- Author: Elex
-- Date: 2024-05-30 Thursday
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
local SBFStageCell_ui = class("SBFStageCell_ui")

--#ui propertys


--#function
function SBFStageCell_ui:create(owner, viewType, paramTable)
	local ret = SBFStageCell_ui.new()
	CustomUtility:LoadUi("SBFStageCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function SBFStageCell_ui:initLang()
end

function SBFStageCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function SBFStageCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function SBFStageCell_ui:onHelpClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onHelpClick", pSender, event)
end

return SBFStageCell_ui

