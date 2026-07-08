----------------------------
-- Author: Elex
-- Date: 2023-11-01 Wednesday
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
local DragonPlayoffFightTimeViewLua_ui = class("DragonPlayoffFightTimeViewLua_ui")

--#ui propertys


--#function
function DragonPlayoffFightTimeViewLua_ui:create(owner, viewType, paramTable)
	local ret = DragonPlayoffFightTimeViewLua_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("DragonPlayoffFightTimeViewLua.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function DragonPlayoffFightTimeViewLua_ui:initLang()
	LabelSmoker:setText(self.m_lblTitle, "52525534")
	LabelSmoker:setText(self.m_lbTime1, "52525618")
	LabelSmoker:setText(self.m_lbTime2, "52525618")
	LabelSmoker:setText(self.m_lbTime3, "52525618")
	ButtonSmoker:setText(self.m_btnConfirm, "101274")
end

function DragonPlayoffFightTimeViewLua_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function DragonPlayoffFightTimeViewLua_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function DragonPlayoffFightTimeViewLua_ui:onCloseButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCloseButtonClick", pSender, event)
end

function DragonPlayoffFightTimeViewLua_ui:onSelect1(pSender, event)
	ButtonSmoker:forwardFunction(self, "onSelect1", pSender, event)
end

function DragonPlayoffFightTimeViewLua_ui:onSelect2(pSender, event)
	ButtonSmoker:forwardFunction(self, "onSelect2", pSender, event)
end

function DragonPlayoffFightTimeViewLua_ui:onSelect3(pSender, event)
	ButtonSmoker:forwardFunction(self, "onSelect3", pSender, event)
end

function DragonPlayoffFightTimeViewLua_ui:onConfirmClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onConfirmClick", pSender, event)
end

function DragonPlayoffFightTimeViewLua_ui:onTouch(pSender, event)
	ButtonSmoker:forwardFunction(self, "onTouch", pSender, event)
end

return DragonPlayoffFightTimeViewLua_ui

