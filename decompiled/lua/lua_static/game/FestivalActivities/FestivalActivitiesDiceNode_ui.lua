----------------------------
-- Author: Elex
-- Date: 2019-03-27 Wednesday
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
local FestivalActivitiesDiceNode_ui = class("FestivalActivitiesDiceNode_ui")

--#ui propertys


--#function
function FestivalActivitiesDiceNode_ui:create(owner, viewType, paramTable)
	local ret = FestivalActivitiesDiceNode_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("FestivalActivitiesDiceNode.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function FestivalActivitiesDiceNode_ui:initLang()
end

function FestivalActivitiesDiceNode_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function FestivalActivitiesDiceNode_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function FestivalActivitiesDiceNode_ui:onClickGoto(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickGoto", pSender, event)
end

function FestivalActivitiesDiceNode_ui:onClickDesc(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickDesc", pSender, event)
end

return FestivalActivitiesDiceNode_ui

