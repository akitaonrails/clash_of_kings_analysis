----------------------------
-- Author: Elex
-- Date: 2024-06-13 Thursday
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
local SBFTaskCell_ui = class("SBFTaskCell_ui")

--#ui propertys


--#function
function SBFTaskCell_ui:create(owner, viewType, paramTable)
	local ret = SBFTaskCell_ui.new()
	CustomUtility:LoadUi("SBFTaskCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function SBFTaskCell_ui:initLang()
	LabelSmoker:setText(self.m_lblTaskFinish, "9461630")
	ButtonSmoker:setText(self.m_btnGetTask, "9461628")
	ButtonSmoker:setText(self.m_btnGetReward, "9461629")
end

function SBFTaskCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function SBFTaskCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function SBFTaskCell_ui:onClickGetTask(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickGetTask", pSender, event)
end

function SBFTaskCell_ui:onClickGetReward(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickGetReward", pSender, event)
end

return SBFTaskCell_ui

