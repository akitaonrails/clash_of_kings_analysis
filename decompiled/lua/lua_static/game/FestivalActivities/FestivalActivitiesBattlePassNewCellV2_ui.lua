----------------------------
-- Author: Elex
-- Date: 2023-10-12 Thursday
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
local FestivalActivitiesBattlePassNewCellV2_ui = class("FestivalActivitiesBattlePassNewCellV2_ui")

--#ui propertys


--#function
function FestivalActivitiesBattlePassNewCellV2_ui:create(owner, viewType, paramTable)
	local ret = FestivalActivitiesBattlePassNewCellV2_ui.new()
	CustomUtility:DoRes(502, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("FestivalActivitiesBattlePassNewCellV2.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function FestivalActivitiesBattlePassNewCellV2_ui:initLang()
end

function FestivalActivitiesBattlePassNewCellV2_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function FestivalActivitiesBattlePassNewCellV2_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return FestivalActivitiesBattlePassNewCellV2_ui

