----------------------------
-- Author: Elex
-- Date: 2018-07-12 Thursday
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
local armyUpgradeSelectCell_ui = class("armyUpgradeSelectCell_ui")

--#ui propertys


--#function
function armyUpgradeSelectCell_ui:create(owner, viewType, paramTable)
	local ret = armyUpgradeSelectCell_ui.new()
	CustomUtility:LoadUi("armyUpgradeSelectCell.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function armyUpgradeSelectCell_ui:initLang()
end

function armyUpgradeSelectCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function armyUpgradeSelectCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function armyUpgradeSelectCell_ui:onReButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onReButtonClick", pSender, event)
end

return armyUpgradeSelectCell_ui

