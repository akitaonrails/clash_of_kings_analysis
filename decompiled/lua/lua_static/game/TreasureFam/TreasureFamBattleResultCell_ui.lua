----------------------------
-- Author: Elex
-- Date: 2018-04-19 Thursday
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
local TreasureFamBattleResultCell_ui = class("TreasureFamBattleResultCell_ui")

--#ui propertys


--#function
function TreasureFamBattleResultCell_ui:create(owner, viewType)
	local ret = TreasureFamBattleResultCell_ui.new()
	CustomUtility:LoadUi("TreasureFamBattleResultCell.ccbi", ret, owner, false, viewType)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function TreasureFamBattleResultCell_ui:initLang()
end

function TreasureFamBattleResultCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function TreasureFamBattleResultCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return TreasureFamBattleResultCell_ui

