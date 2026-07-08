----------------------------
-- Author: Elex
-- Date: 2018-05-24 Thursday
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
local DuoBaoActivityView_ui = class("DuoBaoActivityView_ui")

--#ui propertys


--#function
function DuoBaoActivityView_ui:create(owner, viewType, paramTable)
	local ret = DuoBaoActivityView_ui.new()
	CustomUtility:LoadUi("DuoBaoActivityView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function DuoBaoActivityView_ui:initLang()
end

function DuoBaoActivityView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function DuoBaoActivityView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function DuoBaoActivityView_ui:onPastRewardsButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onPastRewardsButtonClick", pSender, event)
end

function DuoBaoActivityView_ui:onBuyRecordButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBuyRecordButtonClick", pSender, event)
end

function DuoBaoActivityView_ui:initTableView()
	TableViewSmoker:createView(self, "m_tableView1", "game.activity.DuoBaoActivity.DuoBaoActivityCell", 1, 1, "DuoBaoActivityCell")
end

function DuoBaoActivityView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return DuoBaoActivityView_ui

