----------------------------
-- Author: Elex
-- Date: 2026-04-27 Monday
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
local MailBattleBossReportRankCell_ui = class("MailBattleBossReportRankCell_ui")

--#ui propertys


--#function
function MailBattleBossReportRankCell_ui:create(owner, viewType, paramTable)
	local ret = MailBattleBossReportRankCell_ui.new()
	CustomUtility:LoadUi("MailBattleBossReportRankCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function MailBattleBossReportRankCell_ui:initLang()
end

function MailBattleBossReportRankCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function MailBattleBossReportRankCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return MailBattleBossReportRankCell_ui

