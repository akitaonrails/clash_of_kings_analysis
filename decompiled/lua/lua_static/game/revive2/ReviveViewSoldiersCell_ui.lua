----------------------------
-- Author: Elex
-- Date: 2019-04-11 Thursday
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
local ReviveViewSoldiersCell_ui = class("ReviveViewSoldiersCell_ui")

--#ui propertys


--#function
function ReviveViewSoldiersCell_ui:create(owner, viewType, paramTable)
	local ret = ReviveViewSoldiersCell_ui.new()
	CustomUtility:LoadUi("ReviveViewSoldiersCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function ReviveViewSoldiersCell_ui:initLang()
end

function ReviveViewSoldiersCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function ReviveViewSoldiersCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return ReviveViewSoldiersCell_ui

