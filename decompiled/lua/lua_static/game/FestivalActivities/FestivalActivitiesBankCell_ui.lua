----------------------------
-- Author: Elex
-- Date: 2019-01-10 Thursday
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
local FestivalActivitiesBankCell_ui = class("FestivalActivitiesBankCell_ui")

--#ui propertys


--#function
function FestivalActivitiesBankCell_ui:create(owner, viewType, paramTable)
	local ret = FestivalActivitiesBankCell_ui.new()
	CustomUtility:LoadUi("FestivalActivitiesBankCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function FestivalActivitiesBankCell_ui:initLang()
end

function FestivalActivitiesBankCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function FestivalActivitiesBankCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function FestivalActivitiesBankCell_ui:onClickBank(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBank", pSender, event)
end

return FestivalActivitiesBankCell_ui

