----------------------------
-- Author: Elex
-- Date: 2019-06-28 Friday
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
local FestivalActivitiesOnlineRewardCell_ui = class("FestivalActivitiesOnlineRewardCell_ui")

--#ui propertys


--#function
function FestivalActivitiesOnlineRewardCell_ui:create(owner, viewType, paramTable)
	local ret = FestivalActivitiesOnlineRewardCell_ui.new()
	CustomUtility:LoadUi("FestivalActivitiesOnlineRewardCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function FestivalActivitiesOnlineRewardCell_ui:initLang()
	LabelSmoker:setText(self.m_labelAccepted, "176038")
end

function FestivalActivitiesOnlineRewardCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function FestivalActivitiesOnlineRewardCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function FestivalActivitiesOnlineRewardCell_ui:onClickRwdBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickRwdBtn", pSender, event)
end

return FestivalActivitiesOnlineRewardCell_ui

