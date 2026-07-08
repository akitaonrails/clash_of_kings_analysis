----------------------------
-- Author: Elex
-- Date: 2026-05-22 Friday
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
local DragonFireAllianceSupportView_ui = class("DragonFireAllianceSupportView_ui")

--#ui propertys


--#function
function DragonFireAllianceSupportView_ui:create(owner, viewType, paramTable)
	local ret = DragonFireAllianceSupportView_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:LoadUi("DragonFireAllianceSupportView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function DragonFireAllianceSupportView_ui:initLang()
end

function DragonFireAllianceSupportView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function DragonFireAllianceSupportView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function DragonFireAllianceSupportView_ui:onCloseBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCloseBtnClick", pSender, event)
end

function DragonFireAllianceSupportView_ui:onGetAllClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onGetAllClick", pSender, event)
end

function DragonFireAllianceSupportView_ui:initTableView()
	TableViewSmoker:createView(self, "m_tableView", "game.anniversary11.DragonFire.DragonFireAllianceSupportCell", 1, 10, "DragonFireAllianceSupportCell")
end

function DragonFireAllianceSupportView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return DragonFireAllianceSupportView_ui

