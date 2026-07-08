----------------------------
-- Author: Elex
-- Date: 2019-08-14 Wednesday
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
local FestivalActivitiesBattlePassProgressCell_ui = class("FestivalActivitiesBattlePassProgressCell_ui")

--#ui propertys


--#function
function FestivalActivitiesBattlePassProgressCell_ui:create(owner, viewType, paramTable)
	local ret = FestivalActivitiesBattlePassProgressCell_ui.new()
	CustomUtility:LoadUi("FestivalActivitiesBattlePassProgressCell.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function FestivalActivitiesBattlePassProgressCell_ui:initLang()
end

function FestivalActivitiesBattlePassProgressCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function FestivalActivitiesBattlePassProgressCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function FestivalActivitiesBattlePassProgressCell_ui:onClickBtnLock(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnLock", pSender, event)
end

function FestivalActivitiesBattlePassProgressCell_ui:onGetFreeButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onGetFreeButtonClick", pSender, event)
end

function FestivalActivitiesBattlePassProgressCell_ui:onGetPayButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onGetPayButtonClick", pSender, event)
end

return FestivalActivitiesBattlePassProgressCell_ui

