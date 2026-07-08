----------------------------
-- Author: Elex
-- Date: 2019-11-20 Wednesday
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
local debugDialogInfoView_ui = class("debugDialogInfoView_ui")

--#ui propertys


--#function
function debugDialogInfoView_ui:create(owner, viewType, paramTable)
	local ret = debugDialogInfoView_ui.new()
	CustomUtility:LoadUi("debugDialogInfoView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function debugDialogInfoView_ui:initLang()
end

function debugDialogInfoView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function debugDialogInfoView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function debugDialogInfoView_ui:onCloseButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCloseButtonClick", pSender, event)
end

return debugDialogInfoView_ui

