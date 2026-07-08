----------------------------
-- Author: Elex
-- Date: 2020-03-31 Tuesday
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
local FestivalActivitiesFoXiaoBattleCell_ui = class("FestivalActivitiesFoXiaoBattleCell_ui")

--#ui propertys


--#function
function FestivalActivitiesFoXiaoBattleCell_ui:create(owner, viewType, paramTable)
	local ret = FestivalActivitiesFoXiaoBattleCell_ui.new()
	CustomUtility:LoadUi("FestivalActivitiesFoXiaoBattleCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function FestivalActivitiesFoXiaoBattleCell_ui:initLang()
end

function FestivalActivitiesFoXiaoBattleCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function FestivalActivitiesFoXiaoBattleCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function FestivalActivitiesFoXiaoBattleCell_ui:onClickArow(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickArow", pSender, event)
end

return FestivalActivitiesFoXiaoBattleCell_ui

