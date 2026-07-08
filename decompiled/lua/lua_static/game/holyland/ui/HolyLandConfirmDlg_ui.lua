----------------------------
-- Author: Elex
-- Date: 2025-05-07 Wednesday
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
local HolyLandConfirmDlg_ui = class("HolyLandConfirmDlg_ui")

--#ui propertys


--#function
function HolyLandConfirmDlg_ui:create(owner, viewType, paramTable)
	local ret = HolyLandConfirmDlg_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:LoadUi("HolyLandConfirmDlg.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function HolyLandConfirmDlg_ui:initLang()
end

function HolyLandConfirmDlg_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function HolyLandConfirmDlg_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function HolyLandConfirmDlg_ui:onCancel(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCancel", pSender, event)
end

function HolyLandConfirmDlg_ui:onConfirm(pSender, event)
	ButtonSmoker:forwardFunction(self, "onConfirm", pSender, event)
end

return HolyLandConfirmDlg_ui

