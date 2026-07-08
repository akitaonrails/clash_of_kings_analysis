----------------------------
-- Author: Elex
-- Date: 2026-02-04 Wednesday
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
local NewAllianceBossReportRankCell_ui = class("NewAllianceBossReportRankCell_ui")

--#ui propertys


--#function
function NewAllianceBossReportRankCell_ui:create(owner, viewType, paramTable)
	local ret = NewAllianceBossReportRankCell_ui.new()
	CustomUtility:LoadUi("NewAllianceBossMailRankCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function NewAllianceBossReportRankCell_ui:initLang()
end

function NewAllianceBossReportRankCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function NewAllianceBossReportRankCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return NewAllianceBossReportRankCell_ui

