----------------------------
-- Author: Elex
-- Date: 2022-12-13 Tuesday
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
local DragonBattleS10WarmUpInfoView_ui = class("DragonBattleS10WarmUpInfoView_ui")

--#ui propertys


--#function
function DragonBattleS10WarmUpInfoView_ui:create(owner, viewType, paramTable)
	local ret = DragonBattleS10WarmUpInfoView_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("DragonBattleS10WarmUpInfoView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function DragonBattleS10WarmUpInfoView_ui:initLang()
	LabelSmoker:setText(self.m_lblCourseTitle, "138082")
	LabelSmoker:setText(self.m_uText1, "45000239")
	LabelSmoker:setText(self.m_text3, "182174")
	LabelSmoker:setText(self.m_lblTitle4, "52044952")
end

function DragonBattleS10WarmUpInfoView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function DragonBattleS10WarmUpInfoView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function DragonBattleS10WarmUpInfoView_ui:onCloseButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCloseButtonClick", pSender, event)
end

function DragonBattleS10WarmUpInfoView_ui:onCloseButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCloseButtonClick", pSender, event)
end

function DragonBattleS10WarmUpInfoView_ui:onBtnInfo(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtnInfo", pSender, event)
end

function DragonBattleS10WarmUpInfoView_ui:onClickLeft(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickLeft", pSender, event)
end

function DragonBattleS10WarmUpInfoView_ui:onClickRight(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickRight", pSender, event)
end

function DragonBattleS10WarmUpInfoView_ui:onClickMainLeft(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickMainLeft", pSender, event)
end

function DragonBattleS10WarmUpInfoView_ui:onClickMainRight(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickMainRight", pSender, event)
end

function DragonBattleS10WarmUpInfoView_ui:onCloseButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCloseButtonClick", pSender, event)
end

return DragonBattleS10WarmUpInfoView_ui

