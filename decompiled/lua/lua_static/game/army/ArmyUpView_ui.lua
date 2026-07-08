----------------------------
-- Author: Elex
-- Date: 2018-06-08 Friday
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
local ArmyUpView_ui = class("ArmyUpView_ui")

--#ui propertys


--#function
function ArmyUpView_ui:create(owner, viewType)
	local ret = ArmyUpView_ui.new()
	CustomUtility:LoadUi("SoldierUpgradeView.ccbi", ret, owner, true, viewType, viewSize, params)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function ArmyUpView_ui:initLang()
end

function ArmyUpView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function ArmyUpView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function ArmyUpView_ui:onTButtonClick1(pSender, event)
	ButtonSmoker:forwardFunction(self, "onTButtonClick1", pSender, event)
end

function ArmyUpView_ui:onTButtonClick2(pSender, event)
	ButtonSmoker:forwardFunction(self, "onTButtonClick2", pSender, event)
end

function ArmyUpView_ui:onTButtonClick3(pSender, event)
	ButtonSmoker:forwardFunction(self, "onTButtonClick3", pSender, event)
end

function ArmyUpView_ui:onTButtonClick4(pSender, event)
	ButtonSmoker:forwardFunction(self, "onTButtonClick4", pSender, event)
end

function ArmyUpView_ui:onHelpBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onHelpBtnClick", pSender, event)
end

function ArmyUpView_ui:initTableView()
	TableViewSmoker:createView(self, "m_tableView", "game.army.ArmyUpCell", 1, 1, "SoldierUpgradeViewCell")
end

function ArmyUpView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return ArmyUpView_ui

