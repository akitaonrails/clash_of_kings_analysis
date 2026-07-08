----------------------------
-- Author: Elex
-- Date: 2018-12-26 Wednesday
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
local CampIconCell_ui = class("CampIconCell_ui")

--#ui propertys


--#function
function CampIconCell_ui:create(owner, viewType, paramTable)
	local ret = CampIconCell_ui.new()
	CustomUtility:LoadUi("CampIconCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function CampIconCell_ui:initLang()
end

function CampIconCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function CampIconCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return CampIconCell_ui

