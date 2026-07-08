----------------------------
-- Author: Elex
-- Date: 2025-09-11 Thursday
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
local ArmyUpCell_ui = class("ArmyUpCell_ui")

--#ui propertys


--#function
function ArmyUpCell_ui:create(owner, viewType, paramTable)
	local ret = ArmyUpCell_ui.new()
	CustomUtility:LoadUi("SoldierUpgradeViewCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function ArmyUpCell_ui:initLang()
	ButtonSmoker:setText(self.m_seniorUpButton, "52246640")
	ButtonSmoker:setText(self.m_refineButton, "52246645")
end

function ArmyUpCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function ArmyUpCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function ArmyUpCell_ui:onTipsButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onTipsButtonClick", pSender, event)
end

function ArmyUpCell_ui:onUpButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onUpButtonClick", pSender, event)
end

function ArmyUpCell_ui:onAddButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onAddButtonClick", pSender, event)
end

function ArmyUpCell_ui:onClickGetReward(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickGetReward", pSender, event)
end

function ArmyUpCell_ui:onSeniorUpButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onSeniorUpButtonClick", pSender, event)
end

function ArmyUpCell_ui:onRefineButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onRefineButtonClick", pSender, event)
end

return ArmyUpCell_ui

