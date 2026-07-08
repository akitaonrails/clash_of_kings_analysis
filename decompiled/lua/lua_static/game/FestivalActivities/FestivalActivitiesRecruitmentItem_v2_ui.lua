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
local FestivalActivitiesRecruitmentItem_v2_ui = class("FestivalActivitiesRecruitmentItem_v2_ui")

--#ui propertys


--#function
function FestivalActivitiesRecruitmentItem_v2_ui:create(owner, viewType, paramTable)
	local ret = FestivalActivitiesRecruitmentItem_v2_ui.new()
	CustomUtility:LoadUi("FestivalActivitiesRecruitmentItem_v2.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function FestivalActivitiesRecruitmentItem_v2_ui:initLang()
end

function FestivalActivitiesRecruitmentItem_v2_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function FestivalActivitiesRecruitmentItem_v2_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function FestivalActivitiesRecruitmentItem_v2_ui:onClickLeftBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickLeftBtn", pSender, event)
end

function FestivalActivitiesRecruitmentItem_v2_ui:onClickRightBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickRightBtn", pSender, event)
end

function FestivalActivitiesRecruitmentItem_v2_ui:onTipsButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onTipsButtonClick", pSender, event)
end

return FestivalActivitiesRecruitmentItem_v2_ui

