----------------------------
-- Author: Elex
-- Date: 2019-02-14 Thursday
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
local FestivalActivitiesRecruitmentItem_ui = class("FestivalActivitiesRecruitmentItem_ui")

--#ui propertys


--#function
function FestivalActivitiesRecruitmentItem_ui:create(owner, viewType, paramTable)
	local ret = FestivalActivitiesRecruitmentItem_ui.new()
	CustomUtility:LoadUi("FestivalActivitiesRecruitmentItem.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function FestivalActivitiesRecruitmentItem_ui:initLang()
	ButtonSmoker:setText(self.m_contectBtn, "4250070")
end

function FestivalActivitiesRecruitmentItem_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function FestivalActivitiesRecruitmentItem_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function FestivalActivitiesRecruitmentItem_ui:onClickLeftBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickLeftBtn", pSender, event)
end

function FestivalActivitiesRecruitmentItem_ui:onClickRightBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickRightBtn", pSender, event)
end

function FestivalActivitiesRecruitmentItem_ui:onTipsButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onTipsButtonClick", pSender, event)
end

function FestivalActivitiesRecruitmentItem_ui:onContectClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onContectClick", pSender, event)
end

return FestivalActivitiesRecruitmentItem_ui

