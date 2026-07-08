----------------------------
-- Author: Elex
-- Date: 2018-11-28 Wednesday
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
local ChristmasDayLotteryNode_ui = class("ChristmasDayLotteryNode_ui")

--#ui propertys


--#function
function ChristmasDayLotteryNode_ui:create(owner, viewType, paramTable)
	local ret = ChristmasDayLotteryNode_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("ChristmasDayLotteryNode.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function ChristmasDayLotteryNode_ui:initLang()
end

function ChristmasDayLotteryNode_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function ChristmasDayLotteryNode_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function ChristmasDayLotteryNode_ui:onClickRandom(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickRandom", pSender, event)
end

function ChristmasDayLotteryNode_ui:onClickRewardPool(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickRewardPool", pSender, event)
end

function ChristmasDayLotteryNode_ui:onClickGetMore(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickGetMore", pSender, event)
end

function ChristmasDayLotteryNode_ui:onClickGet(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickGet", pSender, event)
end

function ChristmasDayLotteryNode_ui:onClickReset(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickReset", pSender, event)
end

function ChristmasDayLotteryNode_ui:initTableView()
	TableViewSmoker:createView(self, "m_listTableView", "game.FestivalActivities.FestivalActivitiesRewardCell", 0, 5, "FestivalActivitiesRewardCell")
end

function ChristmasDayLotteryNode_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return ChristmasDayLotteryNode_ui

