----------------------------
-- Author: Elex
-- Date: 2019-10-17 Thursday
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
local DragonTowerSweepResult_ui = class("DragonTowerSweepResult_ui")

--#ui propertys


--#function
function DragonTowerSweepResult_ui:create(owner, viewType, paramTable)
	local ret = DragonTowerSweepResult_ui.new()
	CustomUtility:DoRes(505, true)
	CustomUtility:LoadUi("DragonTowerSweepResult_lua.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function DragonTowerSweepResult_ui:initLang()
	LabelSmoker:setText(self.m_statusCardNoTips, "301140")
	ButtonSmoker:setText(self.m_btnSure, "190015")
	ButtonSmoker:setText(self.m_statusCardBuy, "301146")
end

function DragonTowerSweepResult_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function DragonTowerSweepResult_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function DragonTowerSweepResult_ui:onClickBtnOk(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnOk", pSender, event)
end

function DragonTowerSweepResult_ui:onClickBtnBuy(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnBuy", pSender, event)
end

function DragonTowerSweepResult_ui:onClickBtnBack(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnBack", pSender, event)
end

function DragonTowerSweepResult_ui:initTableView()
	TableViewSmoker:createView(self, "m_tableView", "game.NewDragon.DragonTowerSweepResultCell", 1, 5, "DragonTowerSweepResultCell_lua")
end

function DragonTowerSweepResult_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return DragonTowerSweepResult_ui

