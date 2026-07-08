----------------------------
-- Author: Elex
-- Date: 2019-02-18 Monday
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
local FestivalActivitiesBattlePassCell_ui = class("FestivalActivitiesBattlePassCell_ui")

--#ui propertys


--#function
function FestivalActivitiesBattlePassCell_ui:create(owner, viewType, paramTable)
	local ret = FestivalActivitiesBattlePassCell_ui.new()
	CustomUtility:DoRes(502, true)
	CustomUtility:LoadUi("FestivalActivitiesBattlePassCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function FestivalActivitiesBattlePassCell_ui:initLang()
end

function FestivalActivitiesBattlePassCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function FestivalActivitiesBattlePassCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return FestivalActivitiesBattlePassCell_ui

