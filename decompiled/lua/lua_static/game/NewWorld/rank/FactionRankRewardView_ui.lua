----------------------------
-- Author: Elex
-- Date: 2022-09-30 Friday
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
local FactionRankRewardView_ui = class("FactionRankRewardView_ui")

--#ui propertys


--#function
function FactionRankRewardView_ui:create(owner, viewType, paramTable)
	local ret = FactionRankRewardView_ui.new()
	CustomUtility:LoadUi("FactionRankRewardView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function FactionRankRewardView_ui:initLang()
	ButtonSmoker:setText(self.m_btnReward, "107516")
end

function FactionRankRewardView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function FactionRankRewardView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function FactionRankRewardView_ui:onCloseBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCloseBtnClick", pSender, event)
end

function FactionRankRewardView_ui:onClickReward(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickReward", pSender, event)
end

function FactionRankRewardView_ui:initTableView()
	TableViewSmoker:createView(self, "m_listTableView", "game.NewWorld.rank.FactionRankRewardCell", 1, 10, "FactionRankRewardCell")
end

function FactionRankRewardView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return FactionRankRewardView_ui

