----------------------------
-- Author: Elex
-- Date: 2019-07-15 Monday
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
local FestivalActivitiesAnniversaryHistoryNode_ui = class("FestivalActivitiesAnniversaryHistoryNode_ui")

--#ui propertys


--#function
function FestivalActivitiesAnniversaryHistoryNode_ui:create(owner, viewType, paramTable)
	local ret = FestivalActivitiesAnniversaryHistoryNode_ui.new()
	CustomUtility:LoadUi("FestivalActivitiesAnniversaryHistoryNode.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function FestivalActivitiesAnniversaryHistoryNode_ui:initLang()
	LabelSmoker:setText(self.m_shareTimeLabel, "301149")
	ButtonSmoker:setText(self.m_gotoBtn, "133187")
end

function FestivalActivitiesAnniversaryHistoryNode_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function FestivalActivitiesAnniversaryHistoryNode_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function FestivalActivitiesAnniversaryHistoryNode_ui:onClickGoto(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickGoto", pSender, event)
end

return FestivalActivitiesAnniversaryHistoryNode_ui

