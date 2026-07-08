----------------------------
-- Author: Elex
-- Date: 2019-01-22 Tuesday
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
local FestivalActivitiesRecruitmentCellNew_ui = class("FestivalActivitiesRecruitmentCellNew_ui")

--#ui propertys


--#function
function FestivalActivitiesRecruitmentCellNew_ui:create(owner, viewType, paramTable)
	local ret = FestivalActivitiesRecruitmentCellNew_ui.new()
	CustomUtility:LoadUi("FestivalActivitiesRecruitmentCellNew.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function FestivalActivitiesRecruitmentCellNew_ui:initLang()
	ButtonSmoker:setText(self.m_detailBtn, "102271")
end

function FestivalActivitiesRecruitmentCellNew_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function FestivalActivitiesRecruitmentCellNew_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function FestivalActivitiesRecruitmentCellNew_ui:onClickDetailBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickDetailBtn", pSender, event)
end

return FestivalActivitiesRecruitmentCellNew_ui

