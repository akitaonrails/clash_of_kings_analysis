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
local PermitYesNoDialog_ui = class("PermitYesNoDialog_ui")

--#ui propertys


--#function
function PermitYesNoDialog_ui:create(owner, viewType, paramTable)
	local ret = PermitYesNoDialog_ui.new()
	CustomUtility:LoadUi("PermitYesNoDialog.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function PermitYesNoDialog_ui:initLang()
end

function PermitYesNoDialog_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function PermitYesNoDialog_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function PermitYesNoDialog_ui:keyPressedBtnOk(pSender, event)
	ButtonSmoker:forwardFunction(self, "keyPressedBtnOk", pSender, event)
end

return PermitYesNoDialog_ui

