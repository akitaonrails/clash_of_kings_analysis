----------------------------
-- Author: Elex
-- Date: 2022-05-05 Thursday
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
local FestivalActLotteryBloodRoseView_ui = class("FestivalActLotteryBloodRoseView_ui")

--#ui propertys


--#function
function FestivalActLotteryBloodRoseView_ui:create(owner, viewType, paramTable)
	local ret = FestivalActLotteryBloodRoseView_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("FestivalActLotteryBloodRoseView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function FestivalActLotteryBloodRoseView_ui:initLang()
end

function FestivalActLotteryBloodRoseView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function FestivalActLotteryBloodRoseView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function FestivalActLotteryBloodRoseView_ui:onClickRewardPool(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickRewardPool", pSender, event)
end

function FestivalActLotteryBloodRoseView_ui:onClickRandom(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickRandom", pSender, event)
end

function FestivalActLotteryBloodRoseView_ui:onClickGetMore(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickGetMore", pSender, event)
end

function FestivalActLotteryBloodRoseView_ui:onClickGet(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickGet", pSender, event)
end

function FestivalActLotteryBloodRoseView_ui:onClickReset(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickReset", pSender, event)
end

function FestivalActLotteryBloodRoseView_ui:initTableView()
	TableViewSmoker:createView(self, "m_listTableView", "game.FestivalActivities.FestivalActivitiesRewardCell", 0, 5, "FestivalActivitiesRewardCell")
end

function FestivalActLotteryBloodRoseView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return FestivalActLotteryBloodRoseView_ui

