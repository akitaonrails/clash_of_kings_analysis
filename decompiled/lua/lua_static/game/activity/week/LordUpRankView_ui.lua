----------------------------
-- Author: Elex
-- Date: 2018-06-07 Thursday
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
local LordUpRankView_ui = class("LordUpRankView_ui")

--#ui propertys


--#function
function LordUpRankView_ui:create(owner, viewType)
	local ret = LordUpRankView_ui.new()
	CustomUtility:DoRes(310, true)
	CustomUtility:DoRes(7, true)
	CustomUtility:LoadUi("LordUpgradeRankView.ccbi", ret, owner, true, viewType, viewSize, params)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function LordUpRankView_ui:initLang()
end

function LordUpRankView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function LordUpRankView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function LordUpRankView_ui:onClickTab1(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickTab1", pSender, event)
end

function LordUpRankView_ui:onClickTab2(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickTab2", pSender, event)
end

function LordUpRankView_ui:onClickTab3(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickTab3", pSender, event)
end

function LordUpRankView_ui:onClickRankBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickRankBtn", pSender, event)
end

function LordUpRankView_ui:onClickRewardBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickRewardBtn", pSender, event)
end

function LordUpRankView_ui:onGoActButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onGoActButtonClick", pSender, event)
end

function LordUpRankView_ui:initTableView()
	TableViewSmoker:createView(self, "m_tabListTableView", "game.activity.week.LordUpTabCell", 0, 4, "LordUpgradeTabCell")
	TableViewSmoker:createView(self, "m_tableViewRank", "game.activity.week.LordUpRankCell1", 1, 2, "LordUpgradeRankCell1")
	TableViewSmoker:createView(self, "m_tableViewReward", "game.activity.week.LordUpRankCell2", 1, 5, "LordUpgradeRankCell2")
end

function LordUpRankView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return LordUpRankView_ui

