----------------------------
-- Author: Elex
-- Date: 2019-06-21 Friday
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
local FestivalActivitiesBattlePassPayView_ui = class("FestivalActivitiesBattlePassPayView_ui")

--#ui propertys


--#function
function FestivalActivitiesBattlePassPayView_ui:create(owner, viewType, paramTable)
	local ret = FestivalActivitiesBattlePassPayView_ui.new()
	CustomUtility:LoadUi("FestivalActivitiesBattlePassPayView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function FestivalActivitiesBattlePassPayView_ui:initLang()
	LabelSmoker:setText(self.m_titleTTF, "350239")
	LabelSmoker:setText(self.m_lbBuy, "102148")
	LabelSmoker:setText(self.m_lbDesc, "350240")
end

function FestivalActivitiesBattlePassPayView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function FestivalActivitiesBattlePassPayView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function FestivalActivitiesBattlePassPayView_ui:onCloseButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCloseButtonClick", pSender, event)
end

function FestivalActivitiesBattlePassPayView_ui:onClickPay(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickPay", pSender, event)
end

function FestivalActivitiesBattlePassPayView_ui:onCancelButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCancelButtonClick", pSender, event)
end

return FestivalActivitiesBattlePassPayView_ui

