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
local FestivalActivitiesDiceChessLayer_ui = class("FestivalActivitiesDiceChessLayer_ui")

--#ui propertys


--#function
function FestivalActivitiesDiceChessLayer_ui:create(owner, viewType, paramTable)
	local ret = FestivalActivitiesDiceChessLayer_ui.new()
	CustomUtility:LoadUi("FestivalActivitiesDiceChessLayer.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function FestivalActivitiesDiceChessLayer_ui:initLang()
end

function FestivalActivitiesDiceChessLayer_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function FestivalActivitiesDiceChessLayer_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return FestivalActivitiesDiceChessLayer_ui

