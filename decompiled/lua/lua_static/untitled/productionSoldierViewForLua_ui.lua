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
local productionSoldierViewForLua_ui = class("productionSoldierViewForLua_ui")

--#ui propertys


--#function
function productionSoldierViewForLua_ui:create(owner, viewType, paramTable)
	local ret = productionSoldierViewForLua_ui.new()
	CustomUtility:DoRes(520, true)
	CustomUtility:DoRes(6, true)
	CustomUtility:DoRes(666, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("productionSoldierViewForLua.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function productionSoldierViewForLua_ui:initLang()
	LabelSmoker:setText(self.m_labelGuard, "9700205")
	ButtonSmoker:setText(self.m_restraint, "10300057")
end

function productionSoldierViewForLua_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function productionSoldierViewForLua_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function productionSoldierViewForLua_ui:(pSender, event)
	ButtonSmoker:forwardFunction(self, "", pSender, event)
end

function productionSoldierViewForLua_ui:onReduceClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onReduceClick", pSender, event)
end

function productionSoldierViewForLua_ui:onAddClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onAddClick", pSender, event)
end

function productionSoldierViewForLua_ui:onUseAddEftClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onUseAddEftClick", pSender, event)
end

function productionSoldierViewForLua_ui:onControlButton32(pSender, event)
	ButtonSmoker:forwardFunction(self, "onControlButton32", pSender, event)
end

function productionSoldierViewForLua_ui:onClickItem2Add(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickItem2Add", pSender, event)
end

function productionSoldierViewForLua_ui:onGoClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onGoClick", pSender, event)
end

function productionSoldierViewForLua_ui:onImmediateBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onImmediateBtnClick", pSender, event)
end

function productionSoldierViewForLua_ui:onTrainBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onTrainBtnClick", pSender, event)
end

function productionSoldierViewForLua_ui:onGainExplainClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onGainExplainClick", pSender, event)
end

function productionSoldierViewForLua_ui:onInfoBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onInfoBtnClick", pSender, event)
end

function productionSoldierViewForLua_ui:onClickRestraint(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickRestraint", pSender, event)
end

function productionSoldierViewForLua_ui:onUpgradeButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onUpgradeButtonClick", pSender, event)
end

function productionSoldierViewForLua_ui:onFortHelpClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onFortHelpClick", pSender, event)
end

function productionSoldierViewForLua_ui:onClearCDClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClearCDClick", pSender, event)
end

function productionSoldierViewForLua_ui:onClickSetting(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickSetting", pSender, event)
end

function productionSoldierViewForLua_ui:onClickBtnGuard(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnGuard", pSender, event)
end

return productionSoldierViewForLua_ui

