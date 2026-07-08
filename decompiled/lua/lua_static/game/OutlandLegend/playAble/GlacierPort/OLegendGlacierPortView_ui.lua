----------------------------
-- Author: Elex
-- Date: 2025-05-07 Wednesday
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
local OLegendGlacierPortView_ui = class("OLegendGlacierPortView_ui")

--#ui propertys


--#function
function OLegendGlacierPortView_ui:create(owner, viewType, paramTable)
	local ret = OLegendGlacierPortView_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("OLegendGlacierPortView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function OLegendGlacierPortView_ui:initLang()
	ButtonSmoker:setText(self.m_btnBuild, "52904130")
	ButtonSmoker:setText(self.m_btnGo, "180132")
	ButtonSmoker:setText(self.m_btnBattle, "52904129")
	ButtonSmoker:setText(self.m_btnLeft, "52904127")
	ButtonSmoker:setText(self.m_btnRight, "52904128")
end

function OLegendGlacierPortView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function OLegendGlacierPortView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function OLegendGlacierPortView_ui:onButtonBuild(pSender, event)
	ButtonSmoker:forwardFunction(self, "onButtonBuild", pSender, event)
end

function OLegendGlacierPortView_ui:onButtonGo(pSender, event)
	ButtonSmoker:forwardFunction(self, "onButtonGo", pSender, event)
end

function OLegendGlacierPortView_ui:onButtonBattle(pSender, event)
	ButtonSmoker:forwardFunction(self, "onButtonBattle", pSender, event)
end

function OLegendGlacierPortView_ui:onBtnLeftClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtnLeftClick", pSender, event)
end

function OLegendGlacierPortView_ui:onBtnRightClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtnRightClick", pSender, event)
end

return OLegendGlacierPortView_ui

