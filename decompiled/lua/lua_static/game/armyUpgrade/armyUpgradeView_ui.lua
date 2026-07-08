----------------------------
-- Author: Elex
-- Date: 2025-02-21 Friday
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
local armyUpgradeView_ui = class("armyUpgradeView_ui")

--#ui propertys


--#function
function armyUpgradeView_ui:create(owner, viewType, paramTable)
	local ret = armyUpgradeView_ui.new()
	CustomUtility:LoadUi("armyUpgradeView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function armyUpgradeView_ui:initLang()
end

function armyUpgradeView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function armyUpgradeView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function armyUpgradeView_ui:onHelpReturnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onHelpReturnClick", pSender, event)
end

function armyUpgradeView_ui:onReButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onReButtonClick", pSender, event)
end

function armyUpgradeView_ui:onSubButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onSubButtonClick", pSender, event)
end

function armyUpgradeView_ui:onAddButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onAddButtonClick", pSender, event)
end

function armyUpgradeView_ui:onNowButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onNowButtonClick", pSender, event)
end

function armyUpgradeView_ui:onYesButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onYesButtonClick", pSender, event)
end

return armyUpgradeView_ui

