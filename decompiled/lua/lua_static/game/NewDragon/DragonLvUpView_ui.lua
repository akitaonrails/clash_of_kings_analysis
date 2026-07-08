----------------------------
-- Author: Elex
-- Date: 2018-01-25 Thursday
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
local DragonLvUpView_ui = class("DragonLvUpView_ui")

--#ui propertys


--#function
function DragonLvUpView_ui:create(owner, viewType)
	local ret = DragonLvUpView_ui.new()
	CustomUtility:DoRes(520, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("DragonLvUpView.ccbi", ret, owner, true, viewType)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then		owner:initTableViewByOwner()
	else		ret:initTableView()	end	return ret
end

function DragonLvUpView_ui:initLang()
	LabelSmoker:setText(self.m_getExpInfo, "164995")
	LabelSmoker:setText(self.m_levelUpInfo, "139099")
	LabelSmoker:setText(self.m_goldNameLabel, "107518")
	ButtonSmoker:setText(self.m_upgradeBtn, "164431")
	ButtonSmoker:setText(self.m_quickUpgradeBtn, "164996")
end

function DragonLvUpView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function DragonLvUpView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function DragonLvUpView_ui:onClickUpgrade(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickUpgrade", pSender, event)
end

function DragonLvUpView_ui:onClickQuickUpgrade(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickQuickUpgrade", pSender, event)
end

function DragonLvUpView_ui:onClickGold(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickGold", pSender, event)
end

function DragonLvUpView_ui:onClickResource(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickResource", pSender, event)
end

function DragonLvUpView_ui:onCloseButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCloseButtonClick", pSender, event)
end

function DragonLvUpView_ui:initTableView()
	TableViewSmoker:createView(self, "m_pTableView21", "game.NewDragon.DragonInfoCell_New", 1, 12, "DragonInfoCell_New")
end

function DragonLvUpView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return DragonLvUpView_ui

