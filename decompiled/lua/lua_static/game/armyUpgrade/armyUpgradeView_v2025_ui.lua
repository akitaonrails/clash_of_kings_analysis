----------------------------
-- Author: Elex
-- Date: 2025-06-10 Tuesday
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
local armyUpgradeView_v2025_ui = class("armyUpgradeView_v2025_ui")

--#ui propertys


--#function
function armyUpgradeView_v2025_ui:create(owner, viewType, paramTable)
	local ret = armyUpgradeView_v2025_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("armyUpgradeView_v2025.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function armyUpgradeView_v2025_ui:initLang()
end

function armyUpgradeView_v2025_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function armyUpgradeView_v2025_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function armyUpgradeView_v2025_ui:onHelpReturnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onHelpReturnClick", pSender, event)
end

function armyUpgradeView_v2025_ui:onReButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onReButtonClick", pSender, event)
end

function armyUpgradeView_v2025_ui:onSubButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onSubButtonClick", pSender, event)
end

function armyUpgradeView_v2025_ui:onAddButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onAddButtonClick", pSender, event)
end

function armyUpgradeView_v2025_ui:onNowButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onNowButtonClick", pSender, event)
end

function armyUpgradeView_v2025_ui:onYesButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onYesButtonClick", pSender, event)
end

return armyUpgradeView_v2025_ui

