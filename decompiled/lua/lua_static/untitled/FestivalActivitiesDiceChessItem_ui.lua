----------------------------
-- Author: Elex
-- Date: 2020-04-29 Wednesday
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
local FestivalActivitiesDiceChessItem_ui = class("FestivalActivitiesDiceChessItem_ui")

--#ui propertys


--#function
function FestivalActivitiesDiceChessItem_ui:create(owner, viewType, paramTable)
	local ret = FestivalActivitiesDiceChessItem_ui.new()
	CustomUtility:LoadUi("FestivalActivitiesDiceChessItem.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function FestivalActivitiesDiceChessItem_ui:initLang()
end

function FestivalActivitiesDiceChessItem_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function FestivalActivitiesDiceChessItem_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return FestivalActivitiesDiceChessItem_ui

