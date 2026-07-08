----------------------------
-- Author: Elex
-- Date: 2023-07-14 Friday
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
local BeginnerAllianceFunCell_ui = class("BeginnerAllianceFunCell_ui")

--#ui propertys


--#function
function BeginnerAllianceFunCell_ui:create(owner, viewType, paramTable)
	local ret = BeginnerAllianceFunCell_ui.new()
	CustomUtility:LoadUi("BeginnerAllianceFunCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function BeginnerAllianceFunCell_ui:initLang()
end

function BeginnerAllianceFunCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function BeginnerAllianceFunCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return BeginnerAllianceFunCell_ui

