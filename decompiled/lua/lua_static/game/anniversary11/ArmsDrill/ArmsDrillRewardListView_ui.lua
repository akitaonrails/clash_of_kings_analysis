----------------------------
-- Author: Elex
-- Date: 2025-06-23 Monday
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
local ArmsDrillRewardListView_ui = class("ArmsDrillRewardListView_ui")

--#ui propertys


--#function
function ArmsDrillRewardListView_ui:create(owner, viewType, paramTable)
	local ret = ArmsDrillRewardListView_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:LoadUi("ArmsDrillRewardListView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function ArmsDrillRewardListView_ui:initLang()
end

function ArmsDrillRewardListView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function ArmsDrillRewardListView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function ArmsDrillRewardListView_ui:onClickClose(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickClose", pSender, event)
end

function ArmsDrillRewardListView_ui:onBtnTab1Click(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtnTab1Click", pSender, event)
end

function ArmsDrillRewardListView_ui:onBtnTab2Click(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtnTab2Click", pSender, event)
end

function ArmsDrillRewardListView_ui:initTableView()
	TableViewSmoker:createView(self, "m_tableView1", "game.anniversary11.ArmsDrill.ArmsDrillRewardListCell", 1, 10, "ArmsDrillRewardListCell")
	TableViewSmoker:createView(self, "m_tableView2", "game.anniversary11.ArmsDrill.ArmsDrillRewardListCell", 1, 10, "ArmsDrillRewardListCell")
end

function ArmsDrillRewardListView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return ArmsDrillRewardListView_ui

