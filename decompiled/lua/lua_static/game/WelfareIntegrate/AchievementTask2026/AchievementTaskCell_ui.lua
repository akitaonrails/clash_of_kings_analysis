----------------------------
-- Author: Elex
-- Date: 2026-06-02 Tuesday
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
local AchievementTaskCell_ui = class("AchievementTaskCell_ui")

--#ui propertys


--#function
function AchievementTaskCell_ui:create(owner, viewType, paramTable)
	local ret = AchievementTaskCell_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:LoadUi("AchievementTaskCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function AchievementTaskCell_ui:initLang()
end

function AchievementTaskCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function AchievementTaskCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function AchievementTaskCell_ui:onControlButton21(pSender, event)
	ButtonSmoker:forwardFunction(self, "onControlButton21", pSender, event)
end

function AchievementTaskCell_ui:onClickBtnGo(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnGo", pSender, event)
end

function AchievementTaskCell_ui:onGetButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onGetButtonClick", pSender, event)
end

return AchievementTaskCell_ui

