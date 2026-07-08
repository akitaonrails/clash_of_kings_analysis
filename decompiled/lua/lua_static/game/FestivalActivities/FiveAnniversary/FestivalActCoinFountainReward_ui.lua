----------------------------
-- Author: Elex
-- Date: 2019-10-25 Friday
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
local FestivalActCoinFountainReward_ui = class("FestivalActCoinFountainReward_ui")

--#ui propertys


--#function
function FestivalActCoinFountainReward_ui:create(owner, viewType, paramTable)
	local ret = FestivalActCoinFountainReward_ui.new()
	CustomUtility:LoadUi("FestivalActCoinFountainReward.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function FestivalActCoinFountainReward_ui:initLang()
	LabelSmoker:setText(self.m_titleTTF, "650317")
	LabelSmoker:setText(self.m_lbTitleReward, "650319 ")
end

function FestivalActCoinFountainReward_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function FestivalActCoinFountainReward_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function FestivalActCoinFountainReward_ui:onCloseButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCloseButtonClick", pSender, event)
end

function FestivalActCoinFountainReward_ui:initTableView()
	TableViewSmoker:createView(self, "m_tableView", "game.FestivalActivities.FiveAnniversary.FestivalActCoinFountainRewardCell", 1, 10, "FestivalActCoinFountainRewardCell")
end

function FestivalActCoinFountainReward_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return FestivalActCoinFountainReward_ui

