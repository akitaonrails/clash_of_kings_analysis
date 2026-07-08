----------------------------
-- Author: Elex
-- Date: 2026-05-09 Saturday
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
local SoldierTrainingSkillAttrView_ui = class("SoldierTrainingSkillAttrView_ui")

--#ui propertys


--#function
function SoldierTrainingSkillAttrView_ui:create(owner, viewType, paramTable)
	local ret = SoldierTrainingSkillAttrView_ui.new()
	CustomUtility:LoadUi("SoldierTrainingSkillAttrView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function SoldierTrainingSkillAttrView_ui:initLang()
	LabelSmoker:setText(self.m_titleLabel, "9712324")
	LabelSmoker:setText(self.m_lbTitle, "361010")
	LabelSmoker:setText(self.m_title1, "361013")
	LabelSmoker:setText(self.m_title3, "361027")
	LabelSmoker:setText(self.m_title2, "361014")
	ButtonSmoker:setText(self.m_btn1, "361011")
	ButtonSmoker:setText(self.m_btn2, "361012")
end

function SoldierTrainingSkillAttrView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function SoldierTrainingSkillAttrView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function SoldierTrainingSkillAttrView_ui:onClickClose(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickClose", pSender, event)
end

function SoldierTrainingSkillAttrView_ui:onClickBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtn", pSender, event)
end

function SoldierTrainingSkillAttrView_ui:onClickBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtn", pSender, event)
end

function SoldierTrainingSkillAttrView_ui:initTableView()
	TableViewSmoker:createView(self, "m_tbAttr", "game.SoldierTraining.SoldierTrainingSkillAttrViewCell", 1, 10, "SoldierTrainingSkillAttrViewCell")
end

function SoldierTrainingSkillAttrView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return SoldierTrainingSkillAttrView_ui

