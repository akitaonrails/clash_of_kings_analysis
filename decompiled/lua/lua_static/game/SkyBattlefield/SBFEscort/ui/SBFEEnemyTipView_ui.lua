----------------------------
-- Author: Elex
-- Date: 2023-12-12 Tuesday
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
local SBFEEnemyTipView_ui = class("SBFEEnemyTipView_ui")

--#ui propertys


--#function
function SBFEEnemyTipView_ui:create(owner, viewType, paramTable)
	local ret = SBFEEnemyTipView_ui.new()
	CustomUtility:DoRes(100, true)
	CustomUtility:LoadUi("SBFEEnemyTipView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function SBFEEnemyTipView_ui:initLang()
	LabelSmoker:setText(self.m_tipTitle, "5504317")
	ButtonSmoker:setText(self.m_btn, "5504335")
end

function SBFEEnemyTipView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function SBFEEnemyTipView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function SBFEEnemyTipView_ui:onClickBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtn", pSender, event)
end

function SBFEEnemyTipView_ui:onClickSet(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickSet", pSender, event)
end

return SBFEEnemyTipView_ui

