----------------------------
-- Author: Elex
-- Date: 2026-06-08 Monday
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
local NewBattleReportView_ui = class("NewBattleReportView_ui")

--#ui propertys


--#function
function NewBattleReportView_ui:create(owner, viewType, paramTable)
	local ret = NewBattleReportView_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:LoadUi("NewBattleReportView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function NewBattleReportView_ui:initLang()
end

function NewBattleReportView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function NewBattleReportView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function NewBattleReportView_ui:onClickCloseEquipTip(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickCloseEquipTip", pSender, event)
end

function NewBattleReportView_ui:onClickShowSkill1(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickShowSkill1", pSender, event)
end

function NewBattleReportView_ui:onClickClosePowerTip(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickClosePowerTip", pSender, event)
end

function NewBattleReportView_ui:onClickShowSkill1(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickShowSkill1", pSender, event)
end

return NewBattleReportView_ui

