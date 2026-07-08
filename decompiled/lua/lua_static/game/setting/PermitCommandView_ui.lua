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
local PermitCommandView_ui = class("PermitCommandView_ui")

--#ui propertys


--#function
function PermitCommandView_ui:create(owner, viewType, paramTable)
	local ret = PermitCommandView_ui.new()
	CustomUtility:LoadUi("PermitCommandView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function PermitCommandView_ui:initLang()
end

function PermitCommandView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function PermitCommandView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function PermitCommandView_ui:onCloseButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCloseButtonClick", pSender, event)
end

function PermitCommandView_ui:onOkButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onOkButtonClick", pSender, event)
end

function PermitCommandView_ui:onNoButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onNoButtonClick", pSender, event)
end

function PermitCommandView_ui:onJumpButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onJumpButtonClick", pSender, event)
end

return PermitCommandView_ui

