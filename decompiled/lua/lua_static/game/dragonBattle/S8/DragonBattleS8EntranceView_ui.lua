----------------------------
-- Author: Elex
-- Date: 2021-11-29 Monday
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
local DragonBattleS8EntranceView_ui = class("DragonBattleS8EntranceView_ui")

--#ui propertys


--#function
function DragonBattleS8EntranceView_ui:create(owner, viewType, paramTable)
	local ret = DragonBattleS8EntranceView_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("DragonBattleS8EntranceView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function DragonBattleS8EntranceView_ui:initLang()
	LabelSmoker:setText(self.m_labelTitle, "10200464")
	LabelSmoker:setText(self.m_lblCourseTitle, "138082")
	LabelSmoker:setText(self.m_uText1, "45000239")
	LabelSmoker:setText(self.m_text3, "182174")
	LabelSmoker:setText(self.m_lblFieldTitle, "10200466")
	LabelSmoker:setText(self.m_lblShopTitle, "10200467")
	LabelSmoker:setText(self.m_lblGuessTitle, "10200468")
	LabelSmoker:setText(self.m_lblSchedule, "10200465")
end

function DragonBattleS8EntranceView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function DragonBattleS8EntranceView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function DragonBattleS8EntranceView_ui:onClickBtnBack(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnBack", pSender, event)
end

function DragonBattleS8EntranceView_ui:onTipBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onTipBtnClick", pSender, event)
end

function DragonBattleS8EntranceView_ui:onClickBP(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBP", pSender, event)
end

function DragonBattleS8EntranceView_ui:onBtnInfo(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtnInfo", pSender, event)
end

function DragonBattleS8EntranceView_ui:onClickLeft(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickLeft", pSender, event)
end

function DragonBattleS8EntranceView_ui:onClickRight(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickRight", pSender, event)
end

function DragonBattleS8EntranceView_ui:onClickMainLeft(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickMainLeft", pSender, event)
end

function DragonBattleS8EntranceView_ui:onClickMainRight(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickMainRight", pSender, event)
end

function DragonBattleS8EntranceView_ui:onControlClickS8Field(pSender, event)
	ButtonSmoker:forwardFunction(self, "onControlClickS8Field", pSender, event)
end

function DragonBattleS8EntranceView_ui:onControlClickS8Shop(pSender, event)
	ButtonSmoker:forwardFunction(self, "onControlClickS8Shop", pSender, event)
end

function DragonBattleS8EntranceView_ui:onControlClickS8Guess(pSender, event)
	ButtonSmoker:forwardFunction(self, "onControlClickS8Guess", pSender, event)
end

return DragonBattleS8EntranceView_ui

