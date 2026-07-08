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
local FestivalActivitiesLuckyDogCell_v2_ui = class("FestivalActivitiesLuckyDogCell_v2_ui")

--#ui propertys


--#function
function FestivalActivitiesLuckyDogCell_v2_ui:create(owner, viewType, paramTable)
	local ret = FestivalActivitiesLuckyDogCell_v2_ui.new()
	CustomUtility:LoadUi("FestivalActivitiesLuckyDogCell_v2.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function FestivalActivitiesLuckyDogCell_v2_ui:initLang()
end

function FestivalActivitiesLuckyDogCell_v2_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function FestivalActivitiesLuckyDogCell_v2_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function FestivalActivitiesLuckyDogCell_v2_ui:onClickGetMore(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickGetMore", pSender, event)
end

function FestivalActivitiesLuckyDogCell_v2_ui:onClickPicBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickPicBtn", pSender, event)
end

return FestivalActivitiesLuckyDogCell_v2_ui

