----------------------------
-- Author: Elex
-- Date: 2026-06-23 Tuesday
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
local SoldierTrainingView_ui = class("SoldierTrainingView_ui")

--#ui propertys


--#function
function SoldierTrainingView_ui:create(owner, viewType, paramTable)
	local ret = SoldierTrainingView_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("SoldierTrainingView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function SoldierTrainingView_ui:initLang()
	LabelSmoker:setText(self.m_labelTitle, "361200")
	LabelSmoker:setText(self.m_labelTalent1, "361202")
	LabelSmoker:setText(self.m_labelTalent2, "361203")
	LabelSmoker:setText(self.m_pLabelTTF35, "361201")
end

function SoldierTrainingView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function SoldierTrainingView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function SoldierTrainingView_ui:onClickTab1(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickTab1", pSender, event)
end

function SoldierTrainingView_ui:onClickTab2(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickTab2", pSender, event)
end

function SoldierTrainingView_ui:onClickTab3(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickTab3", pSender, event)
end

function SoldierTrainingView_ui:onClickTab4(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickTab4", pSender, event)
end

function SoldierTrainingView_ui:onClickShowDetail(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickShowDetail", pSender, event)
end

function SoldierTrainingView_ui:onClickTopSkill(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickTopSkill", pSender, event)
end

function SoldierTrainingView_ui:onRightBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onRightBtnClick", pSender, event)
end

function SoldierTrainingView_ui:onLeftBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onLeftBtnClick", pSender, event)
end

function SoldierTrainingView_ui:onClickMask(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickMask", pSender, event)
end

function SoldierTrainingView_ui:onClickShowSkillAttr(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickShowSkillAttr", pSender, event)
end

function SoldierTrainingView_ui:onClickLevelUp(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickLevelUp", pSender, event)
end

function SoldierTrainingView_ui:onClickSoldier(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickSoldier", pSender, event)
end

function SoldierTrainingView_ui:onClickSkill(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickSkill", pSender, event)
end

function SoldierTrainingView_ui:onClickMaskList(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickMaskList", pSender, event)
end

function SoldierTrainingView_ui:onClickMaskList11(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickMaskList11", pSender, event)
end

function SoldierTrainingView_ui:onClickMaskAll(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickMaskAll", pSender, event)
end

function SoldierTrainingView_ui:initTableView()
	TableViewSmoker:createView(self, "m_tableView", "game.SoldierTraining.SoldierTrainingSkillCell", 0, 3, "SoldierTrainingSkillCell")
end

function SoldierTrainingView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return SoldierTrainingView_ui

