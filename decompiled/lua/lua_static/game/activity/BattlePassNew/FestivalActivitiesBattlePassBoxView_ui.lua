----------------------------
-- Author: Elex
-- Date: 2019-08-14 Wednesday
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
local FestivalActivitiesBattlePassBoxView_ui = class("FestivalActivitiesBattlePassBoxView_ui")

--#ui propertys


--#function
function FestivalActivitiesBattlePassBoxView_ui:create(owner, viewType, paramTable)
	local ret = FestivalActivitiesBattlePassBoxView_ui.new()
	CustomUtility:LoadUi("FestivalActivitiesBattlePassBoxView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function FestivalActivitiesBattlePassBoxView_ui:initLang()
	LabelSmoker:setText(self.m_openL, "660047")
	LabelSmoker:setText(self.m_pLabelTTF58, "660502")
	LabelSmoker:setText(self.m_preL, "660042")
end

function FestivalActivitiesBattlePassBoxView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function FestivalActivitiesBattlePassBoxView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function FestivalActivitiesBattlePassBoxView_ui:onClickOpenBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickOpenBtn", pSender, event)
end

function FestivalActivitiesBattlePassBoxView_ui:onClickBtnAddBox(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnAddBox", pSender, event)
end

function FestivalActivitiesBattlePassBoxView_ui:onClicklLibaoBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClicklLibaoBtn", pSender, event)
end

function FestivalActivitiesBattlePassBoxView_ui:onClickPreBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickPreBtn", pSender, event)
end

function FestivalActivitiesBattlePassBoxView_ui:onClickShowAvatar(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickShowAvatar", pSender, event)
end

return FestivalActivitiesBattlePassBoxView_ui

