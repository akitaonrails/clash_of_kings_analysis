----------------------------
-- Author: Elex
-- Date: 2018-11-27 Tuesday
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
local FestivalActivitiesDonateNode_ui = class("FestivalActivitiesDonateNode_ui")

--#ui propertys


--#function
function FestivalActivitiesDonateNode_ui:create(owner, viewType, paramTable)
	local ret = FestivalActivitiesDonateNode_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("FestivalActivitiesDonateNode.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function FestivalActivitiesDonateNode_ui:initLang()
end

function FestivalActivitiesDonateNode_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function FestivalActivitiesDonateNode_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function FestivalActivitiesDonateNode_ui:onDonate1Click(pSender, event)
	ButtonSmoker:forwardFunction(self, "onDonate1Click", pSender, event)
end

function FestivalActivitiesDonateNode_ui:onDonate2Click(pSender, event)
	ButtonSmoker:forwardFunction(self, "onDonate2Click", pSender, event)
end

function FestivalActivitiesDonateNode_ui:onDonate3Click(pSender, event)
	ButtonSmoker:forwardFunction(self, "onDonate3Click", pSender, event)
end

function FestivalActivitiesDonateNode_ui:onClickDonationCount(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickDonationCount", pSender, event)
end

function FestivalActivitiesDonateNode_ui:onClickDonateAll(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickDonateAll", pSender, event)
end

function FestivalActivitiesDonateNode_ui:onClickViewResults(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickViewResults", pSender, event)
end

return FestivalActivitiesDonateNode_ui

