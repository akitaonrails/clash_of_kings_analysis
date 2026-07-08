----------------------------
-- Author: Elex
-- Date: 2019-03-18 Monday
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
local FestivalActivitiesRecruitmentCountCell_v2_ui = class("FestivalActivitiesRecruitmentCountCell_v2_ui")

--#ui propertys


--#function
function FestivalActivitiesRecruitmentCountCell_v2_ui:create(owner, viewType, paramTable)
	local ret = FestivalActivitiesRecruitmentCountCell_v2_ui.new()
	CustomUtility:LoadUi("FestivalActivitiesRecruitmentCountCell_v2.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function FestivalActivitiesRecruitmentCountCell_v2_ui:initLang()
end

function FestivalActivitiesRecruitmentCountCell_v2_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function FestivalActivitiesRecruitmentCountCell_v2_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return FestivalActivitiesRecruitmentCountCell_v2_ui

