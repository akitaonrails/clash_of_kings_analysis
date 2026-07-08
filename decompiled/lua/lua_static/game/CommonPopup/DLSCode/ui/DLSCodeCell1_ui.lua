----------------------------
-- Author: Elex
-- Date: 2024-11-15 Friday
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
local DLSCodeCell1_ui = class("DLSCodeCell1_ui")

--#ui propertys


--#function
function DLSCodeCell1_ui:create(owner, viewType, paramTable)
	local ret = DLSCodeCell1_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:LoadUi("DLSCodeCell1.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function DLSCodeCell1_ui:initLang()
end

function DLSCodeCell1_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function DLSCodeCell1_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function DLSCodeCell1_ui:onSelectClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onSelectClick", pSender, event)
end

return DLSCodeCell1_ui

