----------------------------
-- Author: Elex
-- Date: 2018-04-13 Friday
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
local NewDragonSkillView_ui = class("NewDragonSkillView_ui")

--#ui propertys


--#function
function NewDragonSkillView_ui:create(owner, viewType)
	local ret = NewDragonSkillView_ui.new()
	CustomUtility:LoadUi("NewDragonSkillView.ccbi", ret, owner, true, viewType)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then		owner:initTableViewByOwner()
	else		ret:initTableView()	end	return ret
end

function NewDragonSkillView_ui:initLang()
	ButtonSmoker:setText(self.m_upgradeSwitch, "164822")
	ButtonSmoker:setText(self.m_changeSwitch, "164821")
	ButtonSmoker:setText(self.m_upgradeBtn, "139279")
	ButtonSmoker:setText(self.m_getMoreBtn1, "164950")
	ButtonSmoker:setText(self.m_getMoreBtn2, "164950")
end

function NewDragonSkillView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function NewDragonSkillView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function NewDragonSkillView_ui:onClickSkillList(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickSkillList", pSender, event)
end

function NewDragonSkillView_ui:onClickUpgradeSwitch(pSender, event)
	self.m_pNode30:setVisible(true)
	self.m_pNode31:setVisible(false)
	self.m_upgradeSwitch:setEnabled(false)
	self.m_changeSwitch:setEnabled(true)
	self.m_pNode28:setVisible(true)
	ButtonSmoker:forwardFunction(self, "onClickUpgradeSwitch", pSender, event)
end

function NewDragonSkillView_ui:onClickChangeSwitch(pSender, event)
	self.m_pNode31:setVisible(true)
	self.m_pNode30:setVisible(false)
	self.m_upgradeSwitch:setEnabled(true)
	self.m_changeSwitch:setEnabled(false)
	self.m_pNode28:setVisible(false)
	ButtonSmoker:forwardFunction(self, "onClickChangeSwitch", pSender, event)
end

function NewDragonSkillView_ui:onClickUpgrade(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickUpgrade", pSender, event)
end

function NewDragonSkillView_ui:onClickGetBtn1(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickGetBtn1", pSender, event)
end

function NewDragonSkillView_ui:onClickGetBtn2(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickGetBtn2", pSender, event)
end

function NewDragonSkillView_ui:initTableView()
	TableViewSmoker:createView(self, "m_pTableView36", "game.NewDragon.NewDragonSkillIconCell_New", 0, 9, "NewDragonSkillIconCell_New")
	TableViewSmoker:createView(self, "m_pTableView32", "game.NewDragon.NewDragonSkillCell_New", 1, 8, "NewDragonSkillCell_New")
	TableViewSmoker:createView(self, "m_pTableView33", "game.NewDragon.NewDragonSkillChangeCell_New", 1, 16, "NewDragonSkillChangeCell_New")
end

function NewDragonSkillView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return NewDragonSkillView_ui

