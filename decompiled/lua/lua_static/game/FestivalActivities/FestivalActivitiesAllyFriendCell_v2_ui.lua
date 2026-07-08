----------------------------
-- Author: Elex
-- Date: 2019-04-09 Tuesday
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
local FestivalActivitiesAllyFriendCell_v2_ui = class("FestivalActivitiesAllyFriendCell_v2_ui")

--#ui propertys


--#function
function FestivalActivitiesAllyFriendCell_v2_ui:create(owner, viewType, paramTable)
	local ret = FestivalActivitiesAllyFriendCell_v2_ui.new()
	CustomUtility:LoadUi("FestivalActivitiesAllyFriendCell_v2.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function FestivalActivitiesAllyFriendCell_v2_ui:initLang()
end

function FestivalActivitiesAllyFriendCell_v2_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function FestivalActivitiesAllyFriendCell_v2_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function FestivalActivitiesAllyFriendCell_v2_ui:onClickShare(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickShare", pSender, event)
end

return FestivalActivitiesAllyFriendCell_v2_ui

