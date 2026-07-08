----------------------------
-- Author: Elex
-- Date: 2025-04-14 Monday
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
local CivilizationCelebrationBuffCell_ui = class("CivilizationCelebrationBuffCell_ui")

--#ui propertys


--#function
function CivilizationCelebrationBuffCell_ui:create(owner, viewType, paramTable)
	local ret = CivilizationCelebrationBuffCell_ui.new()
	CustomUtility:LoadUi("CivilizationCelebrationBuffCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function CivilizationCelebrationBuffCell_ui:initLang()
	LabelSmoker:setText(self.m_lblActive, "130088")
	LabelSmoker:setText(self.m_lblIsBuy, "623063")
end

function CivilizationCelebrationBuffCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function CivilizationCelebrationBuffCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function CivilizationCelebrationBuffCell_ui:onBtnInfo(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtnInfo", pSender, event)
end

function CivilizationCelebrationBuffCell_ui:onClickPay(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickPay", pSender, event)
end

return CivilizationCelebrationBuffCell_ui

