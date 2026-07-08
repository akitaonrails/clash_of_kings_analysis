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
local WorldCupPlaceBetPopup_ui = class("WorldCupPlaceBetPopup_ui")

--#ui propertys


--#function
function WorldCupPlaceBetPopup_ui:create(owner, viewType, paramTable)
	local ret = WorldCupPlaceBetPopup_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:LoadUi("WorldCupPlaceBetPopup.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function WorldCupPlaceBetPopup_ui:initLang()
	LabelSmoker:setText(self.m_titleLabel, "53171821")
	LabelSmoker:setText(self.m_pLabelTTF45, "53171824")
	LabelSmoker:setText(self.m_pLabelTTF47, "53171825")
	LabelSmoker:setText(self.m_pLabelTTF49, "53171834")
	LabelSmoker:setText(self.m_pLabelTTF53, "53171822")
	LabelSmoker:setText(self.m_pLabelTTF54, "53171823")
	LabelSmoker:setText(self.m_getReward1, "53171835")
end

function WorldCupPlaceBetPopup_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function WorldCupPlaceBetPopup_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function WorldCupPlaceBetPopup_ui:onCloseButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCloseButtonClick", pSender, event)
end

function WorldCupPlaceBetPopup_ui:onAddClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onAddClick", pSender, event)
end

function WorldCupPlaceBetPopup_ui:onSubClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onSubClick", pSender, event)
end

function WorldCupPlaceBetPopup_ui:onConfirmClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onConfirmClick", pSender, event)
end

return WorldCupPlaceBetPopup_ui

