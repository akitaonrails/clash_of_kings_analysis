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
local ArmsDrillAllianceSupportView_ui = class("ArmsDrillAllianceSupportView_ui")

--#ui propertys


--#function
function ArmsDrillAllianceSupportView_ui:create(owner, viewType, paramTable)
	local ret = ArmsDrillAllianceSupportView_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:LoadUi("ArmsDrillAllianceSupportView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function ArmsDrillAllianceSupportView_ui:initLang()
end

function ArmsDrillAllianceSupportView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function ArmsDrillAllianceSupportView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function ArmsDrillAllianceSupportView_ui:onCloseBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCloseBtnClick", pSender, event)
end

function ArmsDrillAllianceSupportView_ui:onGetAllClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onGetAllClick", pSender, event)
end

function ArmsDrillAllianceSupportView_ui:initTableView()
	TableViewSmoker:createView(self, "m_tableView", "game.anniversary11.ArmsDrill.ArmsDrillAllianceSupportCell", 1, 10, "ArmsDrillAllianceSupportCell")
end

function ArmsDrillAllianceSupportView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return ArmsDrillAllianceSupportView_ui

