----------------------------
-- Author: Elex
-- Date: 2025-10-20 Monday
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
local HolyLandYesNoDlg_ui = class("HolyLandYesNoDlg_ui")

--#ui propertys


--#function
function HolyLandYesNoDlg_ui:create(owner, viewType, paramTable)
	local ret = HolyLandYesNoDlg_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:LoadUi("HolyLandYesNoDlg.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function HolyLandYesNoDlg_ui:initLang()
end

function HolyLandYesNoDlg_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function HolyLandYesNoDlg_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function HolyLandYesNoDlg_ui:onCancel(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCancel", pSender, event)
end

function HolyLandYesNoDlg_ui:onConfirm(pSender, event)
	ButtonSmoker:forwardFunction(self, "onConfirm", pSender, event)
end

function HolyLandYesNoDlg_ui:onCancel(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCancel", pSender, event)
end

return HolyLandYesNoDlg_ui

