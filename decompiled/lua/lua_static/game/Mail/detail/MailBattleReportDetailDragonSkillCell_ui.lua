----------------------------
-- Author: Elex
-- Date: 2020-05-22 Friday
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
local MailBattleReportDetailDragonSkillCell_ui = class("MailBattleReportDetailDragonSkillCell_ui")

--#ui propertys


--#function
function MailBattleReportDetailDragonSkillCell_ui:create(owner, viewType, paramTable)
	local ret = MailBattleReportDetailDragonSkillCell_ui.new()
	CustomUtility:DoRes(502, true)
	CustomUtility:DoRes(6, true)
	CustomUtility:LoadUi("MailBattleReportDetailDragonSkillCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function MailBattleReportDetailDragonSkillCell_ui:initLang()
end

function MailBattleReportDetailDragonSkillCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function MailBattleReportDetailDragonSkillCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return MailBattleReportDetailDragonSkillCell_ui

