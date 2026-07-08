----------------------------
-- Author: Elex
-- Date: 2026-05-13 Wednesday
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
local DLSCodeCell_ui = class("DLSCodeCell_ui")

--#ui propertys


--#function
function DLSCodeCell_ui:create(owner, viewType, paramTable)
	local ret = DLSCodeCell_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("DLSCodeCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function DLSCodeCell_ui:initLang()
end

function DLSCodeCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function DLSCodeCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function DLSCodeCell_ui:onChangeClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onChangeClick", pSender, event)
end

function DLSCodeCell_ui:onHelpClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onHelpClick", pSender, event)
end

return DLSCodeCell_ui

