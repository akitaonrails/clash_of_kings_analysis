----------------------------
-- Author: Elex
-- Date: 2020-05-26 Tuesday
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
local MailBattleReportDetailMoreArmyCell_ui = class("MailBattleReportDetailMoreArmyCell_ui")

--#ui propertys


--#function
function MailBattleReportDetailMoreArmyCell_ui:create(owner, viewType, paramTable)
	local ret = MailBattleReportDetailMoreArmyCell_ui.new()
	CustomUtility:DoRes(510, true)
	CustomUtility:DoRes(6, true)
	CustomUtility:LoadUi("MailBattleReportDetailMoreArmyCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function MailBattleReportDetailMoreArmyCell_ui:initLang()
end

function MailBattleReportDetailMoreArmyCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function MailBattleReportDetailMoreArmyCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return MailBattleReportDetailMoreArmyCell_ui

