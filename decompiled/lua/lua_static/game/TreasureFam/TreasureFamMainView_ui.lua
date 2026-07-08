----------------------------
-- Author: Elex
-- Date: 2018-11-23 Friday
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
local TreasureFamMainView_ui = class("TreasureFamMainView_ui")

--#ui propertys


--#function
function TreasureFamMainView_ui:create(owner, viewType, paramTable)
	local ret = TreasureFamMainView_ui.new()
	CustomUtility:LoadUi("TreasureFamMainView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function TreasureFamMainView_ui:initLang()
	LabelSmoker:setText(self.m_titleLabel1, "105847")
	LabelSmoker:setText(self.m_pLabelTTF17, "4512003")
	LabelSmoker:setText(self.m_pLabelTTF21, "4512004")
	LabelSmoker:setText(self.m_pLabelTTF22, "4512041")
	LabelSmoker:setText(self.m_comingSoonLabel, "4512132")
	LabelSmoker:setText(self.m_desLabel1, "4512006")
	LabelSmoker:setText(self.m_desLabel2, "4512007")
	LabelSmoker:setText(self.m_desLabel3, "4512008")
	LabelSmoker:setText(self.m_desLabel4, "4512009")
	LabelSmoker:setText(self.m_titleLabel2, "4512121")
	ButtonSmoker:setText(self.m_exploreButton, "4512010")
	ButtonSmoker:setText(self.m_resetButton, "4512050")
end

function TreasureFamMainView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function TreasureFamMainView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function TreasureFamMainView_ui:onRankButton(pSender, event)
	ButtonSmoker:forwardFunction(self, "onRankButton", pSender, event)
end

function TreasureFamMainView_ui:onShopButton(pSender, event)
	ButtonSmoker:forwardFunction(self, "onShopButton", pSender, event)
end

function TreasureFamMainView_ui:onExploreButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onExploreButtonClick", pSender, event)
end

function TreasureFamMainView_ui:onExploreButton2Click(pSender, event)
	ButtonSmoker:forwardFunction(self, "onExploreButton2Click", pSender, event)
end

function TreasureFamMainView_ui:onResetButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onResetButtonClick", pSender, event)
end

function TreasureFamMainView_ui:onGoThisButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onGoThisButtonClick", pSender, event)
end

return TreasureFamMainView_ui

