----------------------------
-- Author: Elex
-- Date: 2019-04-17 Wednesday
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
local RamadanLotteryNode_ui = class("RamadanLotteryNode_ui")

--#ui propertys


--#function
function RamadanLotteryNode_ui:create(owner, viewType, paramTable)
	local ret = RamadanLotteryNode_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("RamadanLotteryNode.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function RamadanLotteryNode_ui:initLang()
end

function RamadanLotteryNode_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function RamadanLotteryNode_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function RamadanLotteryNode_ui:onClickRandom(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickRandom", pSender, event)
end

function RamadanLotteryNode_ui:onClickRewardPool(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickRewardPool", pSender, event)
end

function RamadanLotteryNode_ui:onClickInfo(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickInfo", pSender, event)
end

function RamadanLotteryNode_ui:onClickGetMore(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickGetMore", pSender, event)
end

function RamadanLotteryNode_ui:onClickGet(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickGet", pSender, event)
end

function RamadanLotteryNode_ui:onClickReset(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickReset", pSender, event)
end

function RamadanLotteryNode_ui:initTableView()
	TableViewSmoker:createView(self, "m_listTableView", "game.FestivalActivities.FestivalActivitiesRewardCell", 0, 5, "FestivalActivitiesRewardCell")
end

function RamadanLotteryNode_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return RamadanLotteryNode_ui

