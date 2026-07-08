----------------------------
-- Author: Elex
-- Date: 2025-07-11 Friday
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
local armyUpgradeSelectCell_v2025_ui = class("armyUpgradeSelectCell_v2025_ui")

--#ui propertys


--#function
function armyUpgradeSelectCell_v2025_ui:create(owner, viewType, paramTable)
	local ret = armyUpgradeSelectCell_v2025_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("armyUpgradeSelectCell_v2025.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function armyUpgradeSelectCell_v2025_ui:initLang()
end

function armyUpgradeSelectCell_v2025_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function armyUpgradeSelectCell_v2025_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function armyUpgradeSelectCell_v2025_ui:onReButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onReButtonClick", pSender, event)
end

return armyUpgradeSelectCell_v2025_ui

