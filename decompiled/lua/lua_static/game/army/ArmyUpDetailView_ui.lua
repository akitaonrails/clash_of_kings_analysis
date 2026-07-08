----------------------------
-- Author: Elex
-- Date: 2021-09-07 Tuesday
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
local ArmyUpDetailView_ui = class("ArmyUpDetailView_ui")

--#ui propertys


--#function
function ArmyUpDetailView_ui:create(owner, viewType, paramTable)
	local ret = ArmyUpDetailView_ui.new()
	CustomUtility:LoadUi("SoldierUpgradeDetailView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function ArmyUpDetailView_ui:initLang()
end

function ArmyUpDetailView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function ArmyUpDetailView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function ArmyUpDetailView_ui:onOkButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onOkButtonClick", pSender, event)
end

return ArmyUpDetailView_ui

