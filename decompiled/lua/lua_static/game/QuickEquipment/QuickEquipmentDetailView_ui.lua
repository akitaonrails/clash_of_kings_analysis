----------------------------
-- Author: Elex
-- Date: 2020-02-18 Tuesday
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
local QuickEquipmentDetailView_ui = class("QuickEquipmentDetailView_ui")

--#ui propertys


--#function
function QuickEquipmentDetailView_ui:create(owner, viewType, paramTable)
	local ret = QuickEquipmentDetailView_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("QuickEquipmentDetailView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function QuickEquipmentDetailView_ui:initLang()
end

function QuickEquipmentDetailView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function QuickEquipmentDetailView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function QuickEquipmentDetailView_ui:onClickBtn1(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtn1", pSender, event)
end

function QuickEquipmentDetailView_ui:onClickBtn2(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtn2", pSender, event)
end

function QuickEquipmentDetailView_ui:onClickBtn3(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtn3", pSender, event)
end

function QuickEquipmentDetailView_ui:onClickBtn4(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtn4", pSender, event)
end

function QuickEquipmentDetailView_ui:onClickBtn5(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtn5", pSender, event)
end

function QuickEquipmentDetailView_ui:onClickReset(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickReset", pSender, event)
end

function QuickEquipmentDetailView_ui:onClickStore(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickStore", pSender, event)
end

function QuickEquipmentDetailView_ui:onClickBackBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBackBtn", pSender, event)
end

return QuickEquipmentDetailView_ui

