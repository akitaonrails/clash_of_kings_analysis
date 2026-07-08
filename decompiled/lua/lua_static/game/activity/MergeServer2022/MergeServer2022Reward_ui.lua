----------------------------
-- Author: Elex
-- Date: 2022-08-09 Tuesday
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
local MergeServer2022Reward_ui = class("MergeServer2022Reward_ui")

--#ui propertys


--#function
function MergeServer2022Reward_ui:create(owner, viewType, paramTable)
	local ret = MergeServer2022Reward_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("MergeServer2022Reward.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function MergeServer2022Reward_ui:initLang()
	LabelSmoker:setText(self.m_pLabelTTF9, "360608")
	ButtonSmoker:setText(self.m_btnReward, "4249120")
	MarqueeSmoker:setText(self.m_lbTitle, "360607")
end

function MergeServer2022Reward_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function MergeServer2022Reward_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function MergeServer2022Reward_ui:onClickClose(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickClose", pSender, event)
end

function MergeServer2022Reward_ui:onClickBtnReward(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnReward", pSender, event)
end

function MergeServer2022Reward_ui:initTableView()
	TableViewSmoker:createView(self, "m_listTableView", "game.FestivalActivities.FestivalActivitiesRewardCell", 0, 10, "FestivalActivitiesRewardCell")
end

function MergeServer2022Reward_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return MergeServer2022Reward_ui

