----------------------------
-- Author: Elex
-- Date: 2019-09-10 Tuesday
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
local QuickSwitchEquipmentLayer_ui = class("QuickSwitchEquipmentLayer_ui")

--#ui propertys


--#function
function QuickSwitchEquipmentLayer_ui:create(owner, viewType, paramTable)
	local ret = QuickSwitchEquipmentLayer_ui.new()
	CustomUtility:LoadUi("QuickSwitchEquipmentLayer.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function QuickSwitchEquipmentLayer_ui:initLang()
end

function QuickSwitchEquipmentLayer_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function QuickSwitchEquipmentLayer_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function QuickSwitchEquipmentLayer_ui:onClickBtnGroup1(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnGroup1", pSender, event)
end

function QuickSwitchEquipmentLayer_ui:onClickBtnGroup2(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnGroup2", pSender, event)
end

function QuickSwitchEquipmentLayer_ui:onClickBtnGroup3(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnGroup3", pSender, event)
end

return QuickSwitchEquipmentLayer_ui

