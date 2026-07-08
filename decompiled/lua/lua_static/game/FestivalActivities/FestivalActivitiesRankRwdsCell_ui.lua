----------------------------
-- Author: Elex
-- Date: 2018-10-31 Wednesday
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
local FestivalActivitiesRankRwdsCell_ui = class("FestivalActivitiesRankRwdsCell_ui")

--#ui propertys


--#function
function FestivalActivitiesRankRwdsCell_ui:create(owner, viewType, paramTable)
	local ret = FestivalActivitiesRankRwdsCell_ui.new()
	CustomUtility:LoadUi("FestivalActivitiesRankRwdsCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function FestivalActivitiesRankRwdsCell_ui:initLang()
	LabelSmoker:setText(self.m_labelAccepted, "176038")
end

function FestivalActivitiesRankRwdsCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function FestivalActivitiesRankRwdsCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function FestivalActivitiesRankRwdsCell_ui:onClickRwdBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickRwdBtn", pSender, event)
end

return FestivalActivitiesRankRwdsCell_ui

