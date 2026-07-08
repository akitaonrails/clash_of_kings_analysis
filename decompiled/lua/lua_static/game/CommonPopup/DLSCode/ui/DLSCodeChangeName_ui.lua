----------------------------
-- Author: Elex
-- Date: 2024-11-01 Friday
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
local DLSCodeChangeName_ui = class("DLSCodeChangeName_ui")

--#ui propertys


--#function
function DLSCodeChangeName_ui:create(owner, viewType, paramTable)
	local ret = DLSCodeChangeName_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:LoadUi("DLSCodeChangeName.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function DLSCodeChangeName_ui:initLang()
end

function DLSCodeChangeName_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function DLSCodeChangeName_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function DLSCodeChangeName_ui:onClickBack(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBack", pSender, event)
end

function DLSCodeChangeName_ui:onUseClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onUseClick", pSender, event)
end

return DLSCodeChangeName_ui

