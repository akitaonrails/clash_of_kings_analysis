----------------------------
-- Author: Elex
-- Date: 2019-04-10 Wednesday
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
local ReviveViewHistorySoldiersCell_ui = class("ReviveViewHistorySoldiersCell_ui")

--#ui propertys


--#function
function ReviveViewHistorySoldiersCell_ui:create(owner, viewType, paramTable)
	local ret = ReviveViewHistorySoldiersCell_ui.new()
	CustomUtility:LoadUi("ReviveViewHistorySoldiersCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function ReviveViewHistorySoldiersCell_ui:initLang()
end

function ReviveViewHistorySoldiersCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function ReviveViewHistorySoldiersCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return ReviveViewHistorySoldiersCell_ui

