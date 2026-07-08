----------------------------
-- Author: Elex
-- Date: 2026-01-26 Monday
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
local AbyssWarAreaView_ui = class("AbyssWarAreaView_ui")

--#ui propertys


--#function
function AbyssWarAreaView_ui:create(owner, viewType, paramTable)
	local ret = AbyssWarAreaView_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:DoRes(519, true)
	CustomUtility:DoRes(666, true)
	CustomUtility:LoadUi("AbyssWarAreaView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function AbyssWarAreaView_ui:initLang()
	LabelSmoker:setText(self.m_BattleReportName, "52793115")
	LabelSmoker:setText(self.m_labelTitle, "105150")
end

function AbyssWarAreaView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function AbyssWarAreaView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function AbyssWarAreaView_ui:onBtnBattleReport(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtnBattleReport", pSender, event)
end

function AbyssWarAreaView_ui:onClickBtnBack(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnBack", pSender, event)
end

function AbyssWarAreaView_ui:onControlButton2(pSender, event)
	ButtonSmoker:forwardFunction(self, "onControlButton2", pSender, event)
end

return AbyssWarAreaView_ui

