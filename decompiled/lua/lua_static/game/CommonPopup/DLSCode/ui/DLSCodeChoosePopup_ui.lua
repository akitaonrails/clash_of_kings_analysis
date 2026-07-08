----------------------------
-- Author: Elex
-- Date: 2024-10-17 Thursday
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
local DLSCodeChoosePopup_ui = class("DLSCodeChoosePopup_ui")

--#ui propertys


--#function
function DLSCodeChoosePopup_ui:create(owner, viewType, paramTable)
	local ret = DLSCodeChoosePopup_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:LoadUi("DLSCodeChoosePopup.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function DLSCodeChoosePopup_ui:initLang()
end

function DLSCodeChoosePopup_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function DLSCodeChoosePopup_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function DLSCodeChoosePopup_ui:onClickBack(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBack", pSender, event)
end

function DLSCodeChoosePopup_ui:onUseClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onUseClick", pSender, event)
end

function DLSCodeChoosePopup_ui:onSelectClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onSelectClick", pSender, event)
end

function DLSCodeChoosePopup_ui:onSelectClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onSelectClick", pSender, event)
end

function DLSCodeChoosePopup_ui:onSelectClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onSelectClick", pSender, event)
end

function DLSCodeChoosePopup_ui:onSelectClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onSelectClick", pSender, event)
end

function DLSCodeChoosePopup_ui:onSelectClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onSelectClick", pSender, event)
end

return DLSCodeChoosePopup_ui

