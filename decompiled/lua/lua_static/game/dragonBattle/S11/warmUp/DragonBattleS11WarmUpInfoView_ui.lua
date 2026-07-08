----------------------------
-- Author: Elex
-- Date: 2024-10-11 Friday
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
local DragonBattleS11WarmUpInfoView_ui = class("DragonBattleS11WarmUpInfoView_ui")

--#ui propertys


--#function
function DragonBattleS11WarmUpInfoView_ui:create(owner, viewType, paramTable)
	local ret = DragonBattleS11WarmUpInfoView_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("DragonBattleS11WarmUpInfoView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function DragonBattleS11WarmUpInfoView_ui:initLang()
	LabelSmoker:setText(self.m_lblCourseTitle, "138082")
	LabelSmoker:setText(self.m_uText1, "45000239")
	LabelSmoker:setText(self.m_lblTitle4, "102139")
end

function DragonBattleS11WarmUpInfoView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function DragonBattleS11WarmUpInfoView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function DragonBattleS11WarmUpInfoView_ui:onCloseButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCloseButtonClick", pSender, event)
end

function DragonBattleS11WarmUpInfoView_ui:onCloseButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCloseButtonClick", pSender, event)
end

function DragonBattleS11WarmUpInfoView_ui:onCloseButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCloseButtonClick", pSender, event)
end

return DragonBattleS11WarmUpInfoView_ui

