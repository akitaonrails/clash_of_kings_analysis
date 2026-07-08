----------------------------
-- Author: Elex
-- Date: 2019-02-13 Wednesday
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
local FestivalActivitiesBankCell_v2_ui = class("FestivalActivitiesBankCell_v2_ui")

--#ui propertys


--#function
function FestivalActivitiesBankCell_v2_ui:create(owner, viewType, paramTable)
	local ret = FestivalActivitiesBankCell_v2_ui.new()
	CustomUtility:LoadUi("FestivalActivitiesBankCell_v2.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function FestivalActivitiesBankCell_v2_ui:initLang()
end

function FestivalActivitiesBankCell_v2_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function FestivalActivitiesBankCell_v2_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function FestivalActivitiesBankCell_v2_ui:onClickBank(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBank", pSender, event)
end

return FestivalActivitiesBankCell_v2_ui

