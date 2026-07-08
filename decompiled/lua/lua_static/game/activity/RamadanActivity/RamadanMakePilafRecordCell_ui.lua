----------------------------
-- Author: Elex
-- Date: 2025-10-14 Tuesday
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
local RamadanMakePilafRecordCell_ui = class("RamadanMakePilafRecordCell_ui")

--#ui propertys


--#function
function RamadanMakePilafRecordCell_ui:create(owner, viewType, paramTable)
	local ret = RamadanMakePilafRecordCell_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:LoadUi("RamadanMakePilafRecordCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function RamadanMakePilafRecordCell_ui:initLang()
	ButtonSmoker:setText(self.m_giveBtn, "650039")
end

function RamadanMakePilafRecordCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function RamadanMakePilafRecordCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function RamadanMakePilafRecordCell_ui:onClickBtnGive(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnGive", pSender, event)
end

return RamadanMakePilafRecordCell_ui

