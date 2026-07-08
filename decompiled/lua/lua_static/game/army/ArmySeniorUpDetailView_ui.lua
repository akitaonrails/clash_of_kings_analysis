----------------------------
-- Author: Elex
-- Date: 2021-11-17 Wednesday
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
local ArmySeniorUpDetailView_ui = class("ArmySeniorUpDetailView_ui")

--#ui propertys


--#function
function ArmySeniorUpDetailView_ui:create(owner, viewType, paramTable)
	local ret = ArmySeniorUpDetailView_ui.new()
	CustomUtility:LoadUi("SoldierSeniorUpgradeDetailView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function ArmySeniorUpDetailView_ui:initLang()
	LabelSmoker:setText(self.m_Label1, "52246667")
end

function ArmySeniorUpDetailView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function ArmySeniorUpDetailView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function ArmySeniorUpDetailView_ui:onOkButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onOkButtonClick", pSender, event)
end

function ArmySeniorUpDetailView_ui:initTableView()
	TableViewSmoker:createView(self, "m_tableview1", "game.army.ArmySeniorUpCell", 1, 10, "SoldierSeniorUpgradeCell")
	TableViewSmoker:createView(self, "m_tableview2", "game.army.ArmySeniorUpCell", 1, 10, "SoldierSeniorUpgradeCell")
	TableViewSmoker:createView(self, "m_tableview3", "game.army.ArmySeniorUpCell", 1, 10, "SoldierSeniorUpgradeCell")
end

function ArmySeniorUpDetailView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return ArmySeniorUpDetailView_ui

