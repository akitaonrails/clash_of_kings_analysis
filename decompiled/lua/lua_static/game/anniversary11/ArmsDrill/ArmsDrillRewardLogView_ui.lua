----------------------------
-- Author: Elex
-- Date: 2025-07-02 Wednesday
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
local ArmsDrillRewardLogView_ui = class("ArmsDrillRewardLogView_ui")

--#ui propertys


--#function
function ArmsDrillRewardLogView_ui:create(owner, viewType, paramTable)
	local ret = ArmsDrillRewardLogView_ui.new()
	CustomUtility:LoadUi("ArmsDrillRewardLogView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function ArmsDrillRewardLogView_ui:initLang()
end

function ArmsDrillRewardLogView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function ArmsDrillRewardLogView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function ArmsDrillRewardLogView_ui:onClickClose(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickClose", pSender, event)
end

function ArmsDrillRewardLogView_ui:initTableView()
	TableViewSmoker:createView(self, "m_tableView", "game.anniversary11.ArmsDrill.ArmsDrillRewardLogViewCell", 1, 10, "ArmsDrillRewardLogViewCell")
end

function ArmsDrillRewardLogView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return ArmsDrillRewardLogView_ui

