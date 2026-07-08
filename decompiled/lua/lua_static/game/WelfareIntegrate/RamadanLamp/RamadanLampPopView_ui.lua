----------------------------
-- Author: Elex
-- Date: 2025-02-14 Friday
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
local RamadanLampPopView_ui = class("RamadanLampPopView_ui")

--#ui propertys


--#function
function RamadanLampPopView_ui:create(owner, viewType, paramTable)
	local ret = RamadanLampPopView_ui.new()
	CustomUtility:DoRes(204, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("RamadanLampPopView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function RamadanLampPopView_ui:initLang()
	LabelSmoker:setText(self.m_itemText4, "102162")
	LabelSmoker:setText(self.m_lbBtn, "150273")
end

function RamadanLampPopView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function RamadanLampPopView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function RamadanLampPopView_ui:onAttackButton(pSender, event)
	ButtonSmoker:forwardFunction(self, "onAttackButton", pSender, event)
end

function RamadanLampPopView_ui:onAddAttackTime(pSender, event)
	ButtonSmoker:forwardFunction(self, "onAddAttackTime", pSender, event)
end

return RamadanLampPopView_ui

