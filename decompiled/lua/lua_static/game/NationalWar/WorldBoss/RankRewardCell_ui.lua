----------------------------
-- Author: Elex
-- Date: 2019-07-26 Friday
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
local RankRewardCell_ui = class("RankRewardCell_ui")

--#ui propertys


--#function
function RankRewardCell_ui:create(owner, viewType, paramTable)
	local ret = RankRewardCell_ui.new()
	CustomUtility:LoadUi("WorldBossRankRewardCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function RankRewardCell_ui:initLang()
end

function RankRewardCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function RankRewardCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function RankRewardCell_ui:onClickReward(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickReward", pSender, event)
end

return RankRewardCell_ui

