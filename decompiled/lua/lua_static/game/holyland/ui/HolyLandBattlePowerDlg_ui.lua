----------------------------
-- Author: Elex
-- Date: 2025-10-25 Saturday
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
local HolyLandBattlePowerDlg_ui = class("HolyLandBattlePowerDlg_ui")

--#ui propertys


--#function
function HolyLandBattlePowerDlg_ui:create(owner, viewType, paramTable)
	local ret = HolyLandBattlePowerDlg_ui.new()
	CustomUtility:LoadUi("HolyLandBattlePowerDlg.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function HolyLandBattlePowerDlg_ui:initLang()
end

function HolyLandBattlePowerDlg_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function HolyLandBattlePowerDlg_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function HolyLandBattlePowerDlg_ui:onCancel(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCancel", pSender, event)
end

return HolyLandBattlePowerDlg_ui

