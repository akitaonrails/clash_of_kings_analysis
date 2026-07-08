----------------------------
-- Author: Elex
-- Date: 2019-04-12 Friday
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
local FestivalActivitiesAllianceRecallNode_v2_ui = class("FestivalActivitiesAllianceRecallNode_v2_ui")

--#ui propertys


--#function
function FestivalActivitiesAllianceRecallNode_v2_ui:create(owner, viewType, paramTable)
	local ret = FestivalActivitiesAllianceRecallNode_v2_ui.new()
	CustomUtility:LoadUi("FestivalActivitiesAllianceRecallNode_v2.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function FestivalActivitiesAllianceRecallNode_v2_ui:initLang()
end

function FestivalActivitiesAllianceRecallNode_v2_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function FestivalActivitiesAllianceRecallNode_v2_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function FestivalActivitiesAllianceRecallNode_v2_ui:onClickGoto(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickGoto", pSender, event)
end

function FestivalActivitiesAllianceRecallNode_v2_ui:onBtnGiftClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtnGiftClick", pSender, event)
end

function FestivalActivitiesAllianceRecallNode_v2_ui:onBtnAllyClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtnAllyClick", pSender, event)
end

function FestivalActivitiesAllianceRecallNode_v2_ui:onBtnFriendClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtnFriendClick", pSender, event)
end

function FestivalActivitiesAllianceRecallNode_v2_ui:onClickTip(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickTip", pSender, event)
end

return FestivalActivitiesAllianceRecallNode_v2_ui

