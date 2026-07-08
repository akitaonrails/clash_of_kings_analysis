----------------------------
-- Author: Elex
-- Date: 2019-03-25 Monday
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
local FestivalActivitiesVoidDonateNode_ui = class("FestivalActivitiesVoidDonateNode_ui")

--#ui propertys


--#function
function FestivalActivitiesVoidDonateNode_ui:create(owner, viewType, paramTable)
	local ret = FestivalActivitiesVoidDonateNode_ui.new()
	CustomUtility:LoadUi("FestivalActivitiesVoidDonateNode.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function FestivalActivitiesVoidDonateNode_ui:initLang()
	LabelSmoker:setText(self.m_infoLabel4, "500105")
	LabelSmoker:setText(self.m_pLabelTTF27, "500117")
	ButtonSmoker:setText(self.m_pControlButton26, "107531")
end

function FestivalActivitiesVoidDonateNode_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function FestivalActivitiesVoidDonateNode_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function FestivalActivitiesVoidDonateNode_ui:onDonate1Click(pSender, event)
	ButtonSmoker:forwardFunction(self, "onDonate1Click", pSender, event)
end

function FestivalActivitiesVoidDonateNode_ui:onDonate2Click(pSender, event)
	ButtonSmoker:forwardFunction(self, "onDonate2Click", pSender, event)
end

function FestivalActivitiesVoidDonateNode_ui:onDonate3Click(pSender, event)
	ButtonSmoker:forwardFunction(self, "onDonate3Click", pSender, event)
end

function FestivalActivitiesVoidDonateNode_ui:onClickDesc(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickDesc", pSender, event)
end

function FestivalActivitiesVoidDonateNode_ui:onClickGoto(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickGoto", pSender, event)
end

return FestivalActivitiesVoidDonateNode_ui

