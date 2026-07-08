----------------------------
-- Author: Elex
-- Date: 2022-10-13 Thursday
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
local DragonTowerSweepResultNew_ui = class("DragonTowerSweepResultNew_ui")

--#ui propertys


--#function
function DragonTowerSweepResultNew_ui:create(owner, viewType, paramTable)
	local ret = DragonTowerSweepResultNew_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("DragonTowerSweepResultNew.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function DragonTowerSweepResultNew_ui:initLang()
	LabelSmoker:setText(self.autounity3848, "169009")
	LabelSmoker:setText(self.m_pLabelTTF1665479101, "52512431")
	LabelSmoker:setText(self.m_pLabelTTF1665479109, "101274")
end

function DragonTowerSweepResultNew_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function DragonTowerSweepResultNew_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function DragonTowerSweepResultNew_ui:onClickBtnBuy(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnBuy", pSender, event)
end

function DragonTowerSweepResultNew_ui:onControlButtonSure(pSender, event)
	ButtonSmoker:forwardFunction(self, "onControlButtonSure", pSender, event)
end

return DragonTowerSweepResultNew_ui

