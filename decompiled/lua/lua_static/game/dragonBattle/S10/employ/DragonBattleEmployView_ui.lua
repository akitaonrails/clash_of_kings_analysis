----------------------------
-- Author: Elex
-- Date: 2023-11-07 Tuesday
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
local DragonBattleEmployView_ui = class("DragonBattleEmployView_ui")

--#ui propertys


--#function
function DragonBattleEmployView_ui:create(owner, viewType, paramTable)
	local ret = DragonBattleEmployView_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("DragonBattleEmployView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function DragonBattleEmployView_ui:initLang()
	LabelSmoker:setText(self.m_leftTxt, "52525636")
	LabelSmoker:setText(self.m_titleLabel, "80000357")
	LabelSmoker:setText(self.m_descLabel, "52525639")
	LabelSmoker:setText(self.m_ruleLabel, "52525637")
	ButtonSmoker:setText(self.m_btnEmployEnter, "140013")
	ButtonSmoker:setText(self.m_btnEnd, "52525448")
end

function DragonBattleEmployView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function DragonBattleEmployView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function DragonBattleEmployView_ui:onClickRuleDes(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickRuleDes", pSender, event)
end

function DragonBattleEmployView_ui:onEmployEnterBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onEmployEnterBtnClick", pSender, event)
end

function DragonBattleEmployView_ui:onEndBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onEndBtnClick", pSender, event)
end

function DragonBattleEmployView_ui:onCloseButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCloseButtonClick", pSender, event)
end

return DragonBattleEmployView_ui

