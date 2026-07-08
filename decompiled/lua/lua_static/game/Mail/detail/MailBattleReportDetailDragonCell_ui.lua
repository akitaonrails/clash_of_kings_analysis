----------------------------
-- Author: Elex
-- Date: 2020-11-12 Thursday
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
local MailBattleReportDetailDragonCell_ui = class("MailBattleReportDetailDragonCell_ui")

--#ui propertys


--#function
function MailBattleReportDetailDragonCell_ui:create(owner, viewType, paramTable)
	local ret = MailBattleReportDetailDragonCell_ui.new()
	CustomUtility:DoRes(502, true)
	CustomUtility:DoRes(6, true)
	CustomUtility:DoRes(8, true)
	CustomUtility:LoadUi("MailBattleReportDetailDragonCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function MailBattleReportDetailDragonCell_ui:initLang()
end

function MailBattleReportDetailDragonCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function MailBattleReportDetailDragonCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function MailBattleReportDetailDragonCell_ui:onClickBtnInfo(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnInfo", pSender, event)
end

return MailBattleReportDetailDragonCell_ui

