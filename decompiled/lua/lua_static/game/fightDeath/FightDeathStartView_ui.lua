----------------------------
-- Author: Elex
-- Date: 2020-03-20 Friday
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
local FightDeathStartView_ui = class("FightDeathStartView_ui")

--#ui propertys


--#function
function FightDeathStartView_ui:create(owner, viewType, paramTable)
	local ret = FightDeathStartView_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("FightDeathStartView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function FightDeathStartView_ui:initLang()
	LabelSmoker:setText(self.m_labelTitle, "9900202")
	LabelSmoker:setText(self.m_labelTitle1, "9900203")
	LabelSmoker:setText(self.m_labelTitle1_1, "681376")
	LabelSmoker:setText(self.m_labelTitle2, "9900204")
	LabelSmoker:setText(self.m_labelTitle3, "9900205")
	LabelSmoker:setText(self.m_descTxt, "9900206")
	ButtonSmoker:setText(self.m_btnBattle, "9900207")
end

function FightDeathStartView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function FightDeathStartView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function FightDeathStartView_ui:onClickBtnSearch(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnSearch", pSender, event)
end

function FightDeathStartView_ui:onClickBtnSearch(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnSearch", pSender, event)
end

function FightDeathStartView_ui:onClickBtnScope1(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnScope1", pSender, event)
end

function FightDeathStartView_ui:onClickBtnScope2(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnScope2", pSender, event)
end

function FightDeathStartView_ui:onClickBtnScope3(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnScope3", pSender, event)
end

function FightDeathStartView_ui:onClickBtnScope4(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnScope4", pSender, event)
end

function FightDeathStartView_ui:onClickBtnClose(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnClose", pSender, event)
end

function FightDeathStartView_ui:onClickBtnSub(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnSub", pSender, event)
end

function FightDeathStartView_ui:onClickBtnAdd(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnAdd", pSender, event)
end

function FightDeathStartView_ui:onClickBtnBattle(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnBattle", pSender, event)
end

return FightDeathStartView_ui

