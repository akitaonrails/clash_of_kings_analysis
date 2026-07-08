----------------------------
-- Author: Elex
-- Date: 2024-11-14 Thursday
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
local DLSCodeToolCell_ui = class("DLSCodeToolCell_ui")

--#ui propertys


--#function
function DLSCodeToolCell_ui:create(owner, viewType, paramTable)
	local ret = DLSCodeToolCell_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("DLSCodeToolCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function DLSCodeToolCell_ui:initLang()
end

function DLSCodeToolCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function DLSCodeToolCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function DLSCodeToolCell_ui:onAddClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onAddClick", pSender, event)
end

function DLSCodeToolCell_ui:onSubClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onSubClick", pSender, event)
end

function DLSCodeToolCell_ui:onSelectClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onSelectClick", pSender, event)
end

function DLSCodeToolCell_ui:onClickConfirm(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickConfirm", pSender, event)
end

return DLSCodeToolCell_ui

