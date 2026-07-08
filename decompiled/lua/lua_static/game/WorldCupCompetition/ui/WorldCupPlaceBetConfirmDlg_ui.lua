----------------------------
-- Author: Elex
-- Date: 2026-05-11 Monday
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
local WorldCupPlaceBetConfirmDlg_ui = class("WorldCupPlaceBetConfirmDlg_ui")

--#ui propertys


--#function
function WorldCupPlaceBetConfirmDlg_ui:create(owner, viewType, paramTable)
	local ret = WorldCupPlaceBetConfirmDlg_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:LoadUi("WorldCupPlaceBetPopupConfirmDlg.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function WorldCupPlaceBetConfirmDlg_ui:initLang()
	LabelSmoker:setText(self.m_pTitleLabel, "53171821")
	ButtonSmoker:setText(self.m_pYesBtn, "623484")
end

function WorldCupPlaceBetConfirmDlg_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function WorldCupPlaceBetConfirmDlg_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function WorldCupPlaceBetConfirmDlg_ui:onCancel(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCancel", pSender, event)
end

function WorldCupPlaceBetConfirmDlg_ui:onConfirm(pSender, event)
	ButtonSmoker:forwardFunction(self, "onConfirm", pSender, event)
end

return WorldCupPlaceBetConfirmDlg_ui

