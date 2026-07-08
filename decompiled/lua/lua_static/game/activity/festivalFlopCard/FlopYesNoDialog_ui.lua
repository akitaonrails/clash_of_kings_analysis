----------------------------
-- Author: Elex
-- Date: 2018-10-17 Wednesday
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
local FlopYesNoDialog_ui = class("FlopYesNoDialog_ui")

--#ui propertys


--#function
function FlopYesNoDialog_ui:create(owner, viewType, paramTable)
	local ret = FlopYesNoDialog_ui.new()
	CustomUtility:DoRes(8, true)
	CustomUtility:LoadUi("FlopYesNoDialog.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function FlopYesNoDialog_ui:initLang()
end

function FlopYesNoDialog_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function FlopYesNoDialog_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function FlopYesNoDialog_ui:onCancelBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCancelBtnClick", pSender, event)
end

function FlopYesNoDialog_ui:onOkBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onOkBtnClick", pSender, event)
end

return FlopYesNoDialog_ui

