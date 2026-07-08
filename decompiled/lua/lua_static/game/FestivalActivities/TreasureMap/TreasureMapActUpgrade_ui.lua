----------------------------
-- Author: Elex
-- Date: 2019-11-12 Tuesday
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
local TreasureMapActUpgrade_ui = class("TreasureMapActUpgrade_ui")

--#ui propertys


--#function
function TreasureMapActUpgrade_ui:create(owner, viewType, paramTable)
	local ret = TreasureMapActUpgrade_ui.new()
	CustomUtility:DoRes(11, true)
	CustomUtility:DoRes(207, true)
	CustomUtility:DoRes(306, true)
	CustomUtility:LoadUi("TreasureMapActUpgrade.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function TreasureMapActUpgrade_ui:initLang()
	ButtonSmoker:setText(self.m_upgradeBtn, "670093")
end

function TreasureMapActUpgrade_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function TreasureMapActUpgrade_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function TreasureMapActUpgrade_ui:onClickUpgradeBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickUpgradeBtn", pSender, event)
end

function TreasureMapActUpgrade_ui:onClickItem(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickItem", pSender, event)
end

function TreasureMapActUpgrade_ui:onClickItem(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickItem", pSender, event)
end

function TreasureMapActUpgrade_ui:onClickItem(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickItem", pSender, event)
end

function TreasureMapActUpgrade_ui:onClickItem(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickItem", pSender, event)
end

function TreasureMapActUpgrade_ui:onClickItem(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickItem", pSender, event)
end

function TreasureMapActUpgrade_ui:onClickItem(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickItem", pSender, event)
end

return TreasureMapActUpgrade_ui

