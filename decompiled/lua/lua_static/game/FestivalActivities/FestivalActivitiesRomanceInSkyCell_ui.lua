----------------------------
-- Author: Elex
-- Date: 2020-05-15 Friday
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
local FestivalActivitiesRomanceInSkyCell_ui = class("FestivalActivitiesRomanceInSkyCell_ui")

--#ui propertys


--#function
function FestivalActivitiesRomanceInSkyCell_ui:create(owner, viewType, paramTable)
	local ret = FestivalActivitiesRomanceInSkyCell_ui.new()
	CustomUtility:LoadUi("FestivalActivitiesRomanceInSkyCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function FestivalActivitiesRomanceInSkyCell_ui:initLang()
end

function FestivalActivitiesRomanceInSkyCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function FestivalActivitiesRomanceInSkyCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function FestivalActivitiesRomanceInSkyCell_ui:onClickArow(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickArow", pSender, event)
end

return FestivalActivitiesRomanceInSkyCell_ui

