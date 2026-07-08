----------------------------
-- Author: Elex
-- Date: 2020-04-26 Sunday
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
local FestivalActivitiesLotteryMohuNode_ui = class("FestivalActivitiesLotteryMohuNode_ui")

--#ui propertys


--#function
function FestivalActivitiesLotteryMohuNode_ui:create(owner, viewType, paramTable)
	local ret = FestivalActivitiesLotteryMohuNode_ui.new()
	CustomUtility:LoadUi("FestivalActivitiesLotteryMohuNode.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function FestivalActivitiesLotteryMohuNode_ui:initLang()
end

function FestivalActivitiesLotteryMohuNode_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function FestivalActivitiesLotteryMohuNode_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function FestivalActivitiesLotteryMohuNode_ui:onClickRewardPool(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickRewardPool", pSender, event)
end

function FestivalActivitiesLotteryMohuNode_ui:onClickRandom(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickRandom", pSender, event)
end

function FestivalActivitiesLotteryMohuNode_ui:onClickGetMore(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickGetMore", pSender, event)
end

function FestivalActivitiesLotteryMohuNode_ui:onClickGet(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickGet", pSender, event)
end

function FestivalActivitiesLotteryMohuNode_ui:onClickReset(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickReset", pSender, event)
end

function FestivalActivitiesLotteryMohuNode_ui:initTableView()
	TableViewSmoker:createView(self, "m_listTableView", "game.FestivalActivities.FestivalActivitiesRewardCell", 0, 5, "FestivalActivitiesRewardCell")
end

function FestivalActivitiesLotteryMohuNode_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return FestivalActivitiesLotteryMohuNode_ui

