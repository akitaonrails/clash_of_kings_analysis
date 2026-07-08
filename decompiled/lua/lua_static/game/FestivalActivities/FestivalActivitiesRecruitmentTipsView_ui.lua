----------------------------
-- Author: Elex
-- Date: 2019-02-18 Monday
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
local FestivalActivitiesRecruitmentTipsView_ui = class("FestivalActivitiesRecruitmentTipsView_ui")

--#ui propertys


--#function
function FestivalActivitiesRecruitmentTipsView_ui:create(owner, viewType, paramTable)
	local ret = FestivalActivitiesRecruitmentTipsView_ui.new()
	CustomUtility:LoadUi("FestivalActivitiesRecruitmentTipsView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function FestivalActivitiesRecruitmentTipsView_ui:initLang()
	ButtonSmoker:setText(self.m_leftBtn, "4250068")
	ButtonSmoker:setText(self.m_rightBtn, "4250069")
end

function FestivalActivitiesRecruitmentTipsView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function FestivalActivitiesRecruitmentTipsView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function FestivalActivitiesRecruitmentTipsView_ui:onLeftBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onLeftBtnClick", pSender, event)
end

function FestivalActivitiesRecruitmentTipsView_ui:onRightBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onRightBtnClick", pSender, event)
end

return FestivalActivitiesRecruitmentTipsView_ui

