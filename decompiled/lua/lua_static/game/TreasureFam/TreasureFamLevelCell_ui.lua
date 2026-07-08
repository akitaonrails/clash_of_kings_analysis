----------------------------
-- Author: Elex
-- Date: 2018-04-11 Wednesday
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
local TreasureFamLevelCell_ui = class("TreasureFamLevelCell_ui")

--#ui propertys


--#function
function TreasureFamLevelCell_ui:create(owner, viewType)
	local ret = TreasureFamLevelCell_ui.new()
	CustomUtility:LoadUi("TreasureFamLevelCell.ccbi", ret, owner, false, viewType)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function TreasureFamLevelCell_ui:initLang()
end

function TreasureFamLevelCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function TreasureFamLevelCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return TreasureFamLevelCell_ui

