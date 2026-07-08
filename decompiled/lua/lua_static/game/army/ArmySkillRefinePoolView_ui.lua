----------------------------
-- Author: Elex
-- Date: 2021-10-20 Wednesday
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
local ArmySkillRefinePoolView_ui = class("ArmySkillRefinePoolView_ui")

--#ui propertys


--#function
function ArmySkillRefinePoolView_ui:create(owner, viewType, paramTable)
	local ret = ArmySkillRefinePoolView_ui.new()
	CustomUtility:LoadUi("SoldierSkillRefinePoolView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function ArmySkillRefinePoolView_ui:initLang()
	LabelSmoker:setText(self.m_lblDes1, "52246657")
	LabelSmoker:setText(self.m_lblDes2, "52246658")
end

function ArmySkillRefinePoolView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function ArmySkillRefinePoolView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function ArmySkillRefinePoolView_ui:onOkButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onOkButtonClick", pSender, event)
end

function ArmySkillRefinePoolView_ui:onClickNum(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickNum", pSender, event)
end

function ArmySkillRefinePoolView_ui:onClickNum(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickNum", pSender, event)
end

function ArmySkillRefinePoolView_ui:onClickNum(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickNum", pSender, event)
end

function ArmySkillRefinePoolView_ui:initTableView()
	TableViewSmoker:createView(self, "m_tableview", "game.army.ArmySkillRefinePoolCell", 1, 10, "SoldierSkillRefinePoolCell")
end

function ArmySkillRefinePoolView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return ArmySkillRefinePoolView_ui

