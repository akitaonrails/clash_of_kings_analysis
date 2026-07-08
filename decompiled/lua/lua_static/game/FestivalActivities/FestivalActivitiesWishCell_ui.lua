----------------------------
-- Author: Elex
-- Date: 2019-07-23 Tuesday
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
local FestivalActivitiesWishCell_ui = class("FestivalActivitiesWishCell_ui")

--#ui propertys


--#function
function FestivalActivitiesWishCell_ui:create(owner, viewType, paramTable)
	local ret = FestivalActivitiesWishCell_ui.new()
	CustomUtility:LoadUi("FestivalActivitiesWishRewardCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function FestivalActivitiesWishCell_ui:initLang()
end

function FestivalActivitiesWishCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function FestivalActivitiesWishCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function FestivalActivitiesWishCell_ui:onExchangeBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onExchangeBtnClick", pSender, event)
end

return FestivalActivitiesWishCell_ui

