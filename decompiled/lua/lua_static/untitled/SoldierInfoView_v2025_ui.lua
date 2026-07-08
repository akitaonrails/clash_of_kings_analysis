----------------------------
-- Author: Elex
-- Date: 2025-05-20 Tuesday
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
local SoldierInfoView_v2025_ui = class("SoldierInfoView_v2025_ui")

--#ui propertys


--#function
function SoldierInfoView_v2025_ui:create(owner, viewType, paramTable)
	local ret = SoldierInfoView_v2025_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:LoadUi("SoldierInfoView_v2025.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function SoldierInfoView_v2025_ui:initLang()
	LabelSmoker:setText(self.m_subtitlename2, "361014")
	LabelSmoker:setText(self.m_titlename, "115885")
end

function SoldierInfoView_v2025_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function SoldierInfoView_v2025_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function SoldierInfoView_v2025_ui:onCloseBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCloseBtn", pSender, event)
end

function SoldierInfoView_v2025_ui:onOkclick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onOkclick", pSender, event)
end

function SoldierInfoView_v2025_ui:onAddClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onAddClick", pSender, event)
end

function SoldierInfoView_v2025_ui:onSubClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onSubClick", pSender, event)
end

return SoldierInfoView_v2025_ui

