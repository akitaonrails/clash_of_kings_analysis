----------------------------
-- Author: Elex
-- Date: 2025-02-11 Tuesday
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
local BattlePassTaskCell_ui = class("BattlePassTaskCell_ui")

--#ui propertys


--#function
function BattlePassTaskCell_ui:create(owner, viewType, paramTable)
	local ret = BattlePassTaskCell_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:DoRes(666, true)
	CustomUtility:LoadUi("BattlePassTaskCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function BattlePassTaskCell_ui:initLang()
	LabelSmoker:setText(self.m_pLabelTTF17, "133114")
	ButtonSmoker:setText(self.m_btnGo, "106228")
end

function BattlePassTaskCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function BattlePassTaskCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function BattlePassTaskCell_ui:onClickBtnGo(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnGo", pSender, event)
end

function BattlePassTaskCell_ui:onClickBtnGet(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnGet", pSender, event)
end

function BattlePassTaskCell_ui:initTableView()
	TableViewSmoker:createView(self, "m_tableView", "game.activity.battlepass6.BattlePassTaskRewardCell", 0, 3, "BattlePassTaskRewardCell")
end

function BattlePassTaskCell_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return BattlePassTaskCell_ui

