----------------------------
-- Author: Elex
-- Date: 2022-08-26 Friday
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
local ArmysReformInfoNode_ui = class("ArmysReformInfoNode_ui")

--#ui propertys


--#function
function ArmysReformInfoNode_ui:create(owner, viewType, paramTable)
	local ret = ArmysReformInfoNode_ui.new()
	CustomUtility:DoRes(202, true)
	CustomUtility:DoRes(520, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("ArmysReformInfoNode.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function ArmysReformInfoNode_ui:initLang()
	LabelSmoker:setText(self.m_power1, "105034")
	LabelSmoker:setText(self.m_attack1, "103600")
	LabelSmoker:setText(self.m_defence1, "103601")
	LabelSmoker:setText(self.m_health1, "103605")
	LabelSmoker:setText(self.m_speed1, "103602")
	LabelSmoker:setText(self.m_weight1, "103604")
	LabelSmoker:setText(self.m_food1, "103606")
	LabelSmoker:setText(self.m_unLockNode1, "165135")
	LabelSmoker:setText(self.m_unLockNode2, "165135")
end

function ArmysReformInfoNode_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function ArmysReformInfoNode_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return ArmysReformInfoNode_ui

