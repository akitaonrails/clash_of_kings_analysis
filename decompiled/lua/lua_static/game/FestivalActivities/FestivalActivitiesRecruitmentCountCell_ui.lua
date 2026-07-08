----------------------------
-- Author: Elex
-- Date: 2019-01-16 Wednesday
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
local FestivalActivitiesRecruitmentCountCell_ui = class("FestivalActivitiesRecruitmentCountCell_ui")

--#ui propertys


--#function
function FestivalActivitiesRecruitmentCountCell_ui:create(owner, viewType, paramTable)
	local ret = FestivalActivitiesRecruitmentCountCell_ui.new()
	CustomUtility:LoadUi("FestivalActivitiesRecruitmentCountCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function FestivalActivitiesRecruitmentCountCell_ui:initLang()
end

function FestivalActivitiesRecruitmentCountCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function FestivalActivitiesRecruitmentCountCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return FestivalActivitiesRecruitmentCountCell_ui

