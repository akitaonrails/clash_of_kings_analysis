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
local PveBattleReportDataView_ui = class("PveBattleReportDataView_ui")

--#ui propertys


--#function
function PveBattleReportDataView_ui:create(owner, viewType, paramTable)
	local ret = PveBattleReportDataView_ui.new()
	CustomUtility:DoRes(6, true)
	CustomUtility:DoRes(9, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("PveBattleReportDataView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function PveBattleReportDataView_ui:initLang()
end

function PveBattleReportDataView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function PveBattleReportDataView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function PveBattleReportDataView_ui:onClickBtnBack(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnBack", pSender, event)
end

function PveBattleReportDataView_ui:onClickTabBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickTabBtn", pSender, event)
end

function PveBattleReportDataView_ui:onClickTabBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickTabBtn", pSender, event)
end

return PveBattleReportDataView_ui

