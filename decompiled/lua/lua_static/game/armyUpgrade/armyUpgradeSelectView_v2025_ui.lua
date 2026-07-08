----------------------------
-- Author: Elex
-- Date: 2025-05-13 Tuesday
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
local armyUpgradeSelectView_v2025_ui = class("armyUpgradeSelectView_v2025_ui")

--#ui propertys


--#function
function armyUpgradeSelectView_v2025_ui:create(owner, viewType, paramTable)
	local ret = armyUpgradeSelectView_v2025_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:LoadUi("armyUpgradeSelectView_v2025.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function armyUpgradeSelectView_v2025_ui:initLang()
end

function armyUpgradeSelectView_v2025_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function armyUpgradeSelectView_v2025_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function armyUpgradeSelectView_v2025_ui:onCloseButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCloseButtonClick", pSender, event)
end

function armyUpgradeSelectView_v2025_ui:initTableView()
	TableViewSmoker:createView(self, "m_listTableView", "game.armyUpgrade.armyUpgradeSelectCell_v2025", 1, 5, "armyUpgradeSelectCell_v2025")
end

function armyUpgradeSelectView_v2025_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return armyUpgradeSelectView_v2025_ui

