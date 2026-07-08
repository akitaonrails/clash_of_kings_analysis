----------------------------
-- Author: Elex
-- Date: 2018-12-25 Tuesday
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
local FestivalActivitiesRecruitmentTableCell_ui = class("FestivalActivitiesRecruitmentTableCell_ui")

--#ui propertys


--#function
function FestivalActivitiesRecruitmentTableCell_ui:create(owner, viewType, paramTable)
	local ret = FestivalActivitiesRecruitmentTableCell_ui.new()
	CustomUtility:LoadUi("FestivalActivitiesRecruitmentTableCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function FestivalActivitiesRecruitmentTableCell_ui:initLang()
end

function FestivalActivitiesRecruitmentTableCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function FestivalActivitiesRecruitmentTableCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return FestivalActivitiesRecruitmentTableCell_ui

