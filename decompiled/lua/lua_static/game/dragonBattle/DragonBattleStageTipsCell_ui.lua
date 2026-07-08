----------------------------
-- Author: Elex
-- Date: 2025-10-29 Wednesday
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
local DragonBattleStageTipsCell_ui = class("DragonBattleStageTipsCell_ui")

--#ui propertys


--#function
function DragonBattleStageTipsCell_ui:create(owner, viewType, paramTable)
	local ret = DragonBattleStageTipsCell_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("DragonBattleStageTipsCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function DragonBattleStageTipsCell_ui:initLang()
end

function DragonBattleStageTipsCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function DragonBattleStageTipsCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function DragonBattleStageTipsCell_ui:onCancelClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCancelClick", pSender, event)
end

return DragonBattleStageTipsCell_ui

