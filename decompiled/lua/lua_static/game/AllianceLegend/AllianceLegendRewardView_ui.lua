----------------------------
-- Author: Elex
-- Date: 2018-03-19 Monday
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
local AllianceLegendRewardView_ui = class("AllianceLegendRewardView_ui")

--#ui propertys


--#function
function AllianceLegendRewardView_ui:create(owner, viewType)
	local ret = AllianceLegendRewardView_ui.new()
	CustomUtility:DoRes(7, true)
	CustomUtility:DoRes(8, true)
	CustomUtility:LoadUi("AllianceLegendRewardView.ccbi", ret, owner, true, viewType)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then		owner:initTableViewByOwner()
	else		ret:initTableView()	end	return ret
end

function AllianceLegendRewardView_ui:initLang()
	LabelSmoker:setText(self.m_listTitleLabel, "140552")
	LabelSmoker:setText(self.m_titleLabel, "160673")
end

function AllianceLegendRewardView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function AllianceLegendRewardView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function AllianceLegendRewardView_ui:onClickClose(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickClose", pSender, event)
end

function AllianceLegendRewardView_ui:onHelpBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onHelpBtnClick", pSender, event)
end

function AllianceLegendRewardView_ui:initTableView()
	TableViewSmoker:createView(self, "m_stepTableView", "game.AllianceLegend.AllianceLegendRewardStepCell", 0, 10, "AllianceLegendRewardStepCell")
	TableViewSmoker:createView(self, "m_rewardListView", "game.AllianceLegend.AllianceLegendGlobalRewardCell", 1, 2, "AllianceLegendGlobalRewardCell")
end

function AllianceLegendRewardView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return AllianceLegendRewardView_ui

