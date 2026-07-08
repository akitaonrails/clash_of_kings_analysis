----------------------------
-- Author: Elex
-- Date: 2020-06-19 Friday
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
local ScienceUpgradeView_ui = class("ScienceUpgradeView_ui")

--#ui propertys


--#function
function ScienceUpgradeView_ui:create(owner, viewType, paramTable)
	local ret = ScienceUpgradeView_ui.new()
	CustomUtility:LoadUi("WorldCraftUpgradeView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function ScienceUpgradeView_ui:initLang()
	LabelSmoker:setText(self.m_pLabelTTF12, "45000229")
end

function ScienceUpgradeView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function ScienceUpgradeView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function ScienceUpgradeView_ui:onClickUpgrade(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickUpgrade", pSender, event)
end

return ScienceUpgradeView_ui

