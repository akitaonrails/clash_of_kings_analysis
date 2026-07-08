----------------------------
-- Author: Elex
-- Date: 2018-12-17 Monday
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
local FestivalActivitiesGuideView_ui = class("FestivalActivitiesGuideView_ui")

--#ui propertys


--#function
function FestivalActivitiesGuideView_ui:create(owner, viewType, paramTable)
	local ret = FestivalActivitiesGuideView_ui.new()
	CustomUtility:DoRes(100, true)
	CustomUtility:LoadUi("FestivalActivitiesGuideView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function FestivalActivitiesGuideView_ui:initLang()
end

function FestivalActivitiesGuideView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function FestivalActivitiesGuideView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return FestivalActivitiesGuideView_ui

