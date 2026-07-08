----------------------------
-- Author: Elex
-- Date: 2026-04-14 Tuesday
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
local SBFNewBuildCell_ui = class("SBFNewBuildCell_ui")

--#ui propertys


--#function
function SBFNewBuildCell_ui:create(owner, viewType, paramTable)
	local ret = SBFNewBuildCell_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("SBFNewBuildCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function SBFNewBuildCell_ui:initLang()
end

function SBFNewBuildCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function SBFNewBuildCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function SBFNewBuildCell_ui:onUpLevelClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onUpLevelClick", pSender, event)
end

function SBFNewBuildCell_ui:onReActivity(pSender, event)
	ButtonSmoker:forwardFunction(self, "onReActivity", pSender, event)
end

return SBFNewBuildCell_ui

