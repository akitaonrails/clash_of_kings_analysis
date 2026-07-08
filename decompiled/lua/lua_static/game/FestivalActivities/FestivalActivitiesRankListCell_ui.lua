----------------------------
-- Author: Elex
-- Date: 2019-04-18 Thursday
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
local FestivalActivitiesRankListCell_ui = class("FestivalActivitiesRankListCell_ui")

--#ui propertys


--#function
function FestivalActivitiesRankListCell_ui:create(owner, viewType, paramTable)
	local ret = FestivalActivitiesRankListCell_ui.new()
	CustomUtility:DoRes(7, true)
	CustomUtility:LoadUi("FestivalActivitiesRankListCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function FestivalActivitiesRankListCell_ui:initLang()
end

function FestivalActivitiesRankListCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function FestivalActivitiesRankListCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return FestivalActivitiesRankListCell_ui

