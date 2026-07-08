----------------------------
-- Author: Elex
-- Date: 2021-11-03 Wednesday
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
local ArmySkillRefineView_ui = class("ArmySkillRefineView_ui")

--#ui propertys


--#function
function ArmySkillRefineView_ui:create(owner, viewType, paramTable)
	local ret = ArmySkillRefineView_ui.new()
	CustomUtility:LoadUi("SoldierSkillRefineView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function ArmySkillRefineView_ui:initLang()
	LabelSmoker:setText(self.m_lblTips, "52246654")
	LabelSmoker:setText(self.m_lblAutoDes2, "52246655")
	ButtonSmoker:setText(self.m_btnSetPool, "52246651")
	ButtonSmoker:setText(self.m_btnRedefine, "52246650")
	ButtonSmoker:setText(self.m_btnChange, "111693")
	ButtonSmoker:setText(self.m_btnStop, "6100034")
end

function ArmySkillRefineView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function ArmySkillRefineView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function ArmySkillRefineView_ui:onClickBtnBack(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnBack", pSender, event)
end

function ArmySkillRefineView_ui:onTipsButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onTipsButtonClick", pSender, event)
end

function ArmySkillRefineView_ui:onClickSetPool(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickSetPool", pSender, event)
end

function ArmySkillRefineView_ui:bottomBlockClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "bottomBlockClick", pSender, event)
end

function ArmySkillRefineView_ui:onClickRedefine(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickRedefine", pSender, event)
end

function ArmySkillRefineView_ui:onClickChange(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickChange", pSender, event)
end

function ArmySkillRefineView_ui:onAddButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onAddButtonClick", pSender, event)
end

function ArmySkillRefineView_ui:onClickGetReward(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickGetReward", pSender, event)
end

function ArmySkillRefineView_ui:onClickAutoChoose(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickAutoChoose", pSender, event)
end

function ArmySkillRefineView_ui:onClickStop(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickStop", pSender, event)
end

function ArmySkillRefineView_ui:initTableView()
	TableViewSmoker:createView(self, "m_tableview", "game.army.ArmySkillRefineCell", 1, 10, "SoldierSkillRefineCell")
end

function ArmySkillRefineView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return ArmySkillRefineView_ui

