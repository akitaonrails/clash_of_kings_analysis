----------------------------
-- Author: Elex
-- Date: 2022-07-19 Tuesday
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
local KingdomMilepostStageCell_ui = class("KingdomMilepostStageCell_ui")

--#ui propertys


--#function
function KingdomMilepostStageCell_ui:create(owner, viewType, paramTable)
	local ret = KingdomMilepostStageCell_ui.new()
	CustomUtility:DoRes(5, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("KingdomMilepostStageCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function KingdomMilepostStageCell_ui:initLang()
	LabelSmoker:setText(self.m_btnLabel, "104953")
	LabelSmoker:setText(self.m_pLabelTTF19, "102539")
	LabelSmoker:setText(self.m_rewardTips, "683912")
	LabelSmoker:setText(self.m_lockLabel, "10300034")
end

function KingdomMilepostStageCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function KingdomMilepostStageCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function KingdomMilepostStageCell_ui:onGainClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onGainClick", pSender, event)
end

function KingdomMilepostStageCell_ui:onSkillClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onSkillClick", pSender, event)
end

function KingdomMilepostStageCell_ui:onRewardGroupClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onRewardGroupClick", pSender, event)
end

function KingdomMilepostStageCell_ui:initTableView()
	TableViewSmoker:createView(self, "m_taskList", "game.KingdomMilepost.view.KingdomMilepostTaskCell", 1, 5, "KingdomMilepostTaskCell")
end

function KingdomMilepostStageCell_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return KingdomMilepostStageCell_ui

