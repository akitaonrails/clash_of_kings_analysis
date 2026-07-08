----------------------------
-- Author: Elex
-- Date: 2019-01-25 Friday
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
local FestivalActivitiesRoseCollectNode_ui = class("FestivalActivitiesRoseCollectNode_ui")

--#ui propertys


--#function
function FestivalActivitiesRoseCollectNode_ui:create(owner, viewType, paramTable)
	local ret = FestivalActivitiesRoseCollectNode_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("FestivalActivitiesRoseCollectNode.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function FestivalActivitiesRoseCollectNode_ui:initLang()
end

function FestivalActivitiesRoseCollectNode_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function FestivalActivitiesRoseCollectNode_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function FestivalActivitiesRoseCollectNode_ui:onDonateClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onDonateClick", pSender, event)
end

function FestivalActivitiesRoseCollectNode_ui:onClickDesc(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickDesc", pSender, event)
end

return FestivalActivitiesRoseCollectNode_ui

