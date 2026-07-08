----------------------------
-- Author: Elex
-- Date: 2021-08-18 Wednesday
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
local FTSelectInPros_ui = class("FTSelectInPros_ui")

--#ui propertys


--#function
function FTSelectInPros_ui:create(owner, viewType, paramTable)
	local ret = FTSelectInPros_ui.new()
	CustomUtility:LoadUi("FTSelectInPros.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function FTSelectInPros_ui:initLang()
end

function FTSelectInPros_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function FTSelectInPros_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function FTSelectInPros_ui:onOkButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onOkButtonClick", pSender, event)
end

return FTSelectInPros_ui

