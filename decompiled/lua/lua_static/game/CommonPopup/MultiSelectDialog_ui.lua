----------------------------
-- Author: Elex
-- Date: 2018-11-27 Tuesday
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
local MultiSelectDialog_ui = class("MultiSelectDialog_ui")

--#ui propertys


--#function
function MultiSelectDialog_ui:create(owner, viewType, paramTable)
	local ret = MultiSelectDialog_ui.new()
	CustomUtility:LoadUi("MultiSelectDialog.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function MultiSelectDialog_ui:initLang()
end

function MultiSelectDialog_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function MultiSelectDialog_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function MultiSelectDialog_ui:onBtnOk1(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtnOk1", pSender, event)
end

function MultiSelectDialog_ui:onBtnOk2(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtnOk2", pSender, event)
end

return MultiSelectDialog_ui

