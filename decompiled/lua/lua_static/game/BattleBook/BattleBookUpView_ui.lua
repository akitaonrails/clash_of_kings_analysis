----------------------------
-- Author: Elex
-- Date: 2025-09-26 Friday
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
local BattleBookUpView_ui = class("BattleBookUpView_ui")

--#ui propertys


--#function
function BattleBookUpView_ui:create(owner, viewType, paramTable)
	local ret = BattleBookUpView_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:DoRes(666, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("BattleBookUpView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function BattleBookUpView_ui:initLang()
	LabelSmoker:setText(self.m_lb1, "105455")
	LabelSmoker:setText(self.m_lb2, "102203")
	LabelSmoker:setText(self.m_lbMax, "101752")
	LabelSmoker:setText(self.m_guardLabel, "361086")
	LabelSmoker:setText(self.m_itemNumTxt, "362020")
	LabelSmoker:setText(self.m_titleTxt, "362020")
	ButtonSmoker:setText(self.m_btnWear1, "361011")
	ButtonSmoker:setText(self.m_btnWear2, "361012")
	ButtonSmoker:setText(self.m_btnActivate, "146314")
end

function BattleBookUpView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function BattleBookUpView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function BattleBookUpView_ui:onClickBtnAttr(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnAttr", pSender, event)
end

function BattleBookUpView_ui:onClickBtnWear(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnWear", pSender, event)
end

function BattleBookUpView_ui:onClickBtnWear(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnWear", pSender, event)
end

function BattleBookUpView_ui:onClickBtnActivate(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnActivate", pSender, event)
end

function BattleBookUpView_ui:onClickBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtn", pSender, event)
end

function BattleBookUpView_ui:onClickAdd(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickAdd", pSender, event)
end

function BattleBookUpView_ui:onClickChangeArmy(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickChangeArmy", pSender, event)
end

function BattleBookUpView_ui:onClickAllAttr(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickAllAttr", pSender, event)
end

function BattleBookUpView_ui:onClickSetGuard(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickSetGuard", pSender, event)
end

function BattleBookUpView_ui:onLeftBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onLeftBtnClick", pSender, event)
end

function BattleBookUpView_ui:onRightBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onRightBtnClick", pSender, event)
end

function BattleBookUpView_ui:onRightBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onRightBtnClick", pSender, event)
end

function BattleBookUpView_ui:onClickLevelupAllBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickLevelupAllBtn", pSender, event)
end

function BattleBookUpView_ui:onClickHelp(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickHelp", pSender, event)
end

return BattleBookUpView_ui

