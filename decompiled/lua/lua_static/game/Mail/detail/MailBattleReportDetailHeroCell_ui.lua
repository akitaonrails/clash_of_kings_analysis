----------------------------
-- Author: Elex
-- Date: 2021-11-12 Friday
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
local MailBattleReportDetailHeroCell_ui = class("MailBattleReportDetailHeroCell_ui")

--#ui propertys


--#function
function MailBattleReportDetailHeroCell_ui:create(owner, viewType, paramTable)
	local ret = MailBattleReportDetailHeroCell_ui.new()
	CustomUtility:DoRes(6, true)
	CustomUtility:LoadUi("MailBattleReportDetailHeroCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function MailBattleReportDetailHeroCell_ui:initLang()
end

function MailBattleReportDetailHeroCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function MailBattleReportDetailHeroCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return MailBattleReportDetailHeroCell_ui

