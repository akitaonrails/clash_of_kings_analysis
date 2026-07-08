----------------------------
-- Author: Elex
-- Date: 2025-02-24 Monday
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
local MarchFormationView_ui = class("MarchFormationView_ui")

--#ui propertys


--#function
function MarchFormationView_ui:create(owner, viewType, paramTable)
	local ret = MarchFormationView_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:DoRes(306, true)
	CustomUtility:DoRes(504, true)
	CustomUtility:DoRes(7, true)
	CustomUtility:LoadUi("MarchFormationView2.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function MarchFormationView_ui:initLang()
end

function MarchFormationView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function MarchFormationView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function MarchFormationView_ui:onClickHeroBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickHeroBtn", pSender, event)
end

function MarchFormationView_ui:onClickDelHero(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickDelHero", pSender, event)
end

function MarchFormationView_ui:onClickDragonBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickDragonBtn", pSender, event)
end

function MarchFormationView_ui:onClickDelDragon(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickDelDragon", pSender, event)
end

function MarchFormationView_ui:onClickAormation(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickAormation", pSender, event)
end

function MarchFormationView_ui:onClickDelBook(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickDelBook", pSender, event)
end

function MarchFormationView_ui:onClickBtnAngleArmy(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnAngleArmy", pSender, event)
end

function MarchFormationView_ui:onHelpClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onHelpClick", pSender, event)
end

function MarchFormationView_ui:onAddClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onAddClick", pSender, event)
end

function MarchFormationView_ui:onClickQuickBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickQuickBtn", pSender, event)
end

function MarchFormationView_ui:onClickMarchBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickMarchBtn", pSender, event)
end

function MarchFormationView_ui:onClickFormatModeBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickFormatModeBtn", pSender, event)
end

function MarchFormationView_ui:onClickFormatPercentBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickFormatPercentBtn", pSender, event)
end

function MarchFormationView_ui:onClickFormatAbsuoluteBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickFormatAbsuoluteBtn", pSender, event)
end

function MarchFormationView_ui:onClickBtnSelMarch1(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnSelMarch1", pSender, event)
end

function MarchFormationView_ui:onClickBtnSelMarch2(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnSelMarch2", pSender, event)
end

function MarchFormationView_ui:onClickBtnSelMarch3(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnSelMarch3", pSender, event)
end

function MarchFormationView_ui:onClickBtnSelMarch4(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnSelMarch4", pSender, event)
end

function MarchFormationView_ui:onClickBtnSelMarch5(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnSelMarch5", pSender, event)
end

function MarchFormationView_ui:onClickBtnSelMarch6(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnSelMarch6", pSender, event)
end

function MarchFormationView_ui:onClickShareBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickShareBtn", pSender, event)
end

return MarchFormationView_ui

