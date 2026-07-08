----------------------------
-- Author: Elex
-- Date: 2025-05-15 Thursday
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
local DLSCodeView_ui = class("DLSCodeView_ui")

--#ui propertys


--#function
function DLSCodeView_ui:create(owner, viewType, paramTable)
	local ret = DLSCodeView_ui.new()
	CustomUtility:LoadUi("DLSCodeView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function DLSCodeView_ui:initLang()
end

function DLSCodeView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function DLSCodeView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function DLSCodeView_ui:onClickClose(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickClose", pSender, event)
end

function DLSCodeView_ui:onReturnButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onReturnButtonClick", pSender, event)
end

function DLSCodeView_ui:onHelpClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onHelpClick", pSender, event)
end

return DLSCodeView_ui

