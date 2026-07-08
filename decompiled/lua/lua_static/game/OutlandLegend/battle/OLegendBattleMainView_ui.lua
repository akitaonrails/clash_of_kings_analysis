----------------------------
-- Author: Elex
-- Date: 2025-02-08 Saturday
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
local OLegendBattleMainView_ui = class("OLegendBattleMainView_ui")

--#ui propertys


--#function
function OLegendBattleMainView_ui:create(owner, viewType, paramTable)
	local ret = OLegendBattleMainView_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("OLegendBattleMainView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function OLegendBattleMainView_ui:initLang()
	MarqueeSmoker:setText(self.m_pLabelTTF81, "52902684")
	MarqueeSmoker:setText(self.m_pLabelTTF82, "52902682")
	MarqueeSmoker:setText(self.m_pLabelTTF83, "52902683")
	MarqueeSmoker:setText(self.m_pLabelTTF84, "52902929")
end

function OLegendBattleMainView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function OLegendBattleMainView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function OLegendBattleMainView_ui:onCloseClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCloseClick", pSender, event)
end

function OLegendBattleMainView_ui:onButtonOther(pSender, event)
	ButtonSmoker:forwardFunction(self, "onButtonOther", pSender, event)
end

function OLegendBattleMainView_ui:onButtonQuest(pSender, event)
	ButtonSmoker:forwardFunction(self, "onButtonQuest", pSender, event)
end

function OLegendBattleMainView_ui:onButtonLogs(pSender, event)
	ButtonSmoker:forwardFunction(self, "onButtonLogs", pSender, event)
end

function OLegendBattleMainView_ui:onButtonShop(pSender, event)
	ButtonSmoker:forwardFunction(self, "onButtonShop", pSender, event)
end

function OLegendBattleMainView_ui:onButtonBack(pSender, event)
	ButtonSmoker:forwardFunction(self, "onButtonBack", pSender, event)
end

function OLegendBattleMainView_ui:onControlEnergy(pSender, event)
	ButtonSmoker:forwardFunction(self, "onControlEnergy", pSender, event)
end

function OLegendBattleMainView_ui:onButtonEmemyInfo(pSender, event)
	ButtonSmoker:forwardFunction(self, "onButtonEmemyInfo", pSender, event)
end

function OLegendBattleMainView_ui:onButtonInfo(pSender, event)
	ButtonSmoker:forwardFunction(self, "onButtonInfo", pSender, event)
end

function OLegendBattleMainView_ui:onButtonEffect(pSender, event)
	ButtonSmoker:forwardFunction(self, "onButtonEffect", pSender, event)
end

function OLegendBattleMainView_ui:onButtonFight(pSender, event)
	ButtonSmoker:forwardFunction(self, "onButtonFight", pSender, event)
end

function OLegendBattleMainView_ui:onButtonQB(pSender, event)
	ButtonSmoker:forwardFunction(self, "onButtonQB", pSender, event)
end

function OLegendBattleMainView_ui:onAddClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onAddClick", pSender, event)
end

function OLegendBattleMainView_ui:onSubClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onSubClick", pSender, event)
end

function OLegendBattleMainView_ui:onButtonArmor(pSender, event)
	ButtonSmoker:forwardFunction(self, "onButtonArmor", pSender, event)
end

function OLegendBattleMainView_ui:onButtonMEQ(pSender, event)
	ButtonSmoker:forwardFunction(self, "onButtonMEQ", pSender, event)
end

function OLegendBattleMainView_ui:onButtonSecWeapon(pSender, event)
	ButtonSmoker:forwardFunction(self, "onButtonSecWeapon", pSender, event)
end

return OLegendBattleMainView_ui

