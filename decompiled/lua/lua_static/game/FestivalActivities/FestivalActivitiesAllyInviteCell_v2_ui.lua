----------------------------
-- Author: Elex
-- Date: 2019-05-17 Friday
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
local FestivalActivitiesAllyInviteCell_v2_ui = class("FestivalActivitiesAllyInviteCell_v2_ui")

--#ui propertys


--#function
function FestivalActivitiesAllyInviteCell_v2_ui:create(owner, viewType, paramTable)
	local ret = FestivalActivitiesAllyInviteCell_v2_ui.new()
	CustomUtility:LoadUi("FestivalActivitiesAllyInviteCell_v2.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function FestivalActivitiesAllyInviteCell_v2_ui:initLang()
end

function FestivalActivitiesAllyInviteCell_v2_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function FestivalActivitiesAllyInviteCell_v2_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function FestivalActivitiesAllyInviteCell_v2_ui:onClickInvite(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickInvite", pSender, event)
end

function FestivalActivitiesAllyInviteCell_v2_ui:onClickRole(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickRole", pSender, event)
end

return FestivalActivitiesAllyInviteCell_v2_ui

