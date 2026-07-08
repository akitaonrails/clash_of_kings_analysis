----------------------------
-- Author: Elex
-- Date: 2021-01-22 Friday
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
local DragonBPTaskCell_ui = class("DragonBPTaskCell_ui")

--#ui propertys


--#function
function DragonBPTaskCell_ui:create(owner, viewType, paramTable)
	local ret = DragonBPTaskCell_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("DragonBPTaskCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function DragonBPTaskCell_ui:initLang()
	LabelSmoker:setText(self.m_pLabelTTF17, "133114")
	ButtonSmoker:setText(self.m_btnGo, "106228")
end

function DragonBPTaskCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function DragonBPTaskCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function DragonBPTaskCell_ui:onClickBtnGo(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnGo", pSender, event)
end

function DragonBPTaskCell_ui:onClickBtnGet(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnGet", pSender, event)
end

function DragonBPTaskCell_ui:initTableView()
	TableViewSmoker:createView(self, "m_tableView", "game.activity.battlepass6.BattlePassTaskRewardCell", 0, 3, "BattlePassTaskRewardCell")
end

function DragonBPTaskCell_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return DragonBPTaskCell_ui

