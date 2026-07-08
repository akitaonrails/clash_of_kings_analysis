----------------------------
-- Author: Elex
-- Date: 2019-07-10 Wednesday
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
local FestivalActivitiesFiveAnniversaryBlessNode_ui = class("FestivalActivitiesFiveAnniversaryBlessNode_ui")

--#ui propertys


--#function
function FestivalActivitiesFiveAnniversaryBlessNode_ui:create(owner, viewType, paramTable)
	local ret = FestivalActivitiesFiveAnniversaryBlessNode_ui.new()
	CustomUtility:LoadUi("FestivalActivitiesFiveAnniversaryBlessNode.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function FestivalActivitiesFiveAnniversaryBlessNode_ui:initLang()
end

function FestivalActivitiesFiveAnniversaryBlessNode_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function FestivalActivitiesFiveAnniversaryBlessNode_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function FestivalActivitiesFiveAnniversaryBlessNode_ui:onClickGo(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickGo", pSender, event)
end

return FestivalActivitiesFiveAnniversaryBlessNode_ui

