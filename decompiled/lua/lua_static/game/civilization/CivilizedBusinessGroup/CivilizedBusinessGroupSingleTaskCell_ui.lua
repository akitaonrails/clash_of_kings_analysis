----------------------------
-- Author: Elex
-- Date: 2019-12-27 Friday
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
local CivilizedBusinessGroupSingleTaskCell_ui = class("CivilizedBusinessGroupSingleTaskCell_ui")

--#ui propertys


--#function
function CivilizedBusinessGroupSingleTaskCell_ui:create(owner, viewType, paramTable)
	local ret = CivilizedBusinessGroupSingleTaskCell_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("CivilizedBusinessGroupSingleTaskCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function CivilizedBusinessGroupSingleTaskCell_ui:initLang()
	LabelSmoker:setText(self.m_title, "663510")
	LabelSmoker:setText(self.m_lblTaskDes, "663510")
	LabelSmoker:setText(self.m_lblTaskProcess, "663510")
	LabelSmoker:setText(self.m_lblNoTaskDes, "624231")
	ButtonSmoker:setText(self.m_btnGetTask, "101313")
	ButtonSmoker:setText(self.m_btnGetReward, "101313")
	ButtonSmoker:setText(self.m_btnGoToSpecial, "115331")
end

function CivilizedBusinessGroupSingleTaskCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function CivilizedBusinessGroupSingleTaskCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function CivilizedBusinessGroupSingleTaskCell_ui:onClickGetTask(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickGetTask", pSender, event)
end

function CivilizedBusinessGroupSingleTaskCell_ui:onClickGetReward(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickGetReward", pSender, event)
end

function CivilizedBusinessGroupSingleTaskCell_ui:onClickGoToSpecial(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickGoToSpecial", pSender, event)
end

return CivilizedBusinessGroupSingleTaskCell_ui

