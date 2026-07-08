----------------------------
-- Author: Elex
-- Date: 2024-06-20 Thursday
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
local SBFCampRecordCell_ui = class("SBFCampRecordCell_ui")

--#ui propertys


--#function
function SBFCampRecordCell_ui:create(owner, viewType, paramTable)
	local ret = SBFCampRecordCell_ui.new()
	CustomUtility:LoadUi("SBFCampRecordCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function SBFCampRecordCell_ui:initLang()
end

function SBFCampRecordCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function SBFCampRecordCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return SBFCampRecordCell_ui

