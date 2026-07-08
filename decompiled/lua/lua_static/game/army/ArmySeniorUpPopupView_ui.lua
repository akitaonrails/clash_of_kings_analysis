----------------------------
-- Author: Elex
-- Date: 2025-09-04 Thursday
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
local ArmySeniorUpPopupView_ui = class("ArmySeniorUpPopupView_ui")

--#ui propertys


--#function
function ArmySeniorUpPopupView_ui:create(owner, viewType, paramTable)
	local ret = ArmySeniorUpPopupView_ui.new()
	CustomUtility:LoadUi("SoldierSeniorUpgradePopupView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function ArmySeniorUpPopupView_ui:initLang()
	ButtonSmoker:setText(self.m_okButton, "52246640")
end

function ArmySeniorUpPopupView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function ArmySeniorUpPopupView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function ArmySeniorUpPopupView_ui:onAddButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onAddButtonClick", pSender, event)
end

function ArmySeniorUpPopupView_ui:onOkButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onOkButtonClick", pSender, event)
end

function ArmySeniorUpPopupView_ui:onTipsButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onTipsButtonClick", pSender, event)
end

function ArmySeniorUpPopupView_ui:initTableView()
	TableViewSmoker:createView(self, "m_tableview", "game.army.ArmySeniorUpCell", 1, 10, "SoldierSeniorUpgradeCell")
end

function ArmySeniorUpPopupView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return ArmySeniorUpPopupView_ui

