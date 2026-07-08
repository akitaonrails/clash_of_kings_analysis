----------------------------
-- Author: Elex
-- Date: 2018-07-05 Thursday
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
local armyUpgradeSelectView_ui = class("armyUpgradeSelectView_ui")

--#ui propertys


--#function
function armyUpgradeSelectView_ui:create(owner, viewType, paramTable)
	local ret = armyUpgradeSelectView_ui.new()
	CustomUtility:LoadUi("armyUpgradeSelectView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function armyUpgradeSelectView_ui:initLang()
end

function armyUpgradeSelectView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function armyUpgradeSelectView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function armyUpgradeSelectView_ui:onCloseButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCloseButtonClick", pSender, event)
end

function armyUpgradeSelectView_ui:initTableView()
	TableViewSmoker:createView(self, "m_listTableView", "game.armyUpgrade.armyUpgradeSelectCell", 1, 5, "armyUpgradeSelectCell")
end

function armyUpgradeSelectView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return armyUpgradeSelectView_ui

