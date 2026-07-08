----------------------------
-- Author: Elex
-- Date: 2020-02-19 Wednesday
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
local FTBattleReportDetail_ui = class("FTBattleReportDetail_ui")

--#ui propertys


--#function
function FTBattleReportDetail_ui:create(owner, viewType, paramTable)
	local ret = FTBattleReportDetail_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("FTBattleReportDetail.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function FTBattleReportDetail_ui:initLang()
	LabelSmoker:setText(self.m_labelTitle, "9711695")
end

function FTBattleReportDetail_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function FTBattleReportDetail_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function FTBattleReportDetail_ui:onCloseButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCloseButtonClick", pSender, event)
end

return FTBattleReportDetail_ui

