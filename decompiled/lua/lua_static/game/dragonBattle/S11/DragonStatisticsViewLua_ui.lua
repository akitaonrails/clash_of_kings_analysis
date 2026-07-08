----------------------------
-- Author: Elex
-- Date: 2023-10-20 Friday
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
local DragonStatisticsViewLua_ui = class("DragonStatisticsViewLua_ui")

--#ui propertys


--#function
function DragonStatisticsViewLua_ui:create(owner, viewType, paramTable)
	local ret = DragonStatisticsViewLua_ui.new()
	CustomUtility:DoRes(500, true)
	CustomUtility:DoRes(506, true)
	CustomUtility:DoRes(512, true)
	CustomUtility:LoadUi("DragonStatisticsViewLua.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function DragonStatisticsViewLua_ui:initLang()
	LabelSmoker:setText(self.m_labelTitle, "10200464")
end

function DragonStatisticsViewLua_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function DragonStatisticsViewLua_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function DragonStatisticsViewLua_ui:onRuleClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onRuleClick", pSender, event)
end

function DragonStatisticsViewLua_ui:onClickTab(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickTab", pSender, event)
end

function DragonStatisticsViewLua_ui:onClickTab(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickTab", pSender, event)
end

function DragonStatisticsViewLua_ui:onClickTab(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickTab", pSender, event)
end

function DragonStatisticsViewLua_ui:onClickTab(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickTab", pSender, event)
end

function DragonStatisticsViewLua_ui:onLeaveClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onLeaveClick", pSender, event)
end

function DragonStatisticsViewLua_ui:onManagerClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onManagerClick", pSender, event)
end

function DragonStatisticsViewLua_ui:onClickHelpBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickHelpBtn", pSender, event)
end

function DragonStatisticsViewLua_ui:onClickClose(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickClose", pSender, event)
end

return DragonStatisticsViewLua_ui

