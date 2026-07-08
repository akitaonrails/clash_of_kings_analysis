----------------------------
-- Author: Elex
-- Date: 2020-11-30 Monday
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
local QuickEquipmentDetailQijiCell_v2020_ui = class("QuickEquipmentDetailQijiCell_v2020_ui")

--#ui propertys


--#function
function QuickEquipmentDetailQijiCell_v2020_ui:create(owner, viewType, paramTable)
	local ret = QuickEquipmentDetailQijiCell_v2020_ui.new()
	CustomUtility:DoRes(8, true)
	CustomUtility:LoadUi("QuickEquipmentDetailQijiCell_v2020.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function QuickEquipmentDetailQijiCell_v2020_ui:initLang()
	ButtonSmoker:setText(self.m_cancelBtn, "160326")
	ButtonSmoker:setText(self.m_activeBtn, "160299")
end

function QuickEquipmentDetailQijiCell_v2020_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function QuickEquipmentDetailQijiCell_v2020_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function QuickEquipmentDetailQijiCell_v2020_ui:onClickCancel(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickCancel", pSender, event)
end

function QuickEquipmentDetailQijiCell_v2020_ui:onClickActive(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickActive", pSender, event)
end

return QuickEquipmentDetailQijiCell_v2020_ui

