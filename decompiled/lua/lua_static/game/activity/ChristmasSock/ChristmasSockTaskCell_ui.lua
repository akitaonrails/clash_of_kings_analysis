----------------------------
-- Author: Elex
-- Date: 2024-12-03 Tuesday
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
local ChristmasSockTaskCell_ui = class("ChristmasSockTaskCell_ui")

--#ui propertys


--#function
function ChristmasSockTaskCell_ui:create(owner, viewType, paramTable)
	local ret = ChristmasSockTaskCell_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:LoadUi("ChristmasSockTaskCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function ChristmasSockTaskCell_ui:initLang()
	LabelSmoker:setText(self.m_lblTaskFinish, "9461630")
	ButtonSmoker:setText(self.m_btnGetTask, "9461628")
	ButtonSmoker:setText(self.m_btnGetReward, "9461629")
end

function ChristmasSockTaskCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function ChristmasSockTaskCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function ChristmasSockTaskCell_ui:onClickGetTask(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickGetTask", pSender, event)
end

function ChristmasSockTaskCell_ui:onClickGetReward(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickGetReward", pSender, event)
end

return ChristmasSockTaskCell_ui

