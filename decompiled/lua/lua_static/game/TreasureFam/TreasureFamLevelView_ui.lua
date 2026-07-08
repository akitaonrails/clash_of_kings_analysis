----------------------------
-- Author: Elex
-- Date: 2018-11-15 Thursday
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
local TreasureFamLevelView_ui = class("TreasureFamLevelView_ui")

--#ui propertys


--#function
function TreasureFamLevelView_ui:create(owner, viewType, paramTable)
	local ret = TreasureFamLevelView_ui.new()
	CustomUtility:LoadUi("TreasureFamLevelView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function TreasureFamLevelView_ui:initLang()
	LabelSmoker:setText(self.m_btnLabel1, "4512004")
	LabelSmoker:setText(self.m_btnLabel2, "4512014")
	LabelSmoker:setText(self.m_btnLabel3, "4512013")
	LabelSmoker:setText(self.m_btnLabel4, "4512015")
	ButtonSmoker:setText(self.m_exploreButton, "5000212")
	ButtonSmoker:setText(self.m_rankBtn, "4512185")
end

function TreasureFamLevelView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function TreasureFamLevelView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function TreasureFamLevelView_ui:onGoThisButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onGoThisButtonClick", pSender, event)
end

function TreasureFamLevelView_ui:onBuyRobButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBuyRobButtonClick", pSender, event)
end

function TreasureFamLevelView_ui:onExploreButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onExploreButtonClick", pSender, event)
end

function TreasureFamLevelView_ui:onRankBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onRankBtnClick", pSender, event)
end

function TreasureFamLevelView_ui:onShopButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onShopButtonClick", pSender, event)
end

function TreasureFamLevelView_ui:onBattleReportButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBattleReportButtonClick", pSender, event)
end

function TreasureFamLevelView_ui:onGainButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onGainButtonClick", pSender, event)
end

function TreasureFamLevelView_ui:onSettingButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onSettingButtonClick", pSender, event)
end

function TreasureFamLevelView_ui:onWhereButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onWhereButtonClick", pSender, event)
end

function TreasureFamLevelView_ui:onLeftButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onLeftButtonClick", pSender, event)
end

function TreasureFamLevelView_ui:onRightButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onRightButtonClick", pSender, event)
end

return TreasureFamLevelView_ui

