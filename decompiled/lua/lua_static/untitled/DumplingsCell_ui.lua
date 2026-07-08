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
local DumplingsCell_ui = class("DumplingsCell_ui")

--#ui propertys


--#function
function DumplingsCell_ui:create(owner, viewType, paramTable)
	local ret = DumplingsCell_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("DumplingsCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function DumplingsCell_ui:initLang()
end

function DumplingsCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function DumplingsCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function DumplingsCell_ui:onButtonObtain(pSender, event)
	ButtonSmoker:forwardFunction(self, "onButtonObtain", pSender, event)
end

function DumplingsCell_ui:onSubClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onSubClick", pSender, event)
end

function DumplingsCell_ui:onAddClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onAddClick", pSender, event)
end

return DumplingsCell_ui

