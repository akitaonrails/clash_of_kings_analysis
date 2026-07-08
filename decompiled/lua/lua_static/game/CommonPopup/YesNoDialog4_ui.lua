----------------------------
-- Author: Elex
-- Date: 2024-05-06 Monday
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
local YesNoDialog4_ui = class("YesNoDialog4_ui")

--#ui propertys


--#function
function YesNoDialog4_ui:create(owner, viewType, paramTable)
	local ret = YesNoDialog4_ui.new()
	CustomUtility:LoadUi("YesNoDialog4.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function YesNoDialog4_ui:initLang()
end

function YesNoDialog4_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function YesNoDialog4_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function YesNoDialog4_ui:onCloseButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCloseButtonClick", pSender, event)
end

function YesNoDialog4_ui:onOkButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onOkButtonClick", pSender, event)
end

return YesNoDialog4_ui

