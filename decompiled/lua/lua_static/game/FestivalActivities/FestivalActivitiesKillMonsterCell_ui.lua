----------------------------
-- Author: Elex
-- Date: 2019-02-28 Thursday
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
local FestivalActivitiesKillMonsterCell_ui = class("FestivalActivitiesKillMonsterCell_ui")

--#ui propertys


--#function
function FestivalActivitiesKillMonsterCell_ui:create(owner, viewType, paramTable)
	local ret = FestivalActivitiesKillMonsterCell_ui.new()
	CustomUtility:DoRes(11, true)
	CustomUtility:LoadUi("FestivalActivitiesKillMonsterCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function FestivalActivitiesKillMonsterCell_ui:initLang()
	LabelSmoker:setText(self.m_personalTitle, "xxx")
	LabelSmoker:setText(self.m_pointLabel, "x")
	LabelSmoker:setText(self.m_pLabelTip1, "x")
	LabelSmoker:setText(self.m_pLabelBtn1, "xxx")
	LabelSmoker:setText(self.m_kingdomTitle, "xxx")
	LabelSmoker:setText(self.m_pointLabel2, "x")
	LabelSmoker:setText(self.m_pLabelTip2, "x")
	LabelSmoker:setText(self.m_pLabelBtn2, "xxx")
end

function FestivalActivitiesKillMonsterCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function FestivalActivitiesKillMonsterCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function FestivalActivitiesKillMonsterCell_ui:onClickDesc(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickDesc", pSender, event)
end

function FestivalActivitiesKillMonsterCell_ui:onClickGetRwds1(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickGetRwds1", pSender, event)
end

function FestivalActivitiesKillMonsterCell_ui:onClickGetRwds2(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickGetRwds2", pSender, event)
end

return FestivalActivitiesKillMonsterCell_ui

