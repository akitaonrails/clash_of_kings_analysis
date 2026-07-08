----------------------------
-- Author: Elex
-- Date: 2019-04-24 Wednesday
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
local RacingDailyRankReward_ui = class("RacingDailyRankReward_ui")

--#ui propertys


--#function
function RacingDailyRankReward_ui:create(owner, viewType, paramTable)
	local ret = RacingDailyRankReward_ui.new()
	CustomUtility:LoadUi("RacingDailyRankReward.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	return ret
end

function RacingDailyRankReward_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function RacingDailyRankReward_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function RacingDailyRankReward_ui:onCleanup()
	NodeSmoker:forwardFunction(self, "onCleanup")
end

function RacingDailyRankReward_ui:onCloseClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCloseClick", pSender, event)
end

function RacingDailyRankReward_ui:onRewardButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onRewardButtonClick", pSender, event)
end

function RacingDailyRankReward_ui:onRankDetail(pSender, event)
	ButtonSmoker:forwardFunction(self, "onRankDetail", pSender, event)
end

return RacingDailyRankReward_ui

