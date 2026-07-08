----------------------------
-- Author: Elex
-- Date: 2018-05-30 Wednesday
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
local ArmyUpPopupView_ui = class("ArmyUpPopupView_ui")

--#ui propertys


--#function
function ArmyUpPopupView_ui:create(owner, viewType)
	local ret = ArmyUpPopupView_ui.new()
	CustomUtility:LoadUi("SoldierUpgradePopupView.ccbi", ret, owner, true, viewType, viewSize, params)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function ArmyUpPopupView_ui:initLang()
end

function ArmyUpPopupView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function ArmyUpPopupView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function ArmyUpPopupView_ui:onOkButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onOkButtonClick", pSender, event)
end

return ArmyUpPopupView_ui

