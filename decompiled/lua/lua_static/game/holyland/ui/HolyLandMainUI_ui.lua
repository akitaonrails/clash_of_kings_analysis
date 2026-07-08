----------------------------
-- Author: Elex
-- Date: 2025-11-19 Wednesday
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
local HolyLandMainUI_ui = class("HolyLandMainUI_ui")

--#ui propertys


--#function
function HolyLandMainUI_ui:create(owner, viewType, paramTable)
	local ret = HolyLandMainUI_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:LoadUi("HolyLandMainUI.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function HolyLandMainUI_ui:initLang()
	LabelSmoker:setText(self.m_pFactionLabel, "80000240")
	LabelSmoker:setText(self.m_pIntelligenceLabel, "53108126")
	LabelSmoker:setText(self.m_pMailLabel, "101205")
	LabelSmoker:setText(self.m_pArmyLabel, "108557")
	LabelSmoker:setText(self.m_pRewardLabel, "102278")
end

function HolyLandMainUI_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function HolyLandMainUI_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function HolyLandMainUI_ui:onChatClicked(pSender, event)
	ButtonSmoker:forwardFunction(self, "onChatClicked", pSender, event)
end

function HolyLandMainUI_ui:onControlButton73(pSender, event)
	ButtonSmoker:forwardFunction(self, "onControlButton73", pSender, event)
end

function HolyLandMainUI_ui:onHomeClicked(pSender, event)
	ButtonSmoker:forwardFunction(self, "onHomeClicked", pSender, event)
end

function HolyLandMainUI_ui:onFactionClicked(pSender, event)
	ButtonSmoker:forwardFunction(self, "onFactionClicked", pSender, event)
end

function HolyLandMainUI_ui:onRewardClicked(pSender, event)
	ButtonSmoker:forwardFunction(self, "onRewardClicked", pSender, event)
end

function HolyLandMainUI_ui:onMailClicked(pSender, event)
	ButtonSmoker:forwardFunction(self, "onMailClicked", pSender, event)
end

function HolyLandMainUI_ui:onArmyClicked(pSender, event)
	ButtonSmoker:forwardFunction(self, "onArmyClicked", pSender, event)
end

function HolyLandMainUI_ui:onIntelligenceClicked(pSender, event)
	ButtonSmoker:forwardFunction(self, "onIntelligenceClicked", pSender, event)
end

function HolyLandMainUI_ui:onDivertClicked(pSender, event)
	ButtonSmoker:forwardFunction(self, "onDivertClicked", pSender, event)
end

function HolyLandMainUI_ui:onGoToClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onGoToClick", pSender, event)
end

function HolyLandMainUI_ui:onNextMapLevelClicked(pSender, event)
	ButtonSmoker:forwardFunction(self, "onNextMapLevelClicked", pSender, event)
end

function HolyLandMainUI_ui:onSearchClicked(pSender, event)
	ButtonSmoker:forwardFunction(self, "onSearchClicked", pSender, event)
end

function HolyLandMainUI_ui:onControlButton109(pSender, event)
	ButtonSmoker:forwardFunction(self, "onControlButton109", pSender, event)
end

function HolyLandMainUI_ui:onControlButton108(pSender, event)
	ButtonSmoker:forwardFunction(self, "onControlButton108", pSender, event)
end

function HolyLandMainUI_ui:onFClicked(pSender, event)
	ButtonSmoker:forwardFunction(self, "onFClicked", pSender, event)
end

function HolyLandMainUI_ui:onOpenFactionRankClicked(pSender, event)
	ButtonSmoker:forwardFunction(self, "onOpenFactionRankClicked", pSender, event)
end

function HolyLandMainUI_ui:onControlButton87(pSender, event)
	ButtonSmoker:forwardFunction(self, "onControlButton87", pSender, event)
end

function HolyLandMainUI_ui:onMileStoneClicked(pSender, event)
	ButtonSmoker:forwardFunction(self, "onMileStoneClicked", pSender, event)
end

function HolyLandMainUI_ui:onAddCommissionClicked(pSender, event)
	ButtonSmoker:forwardFunction(self, "onAddCommissionClicked", pSender, event)
end

function HolyLandMainUI_ui:onDelegateClicked(pSender, event)
	ButtonSmoker:forwardFunction(self, "onDelegateClicked", pSender, event)
end

function HolyLandMainUI_ui:onCancelClicked(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCancelClicked", pSender, event)
end

return HolyLandMainUI_ui

