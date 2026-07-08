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
local FestivalActivitiesRecruitmentBtn_v2_ui = class("FestivalActivitiesRecruitmentBtn_v2_ui")

--#ui propertys


--#function
function FestivalActivitiesRecruitmentBtn_v2_ui:create(owner, viewType, paramTable)
	local ret = FestivalActivitiesRecruitmentBtn_v2_ui.new()
	CustomUtility:DoRes(11, true)
	CustomUtility:DoRes(513, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("FestivalActivitiesRecruitmentBtn_v2.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function FestivalActivitiesRecruitmentBtn_v2_ui:initLang()
	LabelSmoker:setText(self.m_tips2Label, "115018")
	LabelSmoker:setText(self.m_desLabel, "103672")
end

function FestivalActivitiesRecruitmentBtn_v2_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function FestivalActivitiesRecruitmentBtn_v2_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function FestivalActivitiesRecruitmentBtn_v2_ui:onClickRewardBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickRewardBtn", pSender, event)
end

function FestivalActivitiesRecruitmentBtn_v2_ui:onClickEventBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickEventBtn", pSender, event)
end

function FestivalActivitiesRecruitmentBtn_v2_ui:onTipsButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onTipsButtonClick", pSender, event)
end

return FestivalActivitiesRecruitmentBtn_v2_ui

