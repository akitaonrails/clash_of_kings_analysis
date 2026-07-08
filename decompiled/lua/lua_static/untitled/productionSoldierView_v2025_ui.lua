----------------------------
-- Author: Elex
-- Date: 2026-04-16 Thursday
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
local productionSoldierView_v2025_ui = class("productionSoldierView_v2025_ui")

--#ui propertys


--#function
function productionSoldierView_v2025_ui:create(owner, viewType, paramTable)
	local ret = productionSoldierView_v2025_ui.new()
	CustomUtility:DoRes(520, true)
	CustomUtility:DoRes(6, true)
	CustomUtility:DoRes(666, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("productionSoldierView_v2025.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function productionSoldierView_v2025_ui:initLang()
	LabelSmoker:setText(self.m_labelGuard, "9700205")
	ButtonSmoker:setText(self.m_restraint, "10300057")
end

function productionSoldierView_v2025_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function productionSoldierView_v2025_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function productionSoldierView_v2025_ui:onReduceClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onReduceClick", pSender, event)
end

function productionSoldierView_v2025_ui:onAddClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onAddClick", pSender, event)
end

function productionSoldierView_v2025_ui:onUseAddEftClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onUseAddEftClick", pSender, event)
end

function productionSoldierView_v2025_ui:onGoClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onGoClick", pSender, event)
end

function productionSoldierView_v2025_ui:onImmediateBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onImmediateBtnClick", pSender, event)
end

function productionSoldierView_v2025_ui:onTrainBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onTrainBtnClick", pSender, event)
end

function productionSoldierView_v2025_ui:onGainExplainClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onGainExplainClick", pSender, event)
end

function productionSoldierView_v2025_ui:onClearCDClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClearCDClick", pSender, event)
end

function productionSoldierView_v2025_ui:onClickSetting(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickSetting", pSender, event)
end

function productionSoldierView_v2025_ui:onInfoBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onInfoBtnClick", pSender, event)
end

function productionSoldierView_v2025_ui:onUpgradeButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onUpgradeButtonClick", pSender, event)
end

function productionSoldierView_v2025_ui:onFortHelpClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onFortHelpClick", pSender, event)
end

function productionSoldierView_v2025_ui:onClickBtnGuard(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnGuard", pSender, event)
end

function productionSoldierView_v2025_ui:onClickRestraint(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickRestraint", pSender, event)
end

return productionSoldierView_v2025_ui

