----------------------------
-- Author: Elex
-- Date: 2018-11-20 Tuesday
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
local TreasureFamMonsterView_ui = class("TreasureFamMonsterView_ui")

--#ui propertys


--#function
function TreasureFamMonsterView_ui:create(owner, viewType, paramTable)
	local ret = TreasureFamMonsterView_ui.new()
	CustomUtility:LoadUi("TreasureFamMonsterView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function TreasureFamMonsterView_ui:initLang()
	LabelSmoker:setText(self.m_pLabelTTF26, "115331")
	LabelSmoker:setText(self.m_titleLabel, "4512012")
	LabelSmoker:setText(self.m_btnLabel1, "4512004")
	LabelSmoker:setText(self.m_btnLabel2, "4512014")
	LabelSmoker:setText(self.m_btnLabel3, "4512013")
	LabelSmoker:setText(self.m_btnLabel4, "4512015")
	ButtonSmoker:setText(self.m_attackButton, "103600")
end

function TreasureFamMonsterView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function TreasureFamMonsterView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function TreasureFamMonsterView_ui:onAttackButton(pSender, event)
	ButtonSmoker:forwardFunction(self, "onAttackButton", pSender, event)
end

function TreasureFamMonsterView_ui:onDetailButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onDetailButtonClick", pSender, event)
end

function TreasureFamMonsterView_ui:onShopButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onShopButtonClick", pSender, event)
end

function TreasureFamMonsterView_ui:onBattleReportButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBattleReportButtonClick", pSender, event)
end

function TreasureFamMonsterView_ui:onGainButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onGainButtonClick", pSender, event)
end

function TreasureFamMonsterView_ui:onSettingButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onSettingButtonClick", pSender, event)
end

return TreasureFamMonsterView_ui

