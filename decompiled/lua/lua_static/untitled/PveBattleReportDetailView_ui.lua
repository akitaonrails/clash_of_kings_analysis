----------------------------
-- Author: Elex
-- Date: 2023-08-01 Tuesday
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
local PveBattleReportDetailView_ui = class("PveBattleReportDetailView_ui")

--#ui propertys


--#function
function PveBattleReportDetailView_ui:create(owner, viewType, paramTable)
	local ret = PveBattleReportDetailView_ui.new()
	CustomUtility:DoRes(6, true)
	CustomUtility:DoRes(9, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("PveBattleReportDetailView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function PveBattleReportDetailView_ui:initLang()
end

function PveBattleReportDetailView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function PveBattleReportDetailView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function PveBattleReportDetailView_ui:onClickBtnBack(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnBack", pSender, event)
end

function PveBattleReportDetailView_ui:onBtnTextInfo(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtnTextInfo", pSender, event)
end

function PveBattleReportDetailView_ui:onBtnReplay(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtnReplay", pSender, event)
end

function PveBattleReportDetailView_ui:onBtnDataInfo(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtnDataInfo", pSender, event)
end

function PveBattleReportDetailView_ui:onBtnStrength(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtnStrength", pSender, event)
end

function PveBattleReportDetailView_ui:onClickGetRwd(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickGetRwd", pSender, event)
end

return PveBattleReportDetailView_ui

