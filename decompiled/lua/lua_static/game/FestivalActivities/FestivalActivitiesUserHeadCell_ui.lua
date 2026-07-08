----------------------------
-- Author: Elex
-- Date: 2019-09-17 Tuesday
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
local FestivalActivitiesUserHeadCell_ui = class("FestivalActivitiesUserHeadCell_ui")

--#ui propertys


--#function
function FestivalActivitiesUserHeadCell_ui:create(owner, viewType, paramTable)
	local ret = FestivalActivitiesUserHeadCell_ui.new()
	CustomUtility:LoadUi("FestivalActivitiesUserHeadCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function FestivalActivitiesUserHeadCell_ui:initLang()
end

function FestivalActivitiesUserHeadCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function FestivalActivitiesUserHeadCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function FestivalActivitiesUserHeadCell_ui:onClickPicBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickPicBtn", pSender, event)
end

return FestivalActivitiesUserHeadCell_ui

