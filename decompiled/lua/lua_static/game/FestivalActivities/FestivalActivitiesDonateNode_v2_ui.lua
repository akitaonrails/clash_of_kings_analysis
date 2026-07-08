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
local FestivalActivitiesDonateNode_v2_ui = class("FestivalActivitiesDonateNode_v2_ui")

--#ui propertys


--#function
function FestivalActivitiesDonateNode_v2_ui:create(owner, viewType, paramTable)
	local ret = FestivalActivitiesDonateNode_v2_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("FestivalActivitiesDonateNode_v2.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function FestivalActivitiesDonateNode_v2_ui:initLang()
end

function FestivalActivitiesDonateNode_v2_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function FestivalActivitiesDonateNode_v2_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function FestivalActivitiesDonateNode_v2_ui:onDonate1Click(pSender, event)
	ButtonSmoker:forwardFunction(self, "onDonate1Click", pSender, event)
end

function FestivalActivitiesDonateNode_v2_ui:onDonate2Click(pSender, event)
	ButtonSmoker:forwardFunction(self, "onDonate2Click", pSender, event)
end

function FestivalActivitiesDonateNode_v2_ui:onDonate3Click(pSender, event)
	ButtonSmoker:forwardFunction(self, "onDonate3Click", pSender, event)
end

function FestivalActivitiesDonateNode_v2_ui:onClickDonationCount(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickDonationCount", pSender, event)
end

function FestivalActivitiesDonateNode_v2_ui:onClickDonateAll(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickDonateAll", pSender, event)
end

function FestivalActivitiesDonateNode_v2_ui:onClickViewResults(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickViewResults", pSender, event)
end

return FestivalActivitiesDonateNode_v2_ui

