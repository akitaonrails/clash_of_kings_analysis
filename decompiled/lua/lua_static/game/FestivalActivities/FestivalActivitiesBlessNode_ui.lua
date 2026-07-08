----------------------------
-- Author: Elex
-- Date: 2019-03-05 Tuesday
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
local FestivalActivitiesBlessNode_ui = class("FestivalActivitiesBlessNode_ui")

--#ui propertys


--#function
function FestivalActivitiesBlessNode_ui:create(owner, viewType, paramTable)
	local ret = FestivalActivitiesBlessNode_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("FestivalActivitiseBlessNode.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function FestivalActivitiesBlessNode_ui:initLang()
end

function FestivalActivitiesBlessNode_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function FestivalActivitiesBlessNode_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function FestivalActivitiesBlessNode_ui:onClickTree(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickTree", pSender, event)
end

function FestivalActivitiesBlessNode_ui:onClickHua(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickHua", pSender, event)
end

function FestivalActivitiesBlessNode_ui:onClickGive(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickGive", pSender, event)
end

function FestivalActivitiesBlessNode_ui:onClickBless(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBless", pSender, event)
end

function FestivalActivitiesBlessNode_ui:onClickPlant(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickPlant", pSender, event)
end

return FestivalActivitiesBlessNode_ui

