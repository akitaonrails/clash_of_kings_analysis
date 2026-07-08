----------------------------
-- Author: Elex
-- Date: 2024-10-09 Wednesday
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
local SBFAngleCell_ui = class("SBFAngleCell_ui")

--#ui propertys


--#function
function SBFAngleCell_ui:create(owner, viewType, paramTable)
	local ret = SBFAngleCell_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:LoadUi("SBFAngleRankCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function SBFAngleCell_ui:initLang()
end

function SBFAngleCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function SBFAngleCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return SBFAngleCell_ui

