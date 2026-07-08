----------------------------
-- Author: Elex
-- Date: 2018-12-14 Friday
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
local PermitCommandYesNoDialog_ui = class("PermitCommandYesNoDialog_ui")

--#ui propertys


--#function
function PermitCommandYesNoDialog_ui:create(owner, viewType, paramTable)
	local ret = PermitCommandYesNoDialog_ui.new()
	CustomUtility:LoadUi("PermitCommandYesNoDialog.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function PermitCommandYesNoDialog_ui:initLang()
end

function PermitCommandYesNoDialog_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function PermitCommandYesNoDialog_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function PermitCommandYesNoDialog_ui:keyPressedBtnOk(pSender, event)
	ButtonSmoker:forwardFunction(self, "keyPressedBtnOk", pSender, event)
end

function PermitCommandYesNoDialog_ui:keyPressedBtnNo(pSender, event)
	ButtonSmoker:forwardFunction(self, "keyPressedBtnNo", pSender, event)
end

return PermitCommandYesNoDialog_ui

