----------------------------
-- Author: Elex
-- Date: 2017-08-23 16:00:11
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
local PermitView_ui = class("PermitView_ui")

--#ui propertys


--#function
function PermitView_ui:create(owner, viewType)
	local ret = PermitView_ui.new()
	CustomUtility:DoRes(7, true)
	CustomUtility:LoadUi("PermitView.ccbi", ret, owner, false, viewType)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function PermitView_ui:initLang()
end

function PermitView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function PermitView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function PermitView_ui:onYesButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onYesButtonClick", pSender, event)
end

function PermitView_ui:onOkButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onOkButtonClick", pSender, event)
end

function PermitView_ui:onCloseButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCloseButtonClick", pSender, event)
end

return PermitView_ui

