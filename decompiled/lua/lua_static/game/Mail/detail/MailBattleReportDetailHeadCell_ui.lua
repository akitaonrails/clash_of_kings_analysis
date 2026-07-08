----------------------------
-- Author: Elex
-- Date: 2020-05-21 Thursday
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
local MailBattleReportDetailHeadCell_ui = class("MailBattleReportDetailHeadCell_ui")

--#ui propertys


--#function
function MailBattleReportDetailHeadCell_ui:create(owner, viewType, paramTable)
	local ret = MailBattleReportDetailHeadCell_ui.new()
	CustomUtility:LoadUi("MailBattleReportDetailHeadCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function MailBattleReportDetailHeadCell_ui:initLang()
end

function MailBattleReportDetailHeadCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function MailBattleReportDetailHeadCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return MailBattleReportDetailHeadCell_ui

