----------------------------
-- Author: Elex
-- Date: 2025-10-21 Tuesday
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
local RamadanMakePilafDisplayCell_ui = class("RamadanMakePilafDisplayCell_ui")

--#ui propertys


--#function
function RamadanMakePilafDisplayCell_ui:create(owner, viewType, paramTable)
	local ret = RamadanMakePilafDisplayCell_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("RamadanMakePilafDisplayCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function RamadanMakePilafDisplayCell_ui:initLang()
	ButtonSmoker:setText(self.m_btnCopy, "105050")
end

function RamadanMakePilafDisplayCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function RamadanMakePilafDisplayCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function RamadanMakePilafDisplayCell_ui:onClickCopy(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickCopy", pSender, event)
end

return RamadanMakePilafDisplayCell_ui

