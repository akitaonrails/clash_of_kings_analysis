----------------------------
-- Author: Elex
-- Date: 2019-06-25 Tuesday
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
local FestivalActivitiesBattlePassUseItem_ui = class("FestivalActivitiesBattlePassUseItem_ui")

--#ui propertys


--#function
function FestivalActivitiesBattlePassUseItem_ui:create(owner, viewType, paramTable)
	local ret = FestivalActivitiesBattlePassUseItem_ui.new()
	CustomUtility:LoadUi("FestivalActivitiesBattlePassUseItem.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function FestivalActivitiesBattlePassUseItem_ui:initLang()
	LabelSmoker:setText(self.m_numinfo, "ttt")
	LabelSmoker:setText(self.m_desL, "350295")
	LabelSmoker:setText(self.m_num1, "350277")
end

function FestivalActivitiesBattlePassUseItem_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function FestivalActivitiesBattlePassUseItem_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function FestivalActivitiesBattlePassUseItem_ui:onClickBtn2(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtn2", pSender, event)
end

function FestivalActivitiesBattlePassUseItem_ui:onAddClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onAddClick", pSender, event)
end

function FestivalActivitiesBattlePassUseItem_ui:onSubClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onSubClick", pSender, event)
end

function FestivalActivitiesBattlePassUseItem_ui:onClicklLibaoBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClicklLibaoBtn", pSender, event)
end

function FestivalActivitiesBattlePassUseItem_ui:onClickBtn1(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtn1", pSender, event)
end

return FestivalActivitiesBattlePassUseItem_ui

