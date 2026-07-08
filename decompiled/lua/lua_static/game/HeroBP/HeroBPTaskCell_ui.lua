----------------------------
-- Author: Elex
-- Date: 2025-07-10 Thursday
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
local HeroBPTaskCell_ui = class("HeroBPTaskCell_ui")

--#ui propertys


--#function
function HeroBPTaskCell_ui:create(owner, viewType, paramTable)
	local ret = HeroBPTaskCell_ui.new()
	CustomUtility:LoadUi("HeroBPTaskCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function HeroBPTaskCell_ui:initLang()
end

function HeroBPTaskCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function HeroBPTaskCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function HeroBPTaskCell_ui:onClickBtnBuy(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnBuy", pSender, event)
end

function HeroBPTaskCell_ui:onClickBtnGet(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnGet", pSender, event)
end

function HeroBPTaskCell_ui:initTableView()
	TableViewSmoker:createView(self, "m_tbGift", "game.FestivalActivities.FestivalActivitiesRewardCell", 0, 3, "FestivalActivitiesRewardCell")
	TableViewSmoker:createView(self, "m_tbReward", "game.FestivalActivities.FestivalActivitiesRewardCell", 0, 1, "FestivalActivitiesRewardCell")
end

function HeroBPTaskCell_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return HeroBPTaskCell_ui

