----------------------------
-- Author: Elex
-- Date: 2017-11-08 Wednesday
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
local QuickUpgradeConfirmView_ui = class("QuickUpgradeConfirmView_ui")

--#ui propertys


--#function
function QuickUpgradeConfirmView_ui:create(owner, viewType)
	local ret = QuickUpgradeConfirmView_ui.new()
	CustomUtility:LoadUi("QuickUpgradeConfirmView.ccbi", ret, owner, true, viewType)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then		owner:initTableViewByOwner()
	else		ret:initTableView()	end	return ret
end

function QuickUpgradeConfirmView_ui:initLang()
end

function QuickUpgradeConfirmView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function QuickUpgradeConfirmView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function QuickUpgradeConfirmView_ui:onCancelButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCancelButtonClick", pSender, event)
end

function QuickUpgradeConfirmView_ui:onConfirmButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onConfirmButtonClick", pSender, event)
end

function QuickUpgradeConfirmView_ui:initTableView()
	TableViewSmoker:createView(self, "m_upgradeList", "game.QuickUpgrade.QuickUpgradeConfirmCell", 1, 10, "QuickUpgradeConfirmCell")
end

function QuickUpgradeConfirmView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return QuickUpgradeConfirmView_ui

