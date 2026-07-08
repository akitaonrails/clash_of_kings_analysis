----------------------------
-- Author: Elex
-- Date: 2021-01-19 Tuesday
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
local AchievementTask_ui = class("AchievementTask_ui")

--#ui propertys


--#function
function AchievementTask_ui:create(owner, viewType, paramTable)
	local ret = AchievementTask_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("Honor_AchievementTask.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function AchievementTask_ui:initLang()
	LabelSmoker:setText(self.m_lblEmpty, "683145")
end

function AchievementTask_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function AchievementTask_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function AchievementTask_ui:onClickFAQ(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickFAQ", pSender, event)
end

return AchievementTask_ui

