----------------------------
-- Author: Elex
-- Date: 2019-02-13 Wednesday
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
local FestivalActivitiesRankRwdsCell_v2_ui = class("FestivalActivitiesRankRwdsCell_v2_ui")

--#ui propertys


--#function
function FestivalActivitiesRankRwdsCell_v2_ui:create(owner, viewType, paramTable)
	local ret = FestivalActivitiesRankRwdsCell_v2_ui.new()
	CustomUtility:LoadUi("FestivalActivitiesRankRwdsCell_v2.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function FestivalActivitiesRankRwdsCell_v2_ui:initLang()
	LabelSmoker:setText(self.m_labelAccepted, "176038")
end

function FestivalActivitiesRankRwdsCell_v2_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function FestivalActivitiesRankRwdsCell_v2_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function FestivalActivitiesRankRwdsCell_v2_ui:onClickRwdBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickRwdBtn", pSender, event)
end

return FestivalActivitiesRankRwdsCell_v2_ui

