----------------------------
-- Author: Elex
-- Date: 2020-10-19 Monday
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
local TheHeavensExplorerExplainCell_ui = class("TheHeavensExplorerExplainCell_ui")

--#ui propertys


--#function
function TheHeavensExplorerExplainCell_ui:create(owner, viewType, paramTable)
	local ret = TheHeavensExplorerExplainCell_ui.new()
	CustomUtility:LoadUi("TheHeavensExplorerExplainCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function TheHeavensExplorerExplainCell_ui:initLang()
end

function TheHeavensExplorerExplainCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function TheHeavensExplorerExplainCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return TheHeavensExplorerExplainCell_ui

