----------------------------
-- Author: Elex
-- Date: 2019-03-20 Wednesday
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
local CivilizationTimeLimitedActiveLayer_ui = class("CivilizationTimeLimitedActiveLayer_ui")

--#ui propertys


--#function
function CivilizationTimeLimitedActiveLayer_ui:create(owner, viewType, paramTable)
	local ret = CivilizationTimeLimitedActiveLayer_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("CivilizationTimeLimitedActiveLayer.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function CivilizationTimeLimitedActiveLayer_ui:initLang()
	LabelSmoker:setText(self.m_labelTitle, "182116")
	LabelSmoker:setText(self.m_pLabelTTF115, "182117")
	LabelSmoker:setText(self.m_pLabelTTF116, "182118")
	LabelSmoker:setText(self.m_rankGlobal, "182079")
	LabelSmoker:setText(self.m_labelPowerDaily, "182159")
	LabelSmoker:setText(self.m_labelPower, "182081")
	LabelSmoker:setText(self.m_pLabelTTF96, "182107")
	LabelSmoker:setText(self.m_labelCurOver, "176075")
	LabelSmoker:setText(self.m_labelTotalOver, "176075")
	LabelSmoker:setText(self.m_pLabelTTF100, "182108")
	LabelSmoker:setText(self.m_pLabelTTF103, "182121")
	LabelSmoker:setText(self.m_pLabelTTF107, "182125")
	LabelSmoker:setText(self.m_pLabelTTF1031, "182122")
	LabelSmoker:setText(self.m_pLabelTTF1071, "182126")
	LabelSmoker:setText(self.m_pLabelTTF1032, "182123")
	LabelSmoker:setText(self.m_pLabelTTF1072, "310009")
	LabelSmoker:setText(self.m_pLabelTTF1033, "182124")
	LabelSmoker:setText(self.m_pLabelTTF1073, "134104")
end

function CivilizationTimeLimitedActiveLayer_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function CivilizationTimeLimitedActiveLayer_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function CivilizationTimeLimitedActiveLayer_ui:onClickBtnInfo(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnInfo", pSender, event)
end

function CivilizationTimeLimitedActiveLayer_ui:onClickBtnCalendar(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnCalendar", pSender, event)
end

function CivilizationTimeLimitedActiveLayer_ui:onClickTrainingInfantry(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickTrainingInfantry", pSender, event)
end

function CivilizationTimeLimitedActiveLayer_ui:onClickBtnDes1(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnDes1", pSender, event)
end

function CivilizationTimeLimitedActiveLayer_ui:onControlTrainingCavalry(pSender, event)
	ButtonSmoker:forwardFunction(self, "onControlTrainingCavalry", pSender, event)
end

function CivilizationTimeLimitedActiveLayer_ui:onClickBtnDes2(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnDes2", pSender, event)
end

function CivilizationTimeLimitedActiveLayer_ui:onControlTrainingBowmen(pSender, event)
	ButtonSmoker:forwardFunction(self, "onControlTrainingBowmen", pSender, event)
end

function CivilizationTimeLimitedActiveLayer_ui:onClickBtnDes3(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnDes3", pSender, event)
end

function CivilizationTimeLimitedActiveLayer_ui:onControlTrainingVehicle(pSender, event)
	ButtonSmoker:forwardFunction(self, "onControlTrainingVehicle", pSender, event)
end

function CivilizationTimeLimitedActiveLayer_ui:onClickBtnDes4(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnDes4", pSender, event)
end

return CivilizationTimeLimitedActiveLayer_ui

