----------------------------
-- Author: Elex
-- Date: 2019-01-25 Friday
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
local TrainingTroopsActiveLayer_ui = class("TrainingTroopsActiveLayer_ui")

--#ui propertys


--#function
function TrainingTroopsActiveLayer_ui:create(owner, viewType, paramTable)
	local ret = TrainingTroopsActiveLayer_ui.new()
	CustomUtility:DoRes(204, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("TrainingTroopsActiveLayer.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function TrainingTroopsActiveLayer_ui:initLang()
	LabelSmoker:setText(self.m_labelTitle, "182075")
	LabelSmoker:setText(self.m_rankGlobal, "182079")
	LabelSmoker:setText(self.m_rankLocal, "182080")
	LabelSmoker:setText(self.m_labelPower, "182081")
	LabelSmoker:setText(self.m_pLabelTTF96, "182107")
	LabelSmoker:setText(self.m_labelCurOver, "176075")
	LabelSmoker:setText(self.m_labelTotalOver, "176075")
	LabelSmoker:setText(self.m_pLabelTTF100, "182108")
	LabelSmoker:setText(self.m_pLabelTTF103, "182085")
	LabelSmoker:setText(self.m_pLabelTTF107, "182092")
	LabelSmoker:setText(self.m_pLabelTTF1031, "182086")
	LabelSmoker:setText(self.m_pLabelTTF1071, "182092")
	LabelSmoker:setText(self.m_pLabelTTF1032, "182087")
	LabelSmoker:setText(self.m_pLabelTTF1072, "182092")
	LabelSmoker:setText(self.m_pLabelTTF1033, "182088")
	LabelSmoker:setText(self.m_pLabelTTF1073, "182092")
end

function TrainingTroopsActiveLayer_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function TrainingTroopsActiveLayer_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function TrainingTroopsActiveLayer_ui:onClickBtnInfo(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnInfo", pSender, event)
end

function TrainingTroopsActiveLayer_ui:onClickBtnCalendar(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnCalendar", pSender, event)
end

function TrainingTroopsActiveLayer_ui:onClickTrainingInfantry(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickTrainingInfantry", pSender, event)
end

function TrainingTroopsActiveLayer_ui:onControlTrainingCavalry(pSender, event)
	ButtonSmoker:forwardFunction(self, "onControlTrainingCavalry", pSender, event)
end

function TrainingTroopsActiveLayer_ui:onControlTrainingBowmen(pSender, event)
	ButtonSmoker:forwardFunction(self, "onControlTrainingBowmen", pSender, event)
end

function TrainingTroopsActiveLayer_ui:onControlTrainingVehicle(pSender, event)
	ButtonSmoker:forwardFunction(self, "onControlTrainingVehicle", pSender, event)
end

return TrainingTroopsActiveLayer_ui

