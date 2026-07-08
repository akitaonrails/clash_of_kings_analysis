----------------------------
-- Author: Elex
-- Date: 2023-09-25 Monday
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
local FestivalActivitiesBattlePassNewCell_ui = class("FestivalActivitiesBattlePassNewCell_ui")

--#ui propertys


--#function
function FestivalActivitiesBattlePassNewCell_ui:create(owner, viewType, paramTable)
	local ret = FestivalActivitiesBattlePassNewCell_ui.new()
	CustomUtility:DoRes(502, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("FestivalActivitiesBattlePassNewCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function FestivalActivitiesBattlePassNewCell_ui:initLang()
end

function FestivalActivitiesBattlePassNewCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function FestivalActivitiesBattlePassNewCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return FestivalActivitiesBattlePassNewCell_ui

