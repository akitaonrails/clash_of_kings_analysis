----------------------------
-- Author: Elex
-- Date: 2026-01-13 Tuesday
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
local SBFScienceUpLevelCell_ui = class("SBFScienceUpLevelCell_ui")

--#ui propertys


--#function
function SBFScienceUpLevelCell_ui:create(owner, viewType, paramTable)
	local ret = SBFScienceUpLevelCell_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:LoadUi("SBFScienceUpLevelCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function SBFScienceUpLevelCell_ui:initLang()
end

function SBFScienceUpLevelCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function SBFScienceUpLevelCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function SBFScienceUpLevelCell_ui:onUpLevelClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onUpLevelClick", pSender, event)
end

return SBFScienceUpLevelCell_ui

