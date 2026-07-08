----------------------------
-- Author: Elex
-- Date: 2017-08-08 17:03:33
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
local DragonSkill_New_ui = class("DragonSkill_New_ui")

--#ui propertys


--#function
function DragonSkill_New_ui:create(owner, viewType)
	local ret = DragonSkill_New_ui.new()
	CustomUtility:LoadUi("DragonSkill_New.ccbi", ret, owner, true, viewType)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	ret:initTableView()
	return ret
end

function DragonSkill_New_ui:initLang()
	LabelSmoker:setText(self.m_skillList, "164820")
	LabelSmoker:setText(self.m_selectAll, "139097")
	ButtonSmoker:setText(self.m_upgradeSwitch, "164822")
	ButtonSmoker:setText(self.m_changeSwitch, "164821")
	ButtonSmoker:setText(self.m_getMore, "164950")
	ButtonSmoker:setText(self.m_upgradeBtn, "164431")
end

function DragonSkill_New_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function DragonSkill_New_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function DragonSkill_New_ui:onClickSkillList(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickSkillList", pSender, event)
end

function DragonSkill_New_ui:onClickUpgradeSwitch(pSender, event)
	self.m_pNode30:setVisible(true)
	self.m_pNode31:setVisible(false)
	self.m_upgradeSwitch:setEnabled(false)
	self.m_changeSwitch:setEnabled(true)
	self.m_arrowSpr:setPosition(161, 10)
	self.m_pNode28:setVisible(true)
	self.m_pTableView33:setPosition(10000,35)
	self.m_pTableView32:setPosition(-1,108)
	ButtonSmoker:forwardFunction(self, "onClickUpgradeSwitch", pSender, event)
end

function DragonSkill_New_ui:onClickChangeSwitch(pSender, event)
	self.m_pNode31:setVisible(true)
	self.m_pNode30:setVisible(false)
	self.m_upgradeSwitch:setEnabled(true)
	self.m_changeSwitch:setEnabled(false)
	self.m_arrowSpr:setPosition(481, 10)
	self.m_pNode28:setVisible(false)
	self.m_pTableView32:setPosition(10000,108)
	self.m_pTableView33:setPosition(0,35)
	ButtonSmoker:forwardFunction(self, "onClickChangeSwitch", pSender, event)
end

function DragonSkill_New_ui:onClickGet(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickGet", pSender, event)
end

function DragonSkill_New_ui:onClickUpgrade(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickUpgrade", pSender, event)
end

function DragonSkill_New_ui:initTableView()
	TableViewSmoker:createView(self, "m_pTableView36", "game.NewDragon.DragonSkillIconCell_New", 0, 9, "DragonSkillIconCell_New")
	TableViewSmoker:createView(self, "m_pTableView32", "game.NewDragon.DragonSkillCell_New", 1, 8, "DragonSkillCell_New")
	TableViewSmoker:createView(self, "m_pTableView33", "game.NewDragon.DragonSkillChangeCell_New", 1, 16, "DragonSkillChangeCell_New")
end

function DragonSkill_New_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return DragonSkill_New_ui

