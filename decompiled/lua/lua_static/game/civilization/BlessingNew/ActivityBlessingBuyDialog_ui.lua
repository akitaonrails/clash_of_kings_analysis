----------------------------
-- Author: Elex
-- Date: 2024-10-12 Saturday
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
local ActivityBlessingBuyDialog_ui = class("ActivityBlessingBuyDialog_ui")

--#ui propertys


--#function
function ActivityBlessingBuyDialog_ui:create(owner, viewType, paramTable)
	local ret = ActivityBlessingBuyDialog_ui.new()
	CustomUtility:LoadUi("ActivityBlessingBuyDialog.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function ActivityBlessingBuyDialog_ui:initLang()
end

function ActivityBlessingBuyDialog_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function ActivityBlessingBuyDialog_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function ActivityBlessingBuyDialog_ui:onBtnSubClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtnSubClick", pSender, event)
end

function ActivityBlessingBuyDialog_ui:onBtnAddClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtnAddClick", pSender, event)
end

function ActivityBlessingBuyDialog_ui:onBtnBuyClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtnBuyClick", pSender, event)
end

function ActivityBlessingBuyDialog_ui:initTableView()
	TableViewSmoker:createView(self, "m_tableView", "game.civilization.BlessingNew.ActivityBlessingRewardCell", 0, 1, "ActivityBlessingRewardCell")
end

function ActivityBlessingBuyDialog_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return ActivityBlessingBuyDialog_ui

