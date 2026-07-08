----------------------------
-- Author: Elex
-- Date: 2026-06-23 Tuesday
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
local ArmsDrillRankRewardView_ui = class("ArmsDrillRankRewardView_ui")

--#ui propertys


--#function
function ArmsDrillRankRewardView_ui:create(owner, viewType, paramTable)
	local ret = ArmsDrillRankRewardView_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:DoRes(666, true)
	CustomUtility:LoadUi("ArmsDrillRankRewardView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function ArmsDrillRankRewardView_ui:initLang()
	LabelSmoker:setText(self.m_titleLabel, "350405")
	LabelSmoker:setText(self.m_pLabelTTF67, "170008")
	LabelSmoker:setText(self.m_pLabelTTF68, "102139")
	LabelSmoker:setText(self.m_rankDesc, "175426")
	LabelSmoker:setText(self.m_lbTip, "101275")
end

function ArmsDrillRankRewardView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function ArmsDrillRankRewardView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function ArmsDrillRankRewardView_ui:onClickClose(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickClose", pSender, event)
end

function ArmsDrillRankRewardView_ui:initTableView()
	TableViewSmoker:createView(self, "m_contentTable", "game.anniversary11.ArmsDrill.ArmsDrillRankRewardCell", 1, 20, "ArmsDrillRankRewardCell")
end

function ArmsDrillRankRewardView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return ArmsDrillRankRewardView_ui

