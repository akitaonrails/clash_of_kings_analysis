----------------------------
-- Author: Elex
-- Date: 2026-05-13 Wednesday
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
local GatherMonsterActBoxTipNodeCell_ui = class("GatherMonsterActBoxTipNodeCell_ui")

--#ui propertys


--#function
function GatherMonsterActBoxTipNodeCell_ui:create(owner, viewType, paramTable)
	local ret = GatherMonsterActBoxTipNodeCell_ui.new()
	CustomUtility:LoadUi("GatherMonsterActBoxTipNodeCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function GatherMonsterActBoxTipNodeCell_ui:initLang()
end

function GatherMonsterActBoxTipNodeCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function GatherMonsterActBoxTipNodeCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return GatherMonsterActBoxTipNodeCell_ui

